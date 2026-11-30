import 'dart:async';
import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../twin_stick_shooter.dart';

class Enemy extends PositionComponent with HasGameReference<TwinStickShooter> {
  Enemy({required super.position})
      : super(
          size: Vector2.all(enemySize),
          anchor: Anchor.center,
          children: [CircleHitbox()],
        );

  // Chaque ennemi a une vitesse légèrement différente : l'essaim est moins uniforme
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
    // Losange
    _shape = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(0, h / 2)
      ..close();

    // Animation d'apparition : l'ennemi grossit de 0 à 1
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

    // Foncer vers le vaisseau
    final direction = game.ship.position - position;
    if (direction.length2 > 1) {
      direction.normalize();
      position.add(direction * _speed * dt);
    }

    // Rotation sur lui-même (style Geometry Wars)
    angle += enemySpinSpeed * dt;
  }
}