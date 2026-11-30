import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'components/components.dart';
import 'config.dart';

enum PlayState { welcome, playing, paused, gameOver }

class TwinStickShooter extends FlameGame
    with HasCollisionDetection, HasKeyboardHandlerComponents {
  TwinStickShooter()
      : super(
          camera: CameraComponent.withFixedResolution(
            width: gameWidth,
            height: gameHeight,
          ),
        );

  double get width => size.x;
  double get height => size.y;

  final _rand = math.Random();

  late final Ship ship;
  int lives = startingLives;

  // Joysticks (mobile uniquement)
  JoystickComponent? moveJoystick;
  JoystickComponent? aimJoystick;

  // Souris (desktop / web)
  Vector2? mouseAim;
  bool mouseFiring = false;

  bool get isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // ---------- Gestion des états ----------
  late PlayState _playState;
  PlayState get playState => _playState;
  bool get isPlaying => _playState == PlayState.playing;

  set playState(PlayState state) {
    _playState = state;
    switch (state) {
      case PlayState.playing:
        for (final s in PlayState.values) {
          overlays.remove(s.name);
        }
        paused = false; // relance la boucle de jeu
      case PlayState.paused:
        overlays.add(state.name);
        paused = true; // fige la boucle de jeu
      case PlayState.welcome:
      case PlayState.gameOver:
        overlays.add(state.name);
        paused = false;
    }
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;

    world.add(PlayArea());

    ship = Ship(position: size / 2);
    world.add(ship);

    add(TimerComponent(
      period: enemySpawnPeriod,
      repeat: true,
      onTick: _spawnEnemy,
    ));

    if (isMobile) {
      // Joystick gauche : déplacement (cyan)
      moveJoystick = JoystickComponent(
        knob: CircleComponent(
          radius: 35,
          paint: Paint()..color = const Color(0xaa00e5ff),
        ),
        background: CircleComponent(
          radius: 90,
          paint: Paint()..color = const Color(0x3300e5ff),
        ),
        margin: const EdgeInsets.only(left: 60, bottom: 60),
      );
      camera.viewport.add(moveJoystick!);

      // Joystick droit : visée + tir (rose)
      aimJoystick = JoystickComponent(
        knob: CircleComponent(
          radius: 35,
          paint: Paint()..color = const Color(0xaaff2bd6),
        ),
        background: CircleComponent(
          radius: 90,
          paint: Paint()..color = const Color(0x33ff2bd6),
        ),
        margin: const EdgeInsets.only(right: 60, bottom: 60),
      );
      camera.viewport.add(aimJoystick!);
    }

    playState = PlayState.welcome;
  }

  /// Démarre une partie, ou reprend si le jeu est en pause
  void startGame() {
    if (isPlaying) return;
    if (playState == PlayState.paused) {
      playState = PlayState.playing;
      return;
    }

    // Nettoyer la partie précédente
    world.removeAll(world.children.whereType<Enemy>().toList());
    world.removeAll(world.children.whereType<Bullet>().toList());

    ship.reset(size / 2);
    lives = startingLives;
    mouseFiring = false;
    playState = PlayState.playing;
  }

  void togglePause() {
    if (isPlaying) {
      playState = PlayState.paused;
    } else if (playState == PlayState.paused) {
      playState = PlayState.playing;
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final result = super.onKeyEvent(event, keysPressed); // transmet au vaisseau
    if (event is KeyDownEvent) {
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
        startGame();
      } else if (key == LogicalKeyboardKey.escape ||
          key == LogicalKeyboardKey.keyP) {
        togglePause();
      }
    }
    return result;
  }

  /// Appelé quand un ennemi touche le vaisseau
  void onShipHit() {
    if (!isPlaying || ship.isInvulnerable) return;

    world.add(Explosion(
      position: ship.position.clone(),
      color: const Color(0xff00e5ff),
      count: 60,
    ));

    for (final enemy in world.children.whereType<Enemy>().toList()) {
      enemy.destroy();
    }

    lives--;
    if (lives <= 0) {
      playState = PlayState.gameOver;
    } else {
      ship.makeInvulnerable();
    }
  }

  void _spawnEnemy() {
    if (!isPlaying) return;
    if (world.children.whereType<Enemy>().length >= maxEnemies) return;

    for (var i = 0; i < 10; i++) {
      final p = _randomEdgePosition();
      if (p.distanceTo(ship.position) > spawnSafeRadius) {
        world.add(Enemy(position: p));
        return;
      }
    }
  }

  Vector2 _randomEdgePosition() {
    const m = enemySize;
    switch (_rand.nextInt(4)) {
      case 0:
        return Vector2(_rand.nextDouble() * width, m);
      case 1:
        return Vector2(_rand.nextDouble() * width, height - m);
      case 2:
        return Vector2(m, _rand.nextDouble() * height);
      default:
        return Vector2(width - m, _rand.nextDouble() * height);
    }
  }
}