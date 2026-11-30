import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bannière "VAGUE N" qui apparaît au centre puis disparaît
class WaveBanner extends TextComponent {
  WaveBanner({required int wave, required Vector2 position})
      : super(
          text: 'VAGUE $wave',
          position: position,
          anchor: Anchor.center,
          priority: 100, // au-dessus des ennemis
          textRenderer: TextPaint(
            style: GoogleFonts.pressStart2p(
              fontSize: 56,
              color: const Color(0xffffe066),
              shadows: const [Shadow(color: Color(0xffffb300), blurRadius: 20)],
            ),
          ),
        );

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    scale = Vector2.zero();
    add(ScaleEffect.to(
      Vector2.all(1),
      EffectController(duration: 0.4, curve: Curves.easeOutBack),
    ));
    add(ScaleEffect.to(
      Vector2.zero(),
      EffectController(duration: 0.3, startDelay: 1.4, curve: Curves.easeIn),
    ));
    add(RemoveEffect(delay: 1.8));
  }
}