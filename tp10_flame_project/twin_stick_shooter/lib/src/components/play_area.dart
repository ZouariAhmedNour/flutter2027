import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../twin_stick_shooter.dart';

class PlayArea extends RectangleComponent
    with HasGameReference<TwinStickShooter> {
  PlayArea()
      : super(
          paint: Paint()..color = const Color(0xff05010f),
          children: [RectangleHitbox()],
        );

  final _gridPaint = Paint()
    ..color = const Color(0x2200e5ff)
    ..strokeWidth = 1;

  final _borderPaint = Paint()
    ..color = const Color(0xff00e5ff)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    size = Vector2(game.width, game.height);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (double x = 0; x <= size.x; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), _gridPaint);
    }
    for (double y = 0; y <= size.y; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), _gridPaint);
    }
    canvas.drawRect(size.toRect(), _borderPaint);
  }
}