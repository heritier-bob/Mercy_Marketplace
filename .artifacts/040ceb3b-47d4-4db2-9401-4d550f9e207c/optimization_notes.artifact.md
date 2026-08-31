# Notes d'Optimisation de Performance (À faire plus tard)

Ce document sert de rappel pour les optimisations de vitesse à implémenter dans le futur.

## 1. Accélération du chargement des images
Actuellement, l'application télécharge l'image originale (HD) pour chaque vignette, ce qui ralentit l'affichage.

**Action prévue :**
- Modifier `PsNetworkImage` dans `ps_ui_widget.dart` pour utiliser `thumbnailImagePath` comme `imageUrl` principale au lieu de `fullImagePath` dans les listes.
- Réactiver `memCacheWidth` et `memCacheHeight` avec des vérifications de sécurité (`null check`) pour réduire la consommation de RAM sans causer de crash.

## 2. Optimisation des requêtes réseau
- Réduire les délais artificiels dans les chargements de listes.
- Implémenter une mise en cache plus agressive pour les données de profil.

## 3. Nettoyage de la mémoire
- Vérifier les fuites de mémoire potentielles lors des transitions entre le chat et le détail produit.

> [!TIP]
> Lorsque vous serez prêt à accélérer l'application, demandez-moi simplement : **"Applique les optimisations de performance pour les images."**
