class EngineTask {
  const EngineTask(this.label, this.seconds);

  final String label;
  final int seconds;
}

abstract interface class TaskSource {
  String get name;
  EngineTask next(int number);
}

class SimulationSource implements TaskSource {
  const SimulationSource();

  @override
  String get name => 'Simulation';

  @override
  EngineTask next(int number) =>
      EngineTask('Tâche simulée n° $number', 3 + number % 3);
}
