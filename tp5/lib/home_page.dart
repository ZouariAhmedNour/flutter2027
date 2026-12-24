import 'package:material_ui/material_ui.dart';

import 'item_home.dart';
import 'offer_page.dart';

/// Page d'accueil : les offres en haut, la liste des maisons en dessous.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const OfferPage(),
        // Expanded donne à la liste une hauteur : l'espace restant.
        Expanded(
          child: ListView(
            children: const [
              ItemHome(),
              ItemHome(),
              ItemHome(),
            ],
          ),
        ),
      ],
    );
  }
}
