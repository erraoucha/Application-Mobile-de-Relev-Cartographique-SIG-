/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Modèle User - Représente un utilisateur de l'application
/// ==========================================================================

class User {
  final String id;
  final String username;
  final String? passwordHash;
  final String? fullName;
  final String? email;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  User({
    required this.id,
    required this.username,
    this.passwordHash,
    this.fullName,
    this.email,
    this.role = 'user',
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  /// Créer un User à partir d'un Map (depuis SQLite)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String?,
      fullName: map['full_name'] as String?,
      email: map['email'] as String?,
      role: map['role'] as String? ?? 'user',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isActive: (map['is_active'] as int?) == 1,
    );
  }

  /// Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password_hash': passwordHash,
      'full_name': fullName,
      'email': email,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  /// Créer une copie avec des modifications
  User copyWith({
    String? id,
    String? username,
    String? passwordHash,
    String? fullName,
    String? email,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, fullName: $fullName, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
