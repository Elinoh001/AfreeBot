import 'package:afreebot/features/control/application/engine_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cycle activer, pause, reprise, arrêt', () {
    final container = ProviderContainer.test();
    final engine = container.read(engineProvider.notifier);
    EngineState state() => container.read(engineProvider);

    engine.start();
    for (var i = 0; i < 4; i++) {
      engine.tick();
    }
    expect(state().completed, 1);

    engine.pause();
    engine.tick();
    expect(state().elapsed, 4);

    engine.start();
    engine.tick();
    expect(state().elapsed, 5);

    engine.stop();
    expect(state().status, EngineStatus.stopped);
  });
}
