import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

class Explosion extends ParticleSystemComponent {
  Explosion({
    required Vector2 position,
    required Color color,
    int count = 28,
  }) : super(position: position, particle: _build(color, count));

  static final _rand = math.Random();

  static Particle _build(Color color, int count) {
    return Particle.generate(
      count: count,
      lifespan: 0.7,
      generator: (i) {
        // Direction aléatoire sur 360°
        final a = _rand.nextDouble() * 2 * math.pi;
        final dir = Vector2(math.cos(a), math.sin(a));
        final speed = 150 + _rand.nextDouble() * 350;
        final paint = Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

        return AcceleratedParticle(
          speed: dir * speed,
          acceleration: dir * -speed * 1.2, // freine progressivement
          child: ComputedParticle(
            renderer: (canvas, particle) {
              // Rétrécit et s'efface au fil de sa vie
              final t = particle.progress;
              paint.color = color.withValues(alpha: 1 - t);
              canvas.drawCircle(Offset.zero, 3 * (1 - t) + 1, paint);
            },
          ),
        );
      },
    );
  }
}