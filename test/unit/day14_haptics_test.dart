import 'package:between_us/shared/utils/app_haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <String>[];

  setUp(() {
    calls.clear();
    AppHaptics.enableMultiStep = true;
    AppHaptics.cancelAll();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String? ?? 'default');
      }
      return null;
    });
  });

  tearDown(() {
    AppHaptics.cancelAll();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('AppHaptics basic methods invoke expected platform feedback types', () {
    AppHaptics.tap();
    AppHaptics.softImpact();
    AppHaptics.mediumImpact();

    expect(calls, <String>[
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
    ]);
  });

  test('AppHaptics multi-step patterns schedule pulses and cancel cleanly', () {
    final cancelHeartbeat = AppHaptics.heartbeat();
    expect(calls.first, 'HapticFeedbackType.mediumImpact');
    expect(AppHaptics.pendingTimerCount, 3);

    cancelHeartbeat();
    expect(AppHaptics.pendingTimerCount, 0);

    final cancelHug = AppHaptics.hugEmbrace();
    final cancelKiss = AppHaptics.kissFlutter();
    final cancelCelebrate = AppHaptics.celebrate();
    expect(AppHaptics.pendingTimerCount, 8);

    cancelHug();
    cancelKiss();
    cancelCelebrate();
    expect(AppHaptics.pendingTimerCount, 0);
  });

  test('AppHaptics.sliderTick throttles rapid ticks within 45ms window', () {
    final t0 = DateTime(2026, 12, 12, 12, 0, 0, 100);
    AppHaptics.sliderTick(now: t0);
    AppHaptics.sliderTick(now: t0.add(const Duration(milliseconds: 20)));
    AppHaptics.sliderTick(now: t0.add(const Duration(milliseconds: 44)));
    AppHaptics.sliderTick(now: t0.add(const Duration(milliseconds: 50)));

    expect(calls, <String>[
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.selectionClick',
    ]);
  });
}
