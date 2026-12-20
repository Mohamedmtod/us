import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/starry_tokens.dart';

/// Adds an interactive squish (`Curves.elasticOut`, 400ms), haptic tap, and a
/// soft floating lavender heart when the character frame is tapped.
class SquishBounceWrapper extends StatefulWidget {
  const SquishBounceWrapper({
    super.key,
    required this.child,
    required this.animate,
    this.onTap,
  });

  final Widget child;
  final bool animate;
  final VoidCallback? onTap;

  @override
  State<SquishBounceWrapper> createState() => _SquishBounceWrapperState();
}

class _SquishBounceWrapperState extends State<SquishBounceWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _squish;
  late final Animation<double> _heartRise;
  late final Animation<double> _heartOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _squish = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.90)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.90, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 72,
      ),
    ]).animate(_controller);
    _heartRise = Tween<double>(begin: 0, end: -26).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _heartOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 75),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    if (widget.animate) {
      _controller.forward(from: 0.0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final scale = widget.animate ? _squish.value : 1.0;
              return Transform.scale(scale: scale, child: child);
            },
            child: widget.child,
          ),
          if (widget.animate)
            Positioned(
              top: 0,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  if (_controller.isDismissed) {
                    return const SizedBox.shrink();
                  }
                  return Opacity(
                    opacity: _heartOpacity.value,
                    child: Transform.translate(
                      offset: Offset(0, _heartRise.value),
                      child: Icon(
                        AppIcons.heartFill,
                        color: context.starry.accent,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
