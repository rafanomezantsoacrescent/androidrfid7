# RFID Door Platform – Application mobile

Application Flutter pour administrer une plateforme de contrôle d’accès par cartes RFID. Elle communique avec une API REST, également utilisée par des lecteurs ESP32.

## Fonctionnalités

**Administrateur**
- Tableau de bord et statistiques
- Gestion des utilisateurs autorisés
- Gestion des cartes RFID et enrôlement par scan sur un lecteur
- Affectation des cartes aux utilisateurs
- Gestion des appareils et régénération de leurs jetons
- Consultation des journaux d’accès

**Agent**
- Tableau de bord
- Consultation des journaux d’accès

## Technologies

- Flutter / Dart
- Provider (gestion d’état)
- API REST (`http`), authentification par cookie de session
- SharedPreferences (session locale)

## Installation

Prérequis : Flutter avec Dart 3.11.3 ou plus récent, et un téléphone ou émulateur Android.

```bash
git clone https://github.com/rafanomezantsoacrescent/androidrfid7.git
cd androidrfid7
flutter pub get
flutter run
```

## Configuration

L’adresse du serveur se trouve dans `lib/config/app_config.dart` :

- `useLocal = false` : serveur en ligne (`prodUrl`)
- `useLocal = true` : serveur local (remplacez `localUrl` par l’adresse de votre machine)

Un compte sur la plateforme est nécessaire pour se connecter.

## Structure

```
lib/
├── config/     # Thème et configuration
├── models/     # Modèles de données
├── services/   # API et authentification
├── screens/    # Écrans de l’application
└── widgets/    # Composants réutilisables
```

## Auteur

**Rafanomezantsoa Crescent Berthieu Victorien**  
GitHub : [rafanomezantsoacrescent](https://github.com/rafanomezantsoacrescent)
