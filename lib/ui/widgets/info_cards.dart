/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Widgets réutilisables - Cartes d'information
/// ==========================================================================

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/construction_model.dart';

/// Carte d'une construction dans la liste
class ConstructionCard extends StatelessWidget {
  final Construction construction;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onLocate;

  const ConstructionCard({
    super.key,
    required this.construction,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onLocate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingM,
        vertical: Dimensions.paddingS,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec type et actions
              Row(
                children: [
                  // Badge du type
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: construction.constructionType.fillColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: construction.constructionType.color,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getTypeIcon(construction.constructionType),
                          size: 16,
                          color: construction.constructionType.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          construction.constructionType.label,
                          style: TextStyle(
                            color: construction.constructionType.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Actions
                  if (onLocate != null)
                    IconButton(
                      icon: const Icon(Icons.location_on, size: 20),
                      onPressed: onLocate,
                      tooltip: 'Localiser',
                      color: AppColors.primary,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: onEdit,
                      tooltip: 'Modifier',
                      color: AppColors.textSecondary,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      onPressed: onDelete,
                      tooltip: 'Supprimer',
                      color: AppColors.error,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Adresse
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_city,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      construction.address,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              
              // Ville et zone
              if (construction.city != null || construction.zone != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (construction.city != null) ...[
                      const Icon(
                        Icons.place,
                        size: 16,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        construction.city!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (construction.city != null && construction.zone != null)
                      const Text(
                        ' • ',
                        style: TextStyle(color: AppColors.textHint),
                      ),
                    if (construction.zone != null)
                      Text(
                        construction.zone!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ],
              
              // Informations supplémentaires
              const SizedBox(height: 12),
              Row(
                children: [
                  // Nombre d'étages
                  _InfoChip(
                    icon: Icons.layers,
                    label: '${construction.floorCount} étage${construction.floorCount > 1 ? 's' : ''}',
                  ),
                  const SizedBox(width: 12),
                  // Surface
                  if (construction.surfaceArea != null)
                    _InfoChip(
                      icon: Icons.square_foot,
                      label: '${construction.surfaceArea!.toStringAsFixed(0)} m²',
                    ),
                ],
              ),
              
              // Contact
              if (construction.contactName != null || construction.contactPhone != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 16,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        construction.contactName ?? 'Non renseigné',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (construction.contactPhone != null) ...[
                      const Icon(
                        Icons.phone_outlined,
                        size: 14,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        construction.contactPhone!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(ConstructionType type) {
    switch (type) {
      case ConstructionType.residential:
        return Icons.home;
      case ConstructionType.commercial:
        return Icons.store;
      case ConstructionType.industrial:
        return Icons.factory;
      case ConstructionType.administrative:
        return Icons.account_balance;
      case ConstructionType.educational:
        return Icons.school;
      case ConstructionType.healthcare:
        return Icons.local_hospital;
      case ConstructionType.religious:
        return Icons.church;
      case ConstructionType.cultural:
        return Icons.museum;
      case ConstructionType.sports:
        return Icons.sports_soccer;
      case ConstructionType.other:
        return Icons.business;
    }
  }
}

/// Petit chip d'information
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte de statistiques
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte vide (état vide)
class EmptyStateCard extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateCard({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
