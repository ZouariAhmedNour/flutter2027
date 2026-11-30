import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'components/components.dart';
import 'config.dart';

enum PlayState { welcome, playing, paused, gameOver }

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

  final _rand = math.Random();

  late final Ship ship;
  late final TimerComponent _spawnTimer;

  // ---------- État partagé avec Flutter (HUD) ----------
  final score = ValueNotifier(0);
  final highScore = ValueNotifier(0);
  final lives = ValueNotifier(startingLives);
  final multiplier = ValueNotifier(1);
  final wave = ValueNotifier(1);
  int _killsSinceHit = 0;
  double _waveTime = 0;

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

  // ---------- Gestion des états ----------
  late PlayState _playState;
  PlayState get playState => _playState;
  bool get isPlaying => _playState == PlayState.playing;

  set playState(PlayState state) {
    _playState = state;
    switch (state) {
      case PlayState.playing:
        for (final s in PlayState.values) {
          overlays.remove(s.name);
        }
        paused = false;
      case PlayState.paused:
        overlays.add(state.name);
        paused = true;
      case PlayState.welcome:
      case PlayState.gameOver:
        overlays.add(state.name);
        paused = false;
    }
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;

    world.add(PlayArea());

    ship = Ship(position: size / 2);
    world.add(ship);

    _spawnTimer = TimerComponent(
      period: enemySpawnPeriod,
      repeat: true,
      onTick: _spawnEnemies,
    );
    add(_spawnTimer);

    if (isMobile) {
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

    playState = PlayState.welcome;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isPlaying) return;

    // Progression des vagues
    _waveTime += dt;
    if (_waveTime >= waveDuration) _nextWave();
  }

  void startGame() {
    if (isPlaying) return;
    if (playState == PlayState.paused) {
      playState = PlayState.playing;
      return;
    }

    world.removeAll(world.children.whereType<Enemy>().toList());
    world.removeAll(world.children.whereType<Bullet>().toList());

    ship.reset(size / 2);
    score.value = 0;
    lives.value = startingLives;
    multiplier.value = 1;
    wave.value = 1;
    _killsSinceHit = 0;
    _waveTime = 0;
    _spawnTimer.timer.limit = enemySpawnPeriod;
    mouseFiring = false;
    playState = PlayState.playing;
    world.add(WaveBanner(wave: 1, position: size / 2));
  }

  void _nextWave() {
    wave.value++;
    _waveTime = 0;

    // Apparitions de plus en plus rapides
    _spawnTimer.timer.limit = math.max(
      minSpawnPeriod,
      enemySpawnPeriod * math.pow(spawnPeriodFactor, wave.value - 1),
    );

    world.add(WaveBanner(wave: wave.value, position: size / 2));
  }

  void togglePause() {
    if (isPlaying) {
      playState = PlayState.paused;
    } else if (playState == PlayState.paused) {
      playState = PlayState.playing;
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final result = super.onKeyEvent(event, keysPressed);
    if (event is KeyDownEvent) {
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
        startGame();
      } else if (key == LogicalKeyboardKey.escape ||
          key == LogicalKeyboardKey.keyP) {
        togglePause();
      }
    }
    return result;
  }

  /// Appelé quand une balle détruit un ennemi
  void onEnemyKilled(Vector2 at, int basePoints) {
    final points = basePoints * multiplier.value;
    score.value += points;
    if (score.value > highScore.value) highScore.value = score.value;

    _killsSinceHit++;
    multiplier.value =
        math.min(maxMultiplier, 1 + _killsSinceHit ~/ killsPerMultiplier);

    world.add(ScorePopup(points: points, position: at.clone()));
  }

  /// Appelé quand un ennemi touche le vaisseau
  void onShipHit() {
    if (!isPlaying || ship.isInvulnerable) return;

    world.add(Explosion(
      position: ship.position.clone(),
      color: const Color(0xff00e5ff),
      count: 60,
    ));

    for (final enemy in world.children.whereType<Enemy>().toList()) {
      enemy.destroy();
    }

    _killsSinceHit = 0;
    multiplier.value = 1;
    lives.value--;
    if (lives.value <= 0) {
      playState = PlayState.gameOver;
    } else {
      ship.makeInvulnerable();
    }
  }

  // ---------- Apparition des ennemis ----------

  void _spawnEnemies() {
    if (!isPlaying) return;

    // Plus de monde à l'écran et des groupes plus gros au fil des vagues
    final limit = maxEnemies + wave.value * 3;
    final burst = 1 + wave.value ~/ 4;

    for (var i = 0; i < burst; i++) {
      if (world.children.whereType<Enemy>().length >= limit) return;
      _spawnOne(_randomTypeForWave());
    }
  }

  EnemyType _randomTypeForWave() {
    final w = wave.value;
    final available = [
      EnemyType.seeker,
      EnemyType.seeker, // en double : le Seeker reste le plus fréquent
      if (w >= 2) EnemyType.wanderer,
      if (w >= 3) EnemyType.dasher,
      if (w >= 4) EnemyType.splitter,
    ];
    return available[_rand.nextInt(available.length)];
  }

  void _spawnOne(EnemyType type) {
    for (var i = 0; i < 10; i++) {
      final p = _randomEdgePosition();
      if (p.distanceTo(ship.position) > spawnSafeRadius) {
        world.add(Enemy(position: p, type: type));
        return;
      }
    }
  }

  Vector2 _randomEdgePosition() {
    const m = 40.0;
    switch (_rand.nextInt(4)) {
      case 0:
        return Vector2(_rand.nextDouble() * width, m);
      case 1:
        return Vector2(_rand.nextDouble() * width, height - m);
      case 2:
        return Vector2(m, _rand.nextDouble() * height);
      default:
        return Vector2(width - m, _rand.nextDouble() * height);
    }
  }
}