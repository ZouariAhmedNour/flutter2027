// Génère les captures du README (dossier captures/).
// Firebase est remplacé par FakeAuth : aucun compte réel n'est créé.
// Lancer avec : flutter test test/captures_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_login/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth.dart';

const _photo = AssetImage('assets/home1.jpeg');

/// Dossier du SDK Flutter, pour y lire la police Roboto.
String _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  final ligne = File('android/local.properties')
      .readAsLinesSync()
      .firstWhere((l) => l.startsWith('flutter.sdk='));
  return ligne.substring('flutter.sdk='.length).replaceAll(r'\\', r'\');
}

Future<void> _chargerPolices() async {
  // Polices déclarées par l'application (icônes).
  final manifeste = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final famille in manifeste.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(famille['family'] as String);
    for (final police in famille['fonts'] as List<dynamic>) {
      loader.addFont(rootBundle.load((police as Map)['asset'] as String));
    }
    await loader.load();
  }
  // Roboto, police par défaut sur Android.
  final dossier = '${_flutterRoot()}/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final graisse in ['Regular', 'Medium', 'Bold']) {
    final octets = File('$dossier/Roboto-$graisse.ttf').readAsBytesSync();
    roboto.addFont(Future.value(ByteData.sublistView(octets)));
  }
  await roboto.load();
}

final _cle = GlobalKey();

Future<void> _afficher(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(780, 1560);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(key: _cle, child: app));
  // Attend que l'image soit vraiment décodée avant la capture.
  await tester.runAsync(() => precacheImage(_photo, _cle.currentContext!));
  await tester.pumpAndSettle();
}

Future<void> _capturer(WidgetTester tester, String nom) async {
  await tester.pumpAndSettle();
  final rendu =
      _cle.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await rendu.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('captures/$nom.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _remplir(WidgetTester tester, List<String> textes) async {
  for (var i = 0; i < textes.length; i++) {
    await tester.enterText(find.byType(TextField).at(i), textes[i]);
  }
  await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
}

void main() {
  setUpAll(_chargerPolices);

  testWidgets('capture login et signup', (tester) async {
    debugDisableShadows = false; // garde les vraies ombres
    await _afficher(tester, MyApp(auth: FakeAuth()));
    await _capturer(tester, 'login');
    await tester.tap(find.text('Sign Up'));
    await _capturer(tester, 'signup');
    await _remplir(tester, ['etudiant@example.com', 'secret1', 'secret2']);
    await _capturer(tester, 'mots_de_passe_differents');
    debugDisableShadows = true;
  });

  testWidgets('capture inscription réussie', (tester) async {
    debugDisableShadows = false; // garde les vraies ombres
    await _afficher(tester, MyApp(auth: FakeAuth()));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    await _remplir(tester, ['etudiant@example.com', 'secret1', 'secret1']);
    await _capturer(tester, 'inscription_reussie');
    debugDisableShadows = true;
  });
}
