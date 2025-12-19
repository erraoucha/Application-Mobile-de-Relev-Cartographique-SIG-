/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Écran de détail d'une construction (Construction Detail Screen)
/// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/construction_model.dart';
import '../../providers/providers.dart';
import 'construction_form_screen.dart';

class ConstructionDetailScreen extends StatelessWidget {
  final Construction construction;

  const ConstructionDetailScreen({
    super.key,
    required this.construction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar avec mini-carte
          _buildSliverAppBar(context),
          
          // Contenu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge du type
                  _buildTypeBadge(),
                  const SizedBox(height: 16),
                  
                  // Adresse
                  _buildAddressSection(),
                  const SizedBox(height: 24),
                  
                  // Caractéristiques
                  _buildCharacteristicsSection(),
                  const SizedBox(height: 24),
                  
                  // Contact
                  _buildContactSection(),
                  const SizedBox(height: 24),
                  
                  // Description
                  if (construction.description != null)
                    _buildDescriptionSection(),
                  const SizedBox(height: 24),
                  
                  // Métadonnées
                  _buildMetadataSection(),
                  const SizedBox(height: 32),
                  
                  // Actions
                  _buildActionsSection(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: construction.color,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          construction.address.length > 30
              ? '${construction.address.substring(0, 30)}...'
              : construction.address,
          style: const TextStyle(fontSize: 14),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Mini-carte
            FlutterMap(
              options: MapOptions(
                initialCenter: construction.center,
                initialZoom: 17,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: MapConstants.osmTileUrl,
                  userAgentPackageName: 'com.agenceurbaine.sig_mobile_app',
                ),
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: construction.polygonPoints,
                      color: construction.fillColor,
                      borderColor: construction.color,
                      borderStrokeWidth: 3,
                      isFilled: true,
                    ),
                  ],
                ),
              ],
            ),
            // Overlay dégradé
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ConstructionFormScreen(
                  construction: construction,
                  polygonPoints: construction.polygonPoints,
                ),
              ),
            );
          },
          tooltip: 'Modifier',
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () => _showDeleteConfirmation(context),
          tooltip: 'Supprimer',
        ),
      ],
    );
  }

  Widget _buildTypeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: construction.fillColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: construction.color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getTypeIcon(construction.constructionType),
            color: construction.color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            construction.constructionType.label,
            style: TextStyle(
              color: construction.color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Localisation', Icons.location_on),
            const SizedBox(height: 12),
            
            // Adresse
            Text(
              construction.address,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            // Ville, Zone, Code postal
            if (construction.city != null || 
                construction.zone != null ||
                construction.postalCode != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (construction.city != null)
                    _buildInfoChip(Icons.location_city, construction.city!),
                  if (construction.zone != null)
                    _buildInfoChip(Icons.map, construction.zone!),
                  if (construction.postalCode != null)
                    _buildInfoChip(Icons.local_post_office, construction.postalCode!),
                ],
              ),
            ],
            
            // Coordonnées
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.gps_fixed,
                  size: 16,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 8),
                Text(
                  'Centre: ${construction.center.latitude.toStringAsFixed(6)}, ${construction.center.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacteristicsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Caractéristiques', Icons.info),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildCharacteristicTile(
                    icon: Icons.layers,
                    label: 'Étages',
                    value: '${construction.floorCount}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildCharacteristicTile(
                    icon: Icons.square_foot,
                    label: 'Surface',
                    value: construction.surfaceArea != null
                        ? '${construction.surfaceArea!.toStringAsFixed(0)} m²'
                        : 'Non renseignée',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildCharacteristicTile(
                    icon: Icons.pentagon,
                    label: 'Points du polygone',
                    value: '${construction.polygonPoints.length}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildCharacteristicTile(
                    icon: Icons.straighten,
                    label: 'Surface calculée',
                    value: '${construction.calculatedArea.toStringAsFixed(0)} m²',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection() {
    final hasContact = construction.contactName != null ||
        construction.contactPhone != null ||
        construction.contactEmail != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Contact', Icons.person),
            const SizedBox(height: 12),
            
            if (!hasContact)
              const Text(
                'Aucun contact renseigné',
                style: TextStyle(
                  color: AppColors.textHint,
                  fontStyle: FontStyle.italic,
                ),
              )
            else ...[
              if (construction.contactName != null)
                _buildContactRow(Icons.person_outline, construction.contactName!),
              if (construction.contactPhone != null)
                _buildContactRow(Icons.phone_outlined, construction.contactPhone!),
              if (construction.contactEmail != null)
                _buildContactRow(Icons.email_outlined, construction.contactEmail!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Notes', Icons.description),
            const SizedBox(height: 12),
            Text(
              construction.description!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataSection() {
    return Card(
      color: AppColors.surfaceVariant,
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Informations système', Icons.info_outline),
            const SizedBox(height: 12),
            
            _buildMetadataRow('ID', construction.id.substring(0, 8)),
            _buildMetadataRow(
              'Créé le',
              _formatDate(construction.createdAt),
            ),
            _buildMetadataRow(
              'Modifié le',
              _formatDate(construction.updatedAt),
            ),
            _buildMetadataRow('Statut', construction.status),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Localiser sur la carte
        ElevatedButton.icon(
          onPressed: () {
            final provider = context.read<ConstructionProvider>();
            final mapProvider = context.read<MapProvider>();
            
            provider.selectConstruction(construction);
            mapProvider.centerOnConstruction(construction.center);
            
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          icon: const Icon(Icons.map),
          label: const Text('Voir sur la carte'),
        ),
        const SizedBox(height: 12),
        
        // Modifier
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ConstructionFormScreen(
                  construction: construction,
                  polygonPoints: construction.polygonPoints,
                ),
              ),
            );
          },
          icon: const Icon(Icons.edit),
          label: const Text('Modifier'),
        ),
        const SizedBox(height: 12),
        
        // Supprimer
        OutlinedButton.icon(
          onPressed: () => _showDeleteConfirmation(context),
          icon: const Icon(Icons.delete),
          label: const Text('Supprimer'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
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

  Widget _buildCharacteristicTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.textHint),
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
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} à '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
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

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la construction'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer la construction située à "${construction.address}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context
                  .read<ConstructionProvider>()
                  .deleteConstruction(construction.id);
              
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(SuccessMessages.constructionDeleted),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.of(context).pop();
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
