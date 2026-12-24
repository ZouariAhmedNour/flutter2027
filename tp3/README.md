# TP3 Flutter : StatefulWidget et navigation

**Réalisé par :** Zouari Ahmed Nour, 5GLB, groupe 2
**Enseignante :** Rania Ben Hamida

## Objectif

- Utiliser un `StatefulWidget` et `setState()`.
- Ajouter un menu avec le package `curved_labeled_navigation_bar`.
- Comparer trois façons d'afficher les pages : `list[_page]`, `IndexedStack` et `Navigator.push()`.

## Résultat final

Application lancée sur Chrome :

![Application lancée dans Chrome](captures/execution_chrome.png)

## Lancer le projet

```bash
flutter pub get
flutter run                          # version principale (IndexedStack)
flutter run -t lib/main_push.dart    # version Navigator.push()
```

Projet réalisé avec Flutter 3.50.3.

## Structure

| Fichier | Rôle |
|---|---|
| `lib/main.dart` | `MyApp`, `Home` (Stateful) et le menu |
| `lib/home_page.dart`, `search_page.dart`, `chat_page.dart`, `profile_page.dart` | Les quatre pages |
| `lib/main_push.dart` | Essai avec `Navigator.push()` |
| `test/widget_test.dart` | Vérifie la navigation |
| `test/captures_test.dart` | Génère les captures d'étapes de ce README |

## Étapes

### Étapes 1 à 3 : projet, `MyApp` et `Home`

`MyApp` reste un `StatelessWidget` : il fixe le thème violet et ouvre `Home`. `Home` est un `StatefulWidget`, car la page affichée change quand on touche le menu.

> Le sujet utilise `package:flutter/material.dart`. Avec Flutter 3.50.3, le projet généré utilise le package `material_ui`. Les widgets du TP s'écrivent de la même façon.

### Étape 4 : menu et `AppBar`

Installation du package :

```bash
flutter pub add curved_labeled_navigation_bar
```

Le menu se place dans l'attribut `bottomNavigationBar` du `Scaffold`. On ajoute ensuite l'`AppBar` « Navigation ».

| Menu seul | Avec l'AppBar |
|:---:|:---:|
| <img src="captures/etape4a_menu.png" width="220" alt="Menu du bas"> | <img src="captures/etape4b_appbar.png" width="220" alt="Menu et AppBar"> |

### Étapes 5 et 6 : les quatre pages et `setState()`

Chaque page a son fichier et affiche un texte centré. `Home` garde l'index de la page choisie :

```dart
int _page = 0;

body: list[_page],

onTap: (index) {
  setState(() {
    _page = index;
  });
}
```

`setState()` prévient Flutter que `_page` a changé. `build()` est rappelé et la bonne page s'affiche.

| Home | Search | Chat | Profile |
|:---:|:---:|:---:|:---:|
| <img src="captures/etape6_home.png" width="180" alt="Page Home"> | <img src="captures/etape6_search.png" width="180" alt="Page Search"> | <img src="captures/etape6_chat.png" width="180" alt="Page Chat"> | <img src="captures/etape6_profile.png" width="180" alt="Page Profile"> |

### Étape 7 : `IndexedStack`

```dart
body: IndexedStack(
  index: _page,
  children: list,
),
```

L'affichage est identique, et c'est la version gardée dans `main.dart`. La différence est interne : avec `list[_page]`, la page quittée est détruite. Avec `IndexedStack`, les quatre pages restent en mémoire et une seule est visible. Un formulaire ou une position de défilement serait donc conservé.

### Dernière étape : `Navigator.push()`

`Navigator.push()` empile une nouvelle page au-dessus de l'écran actuel. Le code est dans `lib/main_push.dart`.

Les pages du TP n'ont pas de `Scaffold`. Ouvertes directement avec le code du sujet, elles s'affichent en rouge souligné sur fond noir, sans menu ni bouton retour. Dans `main_push.dart`, chaque page est donc placée dans un `Scaffold` avec une `AppBar`, qui ajoute le bouton retour.

| Sans `Scaffold` | Avec `Scaffold` |
|:---:|:---:|
| <img src="captures/push_sans_scaffold.png" width="220" alt="Page sans Scaffold"> | <img src="captures/push_avec_scaffold.png" width="220" alt="Page avec Scaffold et bouton retour"> |

## Comparaison des solutions

| Solution | Avantages | Inconvénients |
|---|---|---|
| `Navigator.push()` | Simple pour les cas de base | Ne conserve pas l'état des pages |
| `IndexedStack` | Conserve l'état, navigation rapide | Plus de mémoire dans les grandes applications |
| `go_router` | Routes avancées, deep links, transitions | Plus complexe pour une petite application |

**Conclusion :** pour un menu du bas, `IndexedStack` convient le mieux, car le menu reste visible et l'état est conservé. `Navigator.push()` convient plutôt pour ouvrir un écran de détail avec un retour.

## Tests

```bash
flutter test
```

Cette commande vérifie la navigation et régénère les captures d'étapes. Celles-ci sont dessinées par le moteur Flutter pendant les tests, au format d'un écran de téléphone, sans émulateur. Seule la capture Chrome vient de l'application lancée.
