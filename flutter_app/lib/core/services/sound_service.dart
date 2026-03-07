/// Sound Service
///
/// Manages game sound effect playback using the just_audio package.
/// Ported from `src/js/utils/sound.js`.
///
/// The web app synthesises sounds via Web Audio API oscillators.
/// In Flutter, we use pre-generated audio asset files instead,
/// loaded from `assets/sounds/`.
///
/// Sound types: tap, place, error, complete, undo, hint, button.

import 'package:just_audio/just_audio.dart';

/// Available sound effect types.
enum SoundType {
  /// Short click when selecting a cell.
  tap,

  /// Confirmation tone when placing a correct digit.
  place,

  /// Low buzz for incorrect placement.
  error,

  /// Celebration fanfare on puzzle completion.
  complete,

  /// Reverse swoosh for undo action.
  undo,

  /// Notification ding when a hint is given.
  hint,

  /// Short UI click for button presses.
  button,
}

/// Manages game sound effects.
///
/// Sounds are played from asset files via the `just_audio` package.
/// The service supports enable/disable toggling and volume control.
class SoundService {
  /// Whether sound is enabled.
  bool _enabled;

  /// Volume level (0.0 to 1.0).
  double _volume;

  /// Whether the service has been initialised.
  bool _initialised = false;

  /// Audio players keyed by sound type.
  final Map<SoundType, AudioPlayer> _players = {};

  /// Asset paths for each sound type.
  static const Map<SoundType, String> _assetPaths = {
    SoundType.tap: 'assets/sounds/tap.mp3',
    SoundType.place: 'assets/sounds/place.mp3',
    SoundType.error: 'assets/sounds/error.mp3',
    SoundType.complete: 'assets/sounds/complete.mp3',
    SoundType.undo: 'assets/sounds/undo.mp3',
    SoundType.hint: 'assets/sounds/hint.mp3',
    SoundType.button: 'assets/sounds/button.mp3',
  };

  SoundService({
    bool enabled = true,
    double volume = 0.5,
  })  : _enabled = enabled,
        _volume = volume.clamp(0.0, 1.0);

  // -------------------------------------------------------------------------
  // Lifecycle
  // -------------------------------------------------------------------------

  /// Initialise audio players for all sound types.
  ///
  /// Call this once during app startup. Safe to call multiple times.
  Future<void> init() async {
    if (_initialised) return;

    for (final type in SoundType.values) {
      final player = AudioPlayer();
      final path = _assetPaths[type];
      if (path != null) {
        try {
          await player.setAsset(path);
          await player.setVolume(_volume);
        } catch (_) {
          // Asset may not exist yet during development
        }
      }
      _players[type] = player;
    }

    _initialised = true;
  }

  /// Dispose all audio players. Call when the service is no longer needed.
  Future<void> dispose() async {
    for (final player in _players.values) {
      await player.dispose();
    }
    _players.clear();
    _initialised = false;
  }

  // -------------------------------------------------------------------------
  // Playback
  // -------------------------------------------------------------------------

  /// Play a sound effect by type.
  ///
  /// Does nothing if sound is disabled or the player is not initialised.
  Future<void> play(SoundType type) async {
    if (!_enabled) return;

    // Lazy init if needed
    if (!_initialised) {
      await init();
    }

    final player = _players[type];
    if (player == null) return;

    try {
      // Reset to start before playing
      await player.seek(Duration.zero);
      await player.play();
    } catch (_) {
      // Silently ignore playback errors
    }
  }

  // -------------------------------------------------------------------------
  // Settings
  // -------------------------------------------------------------------------

  /// Enable or disable all sounds.
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Whether sounds are currently enabled.
  bool get isEnabled => _enabled;

  /// Set the volume level (0.0 to 1.0).
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    for (final player in _players.values) {
      try {
        await player.setVolume(_volume);
      } catch (_) {
        // Ignore
      }
    }
  }

  /// Current volume level.
  double get volume => _volume;

  /// Whether the service has been initialised.
  bool get isInitialised => _initialised;
}
