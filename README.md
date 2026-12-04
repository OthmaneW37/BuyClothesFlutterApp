# Boutique vêtements — TP Flutter (M2 MIAGE)

Application d'achat de vêtements réalisée avec Flutter et Firebase (Firestore). La catégorie d'un nouveau vêtement est détectée par IA à partir de sa photo (Gemini, via Firebase AI Logic).

## Comptes de test

| Login | Password |
|---|---|
| `user1` | `password1` |
| `user2` | `password2` |

## Lancer l'application

Prérequis : Flutter 3.50 (Dart 3.14) et un navigateur.

```bash
flutter pub get
flutter run -d edge     # ou : flutter run -d chrome
```

La configuration Firebase est incluse (`lib/firebase_options.dart`) : l'application se connecte directement à la base du projet.

L'application a été testée sur le web (Microsoft Edge). La configuration Android est présente, mais n'a pas été testée sur un appareil.

## Fonctionnalités

| US | Statut | Détails |
|---|---|---|
| US#1 Connexion | Réalisée | Vérification en base. Identifiants faux ou champs vides : message à l'écran et log dans la console. |
| US#2 Liste des vêtements | Réalisée | Liste lue en temps réel dans Firestore. Un clic ouvre le détail. |
| US#3 Détail | Réalisée | Boutons « Retour » et « Ajouter au panier », avec enregistrement en base. |
| US#4 Panier | Réalisée | Panier de l'utilisateur connecté, total général, croix pour retirer un article (supprimé en base). Aucun bouton de paiement. |
| US#5 Profil | Réalisée | Lecture et enregistrement en base. Code postal limité à 5 chiffres. La déconnexion empêche tout retour en arrière. |
| US#6 Ajout d'un vêtement | Réalisée | Catégorie détectée par IA à l'envoi de l'image, non modifiable. Prix en chiffres uniquement. |

Non réalisé : le paiement, volontairement absent (critère 4 de l'US#4).

### Ajouts par rapport au cahier des charges

- Choix de la taille et de la quantité sur la page de détail. Le même vêtement ajouté deux fois dans la même taille cumule les quantités.
- Retour automatique à la liste, à la même position, après un ajout au panier.
- Transition animée de la photo entre la liste et le détail.
- À l'ajout d'un vêtement : tailles disponibles à cocher, avec un système de tailles proposé selon la catégorie détectée (pointures pour des chaussures, par exemple).

## Détection de la catégorie (US#6)

- **Modèle :** `gemini-3.5-flash-lite`, appelé avec le SDK `firebase_ai` (Firebase AI Logic, Gemini Developer API). Il n'y a pas d'entraînement : c'est un modèle généraliste.
- **Fonctionnement :** l'image choisie est réduite (800 × 1000 px au maximum), puis envoyée avec la consigne « Quelle est la catégorie du vêtement sur cette photo ? ».
- **Catégories possibles :** Haut, Pantalon, Short, Robe, Jupe, Veste, Chaussures, Accessoire et Autre. Un schéma de réponse (`text/x.enum`) oblige le modèle à répondre par l'une de ces valeurs.
- **Erreurs :** délai maximal de 30 secondes et réponse inattendue refusée. L'utilisateur voit un message et peut relancer la détection.
- **Code :** `lib/services/detecteur_gemini.dart`. La page passe par l'interface `DetecteurCategorie`, qui permet de remplacer Gemini par un modèle local sans modifier le formulaire.
- **Images de test :** n'importe quelle photo de vêtement au format JPEG, PNG ou WebP.

## Données Firestore

| Collection | Champs |
|---|---|
| `utilisateurs` | `login`, `password`, `anniversaire`, `adresse`, `codePostal`, `ville` |
| `vetements` | `titre`, `categorie`, `tailles` (tableau ; `taille` pour les premiers vêtements), `marque`, `prix`, `image` (adresse web, ou image encodée en base64) |
| `panier` | `userId`, `vetementId`, `titre`, `taille`, `quantite`, `prix`, `image`, `ajouteLe` |

## Organisation du code

```
lib/
  models/     données typées, lues et écrites dans Firestore
  services/   accès à Firestore et détection de la catégorie
  pages/      écrans de l'application
  widgets/    composants réutilisés (carte, photo, bouton d'ajout…)
  utils/      mise en forme (prix)
  theme.dart  couleurs, styles et mise en page communs
test/         tests d'interface, sans connexion à Firebase
```

Lancer les tests : `flutter test`.

## Limites connues

- Les mots de passe sont stockés et comparés en clair, comme dans le modèle de données du TP. Une vraie application utiliserait Firebase Authentication.
- Sans Firebase Authentication, les règles Firestore ne peuvent pas limiter l'accès aux données de chaque utilisateur.
- App Check n'est pas imposé pour Firebase AI Logic.
- Les images ajoutées sont enregistrées en base64 dans Firestore (600 Ko au maximum), sans Firebase Storage.
- Le prix saisi à l'ajout est un nombre entier, car l'énoncé n'accepte que des chiffres.
- La détection envoie la photo aux serveurs de Google.
