import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tableau de bord")),
      body: const EmptyState(
        icon: Icons.dashboard,
        title: "Aucune activité pour le moment",
        message: "Tes gains et objectifs apparaîtront ici.",
      ),
    );
  }
}
