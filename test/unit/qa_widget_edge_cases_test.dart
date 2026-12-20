import 'dart:io';

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/qa_fixtures.dart';

void main() {
  const sampleManifest = {
    'boy_base',
    'girl_base',
    'boy_studying_normal',
    'girl_studying_normal',
    'boy_relaxing_happy',
    'girl_relaxing_happy',
    'together_studying',
  };

  group('Widget payload edge cases', () {
    test('handles completely missing profiles and statuses gracefully', () {
      final payload = WidgetPayloadBuilder.build(
        myProfile: null,
        myStatus: null,
        partnerProfile: null,
        partnerStatus: null,
        manifestKeys: sampleManifest,
        now: DateTime.utc(2026, 12, 20, 12, 0),
      );

      expect(payload.keys, unorderedEquals(WidgetPayloadBuilder.contractKeys));
      expect(payload['my_activity'], 'relaxing');
      expect(payload['partner_activity'], 'relaxing');
      expect(payload['pending_request'], '');
      expect(payload['active_moment_type'], '');
    });

    test('expired activity falls back to relaxing scene in widget payload', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 20, 12, 0));
      final myStatus = QaFixtures.sampleStatus(
        activity: ActivityId.studying,
        expiresAt: clock().subtract(const Duration(minutes: 5)),
      );
      final payload = WidgetPayloadBuilder.build(
        myProfile: QaFixtures.boyProfile(),
        myStatus: myStatus,
        partnerProfile: QaFixtures.girlProfile(),
        partnerStatus: QaFixtures.sampleStatus(
          userId: QaFixtures.girlId,
          activity: ActivityId.studying,
        ),
        manifestKeys: sampleManifest,
        now: clock(),
      );

      expect(payload['my_activity'], 'relaxing');
      expect(payload['partner_activity'], 'studying');
    });

    test('pending incoming request takes priority payload fields over empty moment', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 20, 12, 0));
      final req = QaFixtures.sampleInteraction(
        id: 'req-42',
        senderId: QaFixtures.girlId,
        receiverId: QaFixtures.boyId,
        type: InteractionType.kiss,
        variant: KissVariant.cheek,
        status: InteractionRequestStatus.sent,
        createdAt: clock(),
      );
      final payload = WidgetPayloadBuilder.build(
        myProfile: QaFixtures.boyProfile(),
        myStatus: QaFixtures.sampleStatus(),
        partnerProfile: QaFixtures.girlProfile(),
        partnerStatus: QaFixtures.sampleStatus(userId: QaFixtures.girlId),
        manifestKeys: sampleManifest,
        pendingIncomingRequest: req,
        now: clock(),
      );

      expect(payload['pending_request'], 'kiss');
      expect(payload['pending_request_id'], 'req-42');
      expect(payload['pending_request_variant'], 'cheek');
    });
  });

  group('Android manifest & native widget static guards', () {
    test('AndroidManifest.xml declares INTERNET, allowBackup=false, and betweenus:// scheme', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android.permission.INTERNET'));
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:scheme="betweenus"'));
    });

    test('BetweenUsWidgetHelper.kt uses static R.drawable map and covers interactive states', () {
      final kt = File(
        'android/app/src/main/kotlin/com/betweenus/between_us/widget/BetweenUsWidgetHelper.kt',
      ).readAsStringSync();
      expect(kt.contains('getIdentifier('), isFalse);
      expect(kt, contains('widget_btn_accept'));
      expect(kt, contains('widget_btn_decline'));
      expect(kt, contains('widget_btn_dismiss_moment'));
      expect(kt, contains('pendingRequest'));
      expect(kt, contains('together_'));
      // F-1: Arabic gender agreement matches localizedAvailability.
      expect(kt, contains('if (isGirl) "تقدر ترن" else "تقدري ترني"'));
      expect(kt, contains('if (isGirl) "مشغولة" else "مشغول"'));
      // V-1: Accept button & moment badge follow active theme palette.
      expect(kt.contains('R.drawable.widget_btn_accept_bg'), isFalse);
      expect(kt, contains('palette.accent'));
      expect(kt, contains('palette.onAccent'));
    });
  });
}
