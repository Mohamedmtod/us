import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/shared/animations/celebration_burst.dart';
import 'package:between_us/shared/animations/interaction_moment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  testWidgets(
      'CelebrationBurst renders nothing when Reduce Motion is active (animate: false)',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const CelebrationBurst(
          animate: false,
          playOnceId: 'burst_rm_off',
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(CelebrationBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'CelebrationBurst plays once for playOnceId and does not replay on rebuild with same id',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const CelebrationBurst(
          animate: true,
          playOnceId: 'burst_id_1',
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.descendant(
        of: find.byType(CelebrationBurst),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );

    // Finish the 900ms burst animation.
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.descendant(
        of: find.byType(CelebrationBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );

    // Rebuilding with the exact same playOnceId must NOT restart the burst.
    await tester.pumpWidget(
      _wrap(
        const CelebrationBurst(
          animate: true,
          playOnceId: 'burst_id_1',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.descendant(
        of: find.byType(CelebrationBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );

    // Changing playOnceId plays a fresh burst cleanly.
    await tester.pumpWidget(
      _wrap(
        const CelebrationBurst(
          animate: true,
          playOnceId: 'burst_id_2',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.descendant(
        of: find.byType(CelebrationBurst),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'InteractionMomentStage triggers CelebrationBurst only for MomentKind.accept with animate: true',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const InteractionMomentStage(
          type: InteractionType.hug,
          kind: MomentKind.accept,
          animate: true,
          playOnceId: 'moment_accept_1',
          boy: SizedBox(width: 40, height: 40),
          girl: SizedBox(width: 40, height: 40),
        ),
      ),
    );
    expect(find.byType(CelebrationBurst), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));

    await tester.pumpWidget(
      _wrap(
        const InteractionMomentStage(
          type: InteractionType.hug,
          kind: MomentKind.reject,
          animate: true,
          playOnceId: 'moment_reject_1',
          boy: SizedBox(width: 40, height: 40),
          girl: SizedBox(width: 40, height: 40),
        ),
      ),
    );
    expect(find.byType(CelebrationBurst), findsNothing);
    await tester.pump(const Duration(milliseconds: 1200));
  });
}
