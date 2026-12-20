import 'package:flutter/foundation.dart';

import '../../../providers/theme_mode_provider.dart';

/// Persisted user customization options for the home-screen widget (ADR-ENV-28).
@immutable
class WidgetSettings {
  const WidgetSettings({
    this.followAppTheme = true,
    this.customTheme,
    this.showNoteBubble = true,
    this.showAvailability = true,
    this.showLabels = true,
    this.showSyncTime = true,
    this.animEnabled = true,
  });

  final bool followAppTheme;
  final AppThemePreset? customTheme;
  final bool showNoteBubble;
  final bool showAvailability;
  final bool showLabels;
  final bool showSyncTime;
  final bool animEnabled;

  /// Resolves which [AppThemePreset] the widget renders right now.
  AppThemePreset resolveTheme(AppThemePreset appPreset) {
    if (followAppTheme || customTheme == null) return appPreset;
    return customTheme!;
  }

  /// Exports the 8 settings keys sent to `home_widget`.
  Map<String, String> toPayloadKeys(AppThemePreset appPreset) {
    final effective = resolveTheme(appPreset);
    return {
      'widget_theme_id': effective.id,
      'widget_theme_mode': followAppTheme ? 'auto' : 'custom',
      'widget_theme_override': customTheme?.id ?? '',
      'widget_show_note': showNoteBubble ? '1' : '0',
      'widget_show_availability': showAvailability ? '1' : '0',
      'widget_show_labels': showLabels ? '1' : '0',
      'widget_show_sync': showSyncTime ? '1' : '0',
      'widget_anim_enabled': animEnabled ? '1' : '0',
    };
  }

  Map<String, Object?> toJson() => {
        'follow_app_theme': followAppTheme,
        'custom_theme': customTheme?.id,
        'show_note_bubble': showNoteBubble,
        'show_availability': showAvailability,
        'show_labels': showLabels,
        'show_sync_time': showSyncTime,
        'anim_enabled': animEnabled,
      };

  factory WidgetSettings.fromJson(Map<String, dynamic> json) {
    final rawCustom = json['custom_theme'] as String?;
    return WidgetSettings(
      followAppTheme: (json['follow_app_theme'] as bool?) ?? true,
      customTheme: rawCustom != null && rawCustom.isNotEmpty
          ? AppThemePreset.fromId(rawCustom)
          : null,
      showNoteBubble: (json['show_note_bubble'] as bool?) ?? true,
      showAvailability: (json['show_availability'] as bool?) ?? true,
      showLabels: (json['show_labels'] as bool?) ?? true,
      showSyncTime: (json['show_sync_time'] as bool?) ?? true,
      animEnabled: (json['anim_enabled'] as bool?) ?? true,
    );
  }

  WidgetSettings copyWith({
    bool? followAppTheme,
    AppThemePreset? customTheme,
    bool clearCustomTheme = false,
    bool? showNoteBubble,
    bool? showAvailability,
    bool? showLabels,
    bool? showSyncTime,
    bool? animEnabled,
  }) {
    return WidgetSettings(
      followAppTheme: followAppTheme ?? this.followAppTheme,
      customTheme: clearCustomTheme ? null : (customTheme ?? this.customTheme),
      showNoteBubble: showNoteBubble ?? this.showNoteBubble,
      showAvailability: showAvailability ?? this.showAvailability,
      showLabels: showLabels ?? this.showLabels,
      showSyncTime: showSyncTime ?? this.showSyncTime,
      animEnabled: animEnabled ?? this.animEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WidgetSettings &&
        other.followAppTheme == followAppTheme &&
        other.customTheme == customTheme &&
        other.showNoteBubble == showNoteBubble &&
        other.showAvailability == showAvailability &&
        other.showLabels == showLabels &&
        other.showSyncTime == showSyncTime &&
        other.animEnabled == animEnabled;
  }

  @override
  int get hashCode => Object.hash(
        followAppTheme,
        customTheme,
        showNoteBubble,
        showAvailability,
        showLabels,
        showSyncTime,
        animEnabled,
      );
}
