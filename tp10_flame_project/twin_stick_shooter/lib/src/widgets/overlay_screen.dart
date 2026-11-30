import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

class OverlayScreen extends StatelessWidget {
  const OverlayScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.info,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? info; // ex. score final

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        color: const Color(0x99000000),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: textTheme.headlineLarge!.copyWith(
                color: const Color(0xff00e5ff),
                shadows: const [Shadow(color: Color(0xff00e5ff), blurRadius: 16)],
              ),
            ).animate().slideY(duration: 750.ms, begin: -3, end: 0),
            if (info != null) ...[
              const SizedBox(height: 24),
              Text(
                info!,
                style: textTheme.titleLarge!
                    .copyWith(color: const Color(0xffffe066)),
              ).animate().fadeIn(delay: 500.ms, duration: 500.ms),
            ],
            const SizedBox(height: 32),
            Text(
              subtitle,
              style: textTheme.titleMedium!.copyWith(color: Colors.white70),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .fadeIn(duration: 1.seconds)
                .then()
                .fadeOut(duration: 1.seconds),
          ],
        ),
      ),
    );
  }
}