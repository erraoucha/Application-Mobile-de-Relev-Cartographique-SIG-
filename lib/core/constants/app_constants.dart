/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Constantes de l'application
/// Contient toutes les constantes utilisées dans l'application
/// ==========================================================================

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Constantes générales de l'application
class AppConstants {
  AppConstants._();

  // Informations de l'application
  static const String appName = 'SIG Mobile';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Application de relevé cartographique';
  
  // Configuration de la base de données
  static const String databaseName = 'sig_mobile.db';
  static const int databaseVersion = 1;
}

/// Constantes liées à la cartographie
class MapConstants {
  MapConstants._();

  // Centre par défaut de la carte (Maroc - Rabat)
  static const LatLng defaultCenter = LatLng(33.9716, -6.8498);
  
  // Niveaux de zoom
  static const double defaultZoom = 13.0;
  static const double minZoom = 3.0;
  static const double maxZoom = 19.0;
  
  // URL des tuiles OpenStreetMap
  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  
  // Attribution OSM
  static const String osmAttribution = '© OpenStreetMap contributors';
  
  // Configuration du système de coordonnées (WGS84)
  static const String crs = 'EPSG:4326';
}

/// Types de construction disponibles
enum ConstructionType {
  residential('Résidentiel', 'residential', Colors.red),
  commercial('Commercial', 'commercial', Colors.blue),
  industrial('Industriel', 'industrial', Colors.amber),
  administrative('Administratif', 'administrative', Colors.green),
  educational('Éducatif', 'educational', Colors.purple),
  healthcare('Santé', 'healthcare', Colors.pink),
  religious('Religieux', 'religious', Colors.teal),
  cultural('Culturel', 'cultural', Colors.orange),
  sports('Sportif', 'sports', Colors.cyan),
  other('Autre', 'other', Colors.grey);

  final String label;
  final String value;
  final Color color;

  const ConstructionType(this.label, this.value, this.color);

  /// Obtenir le type à partir de sa valeur string
  static ConstructionType fromValue(String value) {
    return ConstructionType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ConstructionType.other,
    );
  }
  
  /// Obtenir la couleur avec opacité pour le remplissage des polygones
  Color get fillColor => color.withValues(alpha: 0.3);
  
  /// Obtenir la couleur pour le contour des polygones
  Color get strokeColor => color;
}

/// Constantes des clés de stockage sécurisé
class StorageKeys {
  StorageKeys._();

  static const String userToken = 'user_token';
  static const String userId = 'user_id';
  static const String username = 'username';
  static const String isLoggedIn = 'is_logged_in';
  static const String rememberMe = 'remember_me';
}

/// Constantes des messages d'erreur
class ErrorMessages {
  ErrorMessages._();

  static const String networkError = 'Erreur de connexion réseau';
  static const String databaseError = 'Erreur de base de données';
  static const String authError = 'Erreur d\'authentification';
  static const String invalidCredentials = 'Identifiants invalides';
  static const String sessionExpired = 'Session expirée';
  static const String unknownError = 'Une erreur inattendue s\'est produite';
  static const String locationPermissionDenied = 'Permission de localisation refusée';
  static const String locationServiceDisabled = 'Service de localisation désactivé';
}

/// Constantes des messages de succès
class SuccessMessages {
  SuccessMessages._();

  static const String loginSuccess = 'Connexion réussie';
  static const String logoutSuccess = 'Déconnexion réussie';
  static const String constructionSaved = 'Construction enregistrée avec succès';
  static const String constructionUpdated = 'Construction mise à jour avec succès';
  static const String constructionDeleted = 'Construction supprimée avec succès';
}

/// Constantes de validation des formulaires
class ValidationConstants {
  ValidationConstants._();

  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;
  static const int maxAddressLength = 255;
  static const int maxPhoneLength = 20;
  static const int maxEmailLength = 100;
}

/// Constantes des dimensions et espacements
class Dimensions {
  Dimensions._();

  // Padding et marges
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Border radius
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;
  static const double radiusCircle = 100.0;

  // Tailles des icônes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  // Hauteurs des éléments
  static const double buttonHeight = 48.0;
  static const double inputHeight = 56.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 60.0;
}
