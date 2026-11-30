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

class Enemy extends PositionComponent
    with HasGameReference<TwinStickShooter>, CollisionCallbacks {
  Enemy({required super.position})
      : super(
          size: Vector2.all(enemySize),
          anchor: Anchor.center,
          children: [CircleHitbox()],
        );

  final double _speed = enemySpeed * (0.8 + math.Random().nextDouble() * 0.4);
  late final Path _shape;

  final _glowPaint = Paint()
    ..color = const Color(0xffff2bd6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

  final _linePaint = Paint()
    ..color = const Color(0xffffb3f0)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round;

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    final w = size.x, h = size.y;
    _shape = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(0, h / 2)
      ..close();

    scale = Vector2.zero();
    add(ScaleEffect.to(
      Vector2.all(1),
      EffectController(duration: 0.35, curve: Curves.easeOutBack),
    ));
  }

  @override
  void render(Canvas canvas) {
    canvas.drawPath(_shape, _glowPaint);
    canvas.drawPath(_shape, _linePaint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final direction = game.ship.position - position;
    if (direction.length2 > 1) {
      direction.normalize();
      position.add(direction * _speed * dt);
    }
    angle += enemySpinSpeed * dt;
  }

    @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet) {
      if (isRemoving) return; // deux balles dans la même frame = 1 seul kill
      other.removeFromParent();
      game.onEnemyKilled(position);
      destroy();
    } else if (other is Ship) {
      game.onShipHit();
    }
  }

  /// Fait exploser l'ennemi (appelé par une balle ou quand le vaisseau est touché)
  void destroy() {
    if (isRemoving) return; // évite de le détruire deux fois
    game.world.add(Explosion(
      position: position.clone(),
      color: const Color(0xffff2bd6),
    ));
    removeFromParent();
  }
}