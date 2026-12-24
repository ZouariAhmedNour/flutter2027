import 'package:material_ui/material_ui.dart';

import 'item_home.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        ItemHome(),
        ItemHome(),
        ItemHome(),
        ItemHome(),
      ],
    );
  }
}
