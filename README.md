# SIG Mobile - Application de Relevé Cartographique

## 📱 Description

Application mobile Flutter développée pour une agence urbaine permettant le relevé cartographique des constructions sur le terrain. L'application permet la collecte, la visualisation et l'analyse des données géographiques en mode hors ligne.

**Projet Académique 2025-2026**

---

## 🎯 Fonctionnalités Principales

### 1. Authentification
- Connexion sécurisée avec identifiant et mot de passe
- Gestion des sessions utilisateur
- Stockage sécurisé des credentials

### 2. Cartographie Interactive
- Carte interactive basée sur OpenStreetMap (flutter_map/Leaflet)
- Dessin de polygones pour délimiter les constructions
- Géolocalisation GPS en temps réel
- Zoom et navigation fluides
- Centre par défaut sur Rabat, Maroc

### 3. Gestion des Constructions
- Formulaire complet de saisie des attributs :
  - Référence unique
  - Type de construction (10 types)
  - Nombre d'étages
  - Superficie
  - Adresse complète (ville, zone, rue)
  - Date de construction
  - État général
  - Propriétaire et contact
  - Notes et observations
- Modification et suppression des relevés
- Visualisation détaillée des constructions

### 4. Recherche Multi-critères
- Recherche par référence
- Filtrage par type de construction
- Filtrage par ville et zone
- Recherche par plage de dates
- Recherche textuelle globale

### 5. Symbologie Colorée
Les constructions sont affichées avec des couleurs distinctes selon leur type :
- 🔴 **Résidentiel** : Rouge (#E53935)
- 🔵 **Commercial** : Bleu (#1E88E5)
- 🟡 **Industriel** : Jaune (#FDD835)
- 🟢 **Administratif** : Vert (#43A047)
- 🟣 **Éducatif** : Violet (#8E24AA)
- 🩵 **Santé** : Cyan (#00ACC1)
- 🟤 **Religieux** : Brun (#6D4C41)
- 🟠 **Sportif** : Orange (#FB8C00)
- 🔘 **Terrain vide** : Gris (#757575)
- ⚫ **Autre** : Gris foncé (#546E7A)

### 6. Statistiques
- Nombre total de constructions
- Répartition par type
- Statistiques par utilisateur
- Surface totale relevée

---

## 🛠️ Stack Technique

### Framework
- **Flutter** ^3.10.1 (Dart)
- **Material Design 3**

### Cartographie
- **flutter_map** ^7.0.2 (Implémentation Leaflet.js pour Flutter)
- **latlong2** ^0.9.1 (Système de coordonnées WGS84)

### Base de Données
- **sqflite** ^2.4.1 (SQLite local pour fonctionnement hors ligne)

### Gestion d'État
- **Provider** ^6.1.2 (Pattern BLoC simplifié)

### Géolocalisation
- **geolocator** ^13.0.2 (Services GPS)
- **permission_handler** ^11.4.0 (Gestion des permissions)

### Stockage Sécurisé
- **flutter_secure_storage** ^9.2.2 (Stockage chiffré)

### Utilitaires
- **uuid** ^4.5.1 (Génération d'identifiants uniques)
- **google_fonts** ^6.2.1 (Typographie Poppins)
- **intl** ^0.19.0 (Internationalisation et formatage dates)

---

## 📁 Architecture du Projet

```
lib/
├── main.dart                          # Point d'entrée + SplashScreen
├── core/
│   ├── constants/
│   │   └── app_constants.dart         # Constantes globales
│   ├── theme/
│   │   └── app_theme.dart             # Thème Material 3
│   └── database/
│       └── database_service.dart      # Service SQLite
├── data/
│   ├── models/
│   │   ├── user_model.dart            # Modèle Utilisateur
│   │   ├── construction_model.dart    # Modèle Construction
│   │   ├── polygon_point_model.dart   # Modèle Point Polygone
│   │   └── models.dart                # Exports
│   └── repositories/
│       ├── user_repository.dart       # CRUD Utilisateurs
│       ├── construction_repository.dart # CRUD Constructions
│       └── repositories.dart          # Exports
├── providers/
│   ├── auth_provider.dart             # État Authentification
│   ├── construction_provider.dart     # État Constructions
│   ├── map_provider.dart              # État Carte
│   └── providers.dart                 # Exports
└── ui/
    ├── widgets/
    │   ├── custom_text_field.dart     # Champs de saisie
    │   ├── custom_buttons.dart        # Boutons personnalisés
    │   ├── info_cards.dart            # Cartes d'information
    │   └── widgets.dart               # Exports
    └── screens/
        ├── login_screen.dart          # Écran de connexion
        ├── home_screen.dart           # Écran principal (tabs)
        ├── map_screen.dart            # Carte interactive
        ├── construction_list_screen.dart # Liste des constructions
        ├── search_screen.dart         # Recherche avancée
        ├── profile_screen.dart        # Profil utilisateur
        ├── construction_form_screen.dart # Formulaire construction
        ├── construction_detail_screen.dart # Détails construction
        └── screens.dart               # Exports
```

---

## 🚀 Installation et Lancement

### Prérequis
- Flutter SDK ≥ 3.10.1
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code
- Émulateur Android ou appareil physique

### Étapes

1. **Cloner le repository**
```bash
git clone <repository-url>
cd Application-Mobile-de-Relev-Cartographique-SIG-
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Activer le mode développeur Windows** (si nécessaire)
```bash
start ms-settings:developers
```

4. **Lancer l'application**
```bash
flutter run
```

---

## 👤 Comptes de Test

| Identifiant | Mot de passe | Rôle |
|-------------|--------------|------|
| admin | admin123 | Administrateur |
| agent | agent123 | Agent terrain |

---

## 📊 Schéma de Base de Données

### Table `users`
| Colonne | Type | Description |
|---------|------|-------------|
| id | TEXT | Identifiant unique (UUID) |
| username | TEXT | Nom d'utilisateur |
| password | TEXT | Mot de passe (hashé en production) |
| fullName | TEXT | Nom complet |
| email | TEXT | Email |
| role | TEXT | Rôle (admin/agent) |
| createdAt | TEXT | Date de création |

### Table `constructions`
| Colonne | Type | Description |
|---------|------|-------------|
| id | TEXT | Identifiant unique (UUID) |
| reference | TEXT | Référence unique |
| type | TEXT | Type de construction |
| floors | INTEGER | Nombre d'étages |
| area | REAL | Superficie (m²) |
| address | TEXT | Adresse |
| city | TEXT | Ville |
| zone | TEXT | Zone/Quartier |
| constructionDate | TEXT | Date de construction |
| status | TEXT | État général |
| owner | TEXT | Propriétaire |
| ownerContact | TEXT | Contact propriétaire |
| notes | TEXT | Notes |
| createdAt | TEXT | Date de création |
| updatedAt | TEXT | Date de modification |
| createdBy | TEXT | Créé par (user_id) |
| syncStatus | TEXT | Statut sync (pending/synced) |

### Table `polygon_points`
| Colonne | Type | Description |
|---------|------|-------------|
| id | TEXT | Identifiant unique |
| constructionId | TEXT | FK vers constructions |
| latitude | REAL | Latitude (WGS84) |
| longitude | REAL | Longitude (WGS84) |
| orderIndex | INTEGER | Ordre du point dans le polygone |

---

## 🔒 Permissions Android

L'application requiert les permissions suivantes :
- `INTERNET` : Chargement des tuiles de carte
- `ACCESS_FINE_LOCATION` : GPS haute précision
- `ACCESS_COARSE_LOCATION` : Localisation approximative
- `CAMERA` : Prise de photos (future)
- `READ/WRITE_EXTERNAL_STORAGE` : Stockage fichiers

---

## 📝 Utilisation

### Ajouter une construction

1. Se connecter avec un compte valide
2. Aller sur l'onglet **Carte**
3. Appuyer sur le bouton **Dessiner** (crayon)
4. Tracer le polygone de la construction en tapant sur la carte
5. Appuyer sur **Valider** pour ouvrir le formulaire
6. Remplir les informations de la construction
7. Sauvegarder

### Rechercher une construction

1. Aller sur l'onglet **Recherche**
2. Utiliser les filtres disponibles :
   - Recherche textuelle
   - Type de construction
   - Ville / Zone
   - Plage de dates
3. Les résultats s'affichent en temps réel

### Visualiser sur la carte

1. Sur l'onglet **Carte**, toutes les constructions sont affichées
2. Les couleurs correspondent au type de construction
3. Taper sur un polygone pour voir les détails

---

## 🔜 Évolutions Futures

- [ ] Synchronisation avec serveur distant
- [ ] Export des données (GeoJSON, Shapefile)
- [ ] Prise de photos géolocalisées
- [ ] Mode hors ligne complet avec cache de tuiles
- [ ] Génération de rapports PDF
- [ ] Multi-langue (FR/AR/EN)

---

## 📄 Licence

Projet académique - Tous droits réservés © 2025

---

## 👥 Équipe

Développé dans le cadre du cours de Systèmes d'Information Géographique (SIG)

**Année universitaire 2025-2026**
