import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../providers/theme_mode_provider.dart';
import 'colors.dart';
import 'starry_tokens.dart';

/// Starry Twilight Material 3 themes (Dark default + Light parity), built from
/// one shared definition so both modes stay structurally identical.
class AppTheme {
  AppTheme._();

  /// Bundled Arabic font family (`assets/fonts/`, declared in pubspec.yaml).
  static const String arabicFontFamily = 'Tajawal';

  /// Playful rounded Arabic font for speech bubbles, titles, and widgets.
  static const String cuteArabicFontFamily = 'BalooBhaijaan2';

  /// Font to use for a locale: Tajawal for Arabic, system default otherwise.
  static String? fontFamilyFor(Locale locale) =>
      locale.languageCode == 'ar' ? arabicFontFamily : null;

  static ThemeData dark({String? fontFamily}) {
    final tokens = StarryTokens.dark;
    final scheme = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: AppColors.calmTeal,
      onSecondary: AppColors.darkText,
      tertiary: AppColors.royalBlue,
      surface: AppColors.deepPineTeal,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      onError: tokens.errorSurface,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.midnightNavy,
      appBarForeground: tokens.textPrimary,
      inputFill: AppColors.midnightNavy.withValues(alpha: 0.62),
      outlinedForeground: tokens.textPrimary,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.dark),
    );
  }

  static ThemeData modernTwilight({String? fontFamily}) {
    final tokens = StarryTokens.modernTwilight;
    final scheme = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: AppColors.calmTeal,
      onSecondary: AppColors.darkText,
      tertiary: AppColors.royalBlue,
      surface: AppColors.twilightGlassSurface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      onError: tokens.errorSurface,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.twilightObsidianTop,
      appBarForeground: tokens.textPrimary,
      inputFill: AppColors.twilightObsidianTop.withValues(alpha: 0.65),
      outlinedForeground: tokens.textPrimary,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.dark),
    );
  }

  /// Resolves the [StarryTokens] palette for any [AppThemePreset].
  static StarryTokens tokensForPreset(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.dark:
        return StarryTokens.dark;
      case AppThemePreset.modernTwilight:
        return StarryTokens.modernTwilight;
      case AppThemePreset.royalNavy:
        return StarryTokens.royalNavy;
      case AppThemePreset.oceanNight:
        return StarryTokens.oceanNight;
      case AppThemePreset.velvetRose:
        return StarryTokens.velvetRose;
      case AppThemePreset.mochaNight:
        return StarryTokens.mochaNight;
      case AppThemePreset.azureBreeze:
        return StarryTokens.azureBreeze;
      case AppThemePreset.light:
        return StarryTokens.light;
      case AppThemePreset.warmIvory:
        return StarryTokens.warmIvory;
      case AppThemePreset.sageMorning:
        return StarryTokens.sageMorning;
      case AppThemePreset.peachGlow:
        return StarryTokens.peachGlow;
    }
  }

  /// Builds the exact Material 3 [ThemeData] for any [AppThemePreset].
  static ThemeData forPreset(AppThemePreset preset, {String? fontFamily}) {
    switch (preset) {
      case AppThemePreset.dark:
        return dark(fontFamily: fontFamily);
      case AppThemePreset.modernTwilight:
        return modernTwilight(fontFamily: fontFamily);
      case AppThemePreset.royalNavy:
        return royalNavy(fontFamily: fontFamily);
      case AppThemePreset.oceanNight:
        return oceanNight(fontFamily: fontFamily);
      case AppThemePreset.velvetRose:
        return velvetRose(fontFamily: fontFamily);
      case AppThemePreset.mochaNight:
        return mochaNight(fontFamily: fontFamily);
      case AppThemePreset.azureBreeze:
        return azureBreeze(fontFamily: fontFamily);
      case AppThemePreset.light:
        return light(fontFamily: fontFamily);
      case AppThemePreset.warmIvory:
        return warmIvory(fontFamily: fontFamily);
      case AppThemePreset.sageMorning:
        return sageMorning(fontFamily: fontFamily);
      case AppThemePreset.peachGlow:
        return peachGlow(fontFamily: fontFamily);
    }
  }

  static ThemeData royalNavy({String? fontFamily}) {
    final tokens = StarryTokens.royalNavy;
    final scheme = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: tokens.available,
      onSecondary: AppColors.royalNavyTop,
      tertiary: AppColors.royalAccentText,
      surface: AppColors.royalGlassSurface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      onError: tokens.errorSurface,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.royalNavyTop,
      appBarForeground: tokens.textPrimary,
      inputFill: AppColors.royalNavyTop.withValues(alpha: 0.62),
      outlinedForeground: tokens.textPrimary,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.dark),
    );
  }

  static ThemeData oceanNight({String? fontFamily}) {
    final tokens = StarryTokens.oceanNight;
    final scheme = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: tokens.available,
      onSecondary: AppColors.oceanTop,
      tertiary: AppColors.oceanAccentText,
      surface: AppColors.oceanGlassSurface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      onError: tokens.errorSurface,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.oceanTop,
      appBarForeground: tokens.textPrimary,
      inputFill: AppColors.oceanTop.withValues(alpha: 0.62),
      outlinedForeground: tokens.textPrimary,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.dark),
    );
  }

  static ThemeData mochaNight({String? fontFamily}) {
    final tokens = StarryTokens.mochaNight;
    final scheme = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: tokens.available,
      onSecondary: AppColors.mochaTop,
      tertiary: AppColors.mochaAccentText,
      surface: AppColors.mochaGlassSurface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      onError: tokens.errorSurface,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.mochaTop,
      appBarForeground: tokens.textPrimary,
      inputFill: AppColors.mochaTop.withValues(alpha: 0.62),
      outlinedForeground: tokens.textPrimary,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.dark),
    );
  }

  static ThemeData azureBreeze({String? fontFamily}) {
    final tokens = StarryTokens.azureBreeze;
    final scheme = ColorScheme.light(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: AppColors.calmTeal,
      onSecondary: AppColors.azureCard,
      tertiary: AppColors.azureAccentText,
      surface: AppColors.azureCard,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.azureTop,
      appBarForeground: tokens.accentOnSurface,
      inputFill: tokens.glassSurfaceStrong,
      outlinedForeground: tokens.accentOnSurface,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.light),
    );
  }

  static ThemeData peachGlow({String? fontFamily}) {
    final tokens = StarryTokens.peachGlow;
    final scheme = ColorScheme.light(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: AppColors.calmTeal,
      onSecondary: AppColors.peachCard,
      tertiary: AppColors.peachAccentText,
      surface: AppColors.peachCard,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.peachTop,
      appBarForeground: tokens.accentOnSurface,
      inputFill: tokens.glassSurfaceStrong,
      outlinedForeground: tokens.accentOnSurface,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.light),
    );
  }

  static ThemeData velvetRose({String? fontFamily}) {
    final tokens = StarryTokens.velvetRose;
    final scheme = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: tokens.available,
      onSecondary: AppColors.velvetPlumTop,
      tertiary: AppColors.velvetAccentText,
      surface: AppColors.velvetGlassSurface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      onError: tokens.errorSurface,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.velvetPlumTop,
      appBarForeground: tokens.textPrimary,
      inputFill: AppColors.velvetPlumTop.withValues(alpha: 0.62),
      outlinedForeground: tokens.textPrimary,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.dark),
    );
  }

  static ThemeData warmIvory({String? fontFamily}) {
    final tokens = StarryTokens.warmIvory;
    final scheme = ColorScheme.light(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: AppColors.calmTeal,
      onSecondary: AppColors.ivoryCard,
      tertiary: AppColors.ivoryAccentText,
      surface: AppColors.ivoryCard,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.ivoryTop,
      appBarForeground: tokens.accentOnSurface,
      inputFill: tokens.glassSurfaceStrong,
      outlinedForeground: tokens.accentOnSurface,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.light),
    );
  }

  static ThemeData sageMorning({String? fontFamily}) {
    final tokens = StarryTokens.sageMorning;
    final scheme = ColorScheme.light(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: AppColors.sageAvailable,
      onSecondary: AppColors.sageCard,
      tertiary: AppColors.sageAccentText,
      surface: AppColors.sageCard,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.sageTop,
      appBarForeground: tokens.accentOnSurface,
      inputFill: tokens.glassSurfaceStrong,
      outlinedForeground: tokens.accentOnSurface,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.light),
    );
  }

  static ThemeData light({String? fontFamily}) {
    final tokens = StarryTokens.light;
    final scheme = ColorScheme.light(
      primary: AppColors.deepTwilightPurple,
      onPrimary: AppColors.lightCard,
      secondary: AppColors.calmTeal,
      onSecondary: AppColors.lightCard,
      tertiary: AppColors.royalBlue,
      surface: AppColors.lightCard,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      error: tokens.errorText,
      errorContainer: tokens.errorSurface,
      onErrorContainer: tokens.errorText,
      outline: tokens.controlBorder,
    );
    return _build(
      scheme: scheme,
      tokens: tokens,
      fontFamily: fontFamily,
      scaffold: AppColors.lightBackground,
      appBarForeground: tokens.accentOnSurface,
      inputFill: tokens.glassSurfaceStrong,
      outlinedForeground: tokens.accentOnSurface,
      textButtonForeground: tokens.accentOnSurface,
      elevation: 0,
      overlayStyle: overlayStyleFor(Brightness.light),
    );
  }

  /// Transparent status/navigation bars with icons that contrast with the
  /// page: light icons on the dark theme, dark icons on the light theme.
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    final base = brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return base.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required StarryTokens tokens,
    required String? fontFamily,
    required Color scaffold,
    required Color appBarForeground,
    required Color inputFill,
    required Color outlinedForeground,
    required Color textButtonForeground,
    required double elevation,
    required SystemUiOverlayStyle overlayStyle,
  }) {
    final controlRadius = BorderRadius.circular(AppRadius.control);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: color, width: width),
        );
    const minTarget = Size(kMinTouchTarget, kMinTouchTarget);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: appBarForeground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: overlayStyle,
      ),
      cardTheme: CardThemeData(
        color: tokens.glassSurface,
        elevation: elevation,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: tokens.glassBorder),
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.glassBorder, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        labelStyle: TextStyle(color: tokens.textSecondary),
        hintStyle: TextStyle(color: tokens.textSecondary),
        border: inputBorder(tokens.controlBorder),
        enabledBorder: inputBorder(tokens.controlBorder),
        focusedBorder: inputBorder(tokens.accentOnSurface, 2),
        errorBorder: inputBorder(tokens.errorText),
        focusedErrorBorder: inputBorder(tokens.errorText, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accent,
          foregroundColor: tokens.onAccent,
          minimumSize: const Size.fromHeight(kMinTouchTarget),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textButtonForeground,
          minimumSize: minTarget,
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: outlinedForeground,
          minimumSize: minTarget,
          side: BorderSide(color: tokens.controlBorder),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minTarget),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.glassSurfaceStrong,
        contentTextStyle: TextStyle(color: tokens.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.glassSurfaceStrong,
        elevation: elevation,
        shape: RoundedRectangleBorder(
          borderRadius: controlRadius,
          side: BorderSide(color: tokens.glassBorder),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.accent,
        foregroundColor: tokens.onAccent,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: tokens.controlBorder),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.sheetSurface,
        showDragHandle: true,
        dragHandleColor: tokens.controlBorder,
        elevation: elevation,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.s24),
          ),
          side: BorderSide(color: tokens.glassBorder),
        ),
      ),
    );
  }
}
