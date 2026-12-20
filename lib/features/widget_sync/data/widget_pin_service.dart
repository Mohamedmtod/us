import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Thin MethodChannel wrapper for Android's `AppWidgetManager.requestPinAppWidget`
/// (API 26+). Safe no-op returning `false` on unsupported platforms/tests.
class WidgetPinService {
  const WidgetPinService();

  static const MethodChannel _channel =
      MethodChannel('com.betweenus/between_us/widget');

  Future<bool> isPinSupported() async {
    try {
      final res = await _channel.invokeMethod<bool>('isPinSupported');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> pinWidget({required bool isMedium}) async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'pinWidget',
        {'size': isMedium ? 'medium' : 'small'},
      );
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}

final widgetPinServiceProvider = Provider<WidgetPinService>(
  (ref) => const WidgetPinService(),
);
