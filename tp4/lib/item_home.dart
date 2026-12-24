import 'package:material_ui/material_ui.dart';

/// Carte d'une annonce : titre, image, description et boutons.
class ItemHome extends StatelessWidget {
  const ItemHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Column(
        // La carte prend juste la hauteur de son contenu.
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(
            title: Text('500 dt par mois'),
            subtitle: Text('s+1, 50m'),
            trailing: Icon(Icons.favorite_outline),
          ),
          // Hauteur fixe : l'image reste lisible aussi sur un écran large.
          SizedBox(
            height: 250,
            width: double.infinity,
            child: Image.asset('assets/home1.jpeg', fit: BoxFit.cover),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: const Text(
              'Situé à Paris, à moins de 700 mètres de la gare du Nord et à '
              "moins de 1 km de la gare de l'Est",
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OverflowBar(
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  onPressed: () {},
                  child: const Text('Vérifier la disponibilité'),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Contactez Nous'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
