import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

enum ProjectType {
  flutter,
  android,
  customFile,
}

class ProjectDetector {
  /// Detects the project type for the given directory path.
  /// First checks if it is a valid Flutter project.
  /// If not, checks if it is a valid Native Android project.
  /// Returns null if neither is detected.
  static ProjectType? detect([String? directoryPath]) {
    final path = directoryPath ?? Directory.current.path;

    if (isFlutterProject(path)) {
      return ProjectType.flutter;
    }

    if (isAndroidProject(path)) {
      return ProjectType.android;
    }

    return null;
  }

  /// Checks if directory is a valid Flutter project.
  static bool isFlutterProject(String directoryPath) {
    final pubspecFile = File(p.join(directoryPath, 'pubspec.yaml'));
    if (!pubspecFile.existsSync()) return false;

    try {
      final content = pubspecFile.readAsStringSync();
      final doc = loadYaml(content);
      if (doc is YamlMap) {
        final deps = doc['dependencies'];
        if (deps is YamlMap && deps.containsKey('flutter')) {
          return true;
        }
        return doc.containsKey('flutter');
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Checks if directory is a valid Native Android project.
  static bool isAndroidProject(String directoryPath) {
    final hasAppDir = Directory(p.join(directoryPath, 'app')).existsSync();
    final hasBuildGradle = File(p.join(directoryPath, 'build.gradle')).existsSync() ||
        File(p.join(directoryPath, 'build.gradle.kts')).existsSync() ||
        File(p.join(directoryPath, 'settings.gradle')).existsSync() ||
        File(p.join(directoryPath, 'settings.gradle.kts')).existsSync();
    final hasAppBuildGradle = File(p.join(directoryPath, 'app', 'build.gradle')).existsSync() ||
        File(p.join(directoryPath, 'app', 'build.gradle.kts')).existsSync();

    final isNotFlutter = !isFlutterProject(directoryPath);

    return isNotFlutter && (hasAppDir || hasBuildGradle) && hasAppBuildGradle;
  }
}
