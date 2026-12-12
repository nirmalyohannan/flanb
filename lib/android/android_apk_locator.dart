import 'dart:io';
import 'package:path/path.dart' as p;
import '../build/build_config.dart';

class AndroidApkLocator {
  /// Locates the generated APK file for a Native Android project.
  /// Checks `app/build/outputs/apk/` recursively and scores candidates by flavor, mode, and ABI.
  static File? locate(
    String projectRoot, {
    String? flavor,
    required BuildMode mode,
    BuildAbi abi = BuildAbi.universal,
    DateTime? buildStartTime,
  }) {
    final apkDir = Directory(p.join(projectRoot, 'app', 'build', 'outputs', 'apk'));
    if (!apkDir.existsSync()) {
      return null;
    }

    final List<File> candidateApks = [];

    try {
      final entities = apkDir.listSync(recursive: true, followLinks: false);
      for (final entity in entities) {
        if (entity is File && entity.path.endsWith('.apk')) {
          final name = p.basename(entity.path).toLowerCase();
          if (name.contains('unaligned')) {
            continue;
          }
          candidateApks.add(entity);
        }
      }
    } catch (_) {
      return null;
    }

    if (candidateApks.isEmpty) {
      return null;
    }

    // Filter by build start time if provided
    List<File> validApks = candidateApks;
    if (buildStartTime != null) {
      final startTimeThreshold = buildStartTime.subtract(const Duration(seconds: 10));
      validApks = candidateApks.where((file) {
        try {
          return file.lastModifiedSync().isAfter(startTimeThreshold);
        } catch (_) {
          return true;
        }
      }).toList();
    }

    if (validApks.isEmpty) {
      validApks = candidateApks;
    }

    final modeStr = mode.name.toLowerCase();
    final flavorStr = flavor?.toLowerCase();
    final targetAbi = abi.androidAbiName?.toLowerCase();
    const knownAbis = ['arm64-v8a', 'armeabi-v7a', 'armeabi', 'x86_64', 'x86'];

    File? bestMatch;
    int highestScore = -999999;
    DateTime bestModified = DateTime.fromMillisecondsSinceEpoch(0);

    for (final file in validApks) {
      final relPath = p.relative(file.path, from: apkDir.path).toLowerCase();
      final name = p.basename(file.path).toLowerCase();
      int score = 0;

      if (relPath.contains(modeStr)) score += 20;
      if (flavorStr != null && flavorStr.isNotEmpty && relPath.contains(flavorStr)) {
        score += 40;
      }

      if (name.contains('unsigned')) {
        score -= 50;
      }

      final matchedKnownAbi = knownAbis.any((a) => name.contains(a));
      if (targetAbi == null) {
        if (name.contains('universal')) {
          score += 30;
        } else if (!matchedKnownAbi) {
          score += 25;
        } else {
          score -= 15;
        }
      } else {
        if (name.contains(targetAbi)) {
          score += 30;
        } else if (matchedKnownAbi) {
          score -= 20;
        }
      }

      DateTime modified = DateTime.fromMillisecondsSinceEpoch(0);
      try {
        modified = file.lastModifiedSync();
      } catch (_) {}

      if (score > highestScore || (score == highestScore && modified.isAfter(bestModified))) {
        highestScore = score;
        bestModified = modified;
        bestMatch = file;
      }
    }

    return bestMatch;
  }
}
