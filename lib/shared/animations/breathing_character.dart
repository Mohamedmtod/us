import 'package:flutter/material.dart';

/// Wraps a character widget in a [RepaintBoundary] and applies gentle idle
/// breathing (`1.00 -> 1.02` over 3s) plus a soft vertical float.
///
/// Automatically stops and resets when [animate] is `false`.
class BreathingCharacter extends StatefulWidget {
  const BreathingCharacter({
    super.key,
    required this.child,
    required this.animate,
    this.duration = const Duration(milliseconds: 3000),
    this.floatOffset = 3.0,
  });

  final Widget child;
  final bool animate;
  final Duration duration;
  final double floatOffset;

  @override
  State<BreathingCharacter> createState() => _BreathingCharacterState();
}

class _BreathingCharacterState extends State<BreathingCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _translateY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scale = Tween<double>(begin: 1.0, end: 1.02).animate(curved);
    _translateY = Tween<double>(begin: 0.0, end: -widget.floatOffset)
        .animate(curved);
    _syncPlayback();
  }

  @override
  void didUpdateWidget(covariant BreathingCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.animate != widget.animate) {
      _syncPlayback();
    }
  }

  void _syncPlayback() {
    if (widget.animate) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      if (_controller.value != 0.0) {
        _controller.value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: const ValueKey('breathing_repaint_boundary'),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final dy = widget.animate ? _translateY.value : 0.0;
          final sc = widget.animate ? _scale.value : 1.0;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: sc, child: child),
          );
        },
        child: widget.child,
      ),
    );
  }
}
