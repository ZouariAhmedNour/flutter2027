import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp5/item_home.dart';
import 'package:tp5/main.dart';

void main() {
  testWidgets('Home : offres en haut, liste en dessous', (tester) async {
    await tester.pumpWidget(const MyApp());
    final carrousel = tester.getRect(find.byType(CarouselSlider));
    final liste = tester.getRect(find.byType(ListView));
    expect(carrousel.height, 200);
    expect(liste.top, carrousel.bottom);
    expect(liste.height, greaterThan(0));
    expect(find.byType(ItemHome), findsWidgets);
  });

  testWidgets('Le carrousel avance tout seul', (tester) async {
    await tester.pumpWidget(const MyApp());
    final centre = tester.getCenter(find.byType(CarouselSlider)).dx;
    double x(String titre) => tester.getCenter(find.text(titre)).dx;

    expect(x('-20 % le premier mois'), moreOrLessEquals(centre, epsilon: 1));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(x('Visite gratuite'), moreOrLessEquals(centre, epsilon: 1));
  });

  testWidgets("Search : l'orange fait 3 fois le vert", (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    double hauteur(String texte) => tester
        .getSize(
          find.ancestor(of: find.text(texte), matching: find.byType(Container)),
        )
        .height;
    expect(
      hauteur('Flex 3'),
      moreOrLessEquals(3 * hauteur('Flex 1'), epsilon: 1),
    );
  });

  testWidgets('Le menu change toujours de page', (tester) async {
    await tester.pumpWidget(const MyApp());
    for (final nom in ['Chat', 'Profile']) {
      await tester.tap(find.text(nom));
      await tester.pumpAndSettle();
      expect(find.text('$nom Page'), findsOneWidget);
    }
  });
}
