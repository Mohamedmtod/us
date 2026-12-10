import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/interaction_types.dart';
import '../../core/theme/starry_tokens.dart';
import 'lottie_fx.dart';

enum MomentKind { request, accept, reject }

/// Programmatic "short anime moment" choreography between [boy] and [girl]
/// inside the Character Card. Respects `animate` (MotionPolicy) and stops
/// cleanly when `animate` flips to false (e.g., Reduce Motion or background).
class InteractionMomentStage extends StatefulWidget {
  const InteractionMomentStage({
    super.key,
    required this.type,
    required this.kind,
    required this.animate,
    required this.boy,
    required this.girl,
    this.variant,
    this.drawnSceneAsset,
    this.onCompleted,
  });

  final InteractionType type;
  final KissVariant? variant;
  final MomentKind kind;
  final bool animate;
  final Widget boy;
  final Widget girl;
  final String? drawnSceneAsset;
  final VoidCallback? onCompleted;

  @override
  State<InteractionMomentStage> createState() => _InteractionMomentStageState();
}

class _InteractionMomentStageState extends State<InteractionMomentStage>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Timer? _hapticTimer;
  Timer? _staticCompleteTimer;
  bool _contactHapticFired = false;
  bool _completedFired = false;

  Duration get _duration => widget.kind == MomentKind.reject
      ? const Duration(milliseconds: 1100)
      : const Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _startAnimation();
    } else {
      _scheduleStaticComplete();
    }
  }

  void _fireCompletedOnce() {
    if (_completedFired || !mounted) return;
    _completedFired = true;
    widget.onCompleted?.call();
  }

  void _scheduleStaticComplete() {
    _staticCompleteTimer?.cancel();
    if (_completedFired) return;
    _staticCompleteTimer = Timer(_duration, _fireCompletedOnce);
  }

  @override
  void didUpdateWidget(covariant InteractionMomentStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final planChanged = widget.kind != oldWidget.kind ||
        widget.type != oldWidget.type ||
        widget.variant != oldWidget.variant;
    if (planChanged) {
      _completedFired = false;
    }

    if (!widget.animate && oldWidget.animate) {
      _hapticTimer?.cancel();
      _controller?.stop();
      _controller?.value = 1.0;
      _scheduleStaticComplete();
    } else if (widget.animate && !oldWidget.animate) {
      _staticCompleteTimer?.cancel();
      _completedFired = false;
      _startAnimation();
    } else if (!widget.animate && planChanged) {
      _scheduleStaticComplete();
    } else if (widget.animate && planChanged) {
      _controller?.dispose();
      _controller = null;
      _startAnimation();
    }
  }

  void _startAnimation() {
    _contactHapticFired = false;
    _hapticTimer?.cancel();
    _staticCompleteTimer?.cancel();
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: _duration,
    );
    controller.duration = _duration;
    controller.addListener(_onTick);
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _fireCompletedOnce();
      }
    });

    _triggerInitialHaptic();
    controller.forward(from: 0.0);
  }

  void _triggerInitialHaptic() {
    if (!widget.animate) return;
    switch (widget.kind) {
      case MomentKind.request:
        unawaited(HapticFeedback.lightImpact());
        _hapticTimer = Timer(const Duration(milliseconds: 90), () {
          if (mounted && widget.animate) {
            unawaited(HapticFeedback.lightImpact());
          }
        });
      case MomentKind.reject:
        unawaited(HapticFeedback.selectionClick());
      case MomentKind.accept:
        break;
    }
  }

  void _onTick() {
    final t = _controller?.value ?? 0.0;
    if (widget.kind == MomentKind.accept &&
        !_contactHapticFired &&
        t >= 0.55) {
      _contactHapticFired = true;
      if (widget.animate) {
        unawaited(HapticFeedback.mediumImpact());
        _hapticTimer = Timer(const Duration(milliseconds: 60), () {
          if (mounted && widget.animate) {
            unawaited(HapticFeedback.selectionClick());
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _hapticTimer?.cancel();
    _staticCompleteTimer?.cancel();
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    if (!widget.animate) {
      // Static end-frame with gentle 160ms fade when Reduce Motion is active.
      return AnimatedOpacity(
        opacity: 1.0,
        duration: const Duration(milliseconds: 160),
        child: _buildPose(t: 1.0, tokens: tokens),
      );
    }

    final controller = _controller;
    if (controller == null) {
      return _buildPose(t: 1.0, tokens: tokens);
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => _buildPose(t: controller.value, tokens: tokens),
    );
  }

  Widget _buildPose({required double t, required StarryTokens tokens}) {
    final isReject = widget.kind == MomentKind.reject;

    double boyDx = 0;
    double girlDx = 0;
    double boyDy = 0;
    double girlDy = 0;
    double boyRot = 0;
    double girlRot = 0;
    double scale = 1.0;
    double glowAlpha = 0.28;
    double glowBlur = 24.0;
    double fxOpacity = 0.0;

    if (isReject) {
      if (t < 0.12) {
        final p = t / 0.12;
        scale = 1.0 - 0.01 * p;
      } else if (t < 0.55) {
        final p = Curves.easeOutCubic.transform((t - 0.12) / 0.43);
        boyDx = -10.0 * p;
        girlDx = 10.0 * p;
        fxOpacity = p * 0.65;
      } else if (t < 0.72) {
        final p = (t - 0.55) / 0.17;
        final shake = math.sin(p * math.pi * 4) * (2.0 * math.pi / 180.0);
        boyDx = -10.0;
        girlDx = 10.0;
        boyRot = shake;
        fxOpacity = 0.75;
      } else {
        final p = Curves.easeInOutCubic.transform((t - 0.72) / 0.28);
        boyDx = -10.0 * (1.0 - p);
        girlDx = 10.0 * (1.0 - p);
        fxOpacity = 0.75 * (1.0 - p);
      }
    } else {
      // Accept / Request choreography
      final isHug = widget.type == InteractionType.hug;
      final isHead = widget.variant == KissVariant.head;
      final maxDx = isHug ? 26.0 : 20.0;

      if (t < 0.12) {
        final p = t / 0.12;
        scale = 1.0 - 0.03 * p;
        boyRot = -1.5 * math.pi / 180.0 * p;
        girlRot = 1.5 * math.pi / 180.0 * p;
      } else if (t < 0.55) {
        final p = Curves.easeOutCubic.transform((t - 0.12) / 0.43);
        boyDx = maxDx * p;
        girlDx = -maxDx * p;
        boyDy = -2.0 * p;
        girlDy = -2.0 * p;
        boyRot = (7.0 * math.pi / 180.0) * p;
        girlRot = -(7.0 * math.pi / 180.0) * p;
        scale = 0.97 + 0.03 * p;
      } else if (t < 0.72) {
        final p = (t - 0.55) / 0.17;
        boyDx = maxDx;
        girlDx = -maxDx;
        if (isHug) {
          scale = 1.0 + 0.06 * p;
        } else if (isHead) {
          girlDy = 6.0 * p;
          girlRot = -(4.0 * math.pi / 180.0) * p;
        } else {
          // cheek kiss
          girlDy = -5.0 * p;
          girlRot = (9.0 * math.pi / 180.0) * p;
        }
        glowAlpha = 0.28 + 0.17 * p;
        glowBlur = 24.0 + 16.0 * p;
        fxOpacity = p;
      } else {
        final p = Curves.easeOutBack.transform((t - 0.72) / 0.28);
        boyDx = maxDx * (1.0 - p).clamp(0.0, 1.0);
        girlDx = -maxDx * (1.0 - p).clamp(0.0, 1.0);
        glowAlpha = 0.45 - 0.17 * p.clamp(0.0, 1.0);
        glowBlur = 40.0 - 16.0 * p.clamp(0.0, 1.0);
        fxOpacity = (1.0 - p).clamp(0.0, 1.0);
      }
    }

    final programmaticRow = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.translate(
          offset: Offset(boyDx, boyDy),
          child: Transform.rotate(angle: boyRot, child: widget.boy),
        ),
        Transform.translate(
          offset: Offset(girlDx, girlDy),
          child: Transform.rotate(angle: girlRot, child: widget.girl),
        ),
      ],
    );

    final showDrawn =
        widget.drawnSceneAsset != null && (!widget.animate || t >= 0.45);
    final stageContent = showDrawn
        ? Image.asset(
            widget.drawnSceneAsset!,
            width: 136,
            height: 136,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => programmaticRow,
          )
        : programmaticRow;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: tokens.glow.withValues(alpha: glowAlpha),
                blurRadius: glowBlur,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Transform.scale(
            scale: scale,
            child: stageContent,
          ),
        ),
        if (fxOpacity > 0.01)
          IgnorePointer(
            child: Opacity(
              opacity: fxOpacity.clamp(0.0, 1.0),
              child: LottieFx(
                assetPath: isReject
                    ? 'assets/lottie/cloud.json'
                    : 'assets/lottie/hearts.json',
                size: isReject ? 44 : 56,
                animate: widget.animate,
              ),
            ),
          ),
      ],
    );
  }
}
