import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SessionStatus { idle, starting, running, paused, stopping, stopped, error }

class SessionState {
  const SessionState({
    this.status = SessionStatus.idle,
    this.elapsed = Duration.zero,
    this.error,
  });

  factory SessionState.fromMap(Map<Object?, Object?> map) => SessionState(
        status: SessionStatus.values.byName((map['status'] as String).toLowerCase()),
        elapsed: Duration(milliseconds: map['elapsed'] as int),
        error: map['error'] as String?,
      );

  final SessionStatus status;
  final Duration elapsed;
  final String? error;
}

const sessionChannel = MethodChannel('afreebot/session');
const _events = EventChannel('afreebot/session/events');

final sessionProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    Timer? timer;
    final subscription = _events.receiveBroadcastStream().listen(
      (event) {
        timer?.cancel();
        final received = SessionState.fromMap(event as Map<Object?, Object?>);
        state = received;
        if (received.status != SessionStatus.running) return;
        final watch = Stopwatch()..start();
        timer = Timer.periodic(const Duration(seconds: 1), (_) {
          state = SessionState(
            status: received.status,
            elapsed: received.elapsed + watch.elapsed,
          );
        });
      },
      onError: (Object error) => state = SessionState(
        status: SessionStatus.error,
        error: '$error',
      ),
    );
    ref.onDispose(() {
      timer?.cancel();
      subscription.cancel();
    });
    return const SessionState();
  }

  Future<void> send(String command) => sessionChannel.invokeMethod(command);
}
