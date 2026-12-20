import 'package:between_us/core/theme/app_icons.dart';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';
import '../../core/theme/theme.dart';

/// Sleek frosted-glass AppBar that blends seamlessly over [StarryBackdrop] when
/// paired with `Scaffold(extendBodyBehindAppBar: true)`.
class StarryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StarryAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.centerTitle = true,
    this.leading,
    this.actions,
    this.bottom,
  });

  final String? title;
  final Widget? titleWidget;
  final bool centerTitle;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  static const double toolbarHeight = 64;

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final resolvedTitle = titleWidget ??
        (title != null
            ? Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily:
                          isArabic ? AppTheme.cuteArabicFontFamily : null,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
              )
            : null);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.backdropTop.withValues(alpha: 0.56),
            border: Border(
              bottom: BorderSide(
                color: tokens.glassBorder.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: AppBar(
            toolbarHeight: toolbarHeight,
            titleSpacing: centerTitle ? null : AppSpacing.s16,
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            surfaceTintColor: Colors.transparent,
            centerTitle: centerTitle,
            title: resolvedTitle,
            leading: leading,
            actions: actions,
            bottom: bottom,
          ),
        ),
      ),
    );
  }
}

/// Branded lockup used as the HomeScreen title inside [StarryAppBar].
class StarryHomeBrandTitle extends StatelessWidget {
  const StarryHomeBrandTitle({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: tokens.accent.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: tokens.accent.withValues(alpha: 0.45),
            ),
          ),
          child: Icon(
            AppIcons.heartFill,
            size: 18,
            color: tokens.accentOnSurface,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              title,
              maxLines: 1,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: isArabic ? AppTheme.cuteArabicFontFamily : null,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Translucent pill grouping for top-bar action icons on HomeScreen.
class StarryGlassActionCluster extends StatelessWidget {
  const StarryGlassActionCluster({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;

    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.s16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          decoration: BoxDecoration(
            color: tokens.glassSurface.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: tokens.glassBorder),
          ),
          child: IconTheme.merge(
            data: const IconThemeData(size: 22),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
