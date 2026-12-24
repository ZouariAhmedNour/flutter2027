import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_ui/material_ui.dart';

/// Carrousel des offres affiché en haut de la page d'accueil.
class OfferPage extends StatelessWidget {
  const OfferPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        viewportFraction: 0.8,
        enableInfiniteScroll: true,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 3),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayCurve: Curves.fastOutSlowIn,
        enlargeCenterPage: true,
        enlargeFactor: 0.3,
      ),
      items: const [
        OfferCard(
          titre: '-20 % le premier mois',
          description: 'Pour toute location de 12 mois',
          icone: Icons.local_offer,
          couleur: Colors.purple,
        ),
        OfferCard(
          titre: 'Visite gratuite',
          description: 'Sur rendez-vous, 7 jours sur 7',
          icone: Icons.calendar_month,
          couleur: Colors.teal,
        ),
        OfferCard(
          titre: "Sans frais d'agence",
          description: 'Sur une sélection de logements',
          icone: Icons.key,
          couleur: Colors.deepOrange,
        ),
      ],
    );
  }
}

/// Une offre du carrousel.
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.titre,
    required this.description,
    required this.icone,
    required this.couleur,
  });

  final String titre;
  final String description;
  final IconData icone;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: couleur,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, color: Colors.white, size: 40),
          const SizedBox(height: 8),
          Text(
            titre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
