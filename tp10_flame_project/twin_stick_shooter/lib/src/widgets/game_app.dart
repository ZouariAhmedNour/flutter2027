import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../twin_stick_shooter.dart';
import 'overlay_screen.dart';

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: GameWidget<TwinStickShooter>.controlled(
          gameFactory: TwinStickShooter.new,
          overlayBuilderMap: {
            PlayState.welcome.name: (context, game) => OverlayScreen(
                  title: 'NEON SWARM',
                  subtitle: 'Cliquer ou ESPACE pour jouer',
                  onTap: game.startGame,
                ),
            PlayState.paused.name: (context, game) => OverlayScreen(
                  title: 'PAUSE',
                  subtitle: 'Cliquer ou ÉCHAP pour reprendre',
                  onTap: game.startGame,
                ),
            PlayState.gameOver.name: (context, game) => OverlayScreen(
                  title: 'GAME OVER',
                  subtitle: 'Cliquer ou ESPACE pour rejouer',
                  onTap: game.startGame,
                ),
          },
        ),
      ),
    );
  }
}