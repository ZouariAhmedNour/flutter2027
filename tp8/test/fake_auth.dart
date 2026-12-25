import 'package:firebase_login/services/auth_service.dart';

/// Remplace Firebase dans les tests : aucun compte réel n'est créé.
class FakeAuth extends AuthService {
  FakeAuth({this.erreur});

  /// Si non nul, chaque connexion échoue avec ce message.
  final String? erreur;
  final List<String> appels = [];

  Future<String?> _reponse(String appel, String email) async {
    appels.add(appel);
    if (erreur != null) throw Exception(erreur);
    return email;
  }

  @override
  Future<String?> signUp(String email, String password) =>
      _reponse('signUp $email $password', email);

  @override
  Future<String?> signIn(String email, String password) =>
      _reponse('signIn $email $password', email);

  @override
  Future<String?> signInWithGoogle() =>
      _reponse('google', 'etudiant@example.com');

  @override
  Future<void> signOut() async => appels.add('signOut');
}
