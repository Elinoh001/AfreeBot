import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../activities/data/activity_providers.dart';
import '../domain/earnings_summary.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: switch (activities) {
        AsyncData(:final value) when value.isEmpty => const EmptyState(
            icon: Icons.dashboard,
            title: 'Aucune activité pour le moment',
            message: "Ajoute une activité depuis l'onglet Historique.",
          ),
        AsyncData(:final value) =>
          _Totals(EarningsSummary.from(value, DateTime.now())),
        AsyncError() => const EmptyState(
            icon: Icons.error_outline,
            title: 'Lecture impossible',
            message: "Redémarre l'application.",
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.summary);

  final EarningsSummary summary;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall;
    Widget card(String label, int amount) => Card(
          child: ListTile(
            title: Text(label),
            subtitle: Text(formatAriary(amount), style: style),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        card("Aujourd'hui", summary.today),
        card('Cette semaine', summary.week),
        card('Ce mois', summary.month),
      ],
    );
  }
}
