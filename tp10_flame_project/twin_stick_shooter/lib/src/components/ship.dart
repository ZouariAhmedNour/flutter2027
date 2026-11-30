import 'dart:async';
import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../twin_stick_shooter.dart';

class Ship extends PositionComponent
    with HasGameReference<TwinStickShooter>, KeyboardHandler {
  Ship({required super.position})
      : super(
          size: Vector2.all(shipSize),
          anchor: Anchor.center,
          children: [CircleHitbox()],
        );

  final Vector2 _keyboardInput = Vector2.zero();
  final Vector2 velocity = Vector2.zero();
  late final Path _shape;

  final _glowPaint = Paint()
    ..color = const Color(0xff00e5ff)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

  final _linePaint = Paint()
    ..color = const Color(0xffb3f5ff)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round;

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    final w = size.x, h = size.y;
    // Flèche qui pointe vers le haut (angle = 0)
    _shape = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h)
      ..lineTo(w / 2, h * 0.7)
      ..lineTo(0, h)
      ..close();
  }

  @override
  void render(Canvas canvas) {
    canvas.drawPath(_shape, _glowPaint); // halo flou
    canvas.drawPath(_shape, _linePaint); // trait net
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _keyboardInput.setZero();
    if (keysPressed.contains(LogicalKeyboardKey.keyW) ||
        keysPressed.contains(LogicalKeyboardKey.keyZ)) {
      _keyboardInput.y -= 1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.keyS)) {
      _keyboardInput.y += 1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.keyA) ||
        keysPressed.contains(LogicalKeyboardKey.keyQ)) {
      _keyboardInput.x -= 1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.keyD)) {
      _keyboardInput.x += 1;
    }
    return true; // laisse passer l'événement aux autres composants (visée à l'étape 3)
  }

  @override
  void update(double dt) {
    super.update(dt);

    // 1. Lire l'entrée : joystick s'il est utilisé, sinon clavier
    final input = _keyboardInput.clone();
    final joystick = game.moveJoystick;
    if (joystick != null && !joystick.delta.isZero()) {
      input.setFrom(joystick.relativeDelta);
    }
    if (input.length2 > 1) input.normalize(); // diagonale pas plus rapide

    // 2. Vitesse avec un peu d'inertie
    final target = input * shipSpeed;
    velocity.add((target - velocity) * math.min(1, dt * shipAcceleration));

    // 3. Déplacement indépendant des FPS + rester dans l'arène
    position.add(velocity * dt);
    position.x = position.x.clamp(size.x / 2, game.width - size.x / 2).toDouble();
    position.y = position.y.clamp(size.y / 2, game.height - size.y / 2).toDouble();

    // 4. Orienter le vaisseau dans le sens du mouvement
    if (velocity.length2 > 100) {
      angle = math.atan2(velocity.x, -velocity.y);
    }
  }
}