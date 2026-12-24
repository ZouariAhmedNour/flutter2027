# TP5 Flutter : carrousel et Expanded

**Réalisé par :** Zouari Ahmed Nour, 5GLB, groupe 2
**Enseignante :** Rania Ben Hamida

## Objectif

- Comprendre le widget `Expanded` et son attribut `flex`.
- Ajouter un carrousel d'offres avec le package `carousel_slider`.
- Afficher les offres au-dessus de la liste des maisons du TP4.

## Résultat final

Application lancée sur Chrome :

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
| `lib/main.dart` | Thème, `AppBar` et menu (repris du TP4) |
| `lib/home_page.dart` | Offres en haut, liste des maisons en dessous |
| `lib/offer_page.dart` | Carrousel (`OfferPage`) et carte d'une offre (`OfferCard`) |
| `lib/search_page.dart` | Test du widget `Expanded` |
| `lib/item_home.dart` | Carte d'une maison (reprise du TP4) |
| `test/widget_test.dart` | Vérifie la mise en page, le carrousel et `flex` |
| `test/captures_test.dart` | Génère les captures d'étapes de ce README |

> Le sujet utilise `package:flutter/material.dart`. Avec Flutter 3.50.3, le projet généré utilise le package `material_ui`. Les widgets du TP s'écrivent de la même façon.

## Étape 2 : package et widget `Expanded`

```bash
flutter pub add carousel_slider
```

### Tester `Expanded` dans `search_page.dart`

Dans une `Column`, un `Container` prend la hauteur de son contenu. Placé dans `Expanded`, il prend l'espace restant.

| Sans `Expanded` | Vert dans `Expanded` | Les deux dans `Expanded` |
|:---:|:---:|:---:|
| <img src="captures/expanded1_sans.png" width="220" alt="Deux bandes fines"> | <img src="captures/expanded2_vert.png" width="220" alt="Le vert remplit l'écran"> | <img src="captures/expanded3_deux.png" width="220" alt="Partage égal"> |

L'attribut `flex` fixe le partage de l'espace. Il vaut 1 par défaut.

| Vert `flex: 2` | Orange `flex: 3` |
|:---:|:---:|
| <img src="captures/expanded4_flex2.png" width="220" alt="Le vert prend 2 parts sur 3"> | <img src="captures/expanded5_flex3.png" width="220" alt="L'orange prend 3 parts sur 4"> |
| Vert 2/3, orange 1/3 | Vert 1/4, orange 3/4 |

La version finale de `search_page.dart` est la dernière. Ses textes affichent les vraies valeurs de `flex` (1 et 3).

## Étape 3 : `OfferPage`

Le carrousel est d'abord créé vide, avec une hauteur de 200 :

```dart
CarouselSlider(
  options: CarouselOptions(height: 200),
  items: const [],
)
```

## Étape 4 : offres et liste dans `HomePage`

Une `Column` contient `OfferPage`, puis la `ListView` des maisons. Placée directement dans la `Column`, la liste ne s'affiche pas et Flutter signale l'erreur `Vertical viewport was given unbounded height`.

**Pourquoi ?** Une `ListView` veut prendre toute la hauteur disponible, et une `Column` ne lui donne pas de limite. `Expanded` corrige le problème : la liste reçoit l'espace restant sous le carrousel.

```dart
Column(
  children: [
    const OfferPage(),
    Expanded(
      child: ListView(
        children: const [ItemHome(), ItemHome(), ItemHome()],
      ),
    ),
  ],
)
```

| `ListView` seule | `ListView` dans `Expanded` |
|:---:|:---:|
| <img src="captures/etape4a_sans_expanded.png" width="220" alt="Écran vide"> | <img src="captures/etape4b_avec_expanded.png" width="220" alt="La liste s'affiche"> |

## Étape 5 : remplir le carrousel

Le sujet ne détaille pas cette étape. J'ai ajouté trois offres d'exemple et utilisé les options présentées au début du TP :

| Option | Valeur | Effet |
|---|---|---|
| `height` | 200 | Hauteur du carrousel |
| `viewportFraction` | 0.8 | Une offre prend 80 % de la largeur, les voisines dépassent |
| `enableInfiniteScroll` | true | Après la dernière offre, on revient à la première |
| `autoPlay` | true | Défilement automatique |
| `autoPlayInterval` | 3 s | Temps entre deux offres |
| `autoPlayAnimationDuration` | 800 ms | Durée du passage |
| `autoPlayCurve` | `fastOutSlowIn` | Départ rapide, fin lente |
| `enlargeCenterPage` | true | L'offre du centre est plus grande |
| `enlargeFactor` | 0.3 | Force de cet effet |

| Au départ | Après 3 s | Offre suivante |
|:---:|:---:|:---:|
| <img src="captures/etape5_offre1.png" width="220" alt="Première offre"> | <img src="captures/etape5_offre2.png" width="220" alt="Deuxième offre"> | <img src="captures/etape5_offre3.png" width="220" alt="Troisième offre"> |

## Remarque

Dans le sujet, `HomePage` et `SearchPage` ont leur propre `Scaffold`. Ici, elles renvoient directement une `Column`, car `main.dart` a déjà un `Scaffold`. La couleur de fond du TP4 reste ainsi visible.

## Tests

```bash
flutter test
```

Cette commande vérifie l'application et régénère les captures d'étapes. Celles-ci sont dessinées par le moteur Flutter pendant les tests, au format d'un écran de téléphone, sans émulateur. Seule la capture Chrome vient de l'application lancée.
