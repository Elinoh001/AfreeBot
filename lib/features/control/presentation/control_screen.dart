import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/engine_controller.dart';

class ControlScreen extends ConsumerWidget {
  const ControlScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(engineProvider);
    final controller = ref.read(engineProvider.notifier);
    final source = ref.watch(taskSourceProvider);
    final theme = Theme.of(context);
    final task = engine.task;

    final label = switch (engine.status) {
      EngineStatus.idle => 'Prêt',
      EngineStatus.running => 'En cours',
      EngineStatus.paused => 'En pause',
      EngineStatus.stopped => 'Arrêté',
      EngineStatus.error => 'Erreur',
    };
    String two(int value) => value.toString().padLeft(2, '0');
    final duration = '${two(engine.elapsed ~/ 3600)}:'
        '${two(engine.elapsed ~/ 60 % 60)}:${two(engine.elapsed % 60)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Espace de contrôle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: theme.textTheme.headlineMedium),
                  Text('Source : ${source.name} (aucun gain réel)'),
                  const SizedBox(height: 16),
                  Text(engine.isActive && task != null
                      ? task.label
                      : 'Aucune tâche en cours'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: engine.isActive && task != null
                        ? engine.progress / task.seconds
                        : 0,
                  ),
                  const SizedBox(height: 16),
                  Text('Tâches traitées : ${engine.completed}'),
                  Text('Durée active : $duration'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: engine.status == EngineStatus.running
                ? null
                : controller.start,
            icon: const Icon(Icons.play_arrow),
            label: Text(
              engine.status == EngineStatus.paused ? 'REPRENDRE' : 'ACTIVER',
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: engine.status == EngineStatus.running
                ? controller.pause
                : null,
            icon: const Icon(Icons.pause),
            label: const Text('PAUSE'),
          ),
          OutlinedButton.icon(
            onPressed: engine.isActive ? controller.stop : null,
            icon: const Icon(Icons.stop),
            label: const Text('ARRÊTER'),
          ),
          const SizedBox(height: 16),
          Text('Journal', style: theme.textTheme.titleMedium),
          if (engine.log.isEmpty) const Text('Aucun événement'),
          for (final line in engine.log) Text(line),
        ],
      ),
    );
  }
}
