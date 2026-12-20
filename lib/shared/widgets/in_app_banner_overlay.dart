import 'package:between_us/core/theme/app_icons.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';

/// Pure deduplication helper ensuring initial Realtime snapshot or reconnect
/// does not flood the user with duplicate In-App banners.
class InAppBannerDeduplicator {
  String? _seededLatestId;
  bool _seeded = false;

  /// First snapshot seeds baseline without triggering a banner; later IDs trigger once.
  bool shouldShowEvent(String? latestIncomingId) {
    if (!_seeded) {
      _seeded = true;
      _seededLatestId = latestIncomingId;
      return false;
    }
    if (latestIncomingId == null || latestIncomingId == _seededLatestId) {
      return false;
    }
    _seededLatestId = latestIncomingId;
    return true;
  }
}

/// Gentle floating Starry Twilight banner respecting Emotional UX.
class InAppBannerOverlay extends StatefulWidget {
  const InAppBannerOverlay({
    super.key,
    required this.message,
    required this.icon,
    required this.onDismiss,
    this.duration = const Duration(milliseconds: 3500),
  });

  final String message;
  final IconData icon;
  final VoidCallback onDismiss;
  final Duration duration;

  @override
  State<InAppBannerOverlay> createState() => _InAppBannerOverlayState();
}

class _InAppBannerOverlayState extends State<InAppBannerOverlay> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;

    return Positioned(
      top: MediaQuery.paddingOf(context).top + AppSpacing.s8,
      left: AppSpacing.s16,
      right: AppSpacing.s16,
      child: SafeArea(
        top: false,
        child: Semantics(
          liveRegion: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onDismiss,
              borderRadius: BorderRadius.circular(AppRadius.control),
              child: Container(
                constraints:
                    const BoxConstraints(minHeight: kMinTouchTarget),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  color: tokens.glassSurfaceStrong,
                  border: Border.all(color: tokens.glassBorder),
                  boxShadow: [
                    BoxShadow(color: tokens.glow, blurRadius: 12),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(widget.icon, color: tokens.accentOnSurface),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(AppIcons.close, size: 18),
                      onPressed: widget.onDismiss,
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
