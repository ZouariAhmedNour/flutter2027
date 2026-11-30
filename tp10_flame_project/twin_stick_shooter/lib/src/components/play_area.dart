import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart' hide PointerMoveEvent;

import '../config.dart';
import '../twin_stick_shooter.dart';

class PlayArea extends RectangleComponent
    with
        HasGameReference<TwinStickShooter>,
        PointerMoveCallbacks,
        TapCallbacks,
        DragCallbacks {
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

  // --- Souris (desktop / web uniquement) ---

  @override
  void onPointerMove(PointerMoveEvent event) {
    if (game.isMobile) return;
    game.mouseAim = event.localPosition.clone();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (game.isMobile) return;
    game.mouseAim = event.localPosition.clone();
    game.mouseFiring = true;
  }

  @override
  void onTapUp(TapUpEvent event) {
    game.mouseFiring = false;
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    game.mouseFiring = false;
  }

  // Clic maintenu + déplacement = drag : on continue à tirer
  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (game.isMobile) return;
    game.mouseAim = event.localPosition.clone();
    game.mouseFiring = true;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (game.isMobile) return;
    game.mouseAim = event.localEndPosition.clone();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    game.mouseFiring = false;
  }
}