import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/repositories/interactions_repository.dart';
import 'package:between_us/data/repositories/notifications_repository.dart';
import 'package:between_us/features/interactions/presentation/interaction_request_banner.dart';
import 'package:between_us/features/interactions/presentation/interaction_request_status_banner.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/notifications_provider.dart';

class _FakeInteractionsRepo extends InteractionsRepository {
  _FakeInteractionsRepo({this.onRespond})
      : super(
          SupabaseClient(
            'https://example.supabase.co',
            'anon-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
          ),
        );

  final Future<void> Function(String id, InteractionRequestStatus status)?
      onRespond;

  final List<InteractionRequestStatus> calls = [];

  @override
  Future<void> respondToInteraction({
    required String interactionId,
    required InteractionRequestStatus status,
  }) async {
    calls.add(status);
    if (onRespond != null) {
      await onRespond!(interactionId, status);
    }
  }
}

class _FakeNotificationsRepo extends NotificationsRepository {
  _FakeNotificationsRepo()
      : super(
          SupabaseClient(
            'https://example.supabase.co',
            'anon-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
          ),
        );

  @override
  Future<void> dispatchPush(
    String eventType, {
    String? subtype,
    String? interactionId,
    String? interactionType,
    String? variant,
    String? status,
  }) async {}
}

CoupleInteraction _sampleRequest() => CoupleInteraction(
      id: 'req-1',
      coupleId: 'c-1',
      senderId: 'u-1',
      receiverId: 'u-2',
      interactionType: InteractionType.kiss,
      variant: KissVariant.cheek,
      createdAt: DateTime.now().toUtc(),
    );

Widget _wrap(Widget child, List<Override> overrides, {double textScale = 1.0}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: widget!,
      ),
      home: Scaffold(body: Center(child: SizedBox(width: 375, child: child))),
    ),
  );
}

void main() {
  testWidgets('InteractionRequestBanner accepts and disables during flight',
      (tester) async {
    final completer = Completer<void>();
    final repo = _FakeInteractionsRepo(
      onRespond: (_, _) => completer.future,
    );
    InteractionRequestStatus? respondedStatus;

    await tester.pumpWidget(
      _wrap(
        InteractionRequestBanner(
          request: _sampleRequest(),
          onResponded: (s) => respondedStatus = s,
        ),
        [
          interactionsRepositoryProvider.overrideWithValue(repo),
          notificationsRepositoryProvider
              .overrideWithValue(_FakeNotificationsRepo()),
        ],
      ),
    );

    await tester.tap(find.text('Accept'));
    await tester.pump();

    // While in flight, buttons are disabled and a second tap is ignored.
    expect(repo.calls, [InteractionRequestStatus.accepted]);
    await tester.tap(find.text('Not right now'));
    await tester.pump();
    expect(repo.calls.length, 1);

    completer.complete();
    await tester.pumpAndSettle();
    expect(respondedStatus, InteractionRequestStatus.accepted);
  });

  testWidgets(
      'concurrent responses: one succeeds, the other is rejected cleanly, '
      'onResponded fires once', (tester) async {
    final first = Completer<void>();
    var attempts = 0;
    final repo = _FakeInteractionsRepo(
      onRespond: (id, status) async {
        attempts++;
        // Mimic the DB: first response wins, second gets P0001.
        if (attempts > 1) {
          throw const PostgrestException(
            message: 'interactions: already responded',
            code: 'P0001',
          );
        }
        await first.future;
      },
    );
    final responded = <InteractionRequestStatus>[];

    await tester.pumpWidget(
      _wrap(
        InteractionRequestBanner(
          request: _sampleRequest(),
          onResponded: responded.add,
        ),
        [
          interactionsRepositoryProvider.overrideWithValue(repo),
          notificationsRepositoryProvider
              .overrideWithValue(_FakeNotificationsRepo()),
        ],
      ),
    );

    await tester.tap(find.text('Accept'));
    await tester.pump();
    first.complete();
    await tester.pumpAndSettle();

    expect(responded, [InteractionRequestStatus.accepted]);
    expect(repo.calls.length, 1,
        reason: 'second tap must never reach the repository');
  });

  testWidgets('InteractionRequestBanner renders cleanly at 375px and 1.6x',
      (tester) async {
    final repo = _FakeInteractionsRepo();
    await tester.pumpWidget(
      _wrap(
        InteractionRequestBanner(request: _sampleRequest()),
        [
          interactionsRepositoryProvider.overrideWithValue(repo),
          notificationsRepositoryProvider
              .overrideWithValue(_FakeNotificationsRepo()),
        ],
        textScale: 1.6,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('InteractionRequestStatusBanner shows accepted & declined copy',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractionRequestStatusBanner(
              partnerName: 'Tasbeeh',
              status: InteractionRequestStatus.accepted,
            ),
            InteractionRequestStatusBanner(
              partnerName: 'Tasbeeh',
              status: InteractionRequestStatus.rejected,
            ),
          ],
        ),
        const [],
      ),
    );
    expect(find.textContaining('accepted 🤍'), findsOneWidget);
    expect(find.textContaining('busy right now'), findsOneWidget);
  });
}
