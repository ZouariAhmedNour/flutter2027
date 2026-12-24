import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp2/main.dart';

void main() {
  testWidgets('La page affiche la barre et le texte centré', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.widgetWithText(AppBar, 'Home Page'), findsOneWidget);

    final texte = find.text('Hello word');
    expect(find.ancestor(of: texte, matching: find.byType(Center)),
        findsWidgets);

    final style = tester.widget<Text>(texte).style!;
    expect(style.fontSize, 30);
    expect(style.fontWeight, FontWeight.bold);
  });
}
