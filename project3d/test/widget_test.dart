import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lit la description JSON placée au début d'un fichier GLB.
Future<Map<String, dynamic>> _lireGlb(String chemin) async {
  final donnees = await rootBundle.load(chemin);
  final signature = ascii.decode(donnees.buffer.asUint8List(0, 4));
  expect(signature, 'glTF', reason: '$chemin doit être un fichier GLB');
  final taille = donnees.getUint32(12, Endian.little);
  final texte = utf8.decode(donnees.buffer.asUint8List(20, taille));
  return json.decode(texte) as Map<String, dynamic>;
}

// Le modèle est dessiné par une page web, indisponible dans les tests :
// on vérifie donc que les fichiers 3D sont bien inclus et complets.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('business_man contient des animations', () async {
    final glb = await _lireGlb('assets/business_man.glb');
    final noms = (glb['animations'] as List).map((a) => a['name']).toList();
    expect(noms, hasLength(25));
    expect(noms, containsAll(['Rig|idle', 'Rig|walk', 'Rig|run']));
  });

  test('sheen_chair contient deux textures', () async {
    final glb = await _lireGlb('assets/sheen_chair.glb');
    final variantes =
        glb['extensions']['KHR_materials_variants']['variants'] as List;
    expect(
      variantes.map((v) => v['name']),
      ['Mango Velvet', 'Peacock Velvet'],
    );
  });
}
