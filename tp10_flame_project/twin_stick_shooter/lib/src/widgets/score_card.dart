import 'package:material_ui/material_ui.dart';

import '../twin_stick_shooter.dart';

class ScoreCard extends StatelessWidget {
  const ScoreCard({super.key, required this.game});

  final TwinStickShooter game;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _stat(context, 'VAGUE ', game.wave, Colors.white),

          _stat(context, 'SCORE ', game.score, const Color(0xff00e5ff)),
          _stat(context, 'HI ', game.highScore, const Color(0xffffe066)),
          _stat(context, 'x', game.multiplier, const Color(0xffff2bd6)),
          _stat(context, 'VIES ', game.lives, const Color(0xff7dff6b)),
        ],
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    ValueNotifier<int> notifier,
    Color color,
  ) {
    // Se reconstruit uniquement quand la valeur change
    return ValueListenableBuilder<int>(
      valueListenable: notifier,
      builder: (context, value, child) => Text(
        '$label$value',
        style: Theme.of(context).textTheme.titleMedium!.copyWith(color: color),
      ),
    );
  }
}
