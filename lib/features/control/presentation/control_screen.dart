import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Espace de contrôle")),
      body: const EmptyState(
        icon: Icons.tune,
        title: "Aucune fonction connectée",
        message: "L'état de l'application et de la licence s'affichera ici.",
      ),
    );
  }
}
