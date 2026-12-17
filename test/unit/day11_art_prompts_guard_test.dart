import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final artPromptsFile = File('docs/art/ART_PROMPTS.md');

  late String doc;
  late String paletteBlock;

  setUpAll(() {
    expect(
      artPromptsFile.existsSync(),
      isTrue,
      reason: 'docs/art/ART_PROMPTS.md must exist at repo root',
    );
    doc = artPromptsFile.readAsStringSync();

    final paletteMatch = RegExp(
      r'### `PALETTE_LOCK`[^\n]*\r?\n+```js\r?\n([\s\S]*?)\r?\n```',
    ).firstMatch(doc);
    expect(
      paletteMatch,
      isNotNull,
      reason: 'PALETTE_LOCK js code block must exist in docs/art/ART_PROMPTS.md',
    );
    paletteBlock = paletteMatch!.group(1)!;
  });

  group('ART_PROMPTS.md consistency guards', () {
    test('every HEX color outside PALETTE_LOCK exists inside PALETTE_LOCK', () {
      final hexRegex = RegExp(r'#[0-9A-Fa-f]{6}\b');
      final approvedHexes = hexRegex
          .allMatches(paletteBlock)
          .map((m) => m.group(0)!.toUpperCase())
          .toSet();

      expect(approvedHexes, isNotEmpty);

      final withoutPaletteBlock = doc.replaceFirst(paletteBlock, '');
      final externalHexes = hexRegex
          .allMatches(withoutPaletteBlock)
          .map((m) => m.group(0)!.toUpperCase())
          .toSet();

      expect(externalHexes, isNotEmpty);
      final unapproved = externalHexes.difference(approvedHexes);
      expect(
        unapproved,
        isEmpty,
        reason: 'Found HEX values outside PALETTE_LOCK: $unapproved',
      );
    });

    test('OUTFIT_PALETTE excludes hijab keys and SIGNATURE_PALETTE includes girlHijab', () {
      final outfitMatch = RegExp(
        r'const OUTFIT_PALETTE\s*=\s*\{([\s\S]*?)\};',
      ).firstMatch(paletteBlock);
      final signatureMatch = RegExp(
        r'const SIGNATURE_PALETTE\s*=\s*\{([\s\S]*?)\};',
      ).firstMatch(paletteBlock);

      expect(outfitMatch, isNotNull);
      expect(signatureMatch, isNotNull);

      final outfitBody = outfitMatch!.group(1)!;
      final signatureBody = signatureMatch!.group(1)!;

      expect(outfitBody, isNot(contains('girlHijab')));
      expect(outfitBody, isNot(contains('hijabCloth')));
      expect(signatureBody, contains('girlHijab'));
    });

    test('IDENTITY_LOCK sections contain zero garment or garment-color terms', () {
      final boyMatch = RegExp(
        r'### `IDENTITY_LOCK_BOY`[\s\S]*?(?=### `IDENTITY_LOCK_GIRL`)',
      ).firstMatch(doc);
      final girlMatch = RegExp(
        r'### `IDENTITY_LOCK_GIRL`[\s\S]*?(?=### `CONSISTENCY_RULES`)',
      ).firstMatch(doc);

      expect(boyMatch, isNotNull);
      expect(girlMatch, isNotNull);

      final forbiddenTerms = <String>[
        'burgundy',
        'maroon',
        'cream',
        'light-gray',
        'midnight-purple',
        'hoodie',
        'sweater',
        'skirt',
        'sneakers',
        'pants',
      ];

      for (final entry in <String, String>{
        'IDENTITY_LOCK_BOY': boyMatch!.group(0)!,
        'IDENTITY_LOCK_GIRL': girlMatch!.group(0)!,
      }.entries) {
        for (final term in forbiddenTerms) {
          final pattern = RegExp('\\b${RegExp.escape(term)}\\b', caseSensitive: false);
          expect(
            pattern.hasMatch(entry.value),
            isFalse,
            reason: '${entry.key} must not contain garment/color term "$term"',
          );
        }
      }
    });

    test('Generation-Ready prompts have zero unexpanded [MACRO] tokens and exact 25 Core + 7 Gestures = 32 count', () {
      final sceneMatches = RegExp(
        r'^### \d+\. `((?:boy_|girl_|together_)[a-z0-9_]+)\.png`',
        multiLine: true,
      ).allMatches(doc).toList();

      final sceneIds = sceneMatches.map((m) => m.group(1)!).toList();
      const gestureIds = <String>{
        'together_kiss_cheek',
        'together_kiss_cheek_girl',
        'together_kiss_head',
        'together_kiss_head_girl',
        'together_hug',
        'together_sad',
        'together_im_here',
      };

      final gestureCount = sceneIds.where(gestureIds.contains).length;
      final coreCount = sceneIds.length - gestureCount;

      expect(coreCount, 25, reason: 'Expected 25 Core scenes, found $coreCount');
      expect(gestureCount, 7, reason: 'Expected 7 Gesture scenes, found $gestureCount');
      expect(sceneIds.length, 32);

      final genReadyMatches = RegExp(
        r'\*\*Generation-Ready:\*\*\s*\r?\n+\s*>\s*([^\r\n]+)',
      ).allMatches(doc).toList();

      expect(
        genReadyMatches.length,
        32,
        reason: 'Expected 29 Generation-Ready prompts, found ${genReadyMatches.length}',
      );

      final macroTokenRegex = RegExp(r'\[[A-Z][A-Z0-9_]{2,}\]');
      for (var i = 0; i < genReadyMatches.length; i++) {
        final prompt = genReadyMatches[i].group(1)!;
        final macroMatches = macroTokenRegex.allMatches(prompt).map((m) => m.group(0)!).toList();
        expect(
          macroMatches,
          isEmpty,
          reason: 'Generation-Ready prompt #${i + 1} has unexpanded macro tokens: $macroMatches',
        );
      }
    });
  });
}
