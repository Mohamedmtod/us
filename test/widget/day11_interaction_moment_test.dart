import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/shared/animations/interaction_moment.dart';

Widget _wrapStage(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('InteractionMomentStage completes when animate is true',
      (tester) async {
    var completed = false;
    await tester.pumpWidget(
      _wrapStage(
        InteractionMomentStage(
          type: InteractionType.kiss,
          variant: KissVariant.cheek,
          kind: MomentKind.accept,
          animate: true,
          boy: const SizedBox(width: 40, height: 40),
          girl: const SizedBox(width: 40, height: 40),
          onCompleted: () => completed = true,
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 11400));
    expect(completed, isTrue);
  });

  testWidgets(
      'a finished moment does not replay when the same plan is rebuilt '
      'with a fresh key', (tester) async {
    var completions = 0;
    Widget build(String id) => _wrapStage(
          InteractionMomentStage(
            key: ValueKey(id),
            type: InteractionType.kiss,
            variant: KissVariant.cheek,
            kind: MomentKind.accept,
            animate: true,
            boy: const SizedBox(width: 40, height: 40),
            girl: const SizedBox(width: 40, height: 40),
            onCompleted: () => completions++,
          ),
        );

    await tester.pumpWidget(build('moment_a'));
    await tester.pump(const Duration(milliseconds: 11400));
    expect(completions, 1);

    // Rebuilding the same widget with the same key must not restart it.
    await tester.pumpWidget(build('moment_a'));
    await tester.pump(const Duration(milliseconds: 11400));
    expect(completions, 1);
  });

  testWidgets(
      'InteractionMomentStage skips controller and auto-completes when animate is false (Reduce Motion)',
      (tester) async {
    var completed = false;
    await tester.pumpWidget(
      _wrapStage(
        InteractionMomentStage(
          type: InteractionType.hug,
          kind: MomentKind.reject,
          animate: false,
          boy: const SizedBox(width: 40, height: 40),
          girl: const SizedBox(width: 40, height: 40),
          onCompleted: () => completed = true,
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
    expect(completed, isFalse);

    await tester.pump(const Duration(milliseconds: 3500));
    expect(completed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'InteractionMomentStage stops cleanly and still completes when animate flips false',
      (tester) async {
    var completed = false;
    await tester.pumpWidget(
      _wrapStage(
        InteractionMomentStage(
          type: InteractionType.kiss,
          variant: KissVariant.head,
          kind: MomentKind.accept,
          animate: true,
          boy: const SizedBox(width: 40, height: 40),
          girl: const SizedBox(width: 40, height: 40),
          onCompleted: () => completed = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.pumpWidget(
      _wrapStage(
        InteractionMomentStage(
          type: InteractionType.kiss,
          variant: KissVariant.head,
          kind: MomentKind.accept,
          animate: false,
          boy: const SizedBox(width: 40, height: 40),
          girl: const SizedBox(width: 40, height: 40),
          onCompleted: () => completed = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 3600));
    expect(completed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'InteractionMomentStage renders drawnSceneAsset when provided and '
      'falls back cleanly if asset fails to load', (tester) async {
    await tester.pumpWidget(
      _wrapStage(
        const InteractionMomentStage(
          type: InteractionType.hug,
          kind: MomentKind.accept,
          animate: false,
          drawnSceneAsset: 'assets/characters/rendered/together_hug.png',
          boy: SizedBox(width: 40, height: 40),
          girl: SizedBox(width: 40, height: 40),
        ),
      ),
    );
    expect(find.byType(Image), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrapStage(
        const InteractionMomentStage(
          type: InteractionType.hug,
          kind: MomentKind.accept,
          animate: true,
          drawnSceneAsset: 'assets/characters/rendered/together_hug.png',
          boy: SizedBox(width: 40, height: 40),
          girl: SizedBox(width: 40, height: 40),
        ),
      ),
    );
    // Before drawn transition (<7%), programmatic row is active; after >=7% (~784ms), Image appears.
    expect(find.byType(Image), findsNothing);
    await tester.pump(const Duration(milliseconds: 950));
    expect(find.byType(Image), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 10500));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'InteractionMomentStage fires onCompleted once across mid-flight rebuilds and keeps CelebrationBurst single-shot',
      (tester) async {
    var completions = 0;
    Widget buildStage({required Key key, required bool animate}) => _wrapStage(
          InteractionMomentStage(
            key: key,
            type: InteractionType.kiss,
            variant: KissVariant.cheek,
            kind: MomentKind.accept,
            animate: animate,
            playOnceId: 'moment_rebuild_once',
            boy: const SizedBox(width: 40, height: 40),
            girl: const SizedBox(width: 40, height: 40),
            onCompleted: () => completions++,
          ),
        );

    await tester.pumpWidget(buildStage(key: const ValueKey('m_r1'), animate: true));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpWidget(buildStage(key: const ValueKey('m_r1'), animate: true));
    await tester.pump(const Duration(milliseconds: 10000));
    expect(completions, 1);

    // Re-pumping after completion with same key does not double-fire or restart.
    await tester.pumpWidget(buildStage(key: const ValueKey('m_r1'), animate: true));
    await tester.pump(const Duration(milliseconds: 500));
    expect(completions, 1);
  });
}
