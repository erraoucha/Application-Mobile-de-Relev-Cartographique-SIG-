/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Écran de recherche multicritères (Search Screen)
/// ==========================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/providers.dart';
import '../widgets/widgets.dart';
import 'construction_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  ConstructionType? _selectedType;
  String? _selectedCity;
  String? _selectedZone;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final provider = context.read<ConstructionProvider>();
    
    // Appliquer la recherche textuelle
    provider.search(_searchController.text);
    
    // Appliquer les filtres
    provider.filterByType(_selectedType);
    provider.filterByCity(_selectedCity);
    provider.filterByZone(_selectedZone);
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _selectedType = null;
      _selectedCity = null;
      _selectedZone = null;
    });
    context.read<ConstructionProvider>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recherche'),
        actions: [
          TextButton(
            onPressed: _clearAllFilters,
            child: const Text(
              'Réinitialiser',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Formulaire de recherche
          _buildSearchForm(),
          
          // Résultats
          Expanded(
            child: _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchForm() {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Champ de recherche textuelle
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher par adresse, contact...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch();
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              setState(() {});
              _performSearch();
            },
          ),
          const SizedBox(height: 16),
          
          // Filtres avancés
          ExpansionTile(
            title: Row(
              children: [
                const Icon(Icons.filter_list, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Filtres avancés',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                if (_hasActiveFilters())
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_countActiveFilters()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(top: 8),
            children: [
              // Type de construction
              _buildFilterDropdown<ConstructionType>(
                label: 'Type de construction',
                value: _selectedType,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Tous les types'),
                  ),
                  ...ConstructionType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: type.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(type.label),
                        ],
                      ),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() => _selectedType = value);
                  _performSearch();
                },
              ),
              const SizedBox(height: 12),
              
              // Ville
              Consumer<ConstructionProvider>(
                builder: (context, provider, child) {
                  return _buildFilterDropdown<String>(
                    label: 'Ville',
                    value: _selectedCity,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Toutes les villes'),
                      ),
                      ...provider.cities.map((city) {
                        return DropdownMenuItem(
                          value: city,
                          child: Text(city),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedCity = value);
                      _performSearch();
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
              
              // Zone
              Consumer<ConstructionProvider>(
                builder: (context, provider, child) {
                  return _buildFilterDropdown<String>(
                    label: 'Zone',
                    value: _selectedZone,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Toutes les zones'),
                      ),
                      ...provider.zones.map((zone) {
                        return DropdownMenuItem(
                          value: zone,
                          child: Text(zone),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedZone = value);
                      _performSearch();
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: InputBorder.none,
            ),
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    return Consumer<ConstructionProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final results = provider.filteredConstructions;

        if (results.isEmpty) {
          return EmptyStateCard(
            icon: Icons.search_off,
            title: 'Aucun résultat',
            message: _hasSearchCriteria()
                ? 'Aucune construction ne correspond à vos critères de recherche'
                : 'Utilisez les filtres ci-dessus pour rechercher des constructions',
          );
        }

        return Column(
          children: [
            // Barre de résultats
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingM,
                vertical: Dimensions.paddingS,
              ),
              color: AppColors.background,
              child: Row(
                children: [
                  Text(
                    '${results.length} résultat(s)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_hasSearchCriteria())
                    TextButton.icon(
                      onPressed: _clearAllFilters,
                      icon: const Icon(Icons.clear, size: 18),
                      label: const Text('Effacer'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            
            // Liste des résultats
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: Dimensions.paddingXL),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final construction = results[index];
                  
                  return ConstructionCard(
                    construction: construction,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ConstructionDetailScreen(
                            construction: construction,
                          ),
                        ),
                      );
                    },
                    onLocate: () {
                      provider.selectConstruction(construction);
                      context.read<MapProvider>().centerOnConstruction(
                        construction.center,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  bool _hasActiveFilters() {
    return _selectedType != null || 
           _selectedCity != null || 
           _selectedZone != null;
  }

  int _countActiveFilters() {
    int count = 0;
    if (_selectedType != null) count++;
    if (_selectedCity != null) count++;
    if (_selectedZone != null) count++;
    return count;
  }

  bool _hasSearchCriteria() {
    return _searchController.text.isNotEmpty || _hasActiveFilters();
  }
}
