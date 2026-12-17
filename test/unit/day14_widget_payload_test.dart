import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Day 14 — Widget Payload Speech Bubble & Outfit Colors', () {
    const boy = UserProfile(
      id: 'u_boy',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
      outfitColorHex: '#1F6F5B',
      outfitSecondaryHex: '#2D3A4F',
    );
    const girl = UserProfile(
      id: 'u_girl',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
      outfitColorHex: '#D96B98',
      outfitSecondaryHex: '#9ED2E6',
      outfitTertiaryHex: '#1F5E5B',
    );

    test('includes fresh (<6h) note text/sender and synced garment hexes', () {
      final now = DateTime.utc(2026, 12, 11, 12, 0);
      final note = LittleNote(
        id: 'n1',
        coupleId: 'c1',
        senderId: 'u_girl',
        content: 'وحشتني أوي 🤍',
        createdAt: now.subtract(const Duration(minutes: 25)),
      );

      final payload = WidgetPayloadBuilder.build(
        myProfile: boy,
        myStatus: null,
        partnerProfile: girl,
        partnerStatus: null,
        manifestKeys: const {'boy_base', 'girl_base'},
        latestNote: note,
        now: now,
      );

      expect(payload['latest_note_text'], 'وحشتني أوي 🤍');
      expect(payload['latest_note_sender'], 'partner');
      expect(payload['my_outfit_primary'], '#1F6F5B');
      expect(payload['my_outfit_secondary'], '#2D3A4F');
      expect(payload['partner_outfit_primary'], '#D96B98');
      expect(payload['partner_outfit_secondary'], '#9ED2E6');
      expect(payload['partner_outfit_tertiary'], '#1F5E5B');
    });

    test('hides speech bubble automatically when latest note is older than 6h', () {
      final now = DateTime.utc(2026, 12, 11, 12, 0);
      final oldNote = LittleNote(
        id: 'n2',
        coupleId: 'c1',
        senderId: 'u_boy',
        content: 'صباح الخير',
        createdAt: now.subtract(const Duration(hours: 7)),
      );

      final payload = WidgetPayloadBuilder.build(
        myProfile: boy,
        myStatus: null,
        partnerProfile: girl,
        partnerStatus: null,
        manifestKeys: const {'boy_base', 'girl_base'},
        latestNote: oldNote,
        now: now,
      );

      expect(payload['latest_note_text'], '');
      expect(payload['latest_note_sender'], '');
      expect(payload['latest_note_at'], '');
    });
  });
}
