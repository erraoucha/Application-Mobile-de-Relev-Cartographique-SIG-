/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Modèle PolygonPoint - Représente un point d'un polygone
/// ==========================================================================

import 'package:latlong2/latlong.dart';

/// Modèle représentant un point d'un polygone stocké en base de données
class PolygonPoint {
  final String id;
  final String constructionId;
  final double latitude;
  final double longitude;
  final int pointOrder;

  PolygonPoint({
    required this.id,
    required this.constructionId,
    required this.latitude,
    required this.longitude,
    required this.pointOrder,
  });

  /// Créer un PolygonPoint à partir d'un Map (depuis SQLite)
  factory PolygonPoint.fromMap(Map<String, dynamic> map) {
    return PolygonPoint(
      id: map['id'] as String,
      constructionId: map['construction_id'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      pointOrder: map['point_order'] as int,
    );
  }

  /// Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'construction_id': constructionId,
      'latitude': latitude,
      'longitude': longitude,
      'point_order': pointOrder,
    };
  }

  /// Convertir en LatLng pour flutter_map
  LatLng toLatLng() {
    return LatLng(latitude, longitude);
  }

  /// Créer un PolygonPoint à partir d'un LatLng
  factory PolygonPoint.fromLatLng({
    required String id,
    required String constructionId,
    required LatLng latLng,
    required int pointOrder,
  }) {
    return PolygonPoint(
      id: id,
      constructionId: constructionId,
      latitude: latLng.latitude,
      longitude: latLng.longitude,
      pointOrder: pointOrder,
    );
  }

  @override
  String toString() {
    return 'PolygonPoint(lat: $latitude, lng: $longitude, order: $pointOrder)';
  }
}
