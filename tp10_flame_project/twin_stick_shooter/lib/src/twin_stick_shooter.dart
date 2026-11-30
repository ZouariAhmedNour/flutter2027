import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'components/components.dart';
import 'config.dart';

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

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;

    world.add(PlayArea());

    ship = Ship(position: size / 2);
    world.add(ship);

    // Faire apparaître un ennemi à intervalle régulier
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
  }

    /// Appelé quand un ennemi touche le vaisseau
  void onShipHit() {
    if (ship.isInvulnerable) return;

    world.add(Explosion(
      position: ship.position.clone(),
      color: const Color(0xff00e5ff),
      count: 60,
    ));

    // Nettoyer l'écran : tous les ennemis explosent
    for (final enemy in world.children.whereType<Enemy>().toList()) {
      enemy.destroy();
    }

    ship.makeInvulnerable();
  }

  void _spawnEnemy() {
    // Limiter le nombre d'ennemis à l'écran
    if (world.children.whereType<Enemy>().length >= maxEnemies) return;

    // Chercher une position sur un bord, assez loin du vaisseau
    for (var i = 0; i < 10; i++) {
      final p = _randomEdgePosition();
      if (p.distanceTo(ship.position) > spawnSafeRadius) {
        world.add(Enemy(position: p));
        return;
      }
    }
  }

  Vector2 _randomEdgePosition() {
    const m = enemySize; // marge pour ne pas apparaître à moitié hors de l'arène
    switch (_rand.nextInt(4)) {
      case 0: // haut
        return Vector2(_rand.nextDouble() * width, m);
      case 1: // bas
        return Vector2(_rand.nextDouble() * width, height - m);
      case 2: // gauche
        return Vector2(m, _rand.nextDouble() * height);
      default: // droite
        return Vector2(width - m, _rand.nextDouble() * height);
    }
  }
}