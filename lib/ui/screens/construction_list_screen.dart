/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Écran de liste des constructions (Construction List Screen)
/// ==========================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/providers.dart';
import '../widgets/widgets.dart';
import 'construction_detail_screen.dart';
import 'construction_form_screen.dart';

class ConstructionListScreen extends StatefulWidget {
  const ConstructionListScreen({super.key});

  @override
  State<ConstructionListScreen> createState() => _ConstructionListScreenState();
}

class _ConstructionListScreenState extends State<ConstructionListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Constructions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ConstructionProvider>().loadConstructions();
            },
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistiques
          _buildStatsHeader(),
          
          // Liste des constructions
          Expanded(
            child: _buildConstructionList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Consumer<ConstructionProvider>(
      builder: (context, provider, child) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.analytics,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Total: ${provider.totalCount} construction(s)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Légende des types avec comptage
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ConstructionType.values.map((type) {
                  final count = provider.stats[type] ?? 0;
                  if (count == 0) return const SizedBox.shrink();
                  
                  return InkWell(
                    onTap: () {
                      if (provider.typeFilter == type) {
                        provider.filterByType(null);
                      } else {
                        provider.filterByType(type);
                      }
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: provider.typeFilter == type
                            ? type.color
                            : type.fillColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: type.color,
                          width: provider.typeFilter == type ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: provider.typeFilter == type
                                  ? Colors.white
                                  : type.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${type.label}: $count',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: provider.typeFilter == type
                                  ? Colors.white
                                  : type.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              
              // Bouton pour effacer les filtres
              if (provider.typeFilter != null) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => provider.clearFilters(),
                  icon: const Icon(Icons.clear, size: 18),
                  label: const Text('Effacer le filtre'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildConstructionList() {
    return Consumer<ConstructionProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.filteredConstructions.isEmpty) {
          return EmptyStateCard(
            icon: Icons.location_off,
            title: 'Aucune construction',
            message: provider.typeFilter != null
                ? 'Aucune construction de type "${provider.typeFilter!.label}" trouvée'
                : 'Commencez par ajouter une construction sur la carte',
            actionLabel: 'Aller à la carte',
            onAction: () {
              // Retourner à la carte (index 0)
              DefaultTabController.of(context).animateTo(0);
            },
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await provider.loadConstructions();
          },
          child: ListView.builder(
            padding: const EdgeInsets.only(
              top: Dimensions.paddingS,
              bottom: Dimensions.paddingXL,
            ),
            itemCount: provider.filteredConstructions.length,
            itemBuilder: (context, index) {
              final construction = provider.filteredConstructions[index];
              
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
                  // Sélectionner la construction et aller à la carte
                  provider.selectConstruction(construction);
                  context.read<MapProvider>().centerOnConstruction(construction.center);
                },
                onEdit: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ConstructionFormScreen(
                        construction: construction,
                        polygonPoints: construction.polygonPoints,
                      ),
                    ),
                  );
                },
                onDelete: () => _showDeleteConfirmation(context, construction),
              );
            },
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, construction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la construction'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer la construction située à "${construction.address}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await context
                  .read<ConstructionProvider>()
                  .deleteConstruction(construction.id);
              
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(SuccessMessages.constructionDeleted),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
