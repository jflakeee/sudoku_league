/// Confetti Overlay
///
/// Full-screen confetti celebration effect using the `confetti` package.
/// Triggered on game completion via [ConfettiOverlay.trigger].

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

/// A full-screen overlay that fires a confetti burst from the top center.
///
/// Usage:
/// ```dart
/// // In your widget tree:
/// ConfettiOverlay(trigger: isComplete)
///
/// // Place inside a Stack so it sits above other content.
/// ```
class ConfettiOverlay extends StatefulWidget {
  /// When this transitions from false to true, confetti fires.
  final bool trigger;

  /// Duration of the confetti emission burst.
  final Duration duration;

  const ConfettiOverlay({
    super.key,
    required this.trigger,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  late final ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(duration: widget.duration);

    if (widget.trigger) {
      // Fire immediately if already triggered on mount
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.play();
      });
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _controller.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: _controller,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: false,
        numberOfParticles: 30,
        maxBlastForce: 30,
        minBlastForce: 10,
        emissionFrequency: 0.06,
        gravity: 0.2,
        colors: const [
          Color(0xFFFFD700), // gold
          Color(0xFFFF6B6B), // coral
          Color(0xFF4ECDC4), // teal
          Color(0xFFAB83F6), // purple
          Color(0xFFFF9F43), // orange
          Color(0xFF2ED573), // green
          Color(0xFF70A1FF), // blue
        ],
      ),
    );
  }
}
