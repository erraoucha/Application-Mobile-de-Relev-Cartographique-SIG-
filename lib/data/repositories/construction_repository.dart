/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Repository Construction - Gestion des opérations CRUD pour les constructions
/// ==========================================================================

import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/database_service.dart';
import '../../core/constants/app_constants.dart';
import '../models/models.dart';

/// Repository pour la gestion des constructions
class ConstructionRepository {
  final DatabaseService _databaseService;
  final Uuid _uuid = const Uuid();

  ConstructionRepository({DatabaseService? databaseService})
      : _databaseService = databaseService ?? DatabaseService();

  /// Obtenir toutes les constructions avec leurs polygones
  Future<List<Construction>> getAllConstructions() async {
    final db = await _databaseService.database;
    
    // Récupérer toutes les constructions
    final List<Map<String, dynamic>> constructionMaps = await db.query(
      'constructions',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'created_at DESC',
    );

    // Pour chaque construction, récupérer les points du polygone
    final List<Construction> constructions = [];
    for (final map in constructionMaps) {
      final points = await _getPolygonPoints(map['id'] as String);
      constructions.add(Construction.fromMap(map, points: points));
    }

    return constructions;
  }

  /// Obtenir les constructions par utilisateur
  Future<List<Construction>> getConstructionsByUser(String userId) async {
    final db = await _databaseService.database;
    
    final List<Map<String, dynamic>> constructionMaps = await db.query(
      'constructions',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'active'],
      orderBy: 'created_at DESC',
    );

    final List<Construction> constructions = [];
    for (final map in constructionMaps) {
      final points = await _getPolygonPoints(map['id'] as String);
      constructions.add(Construction.fromMap(map, points: points));
    }

    return constructions;
  }

  /// Obtenir une construction par son ID
  Future<Construction?> getConstructionById(String id) async {
    final db = await _databaseService.database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'constructions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    final points = await _getPolygonPoints(id);
    return Construction.fromMap(maps.first, points: points);
  }

  /// Rechercher des constructions par critères multiples
  Future<List<Construction>> searchConstructions({
    String? query,
    ConstructionType? type,
    String? city,
    String? zone,
  }) async {
    final db = await _databaseService.database;
    
    final List<String> whereConditions = ['status = ?'];
    final List<dynamic> whereArgs = ['active'];

    if (query != null && query.isNotEmpty) {
      whereConditions.add('(address LIKE ? OR city LIKE ? OR zone LIKE ? OR contact_name LIKE ?)');
      final searchPattern = '%$query%';
      whereArgs.addAll([searchPattern, searchPattern, searchPattern, searchPattern]);
    }

    if (type != null) {
      whereConditions.add('construction_type = ?');
      whereArgs.add(type.value);
    }

    if (city != null && city.isNotEmpty) {
      whereConditions.add('city LIKE ?');
      whereArgs.add('%$city%');
    }

    if (zone != null && zone.isNotEmpty) {
      whereConditions.add('zone LIKE ?');
      whereArgs.add('%$zone%');
    }

    final List<Map<String, dynamic>> constructionMaps = await db.query(
      'constructions',
      where: whereConditions.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );

    final List<Construction> constructions = [];
    for (final map in constructionMaps) {
      final points = await _getPolygonPoints(map['id'] as String);
      constructions.add(Construction.fromMap(map, points: points));
    }

    return constructions;
  }

  /// Créer une nouvelle construction avec son polygone
  Future<Construction> createConstruction(Construction construction) async {
    final db = await _databaseService.database;
    
    // Insérer la construction
    await db.insert('constructions', construction.toMap());

    // Insérer les points du polygone
    for (int i = 0; i < construction.polygonPoints.length; i++) {
      final point = PolygonPoint.fromLatLng(
        id: _uuid.v4(),
        constructionId: construction.id,
        latLng: construction.polygonPoints[i],
        pointOrder: i,
      );
      await db.insert('polygon_points', point.toMap());
    }

    return construction;
  }

  /// Mettre à jour une construction
  Future<Construction> updateConstruction(Construction construction) async {
    final db = await _databaseService.database;
    
    final updatedConstruction = construction.copyWith(
      updatedAt: DateTime.now(),
    );

    // Mettre à jour la construction
    await db.update(
      'constructions',
      updatedConstruction.toMap(),
      where: 'id = ?',
      whereArgs: [construction.id],
    );

    // Supprimer les anciens points et ajouter les nouveaux
    await db.delete(
      'polygon_points',
      where: 'construction_id = ?',
      whereArgs: [construction.id],
    );

    for (int i = 0; i < construction.polygonPoints.length; i++) {
      final point = PolygonPoint.fromLatLng(
        id: _uuid.v4(),
        constructionId: construction.id,
        latLng: construction.polygonPoints[i],
        pointOrder: i,
      );
      await db.insert('polygon_points', point.toMap());
    }

    return updatedConstruction;
  }

  /// Supprimer une construction (soft delete)
  Future<void> deleteConstruction(String id) async {
    final db = await _databaseService.database;
    
    await db.update(
      'constructions',
      {
        'status': 'deleted',
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Supprimer définitivement une construction
  Future<void> hardDeleteConstruction(String id) async {
    final db = await _databaseService.database;
    
    // Les points du polygone sont supprimés automatiquement grâce à ON DELETE CASCADE
    await db.delete(
      'constructions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Obtenir les statistiques par type de construction
  Future<Map<ConstructionType, int>> getStatsByType() async {
    final db = await _databaseService.database;
    
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT construction_type, COUNT(*) as count
      FROM constructions
      WHERE status = 'active'
      GROUP BY construction_type
    ''');

    final Map<ConstructionType, int> stats = {};
    for (final row in results) {
      final type = ConstructionType.fromValue(row['construction_type'] as String);
      stats[type] = row['count'] as int;
    }

    return stats;
  }

  /// Obtenir le nombre total de constructions
  Future<int> getTotalCount() async {
    final db = await _databaseService.database;
    
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM constructions WHERE status = 'active'
    ''');

    return result.first['count'] as int;
  }

  /// Méthode privée pour récupérer les points d'un polygone
  Future<List<LatLng>> _getPolygonPoints(String constructionId) async {
    final db = await _databaseService.database;
    
    final List<Map<String, dynamic>> pointMaps = await db.query(
      'polygon_points',
      where: 'construction_id = ?',
      whereArgs: [constructionId],
      orderBy: 'point_order ASC',
    );

    return pointMaps.map((map) => PolygonPoint.fromMap(map).toLatLng()).toList();
  }

  /// Obtenir les villes distinctes
  Future<List<String>> getDistinctCities() async {
    final db = await _databaseService.database;
    
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT DISTINCT city FROM constructions 
      WHERE status = 'active' AND city IS NOT NULL AND city != ''
      ORDER BY city
    ''');

    return results.map((row) => row['city'] as String).toList();
  }

  /// Obtenir les zones distinctes
  Future<List<String>> getDistinctZones() async {
    final db = await _databaseService.database;
    
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT DISTINCT zone FROM constructions 
      WHERE status = 'active' AND zone IS NOT NULL AND zone != ''
      ORDER BY zone
    ''');

    return results.map((row) => row['zone'] as String).toList();
  }
}
