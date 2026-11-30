import 'dart:async';
import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../twin_stick_shooter.dart';
import 'bullet.dart';
import 'explosion.dart';
import 'ship.dart';

enum EnemyType { seeker, wanderer, dasher, splitter, mini }

class Enemy extends PositionComponent
    with HasGameReference<TwinStickShooter>, CollisionCallbacks {
  Enemy({required super.position, this.type = EnemyType.seeker})
      : super(
          size: Vector2.all(sizeFor(type)),
          anchor: Anchor.center,
          children: [CircleHitbox()],
        );

  final EnemyType type;

  static final _rand = math.Random();

  // ---------- Caractéristiques de chaque type ----------
  static double sizeFor(EnemyType t) => switch (t) {
        EnemyType.seeker => enemySize,
        EnemyType.wanderer => 34,
        EnemyType.dasher => 34,
        EnemyType.splitter => 54,
        EnemyType.mini => 22,
      };

  static double _speedFor(EnemyType t) => switch (t) {
        EnemyType.seeker => enemySpeed,
        EnemyType.wanderer => 120,
        EnemyType.dasher => 320,
        EnemyType.splitter => 90,
        EnemyType.mini => 220,
      };

  static int _pointsFor(EnemyType t) => switch (t) {
        EnemyType.seeker => enemyPoints,
        EnemyType.wanderer => 50,
        EnemyType.dasher => 150,
        EnemyType.splitter => 250,
        EnemyType.mini => 50,
      };

  static Color colorFor(EnemyType t) => switch (t) {
        EnemyType.seeker => const Color(0xffff2bd6),
        EnemyType.wanderer => const Color(0xff7dff6b),
        EnemyType.dasher => const Color(0xffff9100),
        EnemyType.splitter => const Color(0xffb388ff),
        EnemyType.mini => const Color(0xffb388ff),
      };

  // Nombre de côtés du polygone et rotation de départ du dessin
  static (int, double) _shapeFor(EnemyType t) => switch (t) {
        EnemyType.seeker => (4, -math.pi / 2), // losange
        EnemyType.wanderer => (4, math.pi / 4), // carré
        EnemyType.dasher => (3, -math.pi / 2), // triangle pointe en haut
        EnemyType.splitter => (6, 0), // hexagone
        EnemyType.mini => (4, -math.pi / 2), // petit losange
      };

  late final double _speed = _speedFor(type) * (0.85 + _rand.nextDouble() * 0.3);
  late int _hp = type == EnemyType.splitter ? 3 : 1;
  final Vector2 _velocity = Vector2.zero();

  late final Path _shape;
  late final Paint _glowPaint;
  late final Paint _linePaint;

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    final color = colorFor(type);

    _glowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    _linePaint = Paint()
      ..color = Color.lerp(color, Colors.white, 0.6)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;

    final (sides, rotation) = _shapeFor(type);
    _shape = _polygon(sides, size.x / 2, rotation);

    // Le Wanderer part dans une direction aléatoire
    if (type == EnemyType.wanderer) {
      final a = _rand.nextDouble() * 2 * math.pi;
      _velocity.setValues(math.cos(a), math.sin(a));
      _velocity.scale(_speed);
    }

    scale = Vector2.zero();
    add(ScaleEffect.to(
      Vector2.all(1),
      EffectController(duration: 0.35, curve: Curves.easeOutBack),
    ));
  }

  Path _polygon(int sides, double radius, double rotation) {
    final c = size / 2;
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final a = rotation + i * 2 * math.pi / sides;
      final x = c.x + math.cos(a) * radius;
      final y = c.y + math.sin(a) * radius;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path..close();
  }

  @override
  void render(Canvas canvas) {
    canvas.drawPath(_shape, _glowPaint);
    canvas.drawPath(_shape, _linePaint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    switch (type) {
      case EnemyType.seeker:
      case EnemyType.mini:
      case EnemyType.splitter:
        _chase(dt);
        angle += enemySpinSpeed * dt;
      case EnemyType.dasher:
        _steer(dt);
      case EnemyType.wanderer:
        _wander(dt);
        angle += enemySpinSpeed * 0.5 * dt;
    }
  }

  /// Poursuite directe
  void _chase(double dt) {
    final dir = game.ship.position - position;
    if (dir.length2 > 1) {
      dir.normalize();
      position.add(dir * _speed * dt);
    }
  }

  /// Poursuite avec inertie : le Dasher dépasse sa cible et dérape
  void _steer(double dt) {
    final dir = game.ship.position - position;
    if (dir.length2 > 1) dir.normalize();
    final target = dir * _speed;
    _velocity.add((target - _velocity) * math.min(1, dt * 1.5));
    position.add(_velocity * dt);
    if (_velocity.length2 > 1) angle = math.atan2(_velocity.x, -_velocity.y);
  }

  /// Déplacement libre avec rebond sur les murs (comme la balle du TP)
  void _wander(double dt) {
    position.add(_velocity * dt);
    final r = size.x / 2;
    if (position.x < r || position.x > game.width - r) {
      _velocity.x = -_velocity.x;
      position.x = position.x.clamp(r, game.width - r).toDouble();
    }
    if (position.y < r || position.y > game.height - r) {
      _velocity.y = -_velocity.y;
      position.y = position.y.clamp(r, game.height - r).toDouble();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet) {
      if (isRemoving || other.isRemoving) return;
      other.removeFromParent();
      _hit();
    } else if (other is Ship) {
      game.onShipHit();
    }
  }

  void _hit() {
    _hp--;
    if (_hp > 0) {
      // Petit "pulse" pour montrer que l'ennemi a été touché
      add(ScaleEffect.by(
        Vector2.all(1.25),
        EffectController(duration: 0.06, reverseDuration: 0.06),
      ));
      return;
    }

    game.onEnemyKilled(position, _pointsFor(type));

    // Le Splitter se divise en 3 minis
    if (type == EnemyType.splitter) {
      for (var i = 0; i < 3; i++) {
        final a = i * 2 * math.pi / 3;
        game.world.add(Enemy(
          position: position + Vector2(math.cos(a), math.sin(a)) * 25,
          type: EnemyType.mini,
        ));
      }
    }
    destroy();
  }

  /// Fait exploser l'ennemi (tué ou nettoyage quand le vaisseau est touché)
  void destroy() {
    if (isRemoving) return;
    game.world.add(Explosion(
      position: position.clone(),
      color: colorFor(type),
      count: type == EnemyType.splitter ? 45 : 28,
    ));
    removeFromParent();
  }
}