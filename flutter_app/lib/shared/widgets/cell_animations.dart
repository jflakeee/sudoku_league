/// Cell Animation Utilities
///
/// Provides reusable animation widgets for Sudoku cell interactions:
/// - [InputBounce]: Scale bounce on digit input (0.8 -> 1.0, 200ms)
/// - [CellWave]: Staggered scale-up on game completion
/// - [CellShake]: Horizontal shake on error input
/// - [ScorePopup]: Floating score text that slides up and fades out

import 'dart:math' as math;

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// InputBounce — Scale bounce on cell input
// ---------------------------------------------------------------------------

/// Wraps a child widget and plays a scale bounce animation (0.8 -> 1.0)
/// each time [trigger] changes to a new non-null value.
class InputBounce extends StatefulWidget {
  /// The child to animate.
  final Widget child;

  /// Changing this value triggers the bounce. Typically pass the cell value.
  final Object? trigger;

  const InputBounce({
    super.key,
    required this.child,
    this.trigger,
  });

  @override
  State<InputBounce> createState() => _InputBounceState();
}

class _InputBounceState extends State<InputBounce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    // Start at full scale (no animation on mount)
    _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant InputBounce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.trigger != null) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// CellWave — Staggered completion wave
// ---------------------------------------------------------------------------

/// Plays a staggered scale-up animation across grid cells on game completion.
///
/// Each cell receives a [delay] based on its position so the wave ripples
/// outward. The animation scales from 1.0 -> 1.12 -> 1.0 over 400ms.
class CellWave extends StatefulWidget {
  /// The child cell widget to animate.
  final Widget child;

  /// Whether the wave animation should play.
  final bool animate;

  /// Per-cell stagger delay (typically row * gridSize + col) * 20ms.
  final Duration delay;

  const CellWave({
    super.key,
    required this.child,
    required this.animate,
    this.delay = Duration.zero,
  });

  @override
  State<CellWave> createState() => _CellWaveState();
}

class _CellWaveState extends State<CellWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller);

    if (widget.animate) {
      _startDelayed();
    }
  }

  @override
  void didUpdateWidget(covariant CellWave oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_started) {
      _startDelayed();
    }
  }

  void _startDelayed() {
    _started = true;
    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// CellShake — Horizontal shake on error
// ---------------------------------------------------------------------------

/// Plays a horizontal shake animation when [shake] transitions to true.
///
/// Uses a custom [AnimatedWidget] that oscillates the child left-right
/// with decreasing amplitude over 400ms.
class CellShake extends StatefulWidget {
  /// The child to animate.
  final Widget child;

  /// Set to true to trigger one shake cycle.
  final bool shake;

  const CellShake({
    super.key,
    required this.child,
    this.shake = false,
  });

  @override
  State<CellShake> createState() => _CellShakeState();
}

class _CellShakeState extends State<CellShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    if (widget.shake) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant CellShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shake && !oldWidget.shake) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShakeTransition(
      animation: _controller,
      child: widget.child,
    );
  }
}

/// Custom [AnimatedWidget] that applies a sinusoidal horizontal translation
/// with exponentially decaying amplitude.
class _ShakeTransition extends AnimatedWidget {
  final Widget child;

  const _ShakeTransition({
    required Animation<double> animation,
    required this.child,
  }) : super(listenable: animation);

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    // 3 oscillations, amplitude decays from 6px to 0
    final t = _animation.value;
    final offset = math.sin(t * math.pi * 6) * (1 - t) * 6.0;

    return Transform.translate(
      offset: Offset(offset, 0),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// ScorePopup — Floating score text
// ---------------------------------------------------------------------------

/// Shows a floating score label that slides upward and fades out.
///
/// Displays when [score] is non-null and > 0. Automatically hides after
/// the animation completes (~600ms).
class ScorePopup extends StatefulWidget {
  /// Score value to display. null or 0 means hidden.
  final int? score;

  /// Text style override.
  final TextStyle? style;

  const ScorePopup({
    super.key,
    this.score,
    this.style,
  });

  @override
  State<ScorePopup> createState() => _ScorePopupState();
}

class _ScorePopupState extends State<ScorePopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  int? _displayedScore;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
      ),
    );
    _slide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1.5),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(covariant ScorePopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.score != null && widget.score! > 0 && widget.score != oldWidget.score) {
      _displayedScore = widget.score;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_displayedScore == null || _displayedScore == 0) {
      return const SizedBox.shrink();
    }

    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: Text(
          '+$_displayedScore',
          style: widget.style ??
              const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.amber,
              ),
        ),
      ),
    );
  }
}
