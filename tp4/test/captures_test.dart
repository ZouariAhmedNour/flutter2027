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

import 'package:tp4/home_page.dart';
import 'package:tp4/main.dart';

const _photo = AssetImage('assets/home1.jpeg');

/// Écran des étapes 2 à 5, avant le changement des couleurs.
Widget _ecran(Widget body) => MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Navigation'),
            centerTitle: true,
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          body: body,
          bottomNavigationBar: CurvedNavigationBar(
            backgroundColor: Colors.blueAccent,
            items: menuItems,
          ),
        ),
      ),
    );

/// La carte en construction, étape par étape.
Widget _carte({
  bool image = false,
  bool texte = false,
  bool padding = false,
  bool boutons = false,
  bool align = false,
  MainAxisSize taille = MainAxisSize.max,
}) {
  final barre = OverflowBar(
    overflowAlignment: OverflowBarAlignment.end,
    children: [
      TextButton(
        onPressed: () {},
        child: const Text('Vérifier la disponibilité'),
      ),
      TextButton(onPressed: () {}, child: const Text('Contactez Nous')),
    ],
  );
  return Card(
    elevation: 4,
    child: Column(
      mainAxisSize: taille,
      children: [
        const ListTile(
          title: Text('500 dt par mois'),
          subtitle: Text('s+1, 50m'),
          trailing: Icon(Icons.favorite_outline),
        ),
        if (image) const Image(image: _photo),
        if (texte)
          Container(
            padding: padding ? const EdgeInsets.all(16) : null,
            child: const Text(
              'Situé à Paris, à moins de 700 mètres de la gare du Nord et à '
              "moins de 1 km de la gare de l'Est",
            ),
          ),
        if (boutons && !align) barre,
        if (boutons && align)
          Align(alignment: AlignmentDirectional.centerEnd, child: barre),
      ],
    ),
  );
}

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
    // Masque le bandeau DEBUG et garde les ombres des cartes.
    WidgetsApp.debugAllowBannerOverride = false;
    await _chargerPolices();
  });

  final etapes = <String, Widget Function()>{
    'etape2_card': () => _ecran(_carte()),
    'etape3a_image': () => _ecran(_carte(image: true)),
    'etape3b_sans_padding': () => _ecran(_carte(image: true, texte: true)),
    'etape3c_avec_padding': () =>
        _ecran(_carte(image: true, texte: true, padding: true)),
    'etape3d_overflowbar': () => _ecran(
          _carte(image: true, texte: true, padding: true, boutons: true),
        ),
    'etape3e_align': () => _ecran(
          _carte(
            image: true,
            texte: true,
            padding: true,
            boutons: true,
            align: true,
          ),
        ),
    'etape3f_mainaxissize': () => _ecran(
          _carte(
            image: true,
            texte: true,
            padding: true,
            boutons: true,
            align: true,
            taille: MainAxisSize.min,
          ),
        ),
    'etape5a_listview': () => _ecran(const HomePage()),
    // Résultat final : la vraie application de lib/main.dart.
    'etape5b_final': () => const MyApp(),
  };

  etapes.forEach((nom, construire) {
    testWidgets('capture $nom', (tester) async {
      debugDisableShadows = false;
      await _afficher(tester, construire());
      await _capturer(tester, nom);
      debugDisableShadows = true;
    });
  });
}
