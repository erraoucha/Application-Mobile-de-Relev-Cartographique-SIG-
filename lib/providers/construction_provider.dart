/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Provider des constructions - Gestion de l'état des constructions
/// ==========================================================================

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/models.dart';
import '../../data/repositories/construction_repository.dart';

/// États possibles du chargement
enum LoadingStatus {
  initial,
  loading,
  loaded,
  error,
}

/// Provider pour gérer l'état des constructions
class ConstructionProvider with ChangeNotifier {
  final ConstructionRepository _repository;
  final Uuid _uuid = const Uuid();

  LoadingStatus _status = LoadingStatus.initial;
  List<Construction> _constructions = [];
  List<Construction> _filteredConstructions = [];
  Construction? _selectedConstruction;
  String? _errorMessage;

  // Filtres actifs
  String _searchQuery = '';
  ConstructionType? _typeFilter;
  String? _cityFilter;
  String? _zoneFilter;

  // Listes pour les filtres
  List<String> _cities = [];
  List<String> _zones = [];

  // Statistiques
  Map<ConstructionType, int> _stats = {};

  ConstructionProvider({ConstructionRepository? repository})
      : _repository = repository ?? ConstructionRepository();

  // Getters
  LoadingStatus get status => _status;
  List<Construction> get constructions => _constructions;
  List<Construction> get filteredConstructions => _filteredConstructions;
  Construction? get selectedConstruction => _selectedConstruction;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == LoadingStatus.loading;
  
  String get searchQuery => _searchQuery;
  ConstructionType? get typeFilter => _typeFilter;
  String? get cityFilter => _cityFilter;
  String? get zoneFilter => _zoneFilter;
  
  List<String> get cities => _cities;
  List<String> get zones => _zones;
  Map<ConstructionType, int> get stats => _stats;
  int get totalCount => _constructions.length;

  /// Charger toutes les constructions
  Future<void> loadConstructions() async {
    _status = LoadingStatus.loading;
    notifyListeners();

    try {
      _constructions = await _repository.getAllConstructions();
      _applyFilters();
      await _loadFilterOptions();
      await _loadStats();
      _status = LoadingStatus.loaded;
    } catch (e) {
      _status = LoadingStatus.error;
      _errorMessage = ErrorMessages.databaseError;
    }

    notifyListeners();
  }

  /// Charger les options de filtres (villes et zones)
  Future<void> _loadFilterOptions() async {
    try {
      _cities = await _repository.getDistinctCities();
      _zones = await _repository.getDistinctZones();
    } catch (e) {
      // Ignorer les erreurs pour les filtres
    }
  }

  /// Charger les statistiques
  Future<void> _loadStats() async {
    try {
      _stats = await _repository.getStatsByType();
    } catch (e) {
      // Ignorer les erreurs pour les stats
    }
  }

  /// Rechercher des constructions
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Filtrer par type de construction
  void filterByType(ConstructionType? type) {
    _typeFilter = type;
    _applyFilters();
    notifyListeners();
  }

  /// Filtrer par ville
  void filterByCity(String? city) {
    _cityFilter = city;
    _applyFilters();
    notifyListeners();
  }

  /// Filtrer par zone
  void filterByZone(String? zone) {
    _zoneFilter = zone;
    _applyFilters();
    notifyListeners();
  }

  /// Réinitialiser tous les filtres
  void clearFilters() {
    _searchQuery = '';
    _typeFilter = null;
    _cityFilter = null;
    _zoneFilter = null;
    _filteredConstructions = List.from(_constructions);
    notifyListeners();
  }

  /// Appliquer les filtres sur la liste
  void _applyFilters() {
    _filteredConstructions = _constructions.where((construction) {
      // Filtre par recherche textuelle
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesAddress = construction.address.toLowerCase().contains(query);
        final matchesCity = construction.city?.toLowerCase().contains(query) ?? false;
        final matchesZone = construction.zone?.toLowerCase().contains(query) ?? false;
        final matchesContact = construction.contactName?.toLowerCase().contains(query) ?? false;
        
        if (!matchesAddress && !matchesCity && !matchesZone && !matchesContact) {
          return false;
        }
      }

      // Filtre par type
      if (_typeFilter != null && construction.constructionType != _typeFilter) {
        return false;
      }

      // Filtre par ville
      if (_cityFilter != null && _cityFilter!.isNotEmpty) {
        if (construction.city != _cityFilter) {
          return false;
        }
      }

      // Filtre par zone
      if (_zoneFilter != null && _zoneFilter!.isNotEmpty) {
        if (construction.zone != _zoneFilter) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Sélectionner une construction
  void selectConstruction(Construction? construction) {
    _selectedConstruction = construction;
    notifyListeners();
  }

  /// Sélectionner une construction par ID
  Future<void> selectConstructionById(String id) async {
    try {
      _selectedConstruction = await _repository.getConstructionById(id);
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorMessages.databaseError;
      notifyListeners();
    }
  }

  /// Créer une nouvelle construction
  Future<Construction?> createConstruction({
    required String userId,
    required String address,
    String? city,
    String? zone,
    String? postalCode,
    required ConstructionType constructionType,
    int floorCount = 1,
    double? surfaceArea,
    String? contactName,
    String? contactPhone,
    String? contactEmail,
    String? description,
    required List<LatLng> polygonPoints,
  }) async {
    try {
      final now = DateTime.now();
      final construction = Construction(
        id: _uuid.v4(),
        userId: userId,
        address: address,
        city: city,
        zone: zone,
        postalCode: postalCode,
        constructionType: constructionType,
        floorCount: floorCount,
        surfaceArea: surfaceArea,
        contactName: contactName,
        contactPhone: contactPhone,
        contactEmail: contactEmail,
        description: description,
        createdAt: now,
        updatedAt: now,
        polygonPoints: polygonPoints,
      );

      final savedConstruction = await _repository.createConstruction(construction);
      
      // Recharger les données
      await loadConstructions();
      
      return savedConstruction;
    } catch (e) {
      _errorMessage = ErrorMessages.databaseError;
      notifyListeners();
      return null;
    }
  }

  /// Mettre à jour une construction
  Future<bool> updateConstruction(Construction construction) async {
    try {
      await _repository.updateConstruction(construction);
      
      // Recharger les données
      await loadConstructions();
      
      // Mettre à jour la sélection si c'est la construction sélectionnée
      if (_selectedConstruction?.id == construction.id) {
        _selectedConstruction = construction;
      }
      
      return true;
    } catch (e) {
      _errorMessage = ErrorMessages.databaseError;
      notifyListeners();
      return false;
    }
  }

  /// Supprimer une construction
  Future<bool> deleteConstruction(String id) async {
    try {
      await _repository.deleteConstruction(id);
      
      // Recharger les données
      await loadConstructions();
      
      // Désélectionner si c'est la construction sélectionnée
      if (_selectedConstruction?.id == id) {
        _selectedConstruction = null;
      }
      
      return true;
    } catch (e) {
      _errorMessage = ErrorMessages.databaseError;
      notifyListeners();
      return false;
    }
  }

  /// Effacer le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
