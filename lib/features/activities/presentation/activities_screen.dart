import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/activity_providers.dart';
import '../domain/activity_category.dart';
import 'activity_form.dart';

class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Activités')),
      body: switch (activities) {
        AsyncData(:final value) when value.isEmpty => const EmptyState(
            icon: Icons.history,
            title: 'Historique vide',
            message: 'Ajoute ta première activité avec le bouton +.',
          ),
        AsyncData(:final value) => ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: value.length,
            itemBuilder: (context, index) => _ActivityTile(value[index]),
          ),
        AsyncError() => const EmptyState(
            icon: Icons.error_outline,
            title: 'Lecture impossible',
            message: "Redémarre l'application.",
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ajouter une activité',
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => const ActivityForm(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ActivityTile extends ConsumerWidget {
  const _ActivityTile(this.activity);

  final Activity activity;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette activité ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(databaseProvider).deleteActivity(activity.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = activity.note;
    final details = [
      activity.category.label,
      formatDate(activity.occurredOn),
      ?note,
    ].join(' · ');

    return ListTile(
      leading: CircleAvatar(
        child: Icon(
          activity.category == ActivityCategory.shorts
              ? Icons.bolt
              : Icons.play_arrow,
        ),
      ),
      title: Text(formatAriary(activity.amount)),
      subtitle: Text(details),
      trailing: IconButton(
        tooltip: 'Supprimer',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _confirmDelete(context, ref),
      ),
    );
  }
}
