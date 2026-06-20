import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../mock/mock_data.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<User?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return MockData.currentUser;
  }

  @override
  Future<User> login(String username, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    final user = MockData.users.firstWhere(
      (u) => u.username == username,
      orElse: () => throw Exception('User not found'),
    );

    if (password != 'password') {
      throw Exception('Invalid password');
    }

    MockData.currentUser = user;
    return user;
  }

  @override
  Future<User> register(String username, String email, String password, String fullName) async {
    await Future.delayed(const Duration(seconds: 1));

    final newUser = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      username: username,
      email: email,
      fullName: fullName,
      role: UserRole.user,
      createdAt: DateTime.now(),
    );

    MockData.users.add(newUser);
    MockData.currentUser = newUser;
    return newUser;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    MockData.currentUser = null;
  }

  @override
  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));

    MockData.users.firstWhere(
      (u) => u.email == email,
      orElse: () => throw Exception('Email not found'),
    );
  }

  @override
  Future<void> updatePassword(String userId, String currentPassword, String newPassword) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (currentPassword != 'password') {
      throw Exception('Current password is incorrect');
    }
  }

  @override
  Future<List<User>> getHelpdeskUsers() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.users.where((u) => u.role == UserRole.helpdesk).toList();
  }

  @override
  Future<List<User>> getAdminUsers() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.users.where((u) => u.role == UserRole.admin).toList();
  }

  @override
  Future<User> updateProfile(String userId, {String? fullName, String? email}) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = MockData.users.indexWhere((u) => u.id == userId);
    if (index == -1) throw Exception('User not found');

    final updated = MockData.users[index].copyWith(
      fullName: fullName ?? MockData.users[index].fullName,
      email: email ?? MockData.users[index].email,
    );

    MockData.users[index] = updated;
    MockData.currentUser = updated;
    return updated;
  }
}
