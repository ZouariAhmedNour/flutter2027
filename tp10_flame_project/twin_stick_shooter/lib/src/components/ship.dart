import 'dart:async';
import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../twin_stick_shooter.dart';
import 'bullet.dart';

class Ship extends PositionComponent
    with HasGameReference<TwinStickShooter>, KeyboardHandler {
  Ship({required super.position})
      : super(
          size: Vector2.all(shipSize),
          anchor: Anchor.center,
          children: [CircleHitbox()],
        );

  final Vector2 _keyboardMove = Vector2.zero();
  final Vector2 _keyboardAim = Vector2.zero();
  final Vector2 velocity = Vector2.zero();
  double _fireCooldown = 0;
  double _invulnerableTime = 0;
  late final Path _shape;

  bool get isInvulnerable => _invulnerableTime > 0;

  void makeInvulnerable() => _invulnerableTime = shipInvulnerableTime;

   /// Remet le vaisseau au centre au début d'une partie
  void reset(Vector2 startPosition) {
    position.setFrom(startPosition);
    velocity.setZero();
    angle = 0;
    _invulnerableTime = shipInvulnerableTime; // courte protection au départ
  }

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
    _shape = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h)
      ..lineTo(w / 2, h * 0.7)
      ..lineTo(0, h)
      ..close();
  }

   @override
  void render(Canvas canvas) {
    if (game.playState == PlayState.gameOver) return; // vaisseau détruit
    if (isInvulnerable && (_invulnerableTime * 10).floor().isEven) return;
    canvas.drawPath(_shape, _glowPaint);
    canvas.drawPath(_shape, _linePaint);
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    bool down(LogicalKeyboardKey k) => keysPressed.contains(k);

    // Déplacement : ZQSD / WASD
    _keyboardMove.setZero();
    if (down(LogicalKeyboardKey.keyW) || down(LogicalKeyboardKey.keyZ)) _keyboardMove.y -= 1;
    if (down(LogicalKeyboardKey.keyS)) _keyboardMove.y += 1;
    if (down(LogicalKeyboardKey.keyA) || down(LogicalKeyboardKey.keyQ)) _keyboardMove.x -= 1;
    if (down(LogicalKeyboardKey.keyD)) _keyboardMove.x += 1;

    // Visée : flèches
    _keyboardAim.setZero();
    if (down(LogicalKeyboardKey.arrowUp)) _keyboardAim.y -= 1;
    if (down(LogicalKeyboardKey.arrowDown)) _keyboardAim.y += 1;
    if (down(LogicalKeyboardKey.arrowLeft)) _keyboardAim.x -= 1;
    if (down(LogicalKeyboardKey.arrowRight)) _keyboardAim.x += 1;

    return true;
  }

    @override
  void update(double dt) {
    super.update(dt);
    if (!game.isPlaying) return; // pas de mouvement ni de tir hors partie
    if (_invulnerableTime > 0) _invulnerableTime -= dt;
    _move(dt);
    _aimAndShoot(dt);
  }

  void _move(double dt) {
    final input = _keyboardMove.clone();
    final stick = game.moveJoystick;
    if (stick != null && !stick.delta.isZero()) input.setFrom(stick.relativeDelta);
    if (input.length2 > 1) input.normalize();

    final target = input * shipSpeed;
    velocity.add((target - velocity) * math.min(1, dt * shipAcceleration));

    position.add(velocity * dt);
    position.x = position.x.clamp(size.x / 2, game.width - size.x / 2).toDouble();
    position.y = position.y.clamp(size.y / 2, game.height - size.y / 2).toDouble();
  }

  void _aimAndShoot(double dt) {
    final aim = Vector2.zero();
    var firing = false;

    // Priorité : joystick droit > flèches > souris
    final aimStick = game.aimJoystick;
    if (aimStick != null && !aimStick.delta.isZero()) {
      aim.setFrom(aimStick.relativeDelta);
      firing = true;
    } else if (!_keyboardAim.isZero()) {
      aim.setFrom(_keyboardAim);
      firing = true;
    } else if (game.mouseAim != null) {
      aim.setFrom(game.mouseAim! - position);
      firing = game.mouseFiring;
    }

    if (aim.length2 > 0.0001) {
      aim.normalize();
      angle = math.atan2(aim.x, -aim.y);
    } else {
      firing = false;
      if (velocity.length2 > 100) angle = math.atan2(velocity.x, -velocity.y);
    }

    _fireCooldown -= dt;
    if (firing && _fireCooldown <= 0) {
      game.world.add(Bullet(
        position: position + aim * (size.y / 2),
        velocity: aim * bulletSpeed,
      ));
      _fireCooldown = fireInterval;
    }
  }
}