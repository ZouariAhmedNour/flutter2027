# TP Flutter : afficher et contrôler un modèle 3D

**Réalisé par :** Zouari Ahmed Nour, 5GLB, groupe 2

## Objectif

Afficher des modèles 3D avec le package `flutter_3d_controller`, puis contrôler leurs animations, leurs textures et la caméra.

## Résultat final

Application lancée sur Chrome :

![Personnage 3D dans Chrome](captures/execution_chrome.png)

## Lancer le projet

```bash
flutter pub get
flutter run
```

Projet réalisé avec Flutter 3.50.3 et `flutter_3d_controller` 3.0.0. Le chargement du modèle peut prendre quelques secondes : une barre orange montre la progression.

## Structure

| Fichier | Rôle |
|---|---|
| `lib/main.dart` | Affichage du modèle et boutons de contrôle |
| `assets/business_man.glb` | Personnage avec 25 animations |
| `assets/sheen_chair.glb` | Chaise avec 2 textures |
| `test/widget_test.dart` | Vérifie les fichiers 3D |

Les fichiers `Football` et `flutter_dash` (format OBJ) étaient fournis avec le sujet, mais `main.dart` ne les utilise pas.

## Installation

**1. Package et modèles**, dans `pubspec.yaml` :

```yaml
dependencies:
  flutter_3d_controller: ^3.0.0

flutter:
  assets:
    - assets/
```

**2. Android**, dans `AndroidManifest.xml` : la permission `INTERNET` et `android:usesCleartextTraffic="true"`. Le modèle est affiché dans une page web locale.

**3. Web**, dans la partie `<head>` de `web/index.html` :

```html
<script type="module" src="./assets/packages/flutter_3d_controller/assets/model_viewer.min.js" defer></script>
```

## Fonctionnement

`Flutter3DViewer` affiche le modèle et `Flutter3DController` le commande :

```dart
Flutter3DController controller = Flutter3DController();

Flutter3DViewer(
  controller: controller,
  src: srcGlb,
  onProgress: (value) => ...,   // progression du chargement
  onLoad: (address) => controller.playAnimation(),
  onError: (error) => ...,
)
```

Le bouton « Change model » modifie `srcGlb` dans `setState()`, et l'autre modèle se charge.

### Boutons, de haut en bas

| Bouton | Méthode | Effet |
|---|---|---|
| Play animation | `playAnimation()` | Lance l'animation |
| Pause | `pauseAnimation()`, `pauseRotation()` | Fige le modèle |
| Reset | `resetAnimation()`, `stopRotation()` | Remet l'animation au début et arrête la rotation |
| Animations | `getAvailableAnimations()` | Liste les animations, puis joue celle choisie 2 fois |
| Textures | `getAvailableTextures()`, `setTexture()` | Liste les textures, puis applique celle choisie |
| Rotate | `startRotation(rotationSpeed: 30)` | Fait tourner le modèle |
| Move camera | `setCameraOrbit(20, 20, 5)` | Place la caméra en hauteur |
| Reset camera | `resetCameraOrbit()` | Remet la caméra en place |
| Change model | `setState()` | Passe du personnage à la chaise |

On peut aussi tourner le modèle à la souris ou au doigt.

## Captures

### Animations

| Liste des animations | Animation `Rig\|run` |
|:---:|:---:|
| <img src="captures/liste_animations.png" width="400" alt="Liste des animations"> | <img src="captures/animation_run.png" width="400" alt="Personnage qui court"> |

### Rotation et caméra

| Rotation | Caméra déplacée |
|:---:|:---:|
| <img src="captures/rotation.png" width="400" alt="Personnage de profil"> | <img src="captures/camera.png" width="400" alt="Personnage vu de haut"> |

### Textures

| Chaise au départ | Liste des textures | Texture « Peacock Velvet » |
|:---:|:---:|:---:|
| <img src="captures/chaise_mango.png" width="270" alt="Chaise orange"> | <img src="captures/liste_textures.png" width="270" alt="Liste des textures"> | <img src="captures/chaise_peacock.png" width="270" alt="Chaise bleu-vert"> |

La chaise n'a pas d'animation : sa liste affiche « Animations list is empty ».

## Changements par rapport au code fourni

- L'import `material_ui` remplace `flutter/material.dart`, comme dans les projets créés avec Flutter 3.50.3.
- Fermer une liste sans rien choisir ne change plus l'animation ni la texture.
- Chaque bouton a une info-bulle.

## Tests

```bash
flutter test
```

Le modèle est dessiné par une page web, indisponible pendant les tests. Ils vérifient donc que les fichiers 3D sont présents et contiennent les animations et les textures attendues.

## Crédits

« Business Man - Low Polygon game character » par [manoeldarochadeoliveira](https://sketchfab.com/manoeldarochadeoliveira), [Sketchfab](https://sketchfab.com/3d-models/business-man-low-polygon-game-character-b6f6740f883b4749abac47af0045a9dd), licence [CC BY 4.0](http://creativecommons.org/licenses/by/4.0/).
