# TP7 Flutter : ajouter Firebase à l'application

**Réalisé par :** Zouari Ahmed Nour, 5GLB, groupe 2
**Enseignante :** Rania Ben Hamida

## Objectif

Relier l'application de connexion du TP6 à un projet Firebase avec FlutterFire CLI. L'authentification est ajoutée au TP8.

## Étape 1 : créer le projet Firebase

Dans la [console Firebase](https://console.firebase.google.com) : **Créer un projet**, puis donner un nom.

## Étape 2 : configurer l'application

```powershell
npm install -g firebase-tools              # Firebase CLI
firebase login                             # connexion au compte Google
firebase projects:list                     # vérifier que le projet est visible
dart pub global activate flutterfire_cli   # FlutterFire CLI
flutterfire configure                      # à lancer dans le dossier tp7
```

> Le sujet installe Firebase CLI avec `curl ... | bash`, une commande prévue pour macOS et Linux. Sous Windows, on passe par `npm`.

Si `flutterfire` n'est pas reconnu, il faut ajouter ce dossier à la variable `Path`, puis rouvrir le terminal :

```
C:\Users\<utilisateur>\AppData\Local\Pub\Cache\bin
```

`flutterfire configure` demande le projet Firebase et les plateformes, enregistre les applications dans Firebase, puis crée les fichiers de configuration :

| Fichier | Rôle |
|---|---|
| `android/app/google-services.json` | Configuration Firebase pour Android |
| `lib/firebase_options.dart` | Configuration de chaque plateforme, utilisée par le code Dart |

## Résultat

Avant la commande, le projet Firebase ne contenait aucune application. Après, `flutterfire configure` en a enregistré quatre, pour cinq plateformes :

| Plateforme | Application Firebase |
|---|---|
| Android | `com.example.firebase_login` |
| iOS et macOS (même application) | `com.example.firebaseLogin` |
| Web | `firebase_login (web)` |
| Windows | `firebase_login (windows)` |

![Applications dans la console Firebase](captures/firebase_applications.png)

**Problème rencontré :** au premier essai, la création de l'application Windows a échoué avec l'erreur 429, car Firebase limite le nombre d'applications créées par minute. Relancer la commande une minute plus tard a suffi.

## Lancer le projet

```bash
flutter pub get
flutter run
```

Projet réalisé avec Flutter 3.50.3. Le code vient du TP6, avec l'import `material_ui` utilisé par cette version. La page Sign Up a aussi été corrigée : sa hauteur était fixe et débordait sur un petit écran.
