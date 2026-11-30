import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

/// Valid frozen IDs from `docs/CONTRACTS.md`.
const Set<String> kValidAvatars = {'boy', 'girl'};
const Set<String> kValidActivities = {
  'studying',
  'at_work',
  'working',
  'break',
  'sleeping',
  'relaxing',
};
const Set<String> kValidMoods = {
  'normal',
  'happy',
  'calm',
  'sad',
  'upset',
  'missing_you',
};

class SyncResult {
  const SyncResult({
    required this.syncedCount,
    required this.flutterDir,
    required this.iosDir,
    required this.androidDir,
  });

  final int syncedCount;
  final String flutterDir;
  final String iosDir;
  final String androidDir;
}

class CharacterAssetValidator {
  CharacterAssetValidator._();

  /// Validates a source filename relative to its subfolder (`boy`, `girl`, `together`).
  static bool isValidSourceFilename({
    required String folder,
    required String filename,
  }) {
    if (!filename.endsWith('.png')) return false;
    final stem = filename.substring(0, filename.length - 4);

    if (folder == 'together') {
      if (!stem.startsWith('together_')) return false;
      final activity = stem.substring('together_'.length);
      return kValidActivities.contains(activity);
    }

    if (!kValidAvatars.contains(folder)) return false;
    if (stem == '${folder}_base') return true;

    final prefix = '${folder}_';
    if (!stem.startsWith(prefix)) return false;
    final remainder = stem.substring(prefix.length);

    for (final activity in kValidActivities) {
      final actPrefix = '${activity}_';
      if (remainder.startsWith(actPrefix)) {
        final mood = remainder.substring(actPrefix.length);
        return kValidMoods.contains(mood);
      }
    }
    return false;
  }

  static bool isValidSceneKey(String key) {
    if (key.startsWith('together_')) {
      return isValidSourceFilename(folder: 'together', filename: '$key.png');
    }
    for (final avatar in kValidAvatars) {
      if (key.startsWith('${avatar}_')) {
        return isValidSourceFilename(folder: avatar, filename: '$key.png');
      }
    }
    return false;
  }
}

class CharacterAssetSync {
  CharacterAssetSync._();

  static const int flutterSize = 512;
  static const int widgetSize = 256;

  static Future<SyncResult> runSync(
    Directory projectRoot, {
    bool dryRun = false,
  }) async {
    final sourceRoot = Directory(
      '${projectRoot.path}${Platform.pathSeparator}assets${Platform.pathSeparator}characters${Platform.pathSeparator}source',
    );
    final manifestFile = File(
      '${projectRoot.path}${Platform.pathSeparator}assets${Platform.pathSeparator}characters${Platform.pathSeparator}manifest.json',
    );
    final flutterOutDir = Directory(
      '${projectRoot.path}${Platform.pathSeparator}assets${Platform.pathSeparator}characters${Platform.pathSeparator}rendered',
    );
    final iosOutDir = Directory(
      '${projectRoot.path}${Platform.pathSeparator}ios${Platform.pathSeparator}BetweenUsWidget${Platform.pathSeparator}Assets.xcassets',
    );
    final androidOutDir = Directory(
      '${projectRoot.path}${Platform.pathSeparator}android${Platform.pathSeparator}app${Platform.pathSeparator}src${Platform.pathSeparator}main${Platform.pathSeparator}res${Platform.pathSeparator}drawable-nodpi',
    );

    if (!manifestFile.existsSync()) {
      throw StateError('Missing manifest.json at ${manifestFile.path}');
    }
    if (!sourceRoot.existsSync()) {
      throw StateError('Missing source directory at ${sourceRoot.path}');
    }

    // 1. Validate every file inside source/{boy,girl,together}
    final discoveredSources = <String>{};
    for (final folder in ['boy', 'girl', 'together']) {
      final subDir = Directory(
        '${sourceRoot.path}${Platform.pathSeparator}$folder',
      );
      if (!subDir.existsSync()) {
        throw StateError('Missing source subfolder: ${subDir.path}');
      }
      for (final entity in subDir.listSync().whereType<File>()) {
        final name = entity.uri.pathSegments.last;
        if (!CharacterAssetValidator.isValidSourceFilename(
          folder: folder,
          filename: name,
        )) {
          throw FormatException(
            'Invalid character filename "$folder/$name" against CONTRACTS.md',
          );
        }
        discoveredSources.add('$folder/$name');
      }
    }

    // 2. Parse and validate manifest.json
    final manifestJson =
        jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    final rawScenes = manifestJson['scenes'] as List<dynamic>? ?? [];
    if (rawScenes.isEmpty) {
      throw FormatException('manifest.json contains no scenes');
    }

    if (!dryRun) {
      flutterOutDir.createSync(recursive: true);
      iosOutDir.createSync(recursive: true);
      androidOutDir.createSync(recursive: true);

      // Write root Xcode Assets.xcassets Contents.json
      final rootContents = File(
        '${iosOutDir.path}${Platform.pathSeparator}Contents.json',
      );
      rootContents.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'info': {'author': 'xcode', 'version': 1},
        }),
      );
    }

    final updatedScenes = <Map<String, dynamic>>[];

    for (final item in rawScenes) {
      final scene = Map<String, dynamic>.from(item as Map);
      final key = scene['key'] as String? ?? '';
      final sourceRel = scene['source'] as String? ?? '';

      if (!CharacterAssetValidator.isValidSceneKey(key)) {
        throw FormatException('Invalid manifest scene key: "$key"');
      }
      if (!discoveredSources.contains(sourceRel)) {
        throw StateError(
          'Manifest scene "$key" references missing source "$sourceRel"',
        );
      }

      final sourceFile = File(
        '${sourceRoot.path}${Platform.pathSeparator}${sourceRel.replaceAll('/', Platform.pathSeparator)}',
      );
      final sourceBytes = sourceFile.readAsBytesSync();
      final decoded = img.decodePng(sourceBytes);
      if (decoded == null) {
        throw FormatException('Failed to decode PNG: ${sourceFile.path}');
      }

      final digest = sha256.convert(sourceBytes).toString().substring(0, 16);
      scene['hash'] = digest;
      updatedScenes.add(scene);

      if (!dryRun) {
        final rendered512 = decoded.width == flutterSize &&
                decoded.height == flutterSize
            ? decoded
            : img.copyResize(
                decoded,
                width: flutterSize,
                height: flutterSize,
                interpolation: img.Interpolation.average,
              );
        final widget256 = decoded.width == widgetSize &&
                decoded.height == widgetSize
            ? decoded
            : img.copyResize(
                decoded,
                width: widgetSize,
                height: widgetSize,
                interpolation: img.Interpolation.average,
              );

        final png512 = img.encodePng(rendered512);
        final png256 = img.encodePng(widget256);

        // Flutter 512x512
        File(
          '${flutterOutDir.path}${Platform.pathSeparator}$key.png',
        ).writeAsBytesSync(png512);

        // Android 256x256 drawable-nodpi
        File(
          '${androidOutDir.path}${Platform.pathSeparator}$key.png',
        ).writeAsBytesSync(png256);

        // iOS WidgetKit 256x256 .imageset
        final imageSetDir = Directory(
          '${iosOutDir.path}${Platform.pathSeparator}$key.imageset',
        )..createSync(recursive: true);
        File(
          '${imageSetDir.path}${Platform.pathSeparator}$key.png',
        ).writeAsBytesSync(png256);
        File(
          '${imageSetDir.path}${Platform.pathSeparator}Contents.json',
        ).writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert({
            'images': [
              {'filename': '$key.png', 'idiom': 'universal', 'scale': '1x'},
              {'idiom': 'universal', 'scale': '2x'},
              {'idiom': 'universal', 'scale': '3x'},
            ],
            'info': {'author': 'xcode', 'version': 1},
          }),
        );
      }
    }

    if (!dryRun) {
      manifestJson['scenes'] = updatedScenes;
      manifestFile.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(manifestJson)}\n',
      );
    }

    return SyncResult(
      syncedCount: updatedScenes.length,
      flutterDir: flutterOutDir.path,
      iosDir: iosOutDir.path,
      androidDir: androidOutDir.path,
    );
  }
}

Future<void> main(List<String> args) async {
  final dryRun = args.contains('--dry-run');
  try {
    final result = await CharacterAssetSync.runSync(
      Directory.current,
      dryRun: dryRun,
    );
    final verb = dryRun ? 'validated' : 'synced';
    stdout.writeln('✓ ${result.syncedCount} scenes $verb');
    if (!dryRun) {
      stdout.writeln('  Flutter 512x512: ${result.flutterDir}');
      stdout.writeln('  iOS 256x256:     ${result.iosDir}');
      stdout.writeln('  Android 256x256: ${result.androidDir}');
    }
  } catch (e) {
    stderr.writeln('✗ Asset sync failed: $e');
    exitCode = 1;
  }
}
