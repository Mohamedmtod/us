import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/errors/error_messages.dart';
import 'package:between_us/core/errors/exceptions.dart';
import 'package:between_us/core/localization/l10n/app_localizations_ar.dart';
import 'package:between_us/core/localization/l10n/app_localizations_en.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';

CoupleInteraction _makeInteraction({
  required String id,
  required String senderId,
  required String receiverId,
  InteractionType type = InteractionType.kiss,
  InteractionRequestStatus status = InteractionRequestStatus.sent,
  DateTime? createdAt,
  DateTime? respondedAt,
  KissVariant? variant,
}) {
  return CoupleInteraction(
    id: id,
    coupleId: 'couple-1',
    senderId: senderId,
    receiverId: receiverId,
    interactionType: type,
    createdAt: createdAt ?? DateTime.now().toUtc(),
    status: status,
    respondedAt: respondedAt,
    variant: variant,
  );
}

void main() {
  group('InteractionRequestStatus & KissVariant & isRequestable', () {
    test('isRequestable is true only for kiss and hug', () {
      expect(InteractionType.kiss.isRequestable, isTrue);
      expect(InteractionType.hug.isRequestable, isTrue);
      expect(InteractionType.cheerUp.isRequestable, isFalse);
      expect(InteractionType.imHere.isRequestable, isFalse);
      expect(InteractionType.thinkingOfYou.isRequestable, isFalse);
      expect(InteractionType.goodNight.isRequestable, isFalse);
    });

    test('CoupleInteraction.fromJson parses status, responded_at, variant', () {
      final model = CoupleInteraction.fromJson({
        'id': 'i-1',
        'couple_id': 'c-1',
        'sender_id': 'u-1',
        'receiver_id': 'u-2',
        'interaction_type': 'kiss',
        'created_at': '2026-12-08T10:00:00.000Z',
        'viewed_at': null,
        'status': 'accepted',
        'responded_at': '2026-12-08T10:01:00.000Z',
        'variant': 'cheek',
      });

      expect(model.status, InteractionRequestStatus.accepted);
      expect(model.respondedAt, DateTime.utc(2026, 12, 8, 10, 1));
      expect(model.variant, KissVariant.cheek);

      final copied = model.copyWith(
        status: InteractionRequestStatus.rejected,
        variant: KissVariant.head,
      );
      expect(copied.status, InteractionRequestStatus.rejected);
      expect(copied.variant, KissVariant.head);
      expect(copied.id, 'i-1');
    });
  });

  group('pendingIncomingRequestProvider (FIFO + 24h)', () {
    test('returns oldest valid incoming requestable interaction', () {
      final now = DateTime.now().toUtc();
      final older = _makeInteraction(
        id: 'older',
        senderId: 'partner',
        receiverId: 'me',
        type: InteractionType.hug,
        createdAt: now.subtract(const Duration(minutes: 30)),
      );
      final newer = _makeInteraction(
        id: 'newer',
        senderId: 'partner',
        receiverId: 'me',
        type: InteractionType.kiss,
        variant: KissVariant.head,
        createdAt: now.subtract(const Duration(minutes: 5)),
      );
      final expired = _makeInteraction(
        id: 'expired',
        senderId: 'partner',
        receiverId: 'me',
        type: InteractionType.kiss,
        createdAt: now.subtract(const Duration(hours: 25)),
      );
      final alreadyResponded = _makeInteraction(
        id: 'responded',
        senderId: 'partner',
        receiverId: 'me',
        type: InteractionType.kiss,
        status: InteractionRequestStatus.accepted,
        respondedAt: now.subtract(const Duration(minutes: 40)),
        createdAt: now.subtract(const Duration(minutes: 45)),
      );
      final outgoing = _makeInteraction(
        id: 'outgoing',
        senderId: 'me',
        receiverId: 'partner',
        type: InteractionType.kiss,
        createdAt: now.subtract(const Duration(minutes: 50)),
      );
      final nonRequestable = _makeInteraction(
        id: 'cheer',
        senderId: 'partner',
        receiverId: 'me',
        type: InteractionType.cheerUp,
        createdAt: now.subtract(const Duration(minutes: 55)),
      );

      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('me'),
          interactionsProvider.overrideWith(
            (ref) => Stream.value([
              newer,
              expired,
              alreadyResponded,
              outgoing,
              nonRequestable,
              older,
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Pump stream
      container.listen(interactionsProvider, (_, _) {});
      return Future<void>.delayed(Duration.zero).then((_) {
        final pending = container.read(pendingIncomingRequestProvider);
        expect(pending?.id, 'older');
      });
    });

    test('localizedErrorMessage maps request expired in EN and AR', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();
      final err = CoupleException('interactions: request expired');

      expect(localizedErrorMessage(en, err), en.interactionRequestExpired);
      expect(localizedErrorMessage(ar, err), ar.interactionRequestExpired);
    });
  });
}
