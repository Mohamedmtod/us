import 'dart:async';

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/status_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeHomeWidgetAdapter implements HomeWidgetAdapter {
  String? appGroupId;
  final Map<String, String> savedData = {};
  int updateCalls = 0;

  @override
  Future<void> setAppGroupId(String groupId) async {
    appGroupId = groupId;
  }

  @override
  Future<void> saveWidgetData(String id, String data) async {
    savedData[id] = data;
  }

  @override
  Future<void> updateWidgets() async {
    updateCalls++;
  }

  @override
  Stream<Uri?> get widgetClicked => const Stream.empty();

  @override
  Future<Uri?> initiallyLaunchedFromApp() async => null;
}

void main() {
  group('WidgetPayloadBuilder & HomeWidgetService', () {
    test('builds exact 16 frozen contract keys with active activity', () {
      final now = DateTime.utc(2026, 11, 30, 12, 0);
      final myExpires = now.add(const Duration(hours: 2));
      final partnerExpires = now.add(const Duration(hours: 4));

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
      final myStatus = UserStatus(
        userId: 'u1',
        coupleId: 'c1',
        activityId: ActivityId.studying,
        moodId: MoodId.missingYou,
        availabilityId: AvailabilityId.replyLater,
        activityExpiresAt: myExpires,
        updatedAt: now,
      );
      final partnerStatus = UserStatus(
        userId: 'u2',
        coupleId: 'c1',
        activityId: ActivityId.atWork,
        moodId: MoodId.normal,
        availabilityId: AvailabilityId.doNotDisturb,
        activityExpiresAt: partnerExpires,
        updatedAt: now.subtract(const Duration(minutes: 5)),
      );

      final payload = WidgetPayloadBuilder.build(
        myProfile: myProfile,
        myStatus: myStatus,
        partnerProfile: partnerProfile,
        partnerStatus: partnerStatus,
        manifestKeys: const {
          'boy_studying_missing_you',
          'girl_at_work_normal',
          'boy_base',
          'girl_base',
        },
        now: now,
      );

      expect(payload.keys.toList(), WidgetPayloadBuilder.contractKeys);
      expect(payload.length, 64);
      expect(payload['pending_request'], '');
      expect(payload['my_name'], 'Mohamed');
      expect(payload['my_scene_key'], 'boy_studying_missing_you');
      expect(payload['my_activity'], 'studying');
      expect(payload['my_mood'], 'missing_you');
      expect(payload['my_availability'], 'reply_later');
      expect(payload['partner_name'], 'Tasbeeh');
      expect(payload['partner_scene_key'], 'girl_at_work_normal');
      expect(payload['partner_activity'], 'at_work');
    });

    test('evaluates local expiration to relaxing while keeping mood/availability', () {
      final now = DateTime.utc(2026, 11, 30, 15, 0);
      final expiredAt = now.subtract(const Duration(minutes: 10));

      final expiredStatus = UserStatus(
        userId: 'u1',
        coupleId: 'c1',
        activityId: ActivityId.studying,
        moodId: MoodId.happy,
        availabilityId: AvailabilityId.available,
        activityExpiresAt: expiredAt,
        updatedAt: now.subtract(const Duration(hours: 2)),
      );

      final payload = WidgetPayloadBuilder.build(
        myProfile: const UserProfile(
          id: 'u1',
          displayName: 'Mohamed',
          avatarType: AvatarType.boy,
        ),
        myStatus: expiredStatus,
        partnerProfile: null,
        partnerStatus: null,
        manifestKeys: const {'boy_relaxing_happy', 'boy_base'},
        now: now,
      );

      expect(payload['my_activity'], 'relaxing');
      expect(payload['my_mood'], 'happy');
      expect(payload['my_availability'], 'available');
      expect(payload['my_scene_key'], 'boy_relaxing_happy');
      expect(payload['my_activity_expires_at'], '');
    });

    test('HomeWidgetService saves all 16 keys and triggers widget update', () async {
      final fake = _FakeHomeWidgetAdapter();
      final service = HomeWidgetService(adapter: fake);
      final payload = WidgetPayloadBuilder.build(
        myProfile: const UserProfile(
          id: 'u1',
          displayName: 'Mohamed',
          avatarType: AvatarType.boy,
        ),
        myStatus: const UserStatus(userId: 'u1', coupleId: 'c1'),
        partnerProfile: null,
        partnerStatus: null,
        manifestKeys: const {'boy_base', 'girl_base'},
      );

      await service.syncPayload(payload);
      expect(fake.appGroupId, HomeWidgetService.appGroupId);
      expect(fake.savedData.keys.toList(), WidgetPayloadBuilder.contractKeys);
      expect(fake.updateCalls, 1);
    });

    test('pending_request emits kiss or hug only for requestable incoming requests', () {
      CoupleInteraction makeReq(InteractionType type) => CoupleInteraction(
            id: 'r1',
            coupleId: 'c1',
            senderId: 'u2',
            receiverId: 'u1',
            interactionType: type,
            createdAt: DateTime.utc(2026, 12, 8, 12),
          );

      for (final (req, expected) in [
        (makeReq(InteractionType.kiss), 'kiss'),
        (makeReq(InteractionType.hug), 'hug'),
        (makeReq(InteractionType.cheerUp), ''),
        (null, ''),
      ]) {
        final payload = WidgetPayloadBuilder.build(
          myProfile: const UserProfile(
            id: 'u1',
            displayName: 'Mohamed',
            avatarType: AvatarType.boy,
          ),
          myStatus: const UserStatus(userId: 'u1', coupleId: 'c1'),
          partnerProfile: null,
          partnerStatus: null,
          manifestKeys: const {'boy_base'},
          pendingIncomingRequest: req,
        );
        expect(payload['pending_request'], expected);
      }
    });
  });
}
