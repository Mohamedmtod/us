import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/features/pairing/presentation/welcome_envelope_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('First-Open Welcome Envelope logic', () {
    test('shows automatically ONLY for member_two when seenAt is null', () {
      const unseenCouple = Couple(
        id: 'c1',
        memberOne: 'u1',
        memberTwo: 'u2',
        welcomeMessage: 'Hello!',
        memberTwoWelcomeSeenAt: null,
      );

      expect(
        shouldShowFirstOpenEnvelope(couple: unseenCouple, currentUserId: 'u2'),
        isTrue,
      );
      expect(
        shouldShowFirstOpenEnvelope(couple: unseenCouple, currentUserId: 'u1'),
        isFalse,
      );

      final seenCouple = Couple(
        id: 'c1',
        memberOne: 'u1',
        memberTwo: 'u2',
        welcomeMessage: 'Hello!',
        memberTwoWelcomeSeenAt: DateTime.utc(2026, 11, 30),
      );
      expect(
        shouldShowFirstOpenEnvelope(couple: seenCouple, currentUserId: 'u2'),
        isFalse,
      );
    });

    test('resolves warm Arabic fallback when welcome_message is null or blank', () {
      const fallback = 'وجودك هنا مخلّي كل حاجة أحلى 🤍';
      expect(resolveWelcomeEnvelopeText(null, fallback), fallback);
      expect(resolveWelcomeEnvelopeText('   ', fallback), fallback);
      expect(resolveWelcomeEnvelopeText('وحشتيني', fallback), 'وحشتيني');
    });
  });

  group('LittleNote & CoupleInteraction models', () {
    test('LittleNote parses JSON and enforces maxChars == 200', () {
      expect(LittleNote.maxChars, 200);
      final note = LittleNote.fromJson({
        'id': 'm1',
        'couple_id': 'c1',
        'sender_id': 'u1',
        'content': 'Hey 🤍',
        'created_at': '2026-11-30T10:00:00Z',
      });
      expect(note.content, 'Hey 🤍');
      expect(note.createdAt, DateTime.utc(2026, 11, 30, 10));
    });

    test('CoupleInteraction parses JSON and detects takeover types', () {
      final hug = CoupleInteraction.fromJson({
        'id': 'i1',
        'couple_id': 'c1',
        'sender_id': 'u1',
        'receiver_id': 'u2',
        'interaction_type': 'hug',
        'created_at': '2026-11-30T10:00:00Z',
        'viewed_at': null,
      });
      expect(hug.interactionType, InteractionType.hug);
      expect(hug.isTakeoverType, isTrue);
      expect(hug.viewedAt, isNull);

      final imHere = CoupleInteraction.fromJson({
        'id': 'i2',
        'couple_id': 'c1',
        'sender_id': 'u1',
        'receiver_id': 'u2',
        'interaction_type': 'im_here',
        'created_at': '2026-11-30T10:00:00Z',
        'viewed_at': '2026-11-30T10:01:00Z',
      });
      expect(imHere.interactionType, InteractionType.imHere);
      expect(imHere.isTakeoverType, isFalse);
      expect(imHere.viewedAt, isNotNull);
    });
  });
}
