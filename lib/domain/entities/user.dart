enum UserRole { admin, helpdesk, user }

class User {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final UserRole role;
  final String? avatarUrl;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isHelpdesk => role == UserRole.helpdesk;
  bool get isUser => role == UserRole.user;
  bool get canManageTickets => isAdmin || isHelpdesk;

  User copyWith({
    String? username,
    String? email,
    String? fullName,
    String? avatarUrl,
  }) {
    return User(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt,
    );
  }
}
