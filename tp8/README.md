# TP8 Flutter : authentification Firebase (e-mail et Google)

**Réalisé par :** Zouari Ahmed Nour, 5GLB, groupe 2
**Enseignante :** Rania Ben Hamida

## Objectif

- Créer un compte avec un e-mail et un mot de passe.
- S'inscrire avec un compte Google.
- Ouvrir la page d'accueil après l'inscription.

## Aperçu

| Login | Sign Up | Mots de passe différents | Inscription réussie |
|:---:|:---:|:---:|:---:|
| <img src="captures/login.png" width="200" alt="Page Login"> | <img src="captures/signup.png" width="200" alt="Page Sign Up"> | <img src="captures/mots_de_passe_differents.png" width="200" alt="Message d'erreur"> | <img src="captures/inscription_reussie.png" width="200" alt="Page d'accueil"> |

Ces captures sont dessinées par le moteur Flutter pendant les tests, avec une fausse authentification (`test/fake_auth.dart`).

## Test avec le vrai Firebase

Inscription avec un e-mail et un mot de passe, dans Chrome :

![Inscription réussie dans Chrome](captures/execution_chrome.png)

Les deux comptes créés apparaissent dans la console : le premier avec un e-mail, le second avec Google (adresse et identifiants masqués).

![Utilisateurs dans la console Firebase](captures/firebase_utilisateurs.png)

## Structure

| Fichier | Rôle |
|---|---|
| `lib/main.dart` | Initialise Firebase et ouvre la page Login |
| `lib/firebase_options.dart` | Configuration créée par `flutterfire configure` |
| `lib/services/auth_service.dart` | Appels à Firebase Authentication et Google |
| `lib/login/login.dart`, `signup.dart` | Pages Login et Sign Up |
| `lib/login/login_widgets.dart` | Champ et bouton communs aux deux pages |
| `lib/home/` | Page d'accueil reprise du TP5 |

## Étape 1 : configurer Firebase

1. Console Firebase, **Authentication**, **Méthode de connexion** : activer **Adresse e-mail/Mot de passe** et **Google**.

![Méthodes de connexion activées](captures/firebase_methodes.png)

2. Obtenir l'empreinte SHA-1 de la clé de debug (mot de passe : `android`) :

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" "-J-Duser.language=en" -list -v -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore"
```

> `keytool` est fourni avec Android Studio. L'option `-J-Duser.language=en` évite une erreur d'affichage de `keytool` sur un Windows en français.

3. **Paramètres du projet**, application Android, **Ajouter une empreinte** : coller le SHA-1.

![Empreinte SHA-1 dans la console Firebase](captures/firebase_sha1.png)

4. Mettre à jour `android/app/google-services.json`, en le téléchargeant depuis cette page ou en relançant `flutterfire configure`.

## Étape 2 : dépendances

```bash
flutter pub add firebase_core firebase_auth google_sign_in
```

## Étape 3 : initialiser Firebase

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

- `ensureInitialized()` prépare le moteur Flutter avant l'appel à Firebase.
- `options` donne la configuration de la plateforme. Elle est nécessaire sur le web.

## Étape 4 : page Sign Up

Chaque `TextField` a un `TextEditingController`, qui permet de lire le texte saisi. `trim()` retire les espaces au début et à la fin.

```dart
if (password != confirmPassword) {
  _message('Passwords do not match');
  return;
}
_signUp(() => widget.auth.signUp(email, password));
```

L'inscription appelle `createUserWithEmailAndPassword`. Le résultat, réussite ou erreur, s'affiche dans une `SnackBar`.

### Google

Le sujet utilise `google_sign_in` 6. Le projet utilise la version 7, dont l'API a changé :

```dart
await GoogleSignIn.instance.initialize();
final account = await GoogleSignIn.instance.authenticate();
```

Sur le web, Firebase ouvre lui-même la fenêtre Google avec `signInWithPopup`.

## Étape 5 : aller à la page d'accueil

```dart
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => Home(auth: widget.auth)),
);
```

| Méthode | Effet |
|---|---|
| `push()` | Ajoute la page au-dessus. Le bouton retour ramène à la précédente |
| `pushReplacement()` | Remplace la page actuelle. On ne peut pas y revenir |

Login et Sign Up s'ouvrent aussi avec `pushReplacement()`. Sinon, Login resterait sous la page d'accueil et le bouton retour y ramènerait.

## Ajouts par rapport au sujet

- La page Login connecte aussi un compte existant.
- Un bouton de déconnexion se trouve dans la barre de la page d'accueil.

## Lancer le projet et les tests

```bash
flutter pub get
flutter run
flutter test
```

Les tests vérifient les messages, l'inscription, Google, la connexion et la déconnexion, sans créer de vrai compte.
