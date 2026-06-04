import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bcrypt/bcrypt.dart';
import '../../domain/entities/user.dart' as app;
import '../../domain/repositories/auth_repository.dart';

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
    final data = await _client
        .from('profiles')
        .select()
        .eq('username', username)
        .maybeSingle();

    if (data == null) throw Exception('User not found');

    final isValid = BCrypt.checkpw(password, data['password_hash']);
    if (!isValid) throw Exception('Invalid password');

    await _saveUserId(data['id']);
    return _mapToUser(data);
  }

  @override
  Future<app.User> register(
    String username, String email, String password, String fullName,
  ) async {
    final existing = await _client
        .from('profiles')
        .select()
        .eq('username', username)
        .maybeSingle();

    if (existing != null) throw Exception('Username already exists');

    final emailExists = await _client
        .from('profiles')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (emailExists != null) throw Exception('Email already exists');

    final hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

    final data = await _client.from('profiles').insert({
      'username': username,
      'email': email,
      'password_hash': hashedPassword,
      'full_name': fullName,
      'role': 'user',
    }).select().single();

    await _saveUserId(data['id']);
    return _mapToUser(data);
  }

  @override
  Future<void> logout() async {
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
    final data = await _client
        .from('profiles')
        .select('password_hash')
        .eq('id', userId)
        .single();

    final isValid = BCrypt.checkpw(currentPassword, data['password_hash']);
    if (!isValid) throw Exception('Current password is incorrect');

    final newHash = BCrypt.hashpw(newPassword, BCrypt.gensalt());

    await _client
        .from('profiles')
        .update({'password_hash': newHash})
        .eq('id', userId);
  }

  @override
  Future<List<app.User>> getAdminUsers() async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('role', 'admin');
    return (data as List).map((e) => _mapToUser(e)).toList();
  }

  app.User _mapToUser(Map<String, dynamic> data) {
    return app.User(
      id: data['id'],
      username: data['username'],
      email: data['email'],
      fullName: data['full_name'],
      role: app.UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => app.UserRole.user,
      ),
      avatarUrl: data['avatar_url'],
      createdAt: DateTime.parse(data['created_at']),
    );
  }
}
