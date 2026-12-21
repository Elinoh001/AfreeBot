import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/task_source.dart';

enum EngineStatus { idle, running, paused, stopped, error }

class EngineState {
  const EngineState({
    this.status = EngineStatus.idle,
    this.task,
    this.progress = 0,
    this.completed = 0,
    this.elapsed = 0,
    this.log = const [],
  });

  final EngineStatus status;
  final EngineTask? task;
  final int progress;
  final int completed;
  final int elapsed;
  final List<String> log;

  bool get isActive =>
      status == EngineStatus.running || status == EngineStatus.paused;
}

final taskSourceProvider = Provider<TaskSource>(
  (ref) => const SimulationSource(),
);

final engineProvider = NotifierProvider<EngineController, EngineState>(
  EngineController.new,
);

class EngineController extends Notifier<EngineState> {
  Timer? _timer;

  @override
  EngineState build() {
    ref.onDispose(() => _timer?.cancel());
    return const EngineState();
  }

  void start() {
    if (state.status == EngineStatus.running) return;
    if (state.status == EngineStatus.paused) {
      _update(EngineStatus.running, message: 'Reprise');
    } else {
      state = const EngineState();
      final task = _nextTask(1);
      if (task == null) return;
      _update(EngineStatus.running, task: task, message: 'Session démarrée');
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void pause() {
    if (state.status != EngineStatus.running) return;
    _timer?.cancel();
    _update(EngineStatus.paused, message: 'Pause');
  }

  void stop() {
    if (!state.isActive) return;
    _timer?.cancel();
    _update(
      EngineStatus.stopped,
      message: 'Session arrêtée : ${state.completed} tâche(s) terminée(s)',
    );
  }

  /// Avance d'une seconde.
  void tick() {
    if (state.status != EngineStatus.running) return;
    final task = state.task!;
    final elapsed = state.elapsed + 1;
    final progress = state.progress + 1;

    if (progress < task.seconds) {
      _update(EngineStatus.running, progress: progress, elapsed: elapsed);
      return;
    }

    final completed = state.completed + 1;
    _update(
      EngineStatus.running,
      progress: 0,
      completed: completed,
      elapsed: elapsed,
      message: '${task.label} terminée',
    );
    final next = _nextTask(completed + 1);
    if (next != null) _update(EngineStatus.running, task: next);
  }

  EngineTask? _nextTask(int number) {
    try {
      return ref.read(taskSourceProvider).next(number);
    } catch (error) {
      _timer?.cancel();
      _update(EngineStatus.error, message: 'Erreur : $error');
      return null;
    }
  }

  void _update(
    EngineStatus status, {
    EngineTask? task,
    int? progress,
    int? completed,
    int? elapsed,
    String? message,
  }) {
    final time = DateTime.now().toIso8601String().substring(11, 19);
    state = EngineState(
      status: status,
      task: task ?? state.task,
      progress: progress ?? state.progress,
      completed: completed ?? state.completed,
      elapsed: elapsed ?? state.elapsed,
      log: message == null
          ? state.log
          : ['$time  $message', ...state.log.take(49)],
    );
  }
}
