import 'package:flame/game.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../twin_stick_shooter.dart';
import 'overlay_screen.dart';
import 'score_card.dart';

class GameApp extends StatefulWidget {
  const GameApp({super.key});

  @override
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final TwinStickShooter game;

  @override
  void initState() {
    super.initState();
    game = TwinStickShooter(); // une seule instance, partagée avec le HUD
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.pressStart2pTextTheme().apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              ScoreCard(game: game),
              Expanded(
                child: GameWidget(
                  game: game,
                  overlayBuilderMap: {
                    PlayState.welcome.name: (context, TwinStickShooter game) =>
                        OverlayScreen(
                          title: 'NEON SWARM',
                          subtitle: 'Cliquer ou ESPACE pour jouer',
                          onTap: game.startGame,
                        ),
                    PlayState.paused.name: (context, TwinStickShooter game) =>
                        OverlayScreen(
                          title: 'PAUSE',
                          subtitle: 'Cliquer ou ECHAP pour reprendre',
                          onTap: game.startGame,
                        ),
                    PlayState.gameOver.name: (context, TwinStickShooter game) =>
                        OverlayScreen(
                          title: 'GAME OVER',
                          info: 'SCORE ${game.score.value}',
                          subtitle: 'Cliquer ou ESPACE pour rejouer',
                          onTap: game.startGame,
                        ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}