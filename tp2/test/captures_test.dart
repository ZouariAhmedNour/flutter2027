// Génère les captures du README (dossier captures/) : une image par étape.
// Lancer avec : flutter test test/captures_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp2/main.dart';

final _theme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
  useMaterial3: true,
);

Widget _app(Widget home) =>
    MaterialApp(title: 'Tp2', theme: _theme, home: home);

/// Page des étapes 5 à 7 : seul le body change.
Widget _page({Widget? body}) => _app(
      Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Home Page'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          body: body,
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

Future<void> _chargerRoboto() async {
  final dossier = '${_flutterRoot()}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final graisse in ['Regular', 'Medium', 'Bold']) {
    final octets = File('$dossier/Roboto-$graisse.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(octets)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    // Masque le bandeau DEBUG sur les captures uniquement.
    WidgetsApp.debugAllowBannerOverride = false;
    await _chargerRoboto();
  });

  final etapes = <String, Widget Function()>{
    'etape3_scaffold': () => _app(const Scaffold()),
    'etape4a_appbar': () =>
        _app(Scaffold(appBar: AppBar(title: const Text('Home Page')))),
    // Ici, le context est situé AU-DESSUS de MaterialApp (comme dans le sujet).
    'etape4b_appbar_couleur': () => Builder(
          builder: (context) => _app(
            Scaffold(
              appBar: AppBar(
                title: const Text('Home Page'),
                backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              ),
            ),
          ),
        ),
    'etape5_myhomepage': () => _page(),
    'etape6_texte': () => _page(body: const Text('Hello word')),
    'etape7_texte_centre': () =>
        _page(body: const Center(child: Text('Hello word'))),
    // Résultat final : le vrai widget de lib/main.dart.
    'etape8_final': () => const MyApp(),
  };

  etapes.forEach((nom, construire) {
    testWidgets('capture $nom', (tester) async {
      tester.view.physicalSize = const Size(780, 1560);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final cle = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: cle, child: construire()));
      await tester.pumpAndSettle();

      final rendu =
          cle.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await rendu.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final fichier = File('captures/$nom.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        expect(fichier.lengthSync(), greaterThan(0));
        image.dispose();
      });
    });
  });
}
