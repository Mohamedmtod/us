import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../../tool/sync_character_assets.dart';

void main() {
  group('CharacterAssetValidator', () {
    test('accepts valid boy, girl, and together filenames', () {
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
    });
  });

  group('CharacterAssetSync pipeline', () {
    test('validates repo manifest and outputs 512x512 & 256x256 PNGs', () async {
      final root = Directory.current;
      final result = await CharacterAssetSync.runSync(root, dryRun: true);
      expect(result.syncedCount, 22);

      final manifestFile = File('assets/characters/manifest.json');
      final manifest =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      final scenes = manifest['scenes'] as List<dynamic>;
      expect(scenes, hasLength(22));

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
  });
}
