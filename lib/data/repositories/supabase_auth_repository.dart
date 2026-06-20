import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart' as app;
import '../../domain/repositories/auth_repository.dart';

/// Normalize a JSON value into a `Map<String, dynamic>`.
///
/// `functions.invoke` returns `response.data` as `dynamic`; depending on the
/// deployed function version / transport quirks it can be a `Map` with
/// different generics, `null`, or a raw `String`. We normalize defensively
/// so a malformed response becomes a readable error instead of a confusing
/// `type 'Null' is not a subtype of type 'Map<String, dynamic>'` cast crash.
Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  throw Exception(
    'Unexpected server response (expected JSON object, got ${v.runtimeType}). '
    'The Edge Function may be misconfigured or the anon key invalid.',
  );
}

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String?> _getSavedUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_user_id');
  }

  Future<void> _saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', userId);
  }

  Future<void> _removeSavedUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
  }

  @override
  Future<app.User?> getCurrentUser() async {
    final userId = await _getSavedUserId();
    if (userId == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return _mapToUser(data);
  }

  @override
  Future<app.User> login(String username, String password) async {
    // Password verification happens server-side in the `login` Edge Function.
    // The plaintext password is sent over HTTPS to our function but is
    // never stored or logged by Supabase queries (no client-side bcrypt,
    // no `profiles.select()` returning password_hash to the client).
    final Map<String, dynamic> result;
    try {
      final response = await _client.functions.invoke(
        'login',
        body: {'username': username, 'password': password},
      );
      result = _asMap(response.data);
    } on Exception catch (e) {
      // Includes FunctionException (e.g. HTTP 401 invalid anon key) — surface
      // it clearly instead of letting it become a confusing type-cast error.
      throw Exception('Login request failed: $e');
    }

    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Login failed');
    }

    // Function response shape varies by deployed version:
    //   latest source → { data: {...full profile} }
    //   stale deploy  → { user: {id, username, role} }
    final raw = result['data'] ?? result['user'];
    if (raw is! Map) {
      throw Exception(
        'Login: response missing profile object. Keys: ${result.keys.toList()}',
      );
    }
    final id = _asMap(raw)['id'];
    if (id == null) throw Exception('Login: profile missing id');
    await _saveUserId(id.toString());

    // Fetch the complete profile from the table — the function may return
    // only minimal fields (id/username/role) depending on deployed version.
    return _fetchUserById(id.toString());
  }

  @override
  Future<app.User> register(
    String username, String email, String password, String fullName,
  ) async {
    // Password hashing happens server-side in the `register` Edge Function.
    final Map<String, dynamic> result;
    try {
      final response = await _client.functions.invoke(
        'register',
        body: {
          'username': username,
          'email': email,
          'password': password,
          'fullName': fullName,
        },
      );
      result = _asMap(response.data);
    } on Exception catch (e) {
      throw Exception('Register request failed: $e');
    }

    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Registration failed');
    }

    final raw = result['data'] ?? result['user'];
    if (raw is! Map) {
      throw Exception(
        'Register: response missing profile object. Keys: ${result.keys.toList()}',
      );
    }
    final id = _asMap(raw)['id'];
    if (id == null) throw Exception('Register: profile missing id');
    await _saveUserId(id.toString());
    return _fetchUserById(id.toString());
  }

  @override
  Future<void> logout() async {
    // Invalidate Supabase auth session (clears tokens/cookies).
    // Wrapped in try-catch: if signOut fails (e.g. already invalid or
    // network error), we still want to clear local state so the user
    // is logged out on the client side.
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Ignore — proceed to clear local session anyway.
    }
    await _removeSavedUserId();
  }

  @override
  Future<void> resetPassword(String email) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (data == null) throw Exception('Email not found');
  }

  @override
  Future<List<app.User>> getHelpdeskUsers() async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('role', 'helpdesk');
    return (data as List).map((e) => _mapToUser(e)).toList();
  }

  @override
  Future<void> updatePassword(String userId, String currentPassword, String newPassword) async {
    // Password verification + hashing happen server-side in the
    // `change-password` Edge Function.
    final Map<String, dynamic> result;
    try {
      final response = await _client.functions.invoke(
        'change-password',
        body: {
          'userId': userId,
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
      result = _asMap(response.data);
    } on Exception catch (e) {
      throw Exception('Change password request failed: $e');
    }

    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to change password');
    }
  }

  @override
  Future<List<app.User>> getAdminUsers() async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('role', 'admin');
    return (data as List).map((e) => _mapToUser(e)).toList();
  }

  /// Fetch a full profile row by id. Used after a successful login/register
  /// because the deployed function may return only minimal fields.
  Future<app.User> _fetchUserById(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return _mapToUser(_asMap(data));
  }

  @override
  Future<app.User> updateProfile(String userId, {String? fullName, String? email}) async {
    final updates = <String, dynamic>{};
    if (fullName != null) updates['full_name'] = fullName;
    if (email != null) updates['email'] = email;

    if (updates.isEmpty) {
      // No changes requested — return current user
      final current = await getCurrentUser();
      return current!;
    }

    final data = await _client
        .from('profiles')
        .update(updates)
        .eq('id', userId)
        .select()
        .single();

    return _mapToUser(data);
  }

  app.User _mapToUser(Map<String, dynamic> data) {
    return app.User(
      id: (data['id'] ?? '').toString(),
      username: (data['username'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      // full_name is nullable in practice — fall back to empty string.
      fullName: (data['full_name'] ?? data['fullName'] ?? '').toString(),
      role: app.UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => app.UserRole.user,
      ),
      avatarUrl: (data['avatar_url'] ?? data['avatarUrl']) as String?,
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'].toString())
          : DateTime.now(),
    );
  }
}
