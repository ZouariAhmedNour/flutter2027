// Dernière étape du TP : la même navigation avec Navigator.push().
// Lancer avec : flutter run -t lib/main_push.dart
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'chat_page.dart';
import 'home_page.dart';
import 'main.dart' show menuItems;
import 'profile_page.dart';
import 'search_page.dart';

void main() {
  runApp(const MyPushApp());
}

class MyPushApp extends StatelessWidget {
  const MyPushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tp3 - Navigator.push',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      home: const HomePush(),
    );
  }
}

class HomePush extends StatelessWidget {
  const HomePush({super.key});

  /// Empile une nouvelle page au-dessus de l'écran actuel.
  ///
  /// Les pages du TP n'ont pas de Scaffold : on leur en donne un ici, sinon
  /// elles s'affichent sur fond noir et sans bouton retour.
  void _ouvrir(BuildContext context, String titre, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(titre),
            centerTitle: true,
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          body: page,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: const HomePage(),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.blueAccent,
        items: menuItems,
        onTap: (index) {
          if (index == 0) {
            _ouvrir(context, 'Home', const HomePage());
          } else if (index == 1) {
            _ouvrir(context, 'Search', const SearchPage());
          } else if (index == 2) {
            _ouvrir(context, 'Chat', const ChatPage());
          } else {
            _ouvrir(context, 'Profile', const ProfilePage());
          }
        },
      ),
    );
  }
}
