import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp4/item_home.dart';
import 'package:tp4/main.dart';

void main() {
  testWidgets('La carte contient tous ses éléments', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: ItemHome())),
      ),
    );
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('500 dt par mois'), findsOneWidget);
    expect(find.text('s+1, 50m'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('Situé à Paris'), findsOneWidget);
    expect(find.byType(TextButton), findsNWidgets(2));
  });

  testWidgets('La page Home est une liste de 4 cartes', (tester) async {
    await tester.pumpWidget(const MyApp());
    final liste = tester.widget<ListView>(find.byType(ListView));
    expect(liste.childrenDelegate.estimatedChildCount, 4);

    // La liste défile.
    final avant = tester.getTopLeft(find.byType(ItemHome).first).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(ItemHome).first).dy,
      lessThan(avant),
    );
  });

  testWidgets('Le menu change toujours de page', (tester) async {
    await tester.pumpWidget(const MyApp());
    for (final nom in ['Search', 'Chat', 'Profile']) {
      await tester.tap(find.text(nom));
      await tester.pumpAndSettle();
      expect(find.text('$nom Page'), findsOneWidget);
    }
  });
}
