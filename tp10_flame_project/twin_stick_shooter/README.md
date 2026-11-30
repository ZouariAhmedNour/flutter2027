# 🚀 Neon Swarm — Twin-Stick Shooter avec Flutter & Flame

Jeu d'arcade 2D de type **twin-stick shooter** (inspiré de *Geometry Wars*), réalisé avec **Flutter** et le moteur de jeu **Flame** dans le cadre du TP *« Présentation de Flame avec Flutter »* (cours Développement mobile — ISSAT).

Le joueur pilote un vaisseau néon au centre d'une arène : il se déplace d'un côté, vise de l'autre, et doit survivre à des vagues d'ennemis géométriques de plus en plus rapides.

> **Réalisé par :** Salma Ben Chaouacha — Ing A3, groupe 2 — ISSAT
> **Contrainte du TP :** utiliser uniquement les packages du codelab Brick Breaker (`flame`, `flutter_animate`, `google_fonts`, `material_ui`).

---

## 📸 Captures d'écran

| Écran d'accueil | En jeu | Game Over |
|:---:|:---:|:---:|
| ![Écran d'accueil](assets/starter_screen.png) | ![Partie en cours](assets/playgame.png) | ![Game Over](assets/game_over.png) |

---

## 🎮 Contrôles

| Action | Clavier / souris (Web, Windows) | Mobile (Android / iOS) |
|---|---|---|
| Se déplacer | `Z Q S D` (AZERTY) ou `W A S D` (QWERTY) | Joystick gauche (cyan) |
| Viser + tirer | Souris (clic maintenu) ou flèches `↑ ↓ ← →` | Joystick droit (rose) |
| Commencer / rejouer | Clic, `Espace` ou `Entrée` | Tap sur l'écran |
| Pause / reprendre | `Échap` ou `P` | — |

---

## ✨ Fonctionnalités

- **Arène néon** à résolution fixe (1600×900) qui s'adapte à toutes les tailles d'écran, forcée en mode paysage sur mobile.
- **Vaisseau twin-stick** : déplacement avec inertie, visée indépendante du déplacement, cadence de tir contrôlée.
- **5 types d'ennemis** au comportement différent :

  | Ennemi | Forme | Comportement | Points |
  |---|---|---|---|
  | Seeker | losange rose | poursuit le vaisseau | 100 |
  | Wanderer | carré vert | erre et rebondit sur les murs | 50 |
  | Dasher | triangle orange | très rapide, dérape avec inertie | 150 |
  | Splitter | hexagone violet | 3 points de vie, se divise en 3 minis | 250 |
  | Mini | petit losange violet | rapide, poursuit le vaisseau | 50 |

- **Système de vagues** : nouvelle vague toutes les 20 s, apparitions plus rapides et plus nombreuses, nouveaux types d'ennemis débloqués (vagues 1 à 4), bannière « VAGUE N » animée.
- **Collisions et explosions** en particules colorées.
- **Score avec multiplicateur** (+1 tous les 10 ennemis tués sans être touché, jusqu'à x10), points flottants « +100 », record de la session.
- **3 vies** avec invincibilité temporaire (clignotement) après chaque choc.
- **États de jeu** : accueil, en jeu, pause, game over, avec overlays Flutter animés.
- **HUD** : vague, score, record, multiplicateur et vies mis à jour en temps réel.
- **Multiplateforme** : Web, Windows, Android (testé sur Chrome et émulateur Android).

---

## 🧱 Architecture du projet

```
lib/
├── main.dart                      # Point d'entrée : mode paysage + plein écran
└── src/
    ├── config.dart                # Constantes du jeu (tailles, vitesses, vagues…)
    ├── twin_stick_shooter.dart    # FlameGame : états, vagues, score, apparitions
    ├── components/
    │   ├── components.dart        # Exports
    │   ├── play_area.dart         # Arène néon + gestion de la souris
    │   ├── ship.dart              # Vaisseau : déplacement, visée, tir, invincibilité
    │   ├── bullet.dart            # Projectiles
    │   ├── enemy.dart             # 5 types d'ennemis et leurs comportements
    │   ├── explosion.dart         # Explosions en particules
    │   ├── score_popup.dart       # Points flottants "+100"
    │   └── wave_banner.dart       # Bannière "VAGUE N"
    └── widgets/
        ├── game_app.dart          # MaterialApp + thème + GameWidget + overlays
        ├── score_card.dart        # HUD (ValueListenableBuilder)
        └── overlay_screen.dart    # Écrans accueil / pause / game over animés
```

---

## 🧠 Notions Flame et Flutter utilisées

### Reprises du TP Brick Breaker
| Notion | Utilisation dans le jeu |
|---|---|
| `FlameGame` + `CameraComponent.withFixedResolution` | Coordonnées fixes 1600×900, mise à l'échelle automatique |
| `PositionComponent`, `RectangleComponent`, `CircleComponent` | Vaisseau, arène, projectiles |
| `HasCollisionDetection`, `CircleHitbox`, `CollisionCallbacks` | Collisions balle ↔ ennemi et ennemi ↔ vaisseau |
| Déplacement indépendant des FPS (`velocity * dt`) | Tous les composants mobiles |
| Rebond sur les murs | Comportement du Wanderer |
| Effets (`ScaleEffect`, `MoveByEffect`, `RemoveEffect`) | Apparition des ennemis, points flottants, bannière |
| `PlayState` + overlays (`GameWidget`) | Accueil, pause, game over |
| `ValueNotifier` + `ValueListenableBuilder` | HUD synchronisé avec l'état du jeu |
| `flutter_animate` | Titre qui glisse, sous-titre qui clignote |
| `google_fonts` (Press Start 2P) | Police arcade du HUD, des overlays et des textes Flame |

### Ajoutées pour ce jeu
| Notion | Utilisation dans le jeu |
|---|---|
| `KeyboardHandler` + `HasKeyboardHandlerComponents` | Déplacement et visée au clavier |
| `PointerMoveCallbacks`, `TapCallbacks`, `DragCallbacks` | Visée et tir à la souris |
| `JoystickComponent` dans `camera.viewport` | Deux joysticks tactiles en HUD |
| `TimerComponent` | Apparition des ennemis, accélérée à chaque vague |
| Système de particules (`ParticleSystemComponent`, `AcceleratedParticle`, `ComputedParticle`) | Explosions |
| `TextComponent` + `TextPaint` | Points flottants et bannière de vague |
| Dessin personnalisé (`render`, `Path`, `MaskFilter.blur`) | Style néon lumineux |
| Comportements d'IA simples | Poursuite, poursuite avec inertie, errance |
| `paused` du moteur Flame | Mise en pause du jeu |

---

## 📦 Packages

```yaml
dependencies:
  flame:            # Moteur de jeu 2D
  flutter_animate:  # Animations des overlays
  google_fonts:     # Police arcade Press Start 2P
  material_ui:      # Widgets Flutter
```

Aucun asset image ni son : tout est dessiné avec des formes géométriques.

---

## ▶️ Lancer le projet

```bash
# Depuis le dossier twin_stick_shooter
flutter pub get

# Web (recommandé : clavier + souris)
flutter run -d chrome

# Windows
flutter run -d windows

# Android (émulateur ou téléphone)
flutter run
```

**Prérequis :** Flutter SDK (Dart 3).

---

## 🛠️ Étapes de développement

Le jeu a été construit en 8 étapes, une Pull Request par étape :

1. **Arène** : caméra à résolution fixe, grille néon, mode paysage
2. **Vaisseau** : dessin néon, déplacement clavier et joystick avec inertie
3. **Tir** : visée souris / flèches / joystick, projectiles
4. **Ennemis** : apparition sur les bords, poursuite du vaisseau
5. **Collisions** : explosions en particules, invincibilité temporaire
6. **États de jeu** : accueil, pause, game over, vies
7. **HUD** : score, record, multiplicateur, points flottants, overlays animés
8. **Vagues** : 5 types d'ennemis, difficulté progressive

---

## 🔮 Améliorations possibles

- Effets sonores (`flame_audio`)
- Record sauvegardé entre les sessions (`shared_preferences`)
- Bonus : tir triple, bouclier, bombe
- Bouton pause sur mobile
- Tremblement de caméra lors des explosions

---

## 📚 Ressources

- [Codelab : Présentation de Flame avec Flutter](https://codelabs.developers.google.com/codelabs/flutter-flame-brick-breaker?hl=fr)
- [Documentation Flame](https://docs.flame-engine.org/)
- [flutter_animate](https://pub.dev/packages/flutter_animate) · [google_fonts](https://pub.dev/packages/google_fonts)