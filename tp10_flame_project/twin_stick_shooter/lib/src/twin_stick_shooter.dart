import 'dart:async';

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
}
