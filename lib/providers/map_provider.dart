/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Provider de la carte - Gestion de l'état de la carte
/// ==========================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/app_constants.dart';

/// Mode d'interaction avec la carte
enum MapMode {
  view,      // Mode visualisation normale
  draw,      // Mode dessin de polygone
  edit,      // Mode édition de polygone
}

/// Provider pour gérer l'état de la carte
class MapProvider with ChangeNotifier {
  MapController? _mapController;
  
  // Position et zoom
  LatLng _center = MapConstants.defaultCenter;
  double _zoom = MapConstants.defaultZoom;
  
  // Mode d'interaction
  MapMode _mode = MapMode.view;
  
  // Points du polygone en cours de dessin
  List<LatLng> _drawingPoints = [];
  
  // ID de la construction en cours d'édition
  String? _editingConstructionId;
  
  // Position GPS actuelle
  LatLng? _currentPosition;
  bool _isLocating = false;
  String? _locationError;

  // Getters
  MapController? get mapController => _mapController;
  LatLng get center => _center;
  double get zoom => _zoom;
  MapMode get mode => _mode;
  List<LatLng> get drawingPoints => List.unmodifiable(_drawingPoints);
  String? get editingConstructionId => _editingConstructionId;
  LatLng? get currentPosition => _currentPosition;
  bool get isLocating => _isLocating;
  String? get locationError => _locationError;
  bool get isDrawing => _mode == MapMode.draw;
  bool get isEditing => _mode == MapMode.edit;
  bool get canCompletePolygon => _drawingPoints.length >= 3;

  /// Initialiser le contrôleur de carte
  void setMapController(MapController controller) {
    _mapController = controller;
  }

  /// Changer le centre de la carte
  void setCenter(LatLng center) {
    _center = center;
    _mapController?.move(center, _zoom);
    notifyListeners();
  }

  /// Changer le niveau de zoom
  void setZoom(double zoom) {
    _zoom = zoom.clamp(MapConstants.minZoom, MapConstants.maxZoom);
    _mapController?.move(_center, _zoom);
    notifyListeners();
  }

  /// Se déplacer vers une position avec zoom optionnel
  void moveTo(LatLng position, {double? zoom}) {
    _center = position;
    if (zoom != null) {
      _zoom = zoom.clamp(MapConstants.minZoom, MapConstants.maxZoom);
    }
    _mapController?.move(_center, _zoom);
    notifyListeners();
  }

  /// Centrer sur une construction
  void centerOnConstruction(LatLng center) {
    moveTo(center, zoom: 17.0);
  }

  /// Passer en mode dessin
  void startDrawing() {
    _mode = MapMode.draw;
    _drawingPoints = [];
    _editingConstructionId = null;
    notifyListeners();
  }

  /// Passer en mode édition
  void startEditing(String constructionId, List<LatLng> existingPoints) {
    _mode = MapMode.edit;
    _editingConstructionId = constructionId;
    _drawingPoints = List.from(existingPoints);
    notifyListeners();
  }

  /// Revenir au mode visualisation
  void cancelDrawing() {
    _mode = MapMode.view;
    _drawingPoints = [];
    _editingConstructionId = null;
    notifyListeners();
  }

  /// Ajouter un point au polygone en cours de dessin
  void addPoint(LatLng point) {
    if (_mode == MapMode.draw || _mode == MapMode.edit) {
      _drawingPoints.add(point);
      notifyListeners();
    }
  }

  /// Supprimer le dernier point ajouté
  void removeLastPoint() {
    if (_drawingPoints.isNotEmpty) {
      _drawingPoints.removeLast();
      notifyListeners();
    }
  }

  /// Effacer tous les points du dessin
  void clearDrawing() {
    _drawingPoints = [];
    notifyListeners();
  }

  /// Finaliser le polygone (retourne les points)
  List<LatLng> completePolygon() {
    if (_drawingPoints.length < 3) {
      return [];
    }
    final points = List<LatLng>.from(_drawingPoints);
    return points;
  }

  /// Obtenir la position GPS actuelle
  Future<void> getCurrentLocation() async {
    _isLocating = true;
    _locationError = null;
    notifyListeners();

    try {
      // Vérifier si le service de localisation est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationError = ErrorMessages.locationServiceDisabled;
        _isLocating = false;
        notifyListeners();
        return;
      }

      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _locationError = ErrorMessages.locationPermissionDenied;
          _isLocating = false;
          notifyListeners();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _locationError = ErrorMessages.locationPermissionDenied;
        _isLocating = false;
        notifyListeners();
        return;
      }

      // Obtenir la position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      _currentPosition = LatLng(position.latitude, position.longitude);
      moveTo(_currentPosition!, zoom: 17.0);
      
    } catch (e) {
      _locationError = ErrorMessages.unknownError;
    }

    _isLocating = false;
    notifyListeners();
  }

  /// Mettre à jour un point spécifique du polygone (pour l'édition)
  void updatePoint(int index, LatLng newPosition) {
    if (index >= 0 && index < _drawingPoints.length) {
      _drawingPoints[index] = newPosition;
      notifyListeners();
    }
  }

  /// Insérer un point à une position spécifique
  void insertPoint(int index, LatLng point) {
    if (index >= 0 && index <= _drawingPoints.length) {
      _drawingPoints.insert(index, point);
      notifyListeners();
    }
  }

  /// Supprimer un point à une position spécifique
  void removePointAt(int index) {
    if (index >= 0 && index < _drawingPoints.length && _drawingPoints.length > 3) {
      _drawingPoints.removeAt(index);
      notifyListeners();
    }
  }

  /// Effacer l'erreur de localisation
  void clearLocationError() {
    _locationError = null;
    notifyListeners();
  }
}
