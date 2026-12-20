import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/theme/starry_tokens.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/shared/animations/day_night_ambience.dart';
import 'package:between_us/shared/animations/motion_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MotionPolicy & Lifecycle pause', () {
    test('animates only when all three guards allow motion', () {
      expect(
        MotionPolicy.evaluate(
          mediaDisableAnimations: false,
          profileReduceMotion: false,
          appResumed: true,
        ),
        isTrue,
      );
      expect(
        MotionPolicy.evaluate(
          mediaDisableAnimations: true,
          profileReduceMotion: false,
          appResumed: true,
        ),
        isFalse,
      );
      expect(
        MotionPolicy.evaluate(
          mediaDisableAnimations: false,
          profileReduceMotion: true,
          appResumed: true,
        ),
        isFalse,
      );
      expect(
        MotionPolicy.evaluate(
          mediaDisableAnimations: false,
          profileReduceMotion: false,
          appResumed: false,
        ),
        isFalse,
      );
    });

    test('AppLifecycleMotionNotifier pauses when not resumed', () {
      final notifier = AppLifecycleMotionNotifier();
      addTearDown(notifier.dispose);
      expect(notifier.state, isTrue);

      notifier.setLifecycleStateForTest(AppLifecycleState.paused);
      expect(notifier.state, isFalse);

      notifier.setLifecycleStateForTest(AppLifecycleState.inactive);
      expect(notifier.state, isFalse);

      notifier.setLifecycleStateForTest(AppLifecycleState.resumed);
      expect(notifier.state, isTrue);
    });
  });

  group('TakeoverTracker viewed_at guard', () {
    CoupleInteraction makeInteraction(
      String id,
      InteractionType type, {
      String receiverId = 'u2',
      DateTime? viewedAt,
    }) {
      return CoupleInteraction(
        id: id,
        coupleId: 'c1',
        senderId: 'u1',
        receiverId: receiverId,
        interactionType: type,
        createdAt: DateTime.utc(2026, 12, 1, 10),
        viewedAt: viewedAt,
      );
    }

    test('selects unviewed hug/kiss/cheer_up once per ID', () {
      final handled = <String>{};
      final items = [
        makeInteraction('i1', InteractionType.imHere),
        makeInteraction('i2', InteractionType.hug,
            viewedAt: DateTime.utc(2026, 12, 1)),
        makeInteraction('i3', InteractionType.kiss),
        makeInteraction('i4', InteractionType.cheerUp, receiverId: 'u1'),
      ];

      final first = TakeoverTracker.pickNextTakeover(
        interactions: items,
        currentUserId: 'u2',
        handledIds: handled,
      );
      expect(first?.id, 'i3');

      handled.add('i3');
      final second = TakeoverTracker.pickNextTakeover(
        interactions: items,
        currentUserId: 'u2',
        handledIds: handled,
      );
      expect(second, isNull);
    });
  });

  group('DayNightAmbience', () {
    test('resolves morning, afternoon, sunset, and night phases accurately', () {
      final morning = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 8, 30),
        brightness: Brightness.light,
      );
      expect(morning.phase, DayPhase.morning);
      expect(morning.showStars, isFalse);
      // Day 10: ambience uses palette-derived tints, not ad-hoc hex values.
      expect(morning.colors.first, StarryTokens.light.morningTint);

      final afternoon = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 14, 0),
        brightness: Brightness.light,
      );
      expect(afternoon.phase, DayPhase.afternoon);
      expect(afternoon.showStars, isFalse);

      final sunset = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 18, 15),
        brightness: Brightness.dark,
      );
      expect(sunset.phase, DayPhase.sunset);
      expect(sunset.showStars, isTrue);

      final night = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.dark,
      );
      expect(night.phase, DayPhase.night);
      expect(night.showStars, isTrue);

      final twilightNight = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.dark,
        tokens: StarryTokens.modernTwilight,
      );
      expect(twilightNight.colors.first, StarryTokens.modernTwilight.backdropTop);
      expect(twilightNight.showStars, isTrue);

      final ivoryNight = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.light,
        tokens: StarryTokens.warmIvory,
      );
      expect(ivoryNight.colors.first, StarryTokens.warmIvory.backdropTop);
      expect(ivoryNight.showStars, isFalse);

      final sageNight = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.light,
        tokens: StarryTokens.sageMorning,
      );
      expect(sageNight.colors.first, StarryTokens.sageMorning.backdropTop);
      expect(sageNight.showStars, isFalse);

      final royalNight = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.dark,
        tokens: StarryTokens.royalNavy,
      );
      expect(royalNight.colors.first, StarryTokens.royalNavy.backdropTop);
      expect(royalNight.showStars, isTrue);

      final azureNight = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.light,
        tokens: StarryTokens.azureBreeze,
      );
      expect(azureNight.colors.first, StarryTokens.azureBreeze.backdropTop);
      expect(azureNight.showStars, isFalse);

      final peachNight = DayNightAmbience.resolve(
        DateTime(2026, 12, 1, 22, 45),
        brightness: Brightness.light,
        tokens: StarryTokens.peachGlow,
      );
      expect(peachNight.colors.first, StarryTokens.peachGlow.backdropTop);
      expect(peachNight.showStars, isFalse);
    });
  });
}
