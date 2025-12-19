/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Repository User - Gestion des opérations CRUD pour les utilisateurs
/// ==========================================================================

import '../../core/database/database_service.dart';
import '../models/user_model.dart';

/// Repository pour la gestion des utilisateurs
class UserRepository {
  final DatabaseService _databaseService;

  UserRepository({DatabaseService? databaseService})
      : _databaseService = databaseService ?? DatabaseService();

  /// Obtenir tous les utilisateurs
  Future<List<User>> getAllUsers() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'is_active = ?',
      whereArgs: [1],
    );
    return maps.map((map) => User.fromMap(map)).toList();
  }

  /// Obtenir un utilisateur par son ID
  Future<User?> getUserById(String id) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Obtenir un utilisateur par son nom d'utilisateur
  Future<User?> getUserByUsername(String username) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Authentifier un utilisateur
  Future<User?> authenticate(String username, String password) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ? AND password_hash = ? AND is_active = ?',
      whereArgs: [username, password, 1],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Créer un nouvel utilisateur
  Future<User> createUser(User user) async {
    final db = await _databaseService.database;
    await db.insert('users', user.toMap());
    return user;
  }

  /// Mettre à jour un utilisateur
  Future<User> updateUser(User user) async {
    final db = await _databaseService.database;
    final updatedUser = user.copyWith(updatedAt: DateTime.now());
    await db.update(
      'users',
      updatedUser.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
    return updatedUser;
  }

  /// Supprimer un utilisateur (soft delete)
  Future<void> deleteUser(String id) async {
    final db = await _databaseService.database;
    await db.update(
      'users',
      {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Changer le mot de passe d'un utilisateur
  Future<void> changePassword(String userId, String newPasswordHash) async {
    final db = await _databaseService.database;
    await db.update(
      'users',
      {
        'password_hash': newPasswordHash,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}
