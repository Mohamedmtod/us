import 'package:flutter/material.dart';

import 'colors.dart';

/// Spacing scale (logical px). Screens use only these values.
class AppSpacing {
  AppSpacing._();

  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
}

/// Corner radii. Cards, inputs and buttons all use [control].
class AppRadius {
  AppRadius._();

  static const double control = 16;
  static const double pill = 999;
}

/// Minimum touch target (Material / WCAG 2.5.8 guidance).
const double kMinTouchTarget = 48;

/// Semantic Starry Twilight tokens. Every value is derived from the locked
/// palette in `CONTRACTS.md` section 12 (via [AppColors]); screens read these
/// through `context.starry` and never reference palette colors directly.
@immutable
class StarryTokens extends ThemeExtension<StarryTokens> {
  const StarryTokens({
    required this.backdropTop,
    required this.backdropBottom,
    required this.glassSurface,
    required this.glassSurfaceStrong,
    required this.glassBorder,
    required this.controlBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.accentOnSurface,
    required this.errorSurface,
    required this.errorText,
    required this.errorBorder,
    required this.available,
    required this.replyLater,
    required this.doNotDisturb,
    required this.pillSurface,
    required this.scrim,
    required this.star,
    required this.glow,
    required this.morningTint,
    required this.afternoonTint,
    required this.sunsetTop,
    required this.sunsetBottom,
  });

  /// Page gradient endpoints (night phase / default backdrop).
  final Color backdropTop;
  final Color backdropBottom;

  /// Translucent card/sheet fill and the stronger fill used by banners/overlays.
  final Color glassSurface;
  final Color glassSurfaceStrong;

  /// Decorative 1px translucent border (cards, dividers).
  final Color glassBorder;

  /// Border of interactive controls (inputs, outlined buttons, chips).
  /// Contrast with the surface it sits on is >= 3:1.
  final Color controlBorder;

  final Color textPrimary;
  final Color textSecondary;

  /// Brand accent fill (primary buttons, progress), the text color to put on
  /// it, and an accent that is readable as text/icon on glass surfaces.
  final Color accent;
  final Color onAccent;
  final Color accentOnSurface;

  final Color errorSurface;
  final Color errorText;
  final Color errorBorder;

  /// Availability status dot/outline colors (never the only status signal:
  /// every badge also carries its text label).
  final Color available;
  final Color replyLater;
  final Color doNotDisturb;
  final Color pillSurface;

  /// Dimming layer behind full-screen overlays, night stars, soft glow.
  final Color scrim;
  final Color star;
  final Color glow;

  /// Day/night ambience tints derived from the palette.
  final Color morningTint;
  final Color afternoonTint;
  final Color sunsetTop;
  final Color sunsetBottom;

  /// Locked palette accents (`CONTRACTS.md` section 12) that are identical in
  /// both modes: character halos and the Sync Magic gradient endpoints.
  Color get haloBoy => AppColors.royalBlue;
  Color get haloGirl => AppColors.primaryLavender;
  Color get secondaryAccent => AppColors.calmTeal;
  Color get syncStart => AppColors.calmTeal;
  Color get syncEnd => AppColors.primaryLavender;

  Color availabilityColor(String id) {
    switch (id) {
      case 'available':
        return available;
      case 'reply_later':
        return replyLater;
      default:
        return doNotDisturb;
    }
  }

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  static final StarryTokens dark = StarryTokens(
    backdropTop: AppColors.midnightNavy,
    backdropBottom: AppColors.deepPineTeal,
    glassSurface: AppColors.deepPineTeal.withValues(alpha: 0.88),
    glassSurfaceStrong: AppColors.deepTwilightPurple.withValues(alpha: 0.96),
    glassBorder: AppColors.primaryLavender.withValues(alpha: 0.30),
    controlBorder: AppColors.lightLavenderText.withValues(alpha: 0.65),
    textPrimary: AppColors.darkText,
    textSecondary: AppColors.darkMutedText,
    accent: AppColors.primaryLavender,
    onAccent: AppColors.lightText,
    accentOnSurface: AppColors.lightLavenderText,
    errorSurface: AppColors.darkErrorBg,
    errorText: AppColors.darkErrorText,
    errorBorder: AppColors.darkErrorText.withValues(alpha: 0.40),
    available: _mix(AppColors.calmTeal, AppColors.darkText, 0.35),
    replyLater: const Color(0xFFFFD54F),
    doNotDisturb: const Color(0xFFF08FA1),
    pillSurface: AppColors.midnightNavy.withValues(alpha: 0.72),
    scrim: AppColors.midnightNavy.withValues(alpha: 0.56),
    star: AppColors.darkText,
    glow: AppColors.primaryLavender.withValues(alpha: 0.25),
    morningTint: _mix(AppColors.midnightNavy, AppColors.calmTeal, 0.20),
    afternoonTint: _mix(AppColors.midnightNavy, AppColors.royalBlue, 0.25),
    sunsetTop: AppColors.deepTwilightPurple,
    sunsetBottom: AppColors.midnightNavy,
  );

  static final StarryTokens light = StarryTokens(
    backdropTop: AppColors.lightBackground,
    backdropBottom:
        _mix(AppColors.lightBackground, AppColors.primaryLavender, 0.25),
    glassSurface: AppColors.lightCard.withValues(alpha: 0.92),
    glassSurfaceStrong: AppColors.lightCard,
    glassBorder: AppColors.lightBorder,
    controlBorder: AppColors.deepTwilightPurple.withValues(alpha: 0.60),
    textPrimary: AppColors.lightText,
    textSecondary: AppColors.lightMutedText,
    accent: AppColors.primaryLavender,
    onAccent: AppColors.lightText,
    accentOnSurface: AppColors.deepTwilightPurple,
    errorSurface: _mix(AppColors.lightCard, const Color(0xFFA83250), 0.08),
    errorText: const Color(0xFFA83250),
    errorBorder: const Color(0xFFA83250).withValues(alpha: 0.45),
    available: AppColors.calmTeal,
    replyLater: const Color(0xFF9A5B00),
    doNotDisturb: const Color(0xFFA83250),
    pillSurface: AppColors.lightBackground,
    scrim: AppColors.midnightNavy.withValues(alpha: 0.56),
    star: AppColors.deepTwilightPurple,
    glow: AppColors.primaryLavender.withValues(alpha: 0.20),
    morningTint:
        _mix(AppColors.lightBackground, AppColors.primaryLavender, 0.15),
    afternoonTint: _mix(AppColors.lightBackground, AppColors.royalBlue, 0.12),
    sunsetTop: _mix(AppColors.lightBackground, AppColors.primaryLavender, 0.35),
    sunsetBottom:
        _mix(AppColors.lightBackground, AppColors.primaryLavender, 0.20),
  );

  @override
  StarryTokens copyWith({
    Color? backdropTop,
    Color? backdropBottom,
    Color? glassSurface,
    Color? glassSurfaceStrong,
    Color? glassBorder,
    Color? controlBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? onAccent,
    Color? accentOnSurface,
    Color? errorSurface,
    Color? errorText,
    Color? errorBorder,
    Color? available,
    Color? replyLater,
    Color? doNotDisturb,
    Color? pillSurface,
    Color? scrim,
    Color? star,
    Color? glow,
    Color? morningTint,
    Color? afternoonTint,
    Color? sunsetTop,
    Color? sunsetBottom,
  }) {
    return StarryTokens(
      backdropTop: backdropTop ?? this.backdropTop,
      backdropBottom: backdropBottom ?? this.backdropBottom,
      glassSurface: glassSurface ?? this.glassSurface,
      glassSurfaceStrong: glassSurfaceStrong ?? this.glassSurfaceStrong,
      glassBorder: glassBorder ?? this.glassBorder,
      controlBorder: controlBorder ?? this.controlBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentOnSurface: accentOnSurface ?? this.accentOnSurface,
      errorSurface: errorSurface ?? this.errorSurface,
      errorText: errorText ?? this.errorText,
      errorBorder: errorBorder ?? this.errorBorder,
      available: available ?? this.available,
      replyLater: replyLater ?? this.replyLater,
      doNotDisturb: doNotDisturb ?? this.doNotDisturb,
      pillSurface: pillSurface ?? this.pillSurface,
      scrim: scrim ?? this.scrim,
      star: star ?? this.star,
      glow: glow ?? this.glow,
      morningTint: morningTint ?? this.morningTint,
      afternoonTint: afternoonTint ?? this.afternoonTint,
      sunsetTop: sunsetTop ?? this.sunsetTop,
      sunsetBottom: sunsetBottom ?? this.sunsetBottom,
    );
  }

  @override
  StarryTokens lerp(ThemeExtension<StarryTokens>? other, double t) {
    if (other is! StarryTokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return StarryTokens(
      backdropTop: l(backdropTop, other.backdropTop),
      backdropBottom: l(backdropBottom, other.backdropBottom),
      glassSurface: l(glassSurface, other.glassSurface),
      glassSurfaceStrong: l(glassSurfaceStrong, other.glassSurfaceStrong),
      glassBorder: l(glassBorder, other.glassBorder),
      controlBorder: l(controlBorder, other.controlBorder),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentOnSurface: l(accentOnSurface, other.accentOnSurface),
      errorSurface: l(errorSurface, other.errorSurface),
      errorText: l(errorText, other.errorText),
      errorBorder: l(errorBorder, other.errorBorder),
      available: l(available, other.available),
      replyLater: l(replyLater, other.replyLater),
      doNotDisturb: l(doNotDisturb, other.doNotDisturb),
      pillSurface: l(pillSurface, other.pillSurface),
      scrim: l(scrim, other.scrim),
      star: l(star, other.star),
      glow: l(glow, other.glow),
      morningTint: l(morningTint, other.morningTint),
      afternoonTint: l(afternoonTint, other.afternoonTint),
      sunsetTop: l(sunsetTop, other.sunsetTop),
      sunsetBottom: l(sunsetBottom, other.sunsetBottom),
    );
  }
}

extension StarryContext on BuildContext {
  /// Tokens for the current theme brightness.
  StarryTokens get starry {
    final theme = Theme.of(this);
    return theme.extension<StarryTokens>() ??
        (theme.brightness == Brightness.dark
            ? StarryTokens.dark
            : StarryTokens.light);
  }
}
