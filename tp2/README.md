# TP2 Flutter : texte centré et barre d'application personnalisée

**Réalisé par :** Salma Ben Chaouacha, 3ème année ingénieur, groupe 2
**Enseignante :** Rania Ben Hamida

## Objectif

- Créer une application Flutter.
- Personnaliser une barre d'application (titre et couleur).
- Afficher un texte centré, puis le mettre en forme.

## Résultat final

Application lancée sur Chrome avec `flutter run -d chrome` :

![Application lancée dans Chrome](captures/execution_chrome.png)

## Lancer le projet

```bash
flutter pub get
flutter run
```

Projet réalisé avec Flutter 3.50.3.

## Structure

| Fichier | Rôle |
|---|---|
| `lib/main.dart` | Code de l'application (`MyApp` et `MyHomePage`) |
| `test/widget_test.dart` | Vérifie la barre, le texte centré et son style |
| `test/captures_test.dart` | Génère les captures d'étapes de ce README |
| `captures/` | Images du README |

## Étapes

### Étapes 1 et 2 : créer le projet et vider `main.dart`

Le projet est créé avec `flutter create`. Le code d'exemple (le compteur) est remplacé par le point d'entrée :

```dart
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}
```

> Le sujet utilise `package:flutter/material.dart`. Avec Flutter 3.50.3, le projet généré utilise le package `material_ui`, déjà déclaré dans `pubspec.yaml`. Les widgets du TP s'écrivent de la même façon.

### Étape 3 : `MyApp`, `MaterialApp` et `Scaffold`

`MyApp` est un `StatelessWidget`, car rien ne change à l'écran.

- `MaterialApp` : base de l'application (thème, navigation, titre).
- `Scaffold` : structure d'un écran (`appBar`, `body`...).

<img src="captures/etape3_scaffold.png" width="220" alt="Écran vide avec Scaffold">

### Étape 4 : thème et `AppBar`

```dart
title: 'Tp2',
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
  useMaterial3: true,
),
```

`ColorScheme.fromSeed` calcule toute la palette à partir du rose. On ajoute ensuite l'`AppBar`, puis sa couleur de fond avec `Theme.of(context).colorScheme.inversePrimary`.

| AppBar simple | Avec `backgroundColor` |
|:---:|:---:|
| <img src="captures/etape4a_appbar.png" width="220" alt="AppBar sans couleur"> | <img src="captures/etape4b_appbar_couleur.png" width="220" alt="AppBar lavande"> |

**Pourquoi la barre est-elle lavande et non rose ?** Le `context` utilisé est celui de `MyApp`, placé au-dessus de `MaterialApp`. `Theme.of(context)` ne trouve donc pas notre thème et renvoie celui par défaut.

### Étape 5 : extraire `MyHomePage`

Le `Scaffold` est déplacé dans son propre widget avec *Extract Widget*. Son `context` est maintenant sous `MaterialApp` : le thème rose est trouvé et la barre devient rose.

<img src="captures/etape5_myhomepage.png" width="220" alt="AppBar rose après extraction">

### Étapes 6 et 7 : ajouter puis centrer le texte

Le texte se place d'abord en haut à gauche du `body`. *Wrap with Center* le centre horizontalement et verticalement.

| `Text('Hello word')` | `Center(child: Text('Hello word'))` |
|:---:|:---:|
| <img src="captures/etape6_texte.png" width="220" alt="Texte en haut à gauche"> | <img src="captures/etape7_texte_centre.png" width="220" alt="Texte centré"> |

### Étape 8 : personnaliser le texte

```dart
body: const Center(
  child: Text(
    'Hello word',
    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
  ),
),
```

<img src="captures/etape8_final.png" width="220" alt="Texte centré, grand et en gras">

## Tests

```bash
flutter test
```

Cette commande vérifie l'application et régénère les captures d'étapes. Celles-ci sont dessinées par le moteur Flutter pendant les tests, au format d'un écran de téléphone, sans émulateur. Seule la capture Chrome vient de l'application lancée.
