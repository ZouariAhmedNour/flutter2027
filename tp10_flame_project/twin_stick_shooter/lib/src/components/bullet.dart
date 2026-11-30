import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../twin_stick_shooter.dart';

class Bullet extends CircleComponent with HasGameReference<TwinStickShooter> {
  Bullet({required super.position, required this.velocity})
      : super(
          radius: bulletRadius,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xffffe066),
          children: [CircleHitbox()],
        );

  final Vector2 velocity;

  final _glowPaint = Paint()
    ..color = const Color(0xffffb300)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

  @override
  void render(Canvas canvas) {
    canvas.drawCircle((size / 2).toOffset(), radius * 1.8, _glowPaint);
    super.render(canvas);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.add(velocity * dt);

    // Supprimer la balle quand elle sort de l'arène (sinon fuite mémoire)
    if (position.x < -20 ||
        position.y < -20 ||
        position.x > game.width + 20 ||
        position.y > game.height + 20) {
      removeFromParent();
    }
  }
}