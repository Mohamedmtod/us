import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../../tool/sync_character_assets.dart';

void main() {
  group('CharacterAssetValidator', () {
    test('accepts valid boy, girl, together, and gesture filenames', () {
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'boy',
          filename: 'boy_base.png',
        ),
        isTrue,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'boy',
          filename: 'boy_studying_missing_you.png',
        ),
        isTrue,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'girl',
          filename: 'girl_at_work_normal.png',
        ),
        isTrue,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'together',
          filename: 'together_sleeping.png',
        ),
        isTrue,
      );
      for (final key in kValidGestureScenes) {
        expect(
          CharacterAssetValidator.isValidSourceFilename(
            folder: 'gestures',
            filename: '$key.png',
          ),
          isTrue,
        );
        expect(CharacterAssetValidator.isValidSceneKey(key), isTrue);
      }
    });

    test('rejects invalid filenames, unknown IDs, and mismatched folders', () {
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'boy',
          filename: 'girl_base.png',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'boy',
          filename: 'boy_busy_happy.png',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'together',
          filename: 'together_studying_happy.png',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'girl',
          filename: 'girl_base.jpg',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'gestures',
          filename: 'together_wave.png',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'gestures',
          filename: 'hug.png',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'gestures',
          filename: 'together_hug.jpg',
        ),
        isFalse,
      );
      expect(
        CharacterAssetValidator.isValidSourceFilename(
          folder: 'together',
          filename: 'together_hug.png',
        ),
        isFalse,
      );
    });
  });

  group('CharacterAssetSync pipeline', () {
    test('validates repo manifest and outputs 512x512 & 256x256 PNGs', () async {
      final root = Directory.current;
      final result = await CharacterAssetSync.runSync(root, dryRun: true);
      expect(result.syncedCount, greaterThanOrEqualTo(22));

      final manifestFile = File('assets/characters/manifest.json');
      final manifest =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      final scenes = manifest['scenes'] as List<dynamic>;
      expect(scenes.length, greaterThanOrEqualTo(22));

      final keys = scenes
          .map((raw) => (raw as Map<String, dynamic>)['key'] as String)
          .toSet();
      const base22 = {
        'boy_base',
        'boy_studying_normal',
        'boy_studying_missing_you',
        'boy_at_work_normal',
        'boy_working_normal',
        'boy_break_happy',
        'boy_break_sad',
        'boy_sleeping_calm',
        'boy_sleeping_missing_you',
        'boy_relaxing_happy',
        'girl_base',
        'girl_studying_normal',
        'girl_studying_missing_you',
        'girl_at_work_normal',
        'girl_working_normal',
        'girl_break_happy',
        'girl_break_sad',
        'girl_sleeping_calm',
        'girl_sleeping_missing_you',
        'girl_relaxing_happy',
        'together_studying',
        'together_sleeping',
      };
      expect(keys, containsAll(base22));

      for (final raw in scenes) {
        final key = (raw as Map<String, dynamic>)['key'] as String;

        final flutterPng = File('assets/characters/rendered/$key.png');
        expect(flutterPng.existsSync(), isTrue, reason: 'Missing $key in rendered');
        final decoded512 = img.decodePng(flutterPng.readAsBytesSync())!;
        expect(decoded512.width, 512);
        expect(decoded512.height, 512);

        final androidPng =
            File('android/app/src/main/res/drawable-nodpi/$key.png');
        expect(androidPng.existsSync(), isTrue, reason: 'Missing $key in Android');
        final decodedAndroid = img.decodePng(androidPng.readAsBytesSync())!;
        expect(decodedAndroid.width, 256);
        expect(decodedAndroid.height, 256);

        final iosPng =
            File('ios/BetweenUsWidget/Assets.xcassets/$key.imageset/$key.png');
        final iosContents = File(
          'ios/BetweenUsWidget/Assets.xcassets/$key.imageset/Contents.json',
        );
        expect(iosPng.existsSync(), isTrue, reason: 'Missing $key in iOS');
        expect(iosContents.existsSync(), isTrue);
        final decodedIos = img.decodePng(iosPng.readAsBytesSync())!;
        expect(decodedIos.width, 256);
        expect(decodedIos.height, 256);
      }
    });

    test('syncs and resizes an isolated temp workspace cleanly', () async {
      final tempDir = Directory.systemTemp.createTempSync('between_us_sync_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      Directory('${tempDir.path}/assets/characters/source/boy')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/girl')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/together')
          .createSync(recursive: true);

      final sample = img.Image(width: 64, height: 64);
      final bytes = img.encodePng(sample);
      File('${tempDir.path}/assets/characters/source/boy/boy_base.png')
          .writeAsBytesSync(bytes);

      File('${tempDir.path}/assets/characters/manifest.json').writeAsStringSync(
        jsonEncode({
          'version': 1,
          'scenes': [
            {
              'key': 'boy_base',
              'avatar': 'boy',
              'activity': null,
              'mood': null,
              'source': 'boy/boy_base.png',
              'hash': '',
            }
          ],
        }),
      );

      final result = await CharacterAssetSync.runSync(tempDir);
      expect(result.syncedCount, 1);

      final outFlutter = img.decodePng(
        File('${tempDir.path}/assets/characters/rendered/boy_base.png')
            .readAsBytesSync(),
      )!;
      expect(outFlutter.width, 512);
      expect(outFlutter.height, 512);

      final outAndroid = img.decodePng(
        File(
          '${tempDir.path}/android/app/src/main/res/drawable-nodpi/boy_base.png',
        ).readAsBytesSync(),
      )!;
      expect(outAndroid.width, 256);
      expect(outAndroid.height, 256);
    });

    test(
        'discovers optional gestures/*.png, registers manifest entries, '
        'and renders 512/256 outputs', () async {
      final tempDir = Directory.systemTemp.createTempSync('between_us_gest_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      Directory('${tempDir.path}/assets/characters/source/boy')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/girl')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/together')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/gestures')
          .createSync(recursive: true);

      final sample = img.Image(width: 64, height: 64, numChannels: 4);
      final bytes = img.encodePng(sample);
      File('${tempDir.path}/assets/characters/source/boy/boy_base.png')
          .writeAsBytesSync(bytes);
      for (final key in kValidGestureScenes) {
        File('${tempDir.path}/assets/characters/source/gestures/$key.png')
            .writeAsBytesSync(bytes);
      }

      final manifestFile =
          File('${tempDir.path}/assets/characters/manifest.json');
      manifestFile.writeAsStringSync(
        jsonEncode({
          'version': 1,
          'scenes': [
            {
              'key': 'boy_base',
              'avatar': 'boy',
              'activity': null,
              'mood': null,
              'source': 'boy/boy_base.png',
              'hash': '',
            }
          ],
        }),
      );

      final expectedCount = 1 + kValidGestureScenes.length;
      final dryResult = await CharacterAssetSync.runSync(tempDir, dryRun: true);
      expect(dryResult.syncedCount, expectedCount);
      final afterDryManifest =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      expect(afterDryManifest['scenes'] as List<dynamic>, hasLength(1));

      final result = await CharacterAssetSync.runSync(tempDir);
      expect(result.syncedCount, expectedCount);

      final updatedManifest =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      final updatedScenes = updatedManifest['scenes'] as List<dynamic>;
      expect(updatedScenes, hasLength(expectedCount));

      for (final key in kValidGestureScenes) {
        final entry = updatedScenes
            .cast<Map<String, dynamic>>()
            .firstWhere((s) => s['key'] == key);
        expect(entry['avatar'], 'together');
        expect(entry['activity'], isNull);
        expect(entry['mood'], isNull);
        expect(entry['gesture'], key.substring('together_'.length));
        expect(entry['source'], 'gestures/$key.png');
        expect((entry['hash'] as String).length, 16);

        final outFlutter = img.decodePng(
          File('${tempDir.path}/assets/characters/rendered/$key.png')
              .readAsBytesSync(),
        )!;
        expect(outFlutter.width, 512);
        expect(outFlutter.height, 512);

        final outAndroid = img.decodePng(
          File(
            '${tempDir.path}/android/app/src/main/res/drawable-nodpi/$key.png',
          ).readAsBytesSync(),
        )!;
        expect(outAndroid.width, 256);
        expect(outAndroid.height, 256);

        expect(
          File(
            '${tempDir.path}/ios/BetweenUsWidget/Assets.xcassets/$key.imageset/$key.png',
          ).existsSync(),
          isTrue,
        );
        expect(
          File(
            '${tempDir.path}/ios/BetweenUsWidget/Assets.xcassets/$key.imageset/Contents.json',
          ).existsSync(),
          isTrue,
        );
      }

      final postSyncDry =
          await CharacterAssetSync.runSync(tempDir, dryRun: true);
      expect(postSyncDry.syncedCount, expectedCount);
    });

    test('rejects invalid filename inside optional gestures folder', () async {
      final tempDir = Directory.systemTemp.createTempSync('between_us_badg_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      Directory('${tempDir.path}/assets/characters/source/boy')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/girl')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/together')
          .createSync(recursive: true);
      Directory('${tempDir.path}/assets/characters/source/gestures')
          .createSync(recursive: true);

      final bytes = img.encodePng(img.Image(width: 32, height: 32));
      File('${tempDir.path}/assets/characters/source/boy/boy_base.png')
          .writeAsBytesSync(bytes);
      File('${tempDir.path}/assets/characters/source/gestures/together_wave.png')
          .writeAsBytesSync(bytes);
      File('${tempDir.path}/assets/characters/manifest.json').writeAsStringSync(
        jsonEncode({
          'version': 1,
          'scenes': [
            {
              'key': 'boy_base',
              'avatar': 'boy',
              'activity': null,
              'mood': null,
              'source': 'boy/boy_base.png',
              'hash': '',
            }
          ],
        }),
      );

      await expectLater(
        () => CharacterAssetSync.runSync(tempDir, dryRun: true),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
