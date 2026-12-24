// Génère les captures du README (dossier captures/).
// Lancer avec : flutter test test/captures_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp3/main.dart';
import 'package:tp3/main_push.dart';
import 'package:tp3/search_page.dart';

/// Étape 4 : body vide, avec ou sans AppBar.
Widget _etape4({required bool avecAppBar}) => MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          appBar: avecAppBar
              ? AppBar(
                  title: const Text('Navigation'),
                  centerTitle: true,
                  backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                )
              : null,
          body: Container(),
          bottomNavigationBar: CurvedNavigationBar(
            backgroundColor: Colors.blueAccent,
            items: menuItems,
          ),
        ),
      ),
    );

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
  // Roboto, police par défaut sur Android. Elle remplace aussi « monospace »,
  // la police du texte d'erreur affiché quand une page n'a pas de Scaffold.
  final dossier = '${_flutterRoot()}/bin/cache/artifacts/material_fonts';
  for (final famille in ['Roboto', 'monospace']) {
    final loader = FontLoader(famille);
    for (final graisse in ['Regular', 'Medium', 'Bold']) {
      final octets = File('$dossier/Roboto-$graisse.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(octets)));
    }
    await loader.load();
  }
}

final _cle = GlobalKey();

Future<void> _afficher(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(780, 1560);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _cle,
      // Fond noir, comme l'écran d'un téléphone derrière l'application.
      child: ColoredBox(color: Colors.black, child: app),
    ),
  );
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

void main() {
  setUpAll(() async {
    // Masque le bandeau DEBUG sur les captures uniquement.
    WidgetsApp.debugAllowBannerOverride = false;
    await _chargerPolices();
  });

  testWidgets('étape 4 : menu puis AppBar', (tester) async {
    await _afficher(tester, _etape4(avecAppBar: false));
    await _capturer(tester, 'etape4a_menu');
    await _afficher(tester, _etape4(avecAppBar: true));
    await _capturer(tester, 'etape4b_appbar');
  });

  testWidgets('étapes 6 et 7 : les quatre pages', (tester) async {
    await _afficher(tester, const MyApp());
    await _capturer(tester, 'etape6_home');
    for (final nom in ['Search', 'Chat', 'Profile']) {
      await tester.tap(find.text(nom));
      await _capturer(tester, 'etape6_${nom.toLowerCase()}');
    }
  });

  testWidgets('Navigator.push sans Scaffold', (tester) async {
    await _afficher(tester, const MyApp());
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(builder: (context) => const SearchPage()),
        );
    await _capturer(tester, 'push_sans_scaffold');
  });

  testWidgets('Navigator.push avec Scaffold', (tester) async {
    await _afficher(tester, const MyPushApp());
    await tester.tap(find.text('Search'));
    await _capturer(tester, 'push_avec_scaffold');
  });
}
