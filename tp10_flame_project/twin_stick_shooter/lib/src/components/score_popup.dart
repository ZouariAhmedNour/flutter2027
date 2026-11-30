import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Petit texte "+100" qui monte puis disparaît
class ScorePopup extends TextComponent {
  ScorePopup({required int points, required Vector2 position})
      : super(
          text: '+$points',
          position: position,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: GoogleFonts.pressStart2p(
              fontSize: 16,
              color: const Color(0xffffe066),
            ),
          ),
        );

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    add(MoveByEffect(
      Vector2(0, -50),
      EffectController(duration: 0.8, curve: Curves.easeOut),
    ));
    add(RemoveEffect(delay: 0.8));
  }
}