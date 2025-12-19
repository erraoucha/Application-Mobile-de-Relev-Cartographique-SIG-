/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Modèle Construction - Représente une construction relevée sur le terrain
/// ==========================================================================

import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';

/// Modèle représentant une construction avec ses données attributaires
class Construction {
  final String id;
  final String userId;
  final String address;
  final String? city;
  final String? zone;
  final String? postalCode;
  final ConstructionType constructionType;
  final int floorCount;
  final double? surfaceArea;
  final String? contactName;
  final String? contactPhone;
  final String? contactEmail;
  final String? description;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  /// Liste des points du polygone
  final List<LatLng> polygonPoints;

  Construction({
    required this.id,
    required this.userId,
    required this.address,
    this.city,
    this.zone,
    this.postalCode,
    required this.constructionType,
    this.floorCount = 1,
    this.surfaceArea,
    this.contactName,
    this.contactPhone,
    this.contactEmail,
    this.description,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    required this.polygonPoints,
  });

  /// Créer une Construction à partir d'un Map (depuis SQLite)
  /// Note: Les points du polygone doivent être ajoutés séparément
  factory Construction.fromMap(Map<String, dynamic> map, {List<LatLng>? points}) {
    return Construction(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      address: map['address'] as String,
      city: map['city'] as String?,
      zone: map['zone'] as String?,
      postalCode: map['postal_code'] as String?,
      constructionType: ConstructionType.fromValue(map['construction_type'] as String),
      floorCount: map['floor_count'] as int? ?? 1,
      surfaceArea: map['surface_area'] as double?,
      contactName: map['contact_name'] as String?,
      contactPhone: map['contact_phone'] as String?,
      contactEmail: map['contact_email'] as String?,
      description: map['description'] as String?,
      status: map['status'] as String? ?? 'active',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      polygonPoints: points ?? [],
    );
  }

  /// Convertir en Map pour SQLite (sans les points du polygone)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'address': address,
      'city': city,
      'zone': zone,
      'postal_code': postalCode,
      'construction_type': constructionType.value,
      'floor_count': floorCount,
      'surface_area': surfaceArea,
      'contact_name': contactName,
      'contact_phone': contactPhone,
      'contact_email': contactEmail,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Calculer le centre du polygone (centroïde)
  LatLng get center {
    if (polygonPoints.isEmpty) {
      return MapConstants.defaultCenter;
    }
    
    double latSum = 0;
    double lngSum = 0;
    
    for (final point in polygonPoints) {
      latSum += point.latitude;
      lngSum += point.longitude;
    }
    
    return LatLng(
      latSum / polygonPoints.length,
      lngSum / polygonPoints.length,
    );
  }

  /// Calculer la surface approximative du polygone en m²
  /// Utilise la formule de Shoelace pour les polygones
  double get calculatedArea {
    if (polygonPoints.length < 3) return 0;
    
    const double earthRadius = 6371000; // Rayon de la Terre en mètres
    double area = 0;
    
    for (int i = 0; i < polygonPoints.length; i++) {
      final j = (i + 1) % polygonPoints.length;
      final lat1 = polygonPoints[i].latitudeInRad;
      final lat2 = polygonPoints[j].latitudeInRad;
      final lng1 = polygonPoints[i].longitudeInRad;
      final lng2 = polygonPoints[j].longitudeInRad;
      
      area += (lng2 - lng1) * (2 + lat1.sin() + lat2.sin());
    }
    
    area = (area * earthRadius * earthRadius / 2).abs();
    return area;
  }

  /// Obtenir la couleur selon le type de construction
  get color => constructionType.color;
  
  /// Obtenir la couleur de remplissage
  get fillColor => constructionType.fillColor;

  /// Créer une copie avec des modifications
  Construction copyWith({
    String? id,
    String? userId,
    String? address,
    String? city,
    String? zone,
    String? postalCode,
    ConstructionType? constructionType,
    int? floorCount,
    double? surfaceArea,
    String? contactName,
    String? contactPhone,
    String? contactEmail,
    String? description,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<LatLng>? polygonPoints,
  }) {
    return Construction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      address: address ?? this.address,
      city: city ?? this.city,
      zone: zone ?? this.zone,
      postalCode: postalCode ?? this.postalCode,
      constructionType: constructionType ?? this.constructionType,
      floorCount: floorCount ?? this.floorCount,
      surfaceArea: surfaceArea ?? this.surfaceArea,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      polygonPoints: polygonPoints ?? this.polygonPoints,
    );
  }

  @override
  String toString() {
    return 'Construction(id: $id, address: $address, type: ${constructionType.label}, points: ${polygonPoints.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Construction && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Extension pour convertir les degrés en radians
extension on double {
  double get latitudeInRad => this * 3.141592653589793 / 180;
  double get longitudeInRad => this * 3.141592653589793 / 180;
  double sin() => _sin(this);
}

double _sin(double x) {
  // Approximation de Taylor pour sin
  double result = x;
  double term = x;
  for (int i = 1; i <= 10; i++) {
    term *= -x * x / ((2 * i) * (2 * i + 1));
    result += term;
  }
  return result;
}
