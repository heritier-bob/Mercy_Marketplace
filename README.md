# Mercy Marketplace

Mercy Marketplace est une plateforme de petites annonces multi-services conçue pour faciliter l'achat et la vente d'articles de manière simple, sécurisée et efficace. Notre application permet aux utilisateurs de publier des annonces, de parcourir des catalogues variés et de se connecter directement entre acheteurs et vendeurs.

L'application est conçue pour être intuitive tout en offrant des fonctionnalités puissantes pour personnaliser votre expérience de commerce en ligne. Que vous soyez un particulier vendant des articles d'occasion ou un professionnel souhaitant promouvoir ses services, Mercy Marketplace s'adapte à vos besoins.

## 🚀 Fonctionnalités Clés

- **Authentification Multi-plateforme** : Connexion sécurisée via Google, Facebook, Apple ou email (Firebase Auth).
- **Système de Paiement Complet** : Intégration de Stripe, Razorpay, Paystack, Braintree et Flutterwave.
- **Géolocalisation & Cartes** : Recherche d'articles et de boutiques à proximité via Google Maps.
- **Messagerie Intégrée** : Chat en temps réel entre utilisateurs avec notifications push (Firebase Messaging).
- **Gestion des Annonces** : Publication simplifiée avec support photos et vidéos.
- **Achats In-App & Abonnements** : Support pour les forfaits de mise en avant d'annonces.
- **Interface Moderne** : Design responsive avec mode sombre et animations fluides.

## 🛠️ Technologies Utilisées

- **Framework** : [Flutter](https://flutter.dev) (Dart)
- **Backend & Cloud** : Firebase (Authentication, Realtime Database, Cloud Messaging, Crashlytics)
- **Cartographie** : Google Maps API & OpenStreetMap
- **Gestion d'État** : Provider
- **Base de données locale** : Sembast & Shared Preferences

## 🏁 Pour Commencer

### Prérequis

- Flutter SDK (version ^3.6.0)
- Un appareil Android/iOS ou un émulateur
- Clés API configurées pour Firebase et Google Maps

### Installation

1.  **Cloner le projet**
2.  **Installer les dépendances** :
    ```bash
    flutter pub get
    ```
3.  **Configurer Firebase** : Ajoutez vos fichiers `google-services.json` (Android) et `GoogleService-Info.plist` (iOS).
4.  **Lancer l'application** :
    ```bash
    flutter run
    ```

## 📖 Ressources Flutter

- [Documentation officielle](https://flutter.dev/docs)
- [Codelab : Votre première application](https://flutter.dev/docs/get-started/codelab)
- [Cookbook : Exemples utiles](https://flutter.dev/docs/cookbook)

---
© 2026 Mercy Marketplace.
