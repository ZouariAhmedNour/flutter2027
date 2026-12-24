// Génère les captures du README (dossier captures/).
// Lancer avec : flutter test test/captures_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:carousel_slider/carousel_slider.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp5/item_home.dart';
import 'package:tp5/main.dart';

const _photo = AssetImage('assets/home1.jpeg');

/// Même écran que l'application, avec le body de l'étape à montrer.
Widget _ecran(Widget body, {int onglet = 0}) => MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: couleurFond,
          appBar: AppBar(
            title: const Text('Navigation'),
            centerTitle: true,
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          body: body,
          bottomNavigationBar: CurvedNavigationBar(
            index: onglet,
            backgroundColor: couleurFond,
            items: menuItems,
          ),
        ),
      ),
    );

Widget _bloc(Color couleur, String texte) =>
    Container(color: couleur, child: Center(child: Text(texte)));

final _vert = _bloc(Colors.green, 'Flex 2');
final _orange = _bloc(Colors.orange, 'Flex 1');

/// Carrousel de l'étape 3 : encore vide.
Widget _offresVides() => CarouselSlider(
      options: CarouselOptions(height: 200),
      items: const [],
    );

Widget _liste() =>
    ListView(children: const [ItemHome(), ItemHome(), ItemHome()]);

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

void main() {
  setUpAll(() async {
    // Masque le bandeau DEBUG sur les captures uniquement.
    WidgetsApp.debugAllowBannerOverride = false;
    await _chargerPolices();
  });

  // Les tests désactivent les ombres : on les garde pour les captures.
  Future<void> avecOmbres(Future<void> Function() action) async {
    debugDisableShadows = false;
    try {
      await action();
    } finally {
      debugDisableShadows = true;
    }
  }

  final expanded = <String, List<Widget>>{
    'expanded1_sans': [_vert, _orange],
    'expanded2_vert': [Expanded(child: _vert), _orange],
    'expanded3_deux': [Expanded(child: _vert), Expanded(child: _orange)],
    'expanded4_flex2': [
      Expanded(flex: 2, child: _vert),
      Expanded(child: _orange),
    ],
  };
  expanded.forEach((nom, enfants) {
    testWidgets('capture $nom', (tester) async {
      await _afficher(tester, _ecran(Column(children: enfants), onglet: 1));
      await _capturer(tester, nom);
    });
  });

  testWidgets('capture expanded5_flex3', (tester) async {
    await _afficher(tester, const MyApp());
    await tester.tap(find.text('Search'));
    await _capturer(tester, 'expanded5_flex3');
  });

  testWidgets('capture etape4a_sans_expanded', (tester) async {
    // Erreur attendue : la ListView n'a pas de hauteur dans la Column.
    final messages = <String>[];
    final ancien = FlutterError.onError;
    FlutterError.onError = (details) => messages.add('${details.exception}');
    await _afficher(
      tester,
      _ecran(Column(children: [_offresVides(), _liste()])),
    );
    await _capturer(tester, 'etape4a_sans_expanded');
    await tester.pumpWidget(const SizedBox());
    FlutterError.onError = ancien;
    expect(messages.first, contains('unbounded height'));
  });

  testWidgets('capture etape4b_avec_expanded', (tester) async {
    await avecOmbres(() async {
      await _afficher(
        tester,
        _ecran(Column(children: [_offresVides(), Expanded(child: _liste())])),
      );
      await _capturer(tester, 'etape4b_avec_expanded');
    });
  });

  testWidgets('capture etape5 : carrousel', (tester) async {
    await avecOmbres(() async {
      await _afficher(tester, const MyApp());
      for (var i = 1; i <= 3; i++) {
        await _capturer(tester, 'etape5_offre$i');
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      }
    });
  });
}
