import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/session_controller.dart';

final _selectedProvider = FutureProvider<String?>(
  (ref) => sessionChannel.invokeMethod<String>('selected'),
);

class ControlScreen extends ConsumerWidget {
  const ControlScreen({super.key});

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final apps = await sessionChannel.invokeListMethod<Map<Object?, Object?>>('apps');
    if (!context.mounted || apps == null) return;
    final app = await showModalBottomSheet<Map<Object?, Object?>>(
      context: context,
      builder: (context) => ListView(
        children: [
          for (final app in apps)
            ListTile(
              title: Text(app['label'] as String),
              subtitle: Text(app['package'] as String),
              onTap: () => Navigator.of(context).pop(app),
            ),
        ],
      ),
    );
    if (app == null) return;
    await sessionChannel.invokeMethod('select', app);
    ref.invalidate(_selectedProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final controller = ref.read(sessionProvider.notifier);
    final status = session.status;
    final paused = status == SessionStatus.paused;
    final running = status == SessionStatus.running;
    final busy = status == SessionStatus.starting || status == SessionStatus.stopping;

    final label = switch (status) {
      SessionStatus.idle => 'Prêt',
      SessionStatus.starting => 'Démarrage',
      SessionStatus.running => 'En cours',
      SessionStatus.paused => 'En pause',
      SessionStatus.stopping => 'Arrêt en cours',
      SessionStatus.stopped => 'Arrêté',
      SessionStatus.error => 'Erreur',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Espace de contrôle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Application Afree'),
            subtitle: Text(ref.watch(_selectedProvider).value ?? 'Non choisie'),
            trailing: TextButton(
              onPressed: running || paused ? null : () => _choose(context, ref),
              child: const Text('Choisir'),
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.headlineMedium),
          Text('Durée : ${session.elapsed.toString().split('.').first}'),
          if (session.error != null)
            Text(
              session.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: running || busy
                ? null
                : () => controller.send(paused ? 'resume' : 'start'),
            child: Text(paused ? 'REPRENDRE' : 'ACTIVER'),
          ),
          FilledButton.tonal(
            onPressed: running ? () => controller.send('pause') : null,
            child: const Text('PAUSE'),
          ),
          OutlinedButton(
            onPressed: running || paused ? () => controller.send('stop') : null,
            child: const Text('ARRÊTER'),
          ),
        ],
      ),
    );
  }
}
