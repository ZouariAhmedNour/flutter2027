import 'package:firebase_login/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Login ouvre Sign Up, puis on revient', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Welcome Back !!'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create an account'), findsOneWidget);

    // Sur un petit écran, il faut défiler jusqu'au lien.
    await tester.ensureVisible(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back !!'), findsOneWidget);
  });
}
