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
    required this.sheetSurface,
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
    required this.canCall,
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
  final Color sheetSurface;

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
  final Color canCall;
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
      case 'can_call':
        return canCall;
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
    glassSurfaceStrong: AppColors.darkGlassStrong.withValues(alpha: 0.96),
    sheetSurface: AppColors.darkSheetNavy,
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
    canCall: AppColors.canCallDark,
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
    sheetSurface: AppColors.lightCard,
    glassBorder: AppColors.lightBorder,
    controlBorder: AppColors.deepTwilightPurple.withValues(alpha: 0.60),
    textPrimary: AppColors.lightText,
    textSecondary: AppColors.lightMutedText,
    accent: AppColors.deepTwilightPurple,
    onAccent: AppColors.lightCard,
    accentOnSurface: AppColors.deepTwilightPurple,
    errorSurface: _mix(AppColors.lightCard, const Color(0xFFA83250), 0.08),
    errorText: const Color(0xFFA83250),
    errorBorder: const Color(0xFFA83250).withValues(alpha: 0.45),
    available: AppColors.calmTeal,
    canCall: AppColors.canCallLight,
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

  static final StarryTokens modernTwilight = StarryTokens(
    backdropTop: AppColors.twilightObsidianTop,
    backdropBottom: AppColors.twilightIndigoBottom,
    glassSurface: AppColors.twilightGlassSurface.withValues(alpha: 0.84),
    glassSurfaceStrong: AppColors.twilightSheetSurface.withValues(alpha: 0.96),
    sheetSurface: AppColors.twilightSheetSurface,
    glassBorder: AppColors.primaryLavender.withValues(alpha: 0.24),
    controlBorder: AppColors.twilightAccentText.withValues(alpha: 0.60),
    textPrimary: AppColors.darkText,
    textSecondary: AppColors.darkMutedText,
    accent: AppColors.twilightAccent,
    onAccent: AppColors.lightText,
    accentOnSurface: AppColors.twilightAccentText,
    errorSurface: AppColors.darkErrorBg,
    errorText: AppColors.darkErrorText,
    errorBorder: AppColors.darkErrorText.withValues(alpha: 0.40),
    available: _mix(AppColors.calmTeal, AppColors.darkText, 0.35),
    canCall: AppColors.canCallDark,
    replyLater: const Color(0xFFFFD54F),
    doNotDisturb: const Color(0xFFF08FA1),
    pillSurface: AppColors.twilightObsidianTop.withValues(alpha: 0.78),
    scrim: AppColors.twilightObsidianTop.withValues(alpha: 0.62),
    star: AppColors.darkText,
    glow: AppColors.twilightAccent.withValues(alpha: 0.22),
    morningTint: _mix(AppColors.twilightObsidianTop, AppColors.royalBlue, 0.22),
    afternoonTint:
        _mix(AppColors.twilightObsidianTop, AppColors.deepTwilightPurple, 0.26),
    sunsetTop: AppColors.twilightSheetSurface,
    sunsetBottom: AppColors.twilightObsidianTop,
  );

  static final StarryTokens velvetRose = StarryTokens(
    backdropTop: AppColors.velvetPlumTop,
    backdropBottom: AppColors.velvetWineBottom,
    glassSurface: AppColors.velvetGlassSurface.withValues(alpha: 0.86),
    glassSurfaceStrong: AppColors.velvetGlassStrong.withValues(alpha: 0.96),
    sheetSurface: AppColors.velvetSheetSurface,
    glassBorder: AppColors.velvetAccent.withValues(alpha: 0.28),
    controlBorder: AppColors.velvetAccentText.withValues(alpha: 0.65),
    textPrimary: AppColors.velvetText,
    textSecondary: AppColors.velvetMutedText,
    accent: AppColors.velvetAccent,
    onAccent: AppColors.velvetPlumTop,
    accentOnSurface: AppColors.velvetAccentText,
    errorSurface: AppColors.velvetErrorBg,
    errorText: AppColors.velvetErrorText,
    errorBorder: AppColors.velvetErrorText.withValues(alpha: 0.42),
    available: const Color(0xFF7FD1C8),
    canCall: const Color(0xFF5CE0B2),
    replyLater: const Color(0xFFFFD54F),
    doNotDisturb: AppColors.velvetDnd,
    pillSurface: AppColors.velvetPlumTop.withValues(alpha: 0.72),
    scrim: AppColors.velvetPlumTop.withValues(alpha: 0.60),
    star: AppColors.velvetText,
    glow: AppColors.velvetAccent.withValues(alpha: 0.24),
    morningTint: _mix(AppColors.velvetPlumTop, AppColors.velvetWineBottom, 0.45),
    afternoonTint: _mix(AppColors.velvetPlumTop, AppColors.deepTwilightPurple, 0.28),
    sunsetTop: _mix(AppColors.velvetWineBottom, const Color(0xFF5B2542), 0.35),
    sunsetBottom: AppColors.velvetPlumTop,
  );

  static final StarryTokens warmIvory = StarryTokens(
    backdropTop: AppColors.ivoryTop,
    backdropBottom: AppColors.ivoryBottom,
    glassSurface: AppColors.ivoryCard.withValues(alpha: 0.94),
    glassSurfaceStrong: AppColors.ivoryCard,
    sheetSurface: AppColors.ivoryCard,
    glassBorder: AppColors.ivoryBorder,
    controlBorder: AppColors.ivoryAccent.withValues(alpha: 0.75),
    textPrimary: AppColors.ivoryText,
    textSecondary: AppColors.ivoryMutedText,
    accent: AppColors.ivoryAccent,
    onAccent: AppColors.ivoryCard,
    accentOnSurface: AppColors.ivoryAccentText,
    errorSurface: _mix(AppColors.ivoryCard, AppColors.ivoryDnd, 0.08),
    errorText: const Color(0xFF9E2B1E),
    errorBorder: AppColors.ivoryDnd.withValues(alpha: 0.45),
    available: AppColors.calmTeal,
    canCall: AppColors.canCallLight,
    replyLater: const Color(0xFF9A5B00),
    doNotDisturb: AppColors.ivoryDnd,
    pillSurface: AppColors.ivoryTop,
    scrim: AppColors.ivoryText.withValues(alpha: 0.48),
    star: AppColors.ivoryAccent,
    glow: AppColors.ivoryAccent.withValues(alpha: 0.14),
    morningTint: _mix(AppColors.ivoryTop, const Color(0xFFFFF8EE), 0.40),
    afternoonTint: _mix(AppColors.ivoryTop, AppColors.ivoryBottom, 0.35),
    sunsetTop: _mix(AppColors.ivoryBottom, const Color(0xFFE8C8BE), 0.35),
    sunsetBottom: AppColors.ivoryTop,
  );

  static final StarryTokens sageMorning = StarryTokens(
    backdropTop: AppColors.sageTop,
    backdropBottom: AppColors.sageBottom,
    glassSurface: AppColors.sageCard.withValues(alpha: 0.94),
    glassSurfaceStrong: AppColors.sageCard,
    sheetSurface: AppColors.sageCard,
    glassBorder: AppColors.sageBorder,
    controlBorder: AppColors.sageAccent.withValues(alpha: 0.70),
    textPrimary: AppColors.sageText,
    textSecondary: AppColors.sageMutedText,
    accent: AppColors.sageAccent,
    onAccent: AppColors.sageCard,
    accentOnSurface: AppColors.sageAccentText,
    errorSurface: _mix(AppColors.sageCard, AppColors.sageDnd, 0.08),
    errorText: const Color(0xFF8F2233),
    errorBorder: AppColors.sageDnd.withValues(alpha: 0.45),
    available: AppColors.sageAvailable,
    canCall: AppColors.sageCanCall,
    replyLater: const Color(0xFF8F5400),
    doNotDisturb: AppColors.sageDnd,
    pillSurface: AppColors.sageTop,
    scrim: AppColors.sageText.withValues(alpha: 0.48),
    star: AppColors.sageAccent,
    glow: AppColors.sageAccent.withValues(alpha: 0.14),
    morningTint: _mix(AppColors.sageTop, AppColors.sageCard, 0.30),
    afternoonTint: _mix(AppColors.sageTop, AppColors.sageBottom, 0.40),
    sunsetTop: _mix(AppColors.sageBottom, const Color(0xFFC5D5BD), 0.40),
    sunsetBottom: AppColors.sageTop,
  );

  @override
  StarryTokens copyWith({
    Color? backdropTop,
    Color? backdropBottom,
    Color? glassSurface,
    Color? glassSurfaceStrong,
    Color? sheetSurface,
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
    Color? canCall,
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
      sheetSurface: sheetSurface ?? this.sheetSurface,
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
      canCall: canCall ?? this.canCall,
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
      sheetSurface: l(sheetSurface, other.sheetSurface),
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
      canCall: l(canCall, other.canCall),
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
