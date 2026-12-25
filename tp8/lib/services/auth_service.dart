import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

/// Regroupe les appels à Firebase Authentication.
///
/// Chaque connexion renvoie l'e-mail de l'utilisateur connecté.
class AuthService {
  const AuthService();

  /// google_sign_in doit être initialisé une seule fois.
  static Future<void>? _googleInit;

  /// Crée un compte avec un e-mail et un mot de passe.
  Future<String?> signUp(String email, String password) async {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    return credential.user?.email;
  }

  /// Connecte un compte existant.
  Future<String?> signIn(String email, String password) async {
    final credential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    return credential.user?.email;
  }

  /// Connecte ou inscrit l'utilisateur avec son compte Google.
  Future<String?> signInWithGoogle() async {
    final UserCredential credential;
    if (kIsWeb) {
      // Sur le web, Firebase ouvre lui-même la fenêtre Google.
      credential =
          await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    } else {
      await (_googleInit ??= GoogleSignIn.instance.initialize());
      final account = await GoogleSignIn.instance.authenticate();
      credential = await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.authentication.idToken),
      );
    }
    return credential.user?.email;
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();
}
