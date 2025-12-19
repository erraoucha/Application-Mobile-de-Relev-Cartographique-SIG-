/// ==========================================================================
/// Application SIG Mobile - Relevé Cartographique
/// ==========================================================================
/// Écran de formulaire de construction (Construction Form Screen)
/// Permet de créer ou modifier une construction avec ses données attributaires
/// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/construction_model.dart';
import '../../providers/providers.dart';
import '../widgets/widgets.dart';

class ConstructionFormScreen extends StatefulWidget {
  final Construction? construction;
  final List<LatLng> polygonPoints;

  const ConstructionFormScreen({
    super.key,
    this.construction,
    required this.polygonPoints,
  });

  @override
  State<ConstructionFormScreen> createState() => _ConstructionFormScreenState();
}

class _ConstructionFormScreenState extends State<ConstructionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs de champs
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _zoneController;
  late TextEditingController _postalCodeController;
  late TextEditingController _floorCountController;
  late TextEditingController _surfaceAreaController;
  late TextEditingController _contactNameController;
  late TextEditingController _contactPhoneController;
  late TextEditingController _contactEmailController;
  late TextEditingController _descriptionController;
  
  ConstructionType _selectedType = ConstructionType.residential;
  bool _isLoading = false;

  bool get _isEditing => widget.construction != null;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final c = widget.construction;
    _addressController = TextEditingController(text: c?.address ?? '');
    _cityController = TextEditingController(text: c?.city ?? '');
    _zoneController = TextEditingController(text: c?.zone ?? '');
    _postalCodeController = TextEditingController(text: c?.postalCode ?? '');
    _floorCountController = TextEditingController(
      text: c?.floorCount.toString() ?? '1',
    );
    _surfaceAreaController = TextEditingController(
      text: c?.surfaceArea?.toString() ?? '',
    );
    _contactNameController = TextEditingController(text: c?.contactName ?? '');
    _contactPhoneController = TextEditingController(text: c?.contactPhone ?? '');
    _contactEmailController = TextEditingController(text: c?.contactEmail ?? '');
    _descriptionController = TextEditingController(text: c?.description ?? '');
    
    if (c != null) {
      _selectedType = c.constructionType;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _zoneController.dispose();
    _postalCodeController.dispose();
    _floorCountController.dispose();
    _surfaceAreaController.dispose();
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    _contactEmailController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveConstruction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final constructionProvider = context.read<ConstructionProvider>();
      
      final userId = authProvider.currentUser?.id ?? 'default-user-001';
      
      if (_isEditing) {
        // Mise à jour
        final updated = widget.construction!.copyWith(
          address: _addressController.text.trim(),
          city: _cityController.text.trim().isNotEmpty 
              ? _cityController.text.trim() 
              : null,
          zone: _zoneController.text.trim().isNotEmpty 
              ? _zoneController.text.trim() 
              : null,
          postalCode: _postalCodeController.text.trim().isNotEmpty 
              ? _postalCodeController.text.trim() 
              : null,
          constructionType: _selectedType,
          floorCount: int.tryParse(_floorCountController.text) ?? 1,
          surfaceArea: double.tryParse(_surfaceAreaController.text),
          contactName: _contactNameController.text.trim().isNotEmpty 
              ? _contactNameController.text.trim() 
              : null,
          contactPhone: _contactPhoneController.text.trim().isNotEmpty 
              ? _contactPhoneController.text.trim() 
              : null,
          contactEmail: _contactEmailController.text.trim().isNotEmpty 
              ? _contactEmailController.text.trim() 
              : null,
          description: _descriptionController.text.trim().isNotEmpty 
              ? _descriptionController.text.trim() 
              : null,
          polygonPoints: widget.polygonPoints,
          updatedAt: DateTime.now(),
        );
        
        final success = await constructionProvider.updateConstruction(updated);
        
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(SuccessMessages.constructionUpdated),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pop();
        }
      } else {
        // Création
        final newConstruction = await constructionProvider.createConstruction(
          userId: userId,
          address: _addressController.text.trim(),
          city: _cityController.text.trim().isNotEmpty 
              ? _cityController.text.trim() 
              : null,
          zone: _zoneController.text.trim().isNotEmpty 
              ? _zoneController.text.trim() 
              : null,
          postalCode: _postalCodeController.text.trim().isNotEmpty 
              ? _postalCodeController.text.trim() 
              : null,
          constructionType: _selectedType,
          floorCount: int.tryParse(_floorCountController.text) ?? 1,
          surfaceArea: double.tryParse(_surfaceAreaController.text),
          contactName: _contactNameController.text.trim().isNotEmpty 
              ? _contactNameController.text.trim() 
              : null,
          contactPhone: _contactPhoneController.text.trim().isNotEmpty 
              ? _contactPhoneController.text.trim() 
              : null,
          contactEmail: _contactEmailController.text.trim().isNotEmpty 
              ? _contactEmailController.text.trim() 
              : null,
          description: _descriptionController.text.trim().isNotEmpty 
              ? _descriptionController.text.trim() 
              : null,
          polygonPoints: widget.polygonPoints,
        );

        if (newConstruction != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(SuccessMessages.constructionSaved),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la construction' : 'Nouvelle construction'),
        actions: [
          if (!_isLoading)
            TextButton.icon(
              onPressed: _saveConstruction,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text(
                'Enregistrer',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(Dimensions.paddingM),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Résumé du polygone
                    _buildPolygonSummary(),
                    const SizedBox(height: 24),
                    
                    // Section: Localisation
                    _buildSectionTitle('Localisation', Icons.location_on),
                    const SizedBox(height: 16),
                    _buildLocationSection(),
                    const SizedBox(height: 24),
                    
                    // Section: Type de construction
                    _buildSectionTitle('Type de construction', Icons.category),
                    const SizedBox(height: 16),
                    _buildTypeSelector(),
                    const SizedBox(height: 24),
                    
                    // Section: Caractéristiques
                    _buildSectionTitle('Caractéristiques', Icons.info),
                    const SizedBox(height: 16),
                    _buildCharacteristicsSection(),
                    const SizedBox(height: 24),
                    
                    // Section: Contact
                    _buildSectionTitle('Contact', Icons.person),
                    const SizedBox(height: 16),
                    _buildContactSection(),
                    const SizedBox(height: 24),
                    
                    // Section: Description
                    _buildSectionTitle('Notes', Icons.description),
                    const SizedBox(height: 16),
                    _buildDescriptionSection(),
                    const SizedBox(height: 32),
                    
                    // Bouton d'enregistrement
                    PrimaryButton(
                      text: _isEditing ? 'Mettre à jour' : 'Enregistrer',
                      icon: Icons.save,
                      isLoading: _isLoading,
                      onPressed: _saveConstruction,
                    ),
                    const SizedBox(height: 16),
                    
                    // Bouton d'annulation
                    SecondaryButton(
                      text: 'Annuler',
                      icon: Icons.close,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPolygonSummary() {
    return Card(
      color: AppColors.primary.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingM),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.pentagon_outlined,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Polygone défini',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.polygonPoints.length} points',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: AppColors.success,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Valide',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      children: [
        // Adresse (obligatoire)
        CustomTextField(
          controller: _addressController,
          label: 'Adresse *',
          hint: 'Ex: 123 Avenue Mohammed V',
          prefixIcon: Icons.location_city,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'L\'adresse est obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        
        // Ville et Zone sur la même ligne
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _cityController,
                label: 'Ville',
                hint: 'Ex: Rabat',
                prefixIcon: Icons.location_city,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: _zoneController,
                label: 'Zone/Quartier',
                hint: 'Ex: Agdal',
                prefixIcon: Icons.map,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Code postal
        CustomTextField(
          controller: _postalCodeController,
          label: 'Code postal',
          hint: 'Ex: 10000',
          prefixIcon: Icons.markunread_mailbox,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(5),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ConstructionType.values.map((type) {
        final isSelected = _selectedType == type;
        
        return InkWell(
          onTap: () {
            setState(() => _selectedType = type);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isSelected ? type.color : type.fillColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: type.color,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getTypeIcon(type),
                  size: 18,
                  color: isSelected ? Colors.white : type.color,
                ),
                const SizedBox(width: 8),
                Text(
                  type.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : type.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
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

  Widget _buildCharacteristicsSection() {
    return Row(
      children: [
        Expanded(
          child: CustomTextField(
            controller: _floorCountController,
            label: 'Nombre d\'étages',
            hint: 'Ex: 3',
            prefixIcon: Icons.layers,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final floors = int.tryParse(value);
                if (floors == null || floors < 1) {
                  return 'Minimum 1';
                }
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: CustomTextField(
            controller: _surfaceAreaController,
            label: 'Surface (m²)',
            hint: 'Ex: 150',
            prefixIcon: Icons.square_foot,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactSection() {
    return Column(
      children: [
        CustomTextField(
          controller: _contactNameController,
          label: 'Nom du contact',
          hint: 'Ex: Ahmed Bennani',
          prefixIcon: Icons.person_outline,
        ),
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _contactPhoneController,
                label: 'Téléphone',
                hint: 'Ex: 0661234567',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(15),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: _contactEmailController,
                label: 'Email',
                hint: 'email@exemple.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final emailRegex = RegExp(
                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                    );
                    if (!emailRegex.hasMatch(value)) {
                      return 'Email invalide';
                    }
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionSection() {
    return CustomTextField(
      controller: _descriptionController,
      label: 'Description / Notes',
      hint: 'Ajoutez des informations complémentaires...',
      prefixIcon: Icons.notes,
      maxLines: 4,
      maxLength: 500,
    );
  }
}
