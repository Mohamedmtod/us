import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/starry_tokens.dart';

/// Gesture button supporting both single tap and a `300ms-500ms` hold-to-send
/// ripple with escalating haptics, while guaranteeing a `>=48dp` touch target.
class HoldToSendRippleChip extends StatefulWidget {
  const HoldToSendRippleChip({
    super.key,
    required this.label,
    required this.onSend,
    required this.animate,
    this.icon,
    this.enabled = true,
    this.holdThreshold = const Duration(milliseconds: 380),
  });

  final String label;
  final VoidCallback onSend;
  final bool animate;
  final IconData? icon;
  final bool enabled;
  final Duration holdThreshold;

  @override
  State<HoldToSendRippleChip> createState() => _HoldToSendRippleChipState();
}

class _HoldToSendRippleChipState extends State<HoldToSendRippleChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rippleController;
  Timer? _escalationTimer;
  Timer? _triggerTimer;
  bool _holding = false;
  bool _sentFromHold = false;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: widget.holdThreshold,
    );
  }

  @override
  void dispose() {
    _cancelTimers();
    _rippleController.dispose();
    super.dispose();
  }

  void _cancelTimers() {
    _escalationTimer?.cancel();
    _triggerTimer?.cancel();
    _escalationTimer = null;
    _triggerTimer = null;
  }

  void _startHold() {
    if (!widget.enabled) return;
    _cancelTimers();
    _sentFromHold = false;
    setState(() => _holding = true);
    HapticFeedback.selectionClick();
    if (widget.animate) {
      _rippleController.forward(from: 0.0);
    }

    _escalationTimer = Timer(const Duration(milliseconds: 180), () {
      if (_holding) {
        HapticFeedback.mediumImpact();
      }
    });
    _triggerTimer = Timer(widget.holdThreshold, () {
      if (!_holding || !mounted) return;
      _sentFromHold = true;
      HapticFeedback.heavyImpact();
      _endHold();
      widget.onSend();
    });
  }

  void _endHold() {
    _cancelTimers();
    if (_rippleController.isAnimating || _rippleController.value != 0.0) {
      _rippleController.reset();
    }
    if (mounted && _holding) {
      setState(() => _holding = false);
    }
  }

  void _handleTap() {
    if (!widget.enabled || _sentFromHold) {
      _sentFromHold = false;
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.starry;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kMinTouchTarget),
      child: GestureDetector(
        onTapDown: (_) => _startHold(),
        onTapUp: (_) => _endHold(),
        onTapCancel: _endHold,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.enabled ? _handleTap : null,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedBuilder(
              animation: _rippleController,
              builder: (context, child) {
                final progress = widget.animate ? _rippleController.value : 0.0;
                return Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: tokens.glassSurface,
                    border: Border.all(
                      color:
                          _holding ? tokens.accent : tokens.controlBorder,
                      width: _holding ? 2 : 1,
                    ),
                    gradient: progress > 0
                        ? LinearGradient(
                            colors: [
                              tokens.secondaryAccent
                                  .withValues(alpha: 0.35 * progress),
                              tokens.accent.withValues(alpha: 0.45 * progress),
                            ],
                          )
                        : null,
                  ),
                  child: child,
                );
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      ExcludeSemantics(
                        child: Icon(
                          widget.icon,
                          size: 18,
                          color: widget.enabled
                              ? tokens.accentOnSurface
                              : scheme.onSurface.withValues(alpha: 0.45),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                    ],
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: widget.enabled
                                ? scheme.onSurface
                                : scheme.onSurface.withValues(alpha: 0.45),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
