/// Timer Notifier
///
/// Manages game elapsed time with start/pause/resume/reset support.
/// Uses a periodic Dart Timer to increment elapsed seconds while the
/// game is running. Mirrors the web app's game/timer.js behavior.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

// ---------------------------------------------------------------------------
// Timer State
// ---------------------------------------------------------------------------

/// Immutable snapshot of the timer state.
class TimerState {
  /// Total elapsed seconds.
  final int elapsedSeconds;

  /// Whether the timer is currently running.
  final bool isRunning;

  /// Whether countdown mode is active.
  final bool isCountdown;

  /// Countdown duration in seconds (0 if not countdown).
  final int durationSeconds;

  const TimerState({
    this.elapsedSeconds = 0,
    this.isRunning = false,
    this.isCountdown = false,
    this.durationSeconds = 0,
  });

  /// Remaining seconds in countdown mode.
  int get remainingSeconds {
    if (!isCountdown || durationSeconds == 0) return 0;
    return (durationSeconds - elapsedSeconds).clamp(0, durationSeconds);
  }

  /// Whether the countdown has reached zero.
  bool get isTimeUp => isCountdown && remainingSeconds <= 0;

  /// Formatted time string "MM:SS".
  String get formatted {
    final total = isCountdown ? remainingSeconds : elapsedSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  TimerState copyWith({
    int? elapsedSeconds,
    bool? isRunning,
    bool? isCountdown,
    int? durationSeconds,
  }) {
    return TimerState(
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isRunning: isRunning ?? this.isRunning,
      isCountdown: isCountdown ?? this.isCountdown,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  @override
  String toString() =>
      'TimerState(elapsed=$elapsedSeconds, running=$isRunning, '
      'countdown=$isCountdown)';
}

// ---------------------------------------------------------------------------
// Timer Notifier
// ---------------------------------------------------------------------------

/// StateNotifier that drives the game timer.
///
/// Increments [TimerState.elapsedSeconds] every second while running.
/// Supports both count-up (classic) and countdown (time-attack) modes.
class TimerNotifier extends StateNotifier<TimerState> {
  Timer? _timer;

  /// Optional callback invoked when countdown reaches zero.
  void Function()? onTimeUp;

  TimerNotifier() : super(const TimerState());

  // -------------------------------------------------------------------------
  // Lifecycle
  // -------------------------------------------------------------------------

  /// Start or resume the timer.
  void start() {
    if (state.isRunning) return;
    state = state.copyWith(isRunning: true);
    _startPeriodicTimer();
  }

  /// Pause the timer (freeze elapsed value).
  void pause() {
    if (!state.isRunning) return;
    _cancelTimer();
    state = state.copyWith(isRunning: false);
  }

  /// Reset the timer to zero and stop it.
  void reset() {
    _cancelTimer();
    state = const TimerState();
    onTimeUp = null;
  }

  /// Set the elapsed seconds (e.g., when restoring a saved game).
  /// Does NOT start the timer automatically.
  void setElapsed(int seconds) {
    state = state.copyWith(elapsedSeconds: seconds);
  }

  /// Configure countdown mode.
  void setCountdown({required int durationSeconds}) {
    state = state.copyWith(
      isCountdown: true,
      durationSeconds: durationSeconds,
    );
  }

  // -------------------------------------------------------------------------
  // Internal
  // -------------------------------------------------------------------------

  void _startPeriodicTimer() {
    _cancelTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.isRunning) return;

      final newElapsed = state.elapsedSeconds + 1;
      state = state.copyWith(elapsedSeconds: newElapsed);

      // Check countdown expiry
      if (state.isCountdown && state.isTimeUp) {
        pause();
        onTimeUp?.call();
      }
    });
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

/// Provider for the game timer.
///
/// Usage:
/// ```dart
/// // Read formatted time
/// final timeStr = ref.watch(timerProvider).formatted;
///
/// // Control the timer
/// ref.read(timerProvider.notifier).start();
/// ref.read(timerProvider.notifier).pause();
/// ```
final timerProvider =
    StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  return TimerNotifier();
});
