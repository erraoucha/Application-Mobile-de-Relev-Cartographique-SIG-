/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Écran de la carte interactive (Map Screen)
/// Affiche la carte avec flutter_map et les polygones des constructions
/// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/construction_model.dart';
import '../../providers/providers.dart';
import '../widgets/widgets.dart';
import 'construction_form_screen.dart';
import 'construction_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    
    // Initialiser le contrôleur dans le provider après le build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MapProvider>().setMapController(_mapController);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Carte
          _buildMap(),
          
          // Barre supérieure
          _buildTopBar(),
          
          // Contrôles de la carte
          _buildMapControls(),
          
          // Barre d'outils de dessin (si en mode dessin)
          _buildDrawingToolbar(),
          
          // Info bulle de la construction sélectionnée
          _buildSelectedConstructionInfo(),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildMap() {
    return Consumer2<MapProvider, ConstructionProvider>(
      builder: (context, mapProvider, constructionProvider, child) {
        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: mapProvider.center,
            initialZoom: mapProvider.zoom,
            minZoom: MapConstants.minZoom,
            maxZoom: MapConstants.maxZoom,
            onTap: (tapPosition, point) => _handleMapTap(point),
            onPositionChanged: (position, hasGesture) {
              if (hasGesture && position.center != null) {
                // Mise à jour silencieuse (sans notifier)
              }
            },
          ),
          children: [
            // Couche de tuiles OpenStreetMap
            TileLayer(
              urlTemplate: MapConstants.osmTileUrl,
              userAgentPackageName: 'com.agenceurbaine.sig_mobile_app',
              maxZoom: 19,
            ),
            
            // Couche des polygones des constructions
            PolygonLayer(
              polygons: _buildConstructionPolygons(constructionProvider.filteredConstructions),
            ),
            
            // Couche du polygone en cours de dessin
            if (mapProvider.isDrawing || mapProvider.isEditing)
              PolygonLayer(
                polygons: [
                  if (mapProvider.drawingPoints.length >= 3)
                    Polygon(
                      points: mapProvider.drawingPoints,
                      color: AppColors.primary.withValues(alpha: 0.3),
                      borderColor: AppColors.primary,
                      borderStrokeWidth: 3,
                      isFilled: true,
                    ),
                ],
              ),
            
            // Marqueurs des points du polygone en cours de dessin
            if (mapProvider.isDrawing || mapProvider.isEditing)
              MarkerLayer(
                markers: _buildDrawingMarkers(mapProvider.drawingPoints),
              ),
            
            // Polyline pour visualiser le dessin avant fermeture
            if ((mapProvider.isDrawing || mapProvider.isEditing) && 
                mapProvider.drawingPoints.length >= 2 &&
                mapProvider.drawingPoints.length < 3)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: mapProvider.drawingPoints,
                    color: AppColors.primary,
                    strokeWidth: 3,
                  ),
                ],
              ),
            
            // Marqueur de position GPS actuelle
            if (mapProvider.currentPosition != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: mapProvider.currentPosition!,
                    width: 30,
                    height: 30,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.info,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.info.withValues(alpha: 0.3),
                            blurRadius: 10,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
            // Attribution
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution(MapConstants.osmAttribution),
              ],
            ),
          ],
        );
      },
    );
  }

  List<Polygon> _buildConstructionPolygons(List<Construction> constructions) {
    return constructions.map((construction) {
      if (construction.polygonPoints.length < 3) return null;
      
      return Polygon(
        points: construction.polygonPoints,
        color: construction.fillColor,
        borderColor: construction.color,
        borderStrokeWidth: 2,
        isFilled: true,
        label: construction.address,
        labelStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      );
    }).whereType<Polygon>().toList();
  }

  List<Marker> _buildDrawingMarkers(List<LatLng> points) {
    return points.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;
      final isFirst = index == 0;
      final isLast = index == points.length - 1;
      
      return Marker(
        point: point,
        width: isFirst ? 24 : 20,
        height: isFirst ? 24 : 20,
        child: GestureDetector(
          onTap: () {
            // Si on clique sur le premier point et qu'il y a au moins 3 points,
            // on peut fermer le polygone
            if (isFirst && points.length >= 3) {
              _completeDrawing();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: isFirst ? AppColors.success : (isLast ? AppColors.primary : AppColors.secondary),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: isFirst && points.length >= 3
                ? const Icon(Icons.check, color: Colors.white, size: 14)
                : null,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildTopBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.map, color: AppColors.primary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Carte des Constructions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Consumer<ConstructionProvider>(
              builder: (context, provider, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${provider.filteredConstructions.length}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      right: 16,
      bottom: 100,
      child: Column(
        children: [
          // Bouton de localisation GPS
          MapControlButton(
            icon: Icons.my_location,
            tooltip: 'Ma position',
            onPressed: () => context.read<MapProvider>().getCurrentLocation(),
          ),
          const SizedBox(height: 8),
          // Zoom +
          MapControlButton(
            icon: Icons.add,
            tooltip: 'Zoom +',
            onPressed: () {
              final mapProvider = context.read<MapProvider>();
              mapProvider.setZoom(mapProvider.zoom + 1);
            },
          ),
          const SizedBox(height: 8),
          // Zoom -
          MapControlButton(
            icon: Icons.remove,
            tooltip: 'Zoom -',
            onPressed: () {
              final mapProvider = context.read<MapProvider>();
              mapProvider.setZoom(mapProvider.zoom - 1);
            },
          ),
          const SizedBox(height: 8),
          // Centrer sur le Maroc
          MapControlButton(
            icon: Icons.center_focus_strong,
            tooltip: 'Centrer',
            onPressed: () {
              context.read<MapProvider>().moveTo(
                MapConstants.defaultCenter,
                zoom: MapConstants.defaultZoom,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawingToolbar() {
    return Consumer<MapProvider>(
      builder: (context, mapProvider, child) {
        if (!mapProvider.isDrawing && !mapProvider.isEditing) {
          return const SizedBox.shrink();
        }
        
        return Positioned(
          bottom: 100,
          left: 16,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Indicateur de mode
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        mapProvider.isDrawing ? Icons.draw : Icons.edit,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        mapProvider.isDrawing ? 'Mode Dessin' : 'Mode Édition',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                
                // Nombre de points
                Text(
                  '${mapProvider.drawingPoints.length} point(s)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Boutons d'action
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Annuler le dernier point
                    IconButton(
                      icon: const Icon(Icons.undo),
                      onPressed: mapProvider.drawingPoints.isNotEmpty
                          ? () => mapProvider.removeLastPoint()
                          : null,
                      tooltip: 'Annuler',
                      color: AppColors.warning,
                    ),
                    // Effacer tout
                    IconButton(
                      icon: const Icon(Icons.clear_all),
                      onPressed: mapProvider.drawingPoints.isNotEmpty
                          ? () => mapProvider.clearDrawing()
                          : null,
                      tooltip: 'Effacer',
                      color: AppColors.error,
                    ),
                    // Valider
                    IconButton(
                      icon: const Icon(Icons.check_circle),
                      onPressed: mapProvider.canCompletePolygon
                          ? _completeDrawing
                          : null,
                      tooltip: 'Valider',
                      color: AppColors.success,
                    ),
                    // Annuler le mode dessin
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => mapProvider.cancelDrawing(),
                      tooltip: 'Annuler',
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                
                // Instructions
                const SizedBox(height: 4),
                const Text(
                  'Touchez la carte pour\najouter des points',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textHint,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectedConstructionInfo() {
    return Consumer<ConstructionProvider>(
      builder: (context, provider, child) {
        final selected = provider.selectedConstruction;
        if (selected == null) return const SizedBox.shrink();
        
        return Positioned(
          bottom: 100,
          left: 16,
          right: 70,
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConstructionDetailScreen(construction: selected),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: selected.fillColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: selected.color, width: 2),
                    ),
                    child: Icon(
                      Icons.home,
                      color: selected.color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selected.address,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selected.constructionType.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: selected.color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => provider.selectConstruction(null),
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFAB() {
    return Consumer<MapProvider>(
      builder: (context, mapProvider, child) {
        // Ne pas afficher le FAB si on est en mode dessin/édition
        if (mapProvider.isDrawing || mapProvider.isEditing) {
          return const SizedBox.shrink();
        }
        
        return FloatingActionButton.extended(
          onPressed: () {
            mapProvider.startDrawing();
          },
          icon: const Icon(Icons.add_location_alt),
          label: const Text('Nouvelle construction'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        );
      },
    );
  }

  void _handleMapTap(LatLng point) {
    final mapProvider = context.read<MapProvider>();
    final constructionProvider = context.read<ConstructionProvider>();
    
    if (mapProvider.isDrawing || mapProvider.isEditing) {
      // Ajouter un point au polygone
      mapProvider.addPoint(point);
    } else {
      // Vérifier si on a cliqué sur un polygone
      final construction = _findConstructionAtPoint(
        point,
        constructionProvider.filteredConstructions,
      );
      
      if (construction != null) {
        constructionProvider.selectConstruction(construction);
      } else {
        constructionProvider.selectConstruction(null);
      }
    }
  }

  Construction? _findConstructionAtPoint(LatLng point, List<Construction> constructions) {
    for (final construction in constructions) {
      if (_isPointInPolygon(point, construction.polygonPoints)) {
        return construction;
      }
    }
    return null;
  }

  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    if (polygon.length < 3) return false;
    
    int intersections = 0;
    for (int i = 0; i < polygon.length; i++) {
      final j = (i + 1) % polygon.length;
      
      if (((polygon[i].latitude > point.latitude) != (polygon[j].latitude > point.latitude)) &&
          (point.longitude < (polygon[j].longitude - polygon[i].longitude) * 
           (point.latitude - polygon[i].latitude) / 
           (polygon[j].latitude - polygon[i].latitude) + polygon[i].longitude)) {
        intersections++;
      }
    }
    
    return intersections % 2 == 1;
  }

  void _completeDrawing() {
    final mapProvider = context.read<MapProvider>();
    final points = mapProvider.completePolygon();
    
    if (points.isNotEmpty) {
      mapProvider.cancelDrawing();
      
      // Naviguer vers le formulaire de création
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConstructionFormScreen(polygonPoints: points),
        ),
      );
    }
  }
}
