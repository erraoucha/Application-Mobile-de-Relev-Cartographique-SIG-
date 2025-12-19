/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Service de base de données SQLite
/// Gère la création, la connexion et les opérations sur la base de données
/// ==========================================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../constants/app_constants.dart';

/// Service singleton pour la gestion de la base de données SQLite
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  /// Obtenir l'instance de la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialiser la base de données
  Future<Database> _initDatabase() async {
    final String path = join(await getDatabasesPath(), AppConstants.databaseName);
    
    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Création des tables lors de la première installation
  Future<void> _onCreate(Database db, int version) async {
    // Table des utilisateurs
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        full_name TEXT,
        email TEXT,
        role TEXT DEFAULT 'user',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // Table des constructions (entités géographiques)
    await db.execute('''
      CREATE TABLE constructions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        address TEXT NOT NULL,
        city TEXT,
        zone TEXT,
        postal_code TEXT,
        construction_type TEXT NOT NULL,
        floor_count INTEGER DEFAULT 1,
        surface_area REAL,
        contact_name TEXT,
        contact_phone TEXT,
        contact_email TEXT,
        description TEXT,
        status TEXT DEFAULT 'active',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Table des coordonnées de polygones (points du polygone)
    await db.execute('''
      CREATE TABLE polygon_points (
        id TEXT PRIMARY KEY,
        construction_id TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        point_order INTEGER NOT NULL,
        FOREIGN KEY (construction_id) REFERENCES constructions (id) ON DELETE CASCADE
      )
    ''');

    // Table des photos associées aux constructions (optionnel)
    await db.execute('''
      CREATE TABLE construction_photos (
        id TEXT PRIMARY KEY,
        construction_id TEXT NOT NULL,
        photo_path TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (construction_id) REFERENCES constructions (id) ON DELETE CASCADE
      )
    ''');

    // Créer les index pour améliorer les performances
    await db.execute('CREATE INDEX idx_constructions_user ON constructions (user_id)');
    await db.execute('CREATE INDEX idx_constructions_type ON constructions (construction_type)');
    await db.execute('CREATE INDEX idx_constructions_city ON constructions (city)');
    await db.execute('CREATE INDEX idx_constructions_zone ON constructions (zone)');
    await db.execute('CREATE INDEX idx_polygon_points_construction ON polygon_points (construction_id)');

    // Insérer un utilisateur par défaut pour les tests
    final now = DateTime.now().toIso8601String();
    await db.insert('users', {
      'id': 'default-user-001',
      'username': 'admin',
      'password_hash': 'admin123', // En production, utiliser un hash sécurisé
      'full_name': 'Administrateur',
      'email': 'admin@agenceurbaine.ma',
      'role': 'admin',
      'created_at': now,
      'updated_at': now,
      'is_active': 1,
    });

    // Utilisateur de test
    await db.insert('users', {
      'id': 'default-user-002',
      'username': 'agent',
      'password_hash': 'agent123',
      'full_name': 'Agent Terrain',
      'email': 'agent@agenceurbaine.ma',
      'role': 'agent',
      'created_at': now,
      'updated_at': now,
      'is_active': 1,
    });
  }

  /// Migration lors des mises à jour de version
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Gérer les migrations futures ici
    if (oldVersion < 2) {
      // Exemple de migration pour version 2
      // await db.execute('ALTER TABLE constructions ADD COLUMN new_field TEXT');
    }
  }

  /// Fermer la base de données
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Supprimer et recréer la base de données (pour le développement)
  Future<void> resetDatabase() async {
    final String path = join(await getDatabasesPath(), AppConstants.databaseName);
    await deleteDatabase(path);
    _database = null;
    await database; // Recrée la base
  }
}
