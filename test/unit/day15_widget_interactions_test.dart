import 'dart:io';

import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:between_us/features/widget_sync/data/widget_background_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ADR-ENV-20 Widget Payload (31 keys & 3-minute TTL)', () {
    const myProfile = UserProfile(
      id: 'u1',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
    );
    const partnerProfile = UserProfile(
      id: 'u2',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
    );

    test('contractKeys has 64 keys including pending request, moment, settings & palette', () {
      expect(WidgetPayloadBuilder.contractKeys.length, 64);
      expect(
        WidgetPayloadBuilder.contractKeys,
        containsAll(<String>[
          'pending_request',
          'pending_request_id',
          'pending_request_variant',
          'active_moment_type',
          'active_moment_variant',
          'active_moment_status',
          'active_moment_expires_at',
          'active_moment_requester',
        ]),
      );
    });

    test('populates pending_request_id and pending_request_variant when incoming request exists', () {
      final now = DateTime.utc(2026, 12, 12, 14, 0, 0);
      final pending = CoupleInteraction(
        id: 'req-kiss-1',
        coupleId: 'c1',
        senderId: 'u2',
        receiverId: 'u1',
        interactionType: InteractionType.kiss,
        variant: KissVariant.cheek,
        status: InteractionRequestStatus.sent,
        createdAt: now.subtract(const Duration(seconds: 20)),
      );

      final payload = WidgetPayloadBuilder.build(
        myProfile: myProfile,
        myStatus: null,
        partnerProfile: partnerProfile,
        partnerStatus: null,
        manifestKeys: const {'boy_base', 'girl_base'},
        pendingIncomingRequest: pending,
        now: now,
      );

      expect(payload.length, 64);
      expect(payload['pending_request'], 'kiss');
      expect(payload['pending_request_id'], 'req-kiss-1');
      expect(payload['pending_request_variant'], 'cheek');
    });

    test('populates active_moment_* for accepted, rejected, and all warm interactions within 3m TTL', () {
      final now = DateTime.utc(2026, 12, 12, 14, 5, 0);
      final cases = <({
        InteractionType type,
        KissVariant? variant,
        InteractionRequestStatus status,
        DateTime createdAt,
        DateTime? respondedAt,
        String expectedType,
        String expectedVariant,
        String expectedStatus,
        DateTime expectedAnchor,
      })>[
        (
          type: InteractionType.hug,
          variant: null,
          status: InteractionRequestStatus.accepted,
          createdAt: now.subtract(const Duration(minutes: 2)),
          respondedAt: now.subtract(const Duration(minutes: 1)),
          expectedType: 'hug',
          expectedVariant: '',
          expectedStatus: 'accepted',
          expectedAnchor: now.subtract(const Duration(minutes: 1)),
        ),
        (
          type: InteractionType.kiss,
          variant: KissVariant.head,
          status: InteractionRequestStatus.accepted,
          createdAt: now.subtract(const Duration(minutes: 2)),
          respondedAt: now.subtract(const Duration(seconds: 30)),
          expectedType: 'kiss',
          expectedVariant: 'head',
          expectedStatus: 'accepted',
          expectedAnchor: now.subtract(const Duration(seconds: 30)),
        ),
        (
          type: InteractionType.hug,
          variant: null,
          status: InteractionRequestStatus.rejected,
          createdAt: now.subtract(const Duration(minutes: 2)),
          respondedAt: now.subtract(const Duration(minutes: 2, seconds: 50)),
          expectedType: 'hug',
          expectedVariant: '',
          expectedStatus: 'rejected',
          expectedAnchor: now.subtract(const Duration(minutes: 2, seconds: 50)),
        ),
        (
          type: InteractionType.cheerUp,
          variant: null,
          status: InteractionRequestStatus.sent,
          createdAt: now.subtract(const Duration(seconds: 45)),
          respondedAt: null,
          expectedType: 'cheer_up',
          expectedVariant: '',
          expectedStatus: 'sent',
          expectedAnchor: now.subtract(const Duration(seconds: 45)),
        ),
        (
          type: InteractionType.imHere,
          variant: null,
          status: InteractionRequestStatus.sent,
          createdAt: now.subtract(const Duration(seconds: 15)),
          respondedAt: null,
          expectedType: 'im_here',
          expectedVariant: '',
          expectedStatus: 'sent',
          expectedAnchor: now.subtract(const Duration(seconds: 15)),
        ),
        (
          type: InteractionType.thinkingOfYou,
          variant: null,
          status: InteractionRequestStatus.sent,
          createdAt: now.subtract(const Duration(minutes: 1)),
          respondedAt: null,
          expectedType: 'thinking_of_you',
          expectedVariant: '',
          expectedStatus: 'sent',
          expectedAnchor: now.subtract(const Duration(minutes: 1)),
        ),
        (
          type: InteractionType.goodNight,
          variant: null,
          status: InteractionRequestStatus.sent,
          createdAt: now.subtract(const Duration(minutes: 2, seconds: 59)),
          respondedAt: null,
          expectedType: 'good_night',
          expectedVariant: '',
          expectedStatus: 'sent',
          expectedAnchor: now.subtract(const Duration(minutes: 2, seconds: 59)),
        ),
      ];

      for (final c in cases) {
        final moment = CoupleInteraction(
          id: 'm-${c.expectedType}-${c.expectedStatus}',
          coupleId: 'c1',
          senderId: 'u2',
          receiverId: 'u1',
          interactionType: c.type,
          variant: c.variant,
          status: c.status,
          createdAt: c.createdAt,
          respondedAt: c.respondedAt,
        );

        final payload = WidgetPayloadBuilder.build(
          myProfile: myProfile,
          myStatus: null,
          partnerProfile: partnerProfile,
          partnerStatus: null,
          manifestKeys: const {'boy_base', 'girl_base'},
          activeMoment: moment,
          now: now,
        );

        expect(payload['active_moment_type'], c.expectedType);
        expect(payload['active_moment_variant'], c.expectedVariant);
        expect(payload['active_moment_status'], c.expectedStatus);
        expect(
          payload['active_moment_expires_at'],
          c.expectedAnchor.add(const Duration(minutes: 3)).toUtc().toIso8601String(),
        );
      }
    });

    test('clears active_moment_* when older than 3m TTL', () {
      final now = DateTime.utc(2026, 12, 12, 14, 10, 0);
      final expiredAccepted = CoupleInteraction(
        id: 'm-old-acc',
        coupleId: 'c1',
        senderId: 'u1',
        receiverId: 'u2',
        interactionType: InteractionType.hug,
        status: InteractionRequestStatus.accepted,
        createdAt: now.subtract(const Duration(minutes: 6)),
        respondedAt: now.subtract(const Duration(minutes: 3, seconds: 1)),
      );
      final expiredWarm = CoupleInteraction(
        id: 'm-old-warm',
        coupleId: 'c1',
        senderId: 'u2',
        receiverId: 'u1',
        interactionType: InteractionType.cheerUp,
        status: InteractionRequestStatus.sent,
        createdAt: now.subtract(const Duration(minutes: 4)),
      );

      for (final moment in [expiredAccepted, expiredWarm]) {
        final payload = WidgetPayloadBuilder.build(
          myProfile: myProfile,
          myStatus: null,
          partnerProfile: partnerProfile,
          partnerStatus: null,
          manifestKeys: const {'boy_base', 'girl_base'},
          activeMoment: moment,
          now: now,
        );

        expect(payload['active_moment_type'], '');
        expect(payload['active_moment_variant'], '');
        expect(payload['active_moment_status'], '');
        expect(payload['active_moment_expires_at'], '');
      }
    });
  });

  group('buildWidgetUpdatesFromFcmData', () {
    final fixedNow = DateTime.utc(2026, 12, 12, 15, 0, 0);
    final expectedNowIso = fixedNow.toIso8601String();
    final expectedExpiresIso =
        fixedNow.add(const Duration(minutes: 3)).toIso8601String();

    test('handles incoming hug and kiss requests', () {
      final hug = buildWidgetUpdatesFromFcmData(<String, dynamic>{
        'event_type': 'interaction',
        'subtype': 'hug',
        'interaction_id': 'id-hug-1',
        'interaction_type': 'hug',
        'variant': '',
        'status': 'sent',
      }, now: fixedNow);
      expect(hug, <String, String>{
        'pending_request': 'hug',
        'pending_request_id': 'id-hug-1',
        'pending_request_variant': '',
        'last_sync_at': expectedNowIso,
      });

      final kissHead = buildWidgetUpdatesFromFcmData(<String, dynamic>{
        'event_type': 'interaction',
        'subtype': 'kiss',
        'interaction_id': 'id-kiss-2',
        'interaction_type': 'kiss',
        'variant': 'head',
      }, now: fixedNow);
      expect(kissHead, <String, String>{
        'pending_request': 'kiss',
        'pending_request_id': 'id-kiss-2',
        'pending_request_variant': 'head',
        'last_sync_at': expectedNowIso,
      });
    });

    test('handles accepted, rejected, and legacy declined responses', () {
      final accepted = buildWidgetUpdatesFromFcmData(<String, dynamic>{
        'event_type': 'interaction',
        'subtype': 'accepted',
        'interaction_id': 'id-kiss-2',
        'interaction_type': 'kiss',
        'variant': 'cheek',
        'status': 'accepted',
      }, now: fixedNow);
      expect(accepted, <String, String>{
        'pending_request': '',
        'pending_request_id': '',
        'pending_request_variant': '',
        'active_moment_type': 'kiss',
        'active_moment_variant': 'cheek',
        'active_moment_status': 'accepted',
        'active_moment_expires_at': expectedExpiresIso,
        'last_sync_at': expectedNowIso,
      });

      for (final subtype in ['rejected', 'declined']) {
        final declined = buildWidgetUpdatesFromFcmData(<String, dynamic>{
          'event_type': 'interaction',
          'subtype': subtype,
          'interaction_id': 'id-hug-3',
          'interaction_type': 'hug',
        }, now: fixedNow);
        expect(declined['pending_request'], '');
        expect(declined['pending_request_id'], '');
        expect(declined['active_moment_type'], 'hug');
        expect(declined['active_moment_status'], 'rejected');
        expect(declined['active_moment_expires_at'], expectedExpiresIso);
      }
    });

    test('handles all warm interactions (cheer_up, im_here, thinking_of_you, good_night)', () {
      for (final warm in ['cheer_up', 'im_here', 'thinking_of_you', 'good_night']) {
        final updates = buildWidgetUpdatesFromFcmData(<String, dynamic>{
          'event_type': 'interaction',
          'subtype': warm,
          'interaction_id': 'id-$warm',
          'interaction_type': warm,
          'status': 'sent',
        }, now: fixedNow);
        expect(updates, <String, String>{
          'active_moment_type': warm,
          'active_moment_variant': '',
          'active_moment_status': 'sent',
          'active_moment_expires_at': expectedExpiresIso,
          'last_sync_at': expectedNowIso,
        });
      }
    });

    test('returns empty map for non-interaction events', () {
      expect(
        buildWidgetUpdatesFromFcmData(<String, dynamic>{
          'event_type': 'status',
          'subtype': 'studying',
        }, now: fixedNow),
        isEmpty,
      );
      expect(
        buildWidgetUpdatesFromFcmData(<String, dynamic>{
          'event_type': 'note',
        }, now: fixedNow),
        isEmpty,
      );
    });
  });

  group('Android Native Interactive Widget Structural Guards', () {
    test('BetweenUsWidgetHelper.kt wires 6 new keys, ViewFlipper, and action PendingIntents', () {
      final helper = File(
        'android/app/src/main/kotlin/com/betweenus/between_us/widget/BetweenUsWidgetHelper.kt',
      ).readAsStringSync();

      for (final token in const [
        'pending_request_id',
        'pending_request_variant',
        'active_moment_type',
        'active_moment_variant',
        'active_moment_status',
        'active_moment_expires_at',
        'BetweenUsWidgetActionReceiver',
        'ACTION_WIDGET_RESPOND',
        'ACTION_WIDGET_DISMISS_MOMENT',
        'widget_anim_flipper',
        'widget_anim_frame_0',
        'widget_anim_frame_1',
        'widget_moment_badge',
        'widget_btn_accept',
        'widget_btn_decline',
        'widget_btn_dismiss_moment',
        'MAX_ANIM_FRAME_BYTES',
        'فرفشي ✨ أنا جنبك',
        'widget_badge_teal_bg',
        'widget_badge_slate_bg',
        'together_\${snapshot.myActivity}',
      ]) {
        expect(helper, contains(token));
      }

      final receiver = File(
        'android/app/src/main/kotlin/com/betweenus/between_us/widget/BetweenUsWidgetActionReceiver.kt',
      ).readAsStringSync();
      for (final token in const [
        'ACTION_WIDGET_RESPOND',
        'ACTION_WIDGET_DISMISS_MOMENT',
        'HomeWidgetBackgroundWorker.enqueueWork',
        'BetweenUsWidgetHelper.updateAllWidgets',
        'es.antonborri.home_widget.action.BACKGROUND',
      ]) {
        expect(receiver, contains(token));
      }
    });

    test('medium and small widget layouts declare ViewFlipper and interactive buttons', () {
      for (final path in const [
        'android/app/src/main/res/layout/between_us_widget_medium.xml',
        'android/app/src/main/res/layout/between_us_widget_small.xml',
      ]) {
        final xml = File(path).readAsStringSync();
        for (final token in const [
          '<ViewFlipper',
          'widget_anim_flipper',
          'widget_anim_frame_0',
          'widget_anim_frame_1',
          'widget_moment_badge',
          'widget_request_actions',
          'widget_btn_accept',
          'widget_btn_decline',
          'widget_btn_dismiss_moment',
          'android:layoutDirection="rtl"',
        ]) {
          expect(xml, contains(token), reason: '$path missing $token');
        }
      }
    });

    test('AndroidManifest.xml registers BetweenUsWidgetActionReceiver and HomeWidgetBackgroundReceiver', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('BetweenUsWidgetActionReceiver'));
      expect(
        manifest,
        contains('es.antonborri.home_widget.HomeWidgetBackgroundReceiver'),
      );
      expect(
        manifest,
        contains('es.antonborri.home_widget.action.BACKGROUND'),
      );
    });
  });
}
