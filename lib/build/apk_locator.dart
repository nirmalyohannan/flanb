import 'dart:io';
import 'package:path/path.dart' as p;
import 'build_config.dart';

class ApkLocator {
  /// Searches for the generated APK in the Flutter project build output.
  /// Returns the absolute path of the generated APK, or null if not found.
  static File? locate(
    String projectRoot,
    BuildConfig config, {
    DateTime? buildStartTime,
  }) {
    final searchDirs = [
      Directory(p.join(projectRoot, 'build', 'app', 'outputs', 'flutter-apk')),
      Directory(p.join(projectRoot, 'build', 'app', 'outputs', 'apk')),
    ];

    final List<File> apkCandidates = [];

    for (final dir in searchDirs) {
      if (!dir.existsSync()) continue;

      try {
        final entities = dir.listSync(recursive: true, followLinks: false);
        for (final entity in entities) {
          if (entity is File && entity.path.endsWith('.apk')) {
            // Exclude intermediate unaligned / unsigned / tmp apks if necessary
            final name = p.basename(entity.path).toLowerCase();
            if (name.contains('unaligned') || name.contains('unsigned')) {
              continue;
            }
            apkCandidates.add(entity);
          }
        }
      } catch (_) {}
    }

    if (apkCandidates.isEmpty) return null;

    // Filter by timestamp if provided (with 10-second margin of safety)
    final cutoffTime = buildStartTime?.subtract(const Duration(seconds: 10));
    final validCandidates = cutoffTime == null
        ? apkCandidates
        : apkCandidates.where((file) {
            try {
              return file.lastModifiedSync().isAfter(cutoffTime);
            } catch (_) {
              return true;
            }
          }).toList();

    if (validCandidates.isEmpty) {
      // Fall back to all candidates if timestamp filter excluded everything
      validCandidates.addAll(apkCandidates);
    }

    final modeStr = config.mode.name.toLowerCase();
    final flavorStr = config.flavor?.toLowerCase();
    final targetAbi = config.abi.androidAbiName?.toLowerCase();
    const knownAbis = ['arm64-v8a', 'armeabi-v7a', 'armeabi', 'x86_64', 'x86'];

    // Score candidates based on match relevance, using mtime only as a tiebreaker.
    File? bestMatch;
    int highestScore = -999999;
    DateTime bestModified = DateTime.fromMillisecondsSinceEpoch(0);

    for (final file in validCandidates) {
      final name = p.basename(file.path).toLowerCase();
      int score = 0;

      if (name.contains(modeStr)) score += 20;
      if (flavorStr != null && flavorStr.isNotEmpty) {
        if (name.contains(flavorStr)) score += 40;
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

      if (name.startsWith('app-')) score += 5;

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
