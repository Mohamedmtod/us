import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/shared/animations/interaction_moment.dart';
import 'package:between_us/shared/widgets/note_speech_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Hug/Kiss accept duration stays open past 5s and Skip completes immediately once',
      (tester) async {
    var completedCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: InteractionMomentStage(
              type: InteractionType.hug,
              kind: MomentKind.accept,
              animate: true,
              skipLabel: 'تخطي',
              playOnceId: 'hug_skip_1',
              boy: const SizedBox(width: 40, height: 40),
              girl: const SizedBox(width: 40, height: 40),
              onCompleted: () => completedCount++,
            ),
          ),
        ),
      ),
    );

    // Still playing well past 5 seconds (11.2s total).
    await tester.pump(const Duration(seconds: 5));
    expect(completedCount, 0);

    final skipBtn = find.byKey(const ValueKey('moment_skip_button'));
    expect(skipBtn, findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);

    await tester.tap(skipBtn);
    await tester.pump();
    expect(completedCount, 1);

    // Advancing past original duration must never double-fire onCompleted.
    await tester.pump(const Duration(seconds: 7));
    expect(completedCount, 1);
  });

  testWidgets('NoteSpeechBubble displays sender message under Reduce Motion',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: Center(
            child: NoteSpeechBubble(
              text: 'وحشتيني أوي 🤍',
              animate: false,
            ),
          ),
        ),
      ),
    );

    expect(find.text('وحشتيني أوي 🤍'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
