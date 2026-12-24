import 'package:material_ui/material_ui.dart';

/// Page de test du widget Expanded : l'orange prend 3 fois l'espace du vert.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          // flex vaut 1 par défaut.
          child: Container(
            color: Colors.green,
            child: const Center(child: Text('Flex 1')),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            color: Colors.orange,
            child: const Center(child: Text('Flex 3')),
          ),
        ),
      ],
    );
  }
}
