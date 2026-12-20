import 'package:between_us/core/theme/app_icons.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/interaction_types.dart';
import '../../core/theme/starry_tokens.dart';
import '../../features/characters/data/outfit_recolor_service.dart';
import '../../features/characters/presentation/character_renderer.dart';
import '../utils/app_haptics.dart';
import 'celebration_burst.dart';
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
    this.drawnSceneImageProvider,
    this.boyOutfit = const OutfitColorSet(),
    this.girlOutfit = const OutfitColorSet(),
    this.playOnceId,
    this.skipLabel = 'تخطي',
    this.onCompleted,
  });

  final InteractionType type;
  final KissVariant? variant;
  final MomentKind kind;
  final bool animate;
  final Widget boy;
  final Widget girl;
  final String? drawnSceneAsset;
  final ImageProvider? drawnSceneImageProvider;
  final OutfitColorSet boyOutfit;
  final OutfitColorSet girlOutfit;
  final String? playOnceId;
  final String skipLabel;
  final VoidCallback? onCompleted;

  @override
  State<InteractionMomentStage> createState() => _InteractionMomentStageState();
}

class _InteractionMomentStageState extends State<InteractionMomentStage>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  VoidCallback? _cancelHaptic;
  Timer? _staticCompleteTimer;
  Timer? _recolorFallbackTimer;
  bool _contactHapticFired = false;
  bool _completedFired = false;
  bool _drawnRecolorReady = false;
  int _prewarmEpoch = 0;

  Duration get _duration {
    switch (widget.kind) {
      case MomentKind.accept:
        return const Duration(milliseconds: 11200);
      case MomentKind.reject:
        return const Duration(milliseconds: 3200);
      case MomentKind.request:
        return const Duration(milliseconds: 2400);
    }
  }

  @override
  void initState() {
    super.initState();
    _prewarmDrawnScene(fromInit: true);
    if (widget.animate) {
      _startAnimation();
    } else {
      _scheduleStaticComplete();
    }
  }

  void _prewarmDrawnScene({bool fromInit = false}) {
    _recolorFallbackTimer?.cancel();
    _recolorFallbackTimer = null;
    final asset = widget.drawnSceneAsset;
    final outfitsAreDefault =
        widget.boyOutfit.isDefault && widget.girlOutfit.isDefault;
    if (widget.drawnSceneImageProvider != null ||
        asset == null ||
        outfitsAreDefault) {
      _drawnRecolorReady = true;
      return;
    }

    final cached = OutfitRecolorService.getCached(
      sceneAssetPath: asset,
      boyOutfit: widget.boyOutfit,
      girlOutfit: widget.girlOutfit,
    );
    if (cached != null) {
      _drawnRecolorReady = true;
      return;
    }

    _drawnRecolorReady = false;
    final epoch = ++_prewarmEpoch;
    _recolorFallbackTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted || epoch != _prewarmEpoch || _drawnRecolorReady) return;
      setState(() => _drawnRecolorReady = true);
    });
    OutfitRecolorService.loadRecolored(
      sceneAssetPath: asset,
      boyOutfit: widget.boyOutfit,
      girlOutfit: widget.girlOutfit,
    ).then((_) {
      if (!mounted || epoch != _prewarmEpoch) return;
      _recolorFallbackTimer?.cancel();
      _recolorFallbackTimer = null;
      if (!_drawnRecolorReady) {
        setState(() => _drawnRecolorReady = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = widget.drawnSceneImageProvider;
    final asset = widget.drawnSceneAsset;
    if (provider != null) {
      unawaited(precacheImage(provider, context));
    } else if (asset != null) {
      unawaited(precacheImage(AssetImage(asset), context));
    }
  }

  void _fireCompletedOnce() {
    if (_completedFired || !mounted) return;
    _completedFired = true;
    widget.onCompleted?.call();
  }

  void _skip() {
    AppHaptics.softImpact();
    _cancelHaptic?.call();
    _cancelHaptic = null;
    _staticCompleteTimer?.cancel();
    _controller?.stop();
    _fireCompletedOnce();
  }

  void _scheduleStaticComplete() {
    _staticCompleteTimer?.cancel();
    if (_completedFired) return;
    _staticCompleteTimer =
        Timer(const Duration(milliseconds: 3500), _fireCompletedOnce);
  }

  @override
  void didUpdateWidget(covariant InteractionMomentStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.drawnSceneAsset != oldWidget.drawnSceneAsset ||
        widget.drawnSceneImageProvider != oldWidget.drawnSceneImageProvider ||
        widget.boyOutfit != oldWidget.boyOutfit ||
        widget.girlOutfit != oldWidget.girlOutfit) {
      _prewarmDrawnScene();
    }
    final planChanged = widget.kind != oldWidget.kind ||
        widget.type != oldWidget.type ||
        widget.variant != oldWidget.variant;
    if (planChanged) {
      _completedFired = false;
    }

    if (!widget.animate && oldWidget.animate) {
      _cancelHaptic?.call();
      _cancelHaptic = null;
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
      _controller?.stop();
      _startAnimation();
    }
  }

  void _startAnimation() {
    _contactHapticFired = false;
    _cancelHaptic?.call();
    _cancelHaptic = null;
    _staticCompleteTimer?.cancel();
    final isNew = _controller == null;
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: _duration,
    );
    controller.duration = _duration;
    if (isNew) {
      controller.addListener(_onTick);
      controller.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _fireCompletedOnce();
        }
      });
    }

    _triggerInitialHaptic();
    controller.forward(from: 0.0);
  }

  void _triggerInitialHaptic() {
    if (!widget.animate) return;
    _cancelHaptic?.call();
    switch (widget.kind) {
      case MomentKind.request:
        _cancelHaptic = AppHaptics.confirm();
      case MomentKind.reject:
        _cancelHaptic = AppHaptics.gentleDecline();
      case MomentKind.accept:
        _cancelHaptic = AppHaptics.heartbeat();
    }
  }

  void _onTick() {
    final t = _controller?.value ?? 0.0;
    if (widget.kind == MomentKind.accept &&
        !_contactHapticFired &&
        t >= 0.08) {
      _contactHapticFired = true;
      if (widget.animate) {
        _cancelHaptic?.call();
        if (widget.type == InteractionType.kiss) {
          _cancelHaptic = AppHaptics.kissFlutter();
        } else if (widget.type == InteractionType.hug) {
          _cancelHaptic = AppHaptics.hugEmbrace();
        } else {
          _cancelHaptic = AppHaptics.confirm();
        }
      }
    }
  }

  @override
  void dispose() {
    _cancelHaptic?.call();
    _staticCompleteTimer?.cancel();
    _recolorFallbackTimer?.cancel();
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
      final isAccept = widget.kind == MomentKind.accept;
      final maxDx = isHug ? 26.0 : 20.0;

      if (isAccept) {
        if (t < 0.08) {
          final p = Curves.easeOutCubic.transform(t / 0.08);
          boyDx = maxDx * p;
          girlDx = -maxDx * p;
          boyRot = (7.0 * math.pi / 180.0) * p;
          girlRot = -(7.0 * math.pi / 180.0) * p;
          scale = 0.96 + 0.04 * p;
          glowAlpha = 0.28 + 0.14 * p;
          fxOpacity = p * 0.7;
        } else if (t < 0.90) {
          // Extended 9.2s intimate embrace hold with slow gentle breath & shimmer.
          final holdP = (t - 0.08) / 0.82;
          final breath = 0.5 - 0.5 * math.cos(holdP * math.pi * 6);
          boyDx = maxDx;
          girlDx = -maxDx;
          scale = 1.0 + 0.045 * breath;
          if (!isHug) {
            if (isHead) {
              girlDy = 4.0 + 2.0 * breath;
              girlRot = -(3.5 * math.pi / 180.0);
            } else {
              girlDy = -4.0 - 1.5 * breath;
              girlRot = 7.5 * math.pi / 180.0;
            }
          }
          glowAlpha = 0.30 + 0.15 * breath;
          glowBlur = 26.0 + 16.0 * breath;
          fxOpacity = 0.65 + 0.35 * breath;
        } else {
          final p = Curves.easeInOutCubic.transform((t - 0.90) / 0.10);
          boyDx = maxDx * (1.0 - p);
          girlDx = -maxDx * (1.0 - p);
          glowAlpha = 0.36 - 0.10 * p;
          glowBlur = 32.0 - 10.0 * p;
          fxOpacity = 0.65 * (1.0 - p);
        }
      } else {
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

    final drawnProvider = widget.drawnSceneImageProvider;
    final hasDrawn = drawnProvider != null || widget.drawnSceneAsset != null;
    final drawnThreshold = widget.kind == MomentKind.accept ? 0.07 : 0.45;
    final showDrawn = hasDrawn &&
        (_drawnRecolorReady || drawnProvider != null) &&
        (!widget.animate || t >= drawnThreshold);
    final stageContent = showDrawn
        ? (drawnProvider != null
            ? Image(
                image: drawnProvider,
                width: 188,
                height: 188,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => programmaticRow,
              )
            : RecoloredSceneImage(
                assetPath: widget.drawnSceneAsset!,
                fallbackAsset: widget.drawnSceneAsset!,
                width: 188,
                height: 188,
                boyOutfit: widget.boyOutfit,
                girlOutfit: widget.girlOutfit,
                holdBlankWhileRecoloring: true,
                errorFallback: programmaticRow,
              ))
        : programmaticRow;

    final double ringProgress;
    if (!isReject && widget.kind == MomentKind.accept && t >= 0.08 && t <= 0.90) {
      // Three slow concentric aura waves across the 9.2s intimate embrace hold.
      final holdP = (t - 0.08) / 0.82;
      ringProgress = (holdP * 3.0) % 1.0;
    } else if (!isReject && t >= 0.50) {
      ringProgress = ((t - 0.50) / 0.45).clamp(0.0, 1.0);
    } else {
      ringProgress = 0.0;
    }
    final glowRadiusAlpha =
        isReject ? 0.16 : glowAlpha.clamp(0.0, 0.45);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          child: Stack(
            alignment: Alignment.center,
            children: [
            IgnorePointer(
              child: Container(
                width: 240,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      tokens.glow.withValues(alpha: glowRadiusAlpha),
                      tokens.accent.withValues(alpha: glowRadiusAlpha * 0.45),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
            if (ringProgress > 0.01 && ringProgress < 0.99 && widget.animate)
              IgnorePointer(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: CustomPaint(
                    painter: _ConcentricRingPainter(
                      progress: ringProgress,
                      ringColor: tokens.accent,
                      glowColor: tokens.glow,
                    ),
                  ),
                ),
              ),
            if (widget.kind == MomentKind.accept && widget.animate)
              CelebrationBurst(
                animate: widget.animate,
                playOnceId: widget.playOnceId,
                size: 220,
              ),
            if (widget.kind == MomentKind.accept && widget.animate)
              IgnorePointer(
                child: SizedBox(
                  width: 220,
                  height: 200,
                  child: CustomPaint(
                    painter: _FloatingHeartsPainter(
                      progress: t,
                      primaryColor: tokens.accent,
                      glowColor: tokens.glow,
                    ),
                  ),
                ),
              ),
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
                child: Transform.translate(
                  offset: Offset(0, isReject ? -72 : -40),
                  child: Opacity(
                    opacity: fxOpacity.clamp(0.0, 1.0),
                    child: LottieFx(
                      assetPath: isReject
                          ? 'assets/lottie/cloud.json'
                          : 'assets/lottie/hearts.json',
                      size: isReject ? 56 : 80,
                      animate: widget.animate,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: OutlinedButton.icon(
            key: const ValueKey('moment_skip_button'),
            onPressed: _skip,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              foregroundColor: tokens.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            icon: const ExcludeSemantics(
              child: Icon(AppIcons.skipNext, size: 18),
            ),
            label: Text(widget.skipLabel),
          ),
        ),
      ],
    );
  }
}

class _ConcentricRingPainter extends CustomPainter {
  const _ConcentricRingPainter({
    required this.progress,
    required this.ringColor,
    required this.glowColor,
  });

  final double progress;
  final Color ringColor;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final eased = Curves.easeOutCubic.transform(progress);
    final alpha = (1.0 - progress).clamp(0.0, 1.0) * 0.55;
    if (alpha <= 0.01) return;

    final maxR = size.shortestSide * 0.48;
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 * (1.0 - progress * 0.5)
      ..color = ringColor.withValues(alpha: alpha);
    canvas.drawCircle(center, 36.0 + (maxR - 36.0) * eased, outerPaint);

    final innerEased = Curves.easeOut.transform((progress * 0.85).clamp(0.0, 1.0));
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = glowColor.withValues(alpha: alpha * 0.7);
    canvas.drawCircle(center, 24.0 + (maxR * 0.72 - 24.0) * innerEased, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _FloatingHeartsPainter extends CustomPainter {
  const _FloatingHeartsPainter({
    required this.progress,
    required this.primaryColor,
    required this.glowColor,
  });

  final double progress;
  final Color primaryColor;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.08 || progress > 0.95) return;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 6; i++) {
      final cycle = ((progress * 2.5) + i * 0.17) % 1.0;
      final fade = math.sin(cycle * math.pi).clamp(0.0, 1.0);
      final xFrac = 0.18 + (i % 3) * 0.32 + 0.05 * math.sin(cycle * math.pi * 2 + i);
      final y = size.height * (0.85 - cycle * 0.72);
      final x = size.width * xFrac;
      paint.color = (i.isEven ? primaryColor : glowColor).withValues(alpha: fade * 0.55);
      final r = 3.5 + (i % 2) * 1.5;
      // Draw a cute little twin-lobe heart or sparkle dot cleanly
      canvas.drawCircle(Offset(x - r * 0.45, y - r * 0.2), r * 0.55, paint);
      canvas.drawCircle(Offset(x + r * 0.45, y - r * 0.2), r * 0.55, paint);
      final path = Path()
        ..moveTo(x - r, y)
        ..lineTo(x, y + r * 1.1)
        ..lineTo(x + r, y)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingHeartsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
