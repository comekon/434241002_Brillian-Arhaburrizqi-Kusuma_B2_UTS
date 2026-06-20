import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> login(String username, String password);
  Future<User> register(String username, String email, String password, String fullName);
  Future<void> logout();
  Future<void> resetPassword(String email);
  Future<List<User>> getHelpdeskUsers();
  Future<List<User>> getAdminUsers();
  Future<void> updatePassword(String userId, String currentPassword, String newPassword);
  Future<User> updateProfile(String userId, {String? fullName, String? email});
}
