import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:material_ui/material_ui.dart';

import 'chat_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'search_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tp3',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      home: const Home(),
    );
  }
}

/// Écran principal : Stateful, car la page affichée change au clic.
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  /// Index de la page affichée.
  int _page = 0;

  final List<Widget> list = const [
    HomePage(),
    SearchPage(),
    ChatPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // Étape 6 : body: list[_page]
      // Étape 7 : IndexedStack garde les quatre pages et leur état en mémoire.
      body: IndexedStack(
        index: _page,
        children: list,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.blueAccent,
        items: menuItems,
        onTap: (index) {
          setState(() {
            _page = index;
          });
        },
      ),
    );
  }
}

/// Les quatre entrées du menu, dans le même ordre que les pages.
final List<CurvedNavigationBarItem> menuItems = [
  CurvedNavigationBarItem(child: const Icon(Icons.home), label: 'Home'),
  CurvedNavigationBarItem(child: const Icon(Icons.search), label: 'Search'),
  CurvedNavigationBarItem(child: const Icon(Icons.message), label: 'Chat'),
  CurvedNavigationBarItem(
    child: const Icon(Icons.perm_identity),
    label: 'Profile',
  ),
];
