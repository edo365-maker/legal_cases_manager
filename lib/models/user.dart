class User {
  final int? id;
  final String username;
  final String passwordHash;
  final String fullName;
  final String role;
  final String createdAt;

  User({
    this.id,
    required this.username,
    required this.passwordHash,
    required this.fullName,
    required this.role,
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      passwordHash: map['password_hash'],
      fullName: map['full_name'],
      role: map['role'],
      createdAt: map['created_at'],
    );
  }
}
