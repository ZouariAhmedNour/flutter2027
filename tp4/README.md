# TP4 Flutter : cartes, images et listes

**Réalisé par :** Zouari Ahmed Nour, 5GLB, groupe 2
**Enseignante :** Rania Ben Hamida

## Objectif

Construire une page d'annonces de logements avec `Card`, `ListTile`, `Column`, `Container`, `Image`, `OverflowBar`, `TextButton`, `Align` et `ListView`. Le TP reprend la navigation du TP3.

## Résultat final

<img src="captures/etape5b_final.png" width="280" alt="Liste d'annonces avec les couleurs finales">

## Lancer le projet

```bash
flutter pub get
flutter run
```

Projet réalisé avec Flutter 3.50.3.

## Structure

| Fichier | Rôle |
|---|---|
| `lib/main.dart` | Thème, couleurs, `AppBar` et menu |
| `lib/home_page.dart` | Liste des annonces (`ListView`) |
| `lib/item_home.dart` | Carte d'une annonce (`ItemHome`) |
| `lib/search_page.dart`, `chat_page.dart`, `profile_page.dart` | Pages reprises du TP3 |
| `assets/home1.jpeg` | Image de l'annonce |
| `test/widget_test.dart` | Vérifie la carte, la liste et le menu |
| `test/captures_test.dart` | Génère les captures de ce README |

## Widgets utilisés

| Widget | Rôle dans le TP |
|---|---|
| `Card` | Cadre arrondi avec une ombre (`elevation`) |
| `Column` | Place les éléments de haut en bas |
| `ListTile` | Ligne avec titre, sous-titre et icône à droite (`trailing`) |
| `Container` | Boîte qui ajoute ici une marge intérieure (`padding`) |
| `Image.asset` | Affiche une image du projet |
| `OverflowBar` | Aligne les boutons, et les empile si la place manque |
| `TextButton` | Bouton sans fond |
| `Align` | Place son enfant à un endroit précis |
| `ListView` | Liste qui défile |

## Étapes

> Le sujet utilise `package:flutter/material.dart`. Avec Flutter 3.50.3, le projet généré utilise le package `material_ui`. Les widgets du TP s'écrivent de la même façon.

### Étape 2 : la carte

Une `Card` contient une `Column`, dont le premier élément est un `ListTile`.

```dart
const ListTile(
  title: Text('500 dt par mois'),
  subtitle: Text('s+1, 50m'),
  trailing: Icon(Icons.favorite_outline),
),
```

<img src="captures/etape2_card.png" width="220" alt="Carte avec ListTile">

### Étape 3 : image, texte et boutons

L'image est placée dans `assets/`, puis déclarée dans `pubspec.yaml` :

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/home1.jpeg
```

On ajoute ensuite la description. Sans `padding`, le texte touche le bord de la carte.

| Image | Texte sans padding | Texte avec padding |
|:---:|:---:|:---:|
| <img src="captures/etape3a_image.png" width="220" alt="Carte avec image"> | <img src="captures/etape3b_sans_padding.png" width="220" alt="Texte collé au bord"> | <img src="captures/etape3c_avec_padding.png" width="220" alt="Texte avec marge"> |

Les deux boutons sont dans une `OverflowBar`. Par défaut, la `Column` les centre : `Align` les place à droite. Enfin, `mainAxisSize: MainAxisSize.min` réduit la carte à la hauteur de son contenu.

| `OverflowBar` | Avec `Align` | Avec `MainAxisSize.min` |
|:---:|:---:|:---:|
| <img src="captures/etape3d_overflowbar.png" width="220" alt="Boutons centrés"> | <img src="captures/etape3e_align.png" width="220" alt="Boutons à droite"> | <img src="captures/etape3f_mainaxissize.png" width="220" alt="Carte à la hauteur du contenu"> |

### Étape 4 : `ItemHome` dans son propre fichier

La carte est déplacée dans `lib/item_home.dart`. Elle peut maintenant être réutilisée sans recopier le code.

Dans cette version, l'image a une hauteur fixe de 250 avec `BoxFit.cover`. Elle garde ainsi une taille correcte sur un écran large.

### Étape 5 : `ListView` et couleurs

```dart
return ListView(
  children: const [
    ItemHome(),
    ItemHome(),
    ItemHome(),
    ItemHome(),
  ],
);
```

La même couleur de fond, `Color.fromRGBO(234, 218, 240, 1)`, est ensuite donnée au `Scaffold` et au `CurvedNavigationBar`.

| `ListView` | Avec les couleurs finales |
|:---:|:---:|
| <img src="captures/etape5a_listview.png" width="220" alt="Liste de cartes"> | <img src="captures/etape5b_final.png" width="220" alt="Résultat final"> |

## Tests

```bash
flutter test
```

Cette commande vérifie l'application et régénère les captures. Elles sont dessinées par le moteur Flutter pendant les tests, au format d'un écran de téléphone, sans émulateur.

## Image

`assets/home1.jpeg` est une illustration créée pour ce TP. Pour utiliser une photo, il suffit de remplacer ce fichier en gardant le même nom.
