import 'package:firebase_login/home/home.dart';
import 'package:firebase_login/login/login.dart';
import 'package:firebase_login/login/signup.dart';
import 'package:firebase_login/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth.dart';

Future<void> _inscription(
  WidgetTester tester,
  FakeAuth auth, {
  required String email,
  required String mdp,
  required String confirmation,
}) async {
  await tester.pumpWidget(MaterialApp(home: SignUpPage(auth: auth)));
  final champs = find.byType(TextField);
  await tester.enterText(champs.at(0), email);
  await tester.enterText(champs.at(1), mdp);
  await tester.enterText(champs.at(2), confirmation);
  final bouton = find.widgetWithText(ElevatedButton, 'Sign Up');
  await tester.ensureVisible(bouton);
  await tester.tap(bouton);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mots de passe différents : pas d\'inscription', (tester) async {
    final auth = FakeAuth();
    await _inscription(tester, auth,
        email: 'a@example.com', mdp: 'secret1', confirmation: 'secret2');
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(auth.appels, isEmpty);
  });

  testWidgets('Champs vides : message', (tester) async {
    final auth = FakeAuth();
    await _inscription(tester, auth, email: '', mdp: '', confirmation: '');
    expect(find.text('Please enter your email and password'), findsOneWidget);
    expect(auth.appels, isEmpty);
  });

  testWidgets('Inscription réussie : Home sans retour', (tester) async {
    final auth = FakeAuth();
    await _inscription(tester, auth,
        email: ' a@example.com ', mdp: 'secret1', confirmation: 'secret1');
    // trim() a retiré les espaces.
    expect(auth.appels, ['signUp a@example.com secret1']);
    expect(find.byType(Home), findsOneWidget);
    expect(find.byType(SignUpPage), findsNothing);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('Inscription refusée : on reste sur la page', (tester) async {
    await _inscription(tester, FakeAuth(erreur: 'email-already-in-use'),
        email: 'a@example.com', mdp: 'secret1', confirmation: 'secret1');
    expect(find.textContaining('Sign-up failed'), findsOneWidget);
    expect(find.byType(SignUpPage), findsOneWidget);
  });

  testWidgets('Google, puis déconnexion', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(MaterialApp(home: SignUpPage(auth: auth)));
    await tester.ensureVisible(find.text('Sign Up with Google'));
    await tester.tap(find.text('Sign Up with Google'));
    await tester.pumpAndSettle();
    expect(find.byType(Home), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(auth.appels, ['google', 'signOut']);
  });

  testWidgets('Connexion depuis Login', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(MyApp(auth: auth));
    await tester.enterText(find.byType(TextField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret1');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(auth.appels, ['signIn a@example.com secret1']);
    expect(find.byType(Home), findsOneWidget);
  });
}
