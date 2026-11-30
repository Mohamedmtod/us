import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/colors.dart';

/// Gesture button supporting both single tap and a `300ms-500ms` hold-to-send
/// ripple with escalating haptics, while guaranteeing a `>=48dp` touch target.
class HoldToSendRippleChip extends StatefulWidget {
  const HoldToSendRippleChip({
    super.key,
    required this.label,
    required this.onSend,
    required this.animate,
    this.enabled = true,
    this.holdThreshold = const Duration(milliseconds: 380),
  });

  final String label;
  final VoidCallback onSend;
  final bool animate;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: GestureDetector(
        onTapDown: (_) => _startHold(),
        onTapUp: (_) => _endHold(),
        onTapCancel: _endHold,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.enabled ? _handleTap : null,
            borderRadius: BorderRadius.circular(24),
            child: AnimatedBuilder(
              animation: _rippleController,
              builder: (context, child) {
                final progress = widget.animate ? _rippleController.value : 0.0;
                return Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: isDark
                        ? AppColors.midnightNavy.withValues(alpha: 0.72)
                        : scheme.surface,
                    border: Border.all(
                      color: _holding
                          ? AppColors.primaryLavender
                          : scheme.outline.withValues(alpha: 0.35),
                      width: _holding ? 1.6 : 1.0,
                    ),
                    gradient: progress > 0
                        ? LinearGradient(
                            colors: [
                              AppColors.calmTeal.withValues(alpha: 0.35 * progress),
                              AppColors.primaryLavender
                                  .withValues(alpha: 0.45 * progress),
                            ],
                          )
                        : null,
                  ),
                  child: child,
                );
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Text(
                  widget.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: widget.enabled
                            ? scheme.onSurface
                            : scheme.onSurface.withValues(alpha: 0.45),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
