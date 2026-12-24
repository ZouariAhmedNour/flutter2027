import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp3/main.dart';
import 'package:tp3/main_push.dart';

void main() {
  testWidgets('Le menu change la page affichée', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Navigation'), findsOneWidget);
    expect(find.text('Home Page'), findsOneWidget);

    for (final nom in ['Search', 'Chat', 'Profile', 'Home']) {
      await tester.tap(find.text(nom));
      await tester.pumpAndSettle();
      expect(find.text('$nom Page'), findsOneWidget);
    }
  });

  testWidgets('IndexedStack garde les pages masquées', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Chat Page'), findsNothing);
    expect(find.text('Chat Page', skipOffstage: false), findsOneWidget);
  });

  testWidgets('Navigator.push ouvre une page puis revient', (tester) async {
    await tester.pumpWidget(const MyPushApp());

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search Page'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Search Page'), findsNothing);
    expect(find.text('Home Page'), findsOneWidget);
  });
}
