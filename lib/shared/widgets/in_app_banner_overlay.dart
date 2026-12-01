import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';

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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      left: 16,
      right: 16,
      child: SafeArea(
        top: false,
        child: Semantics(
          liveRegion: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onDismiss,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: isDark
                      ? AppColors.deepTwilightPurple.withValues(alpha: 0.96)
                      : AppColors.lightCard,
                  border: Border.all(
                    color: AppColors.primaryLavender.withValues(alpha: 0.7),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryLavender.withValues(alpha: 0.25),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(widget.icon, color: AppColors.primaryLavender),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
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
