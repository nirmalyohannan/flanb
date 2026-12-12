import 'dart:io';
import 'package:flanb/build/apk_locator.dart';
import 'package:flanb/build/build_config.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('ApkLocator', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('flanb_apk_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('locates flavored release APK correctly', () {
      final apkDir = Directory(p.join(tempDir.path, 'build', 'app', 'outputs', 'flutter-apk'))
        ..createSync(recursive: true);

      File(p.join(apkDir.path, 'app-dev-release.apk')).writeAsStringSync('apk1');
      File(p.join(apkDir.path, 'app-staging-release.apk')).writeAsStringSync('apk2');

      final config = BuildConfig(
        flavor: 'staging',
        mode: BuildMode.release,
      );

      final located = ApkLocator.locate(tempDir.path, config);
      expect(located, isNotNull);
      expect(p.basename(located!.path), equals('app-staging-release.apk'));
    });

    test('flavor and mode score outweigh older/newer timestamp differences', () async {
      final apkDir = Directory(p.join(tempDir.path, 'build', 'app', 'outputs', 'flutter-apk'))
        ..createSync(recursive: true);

      final staging = File(p.join(apkDir.path, 'app-staging-release.apk'))..writeAsStringSync('staging');
      staging.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 2)));

      final dev = File(p.join(apkDir.path, 'app-dev-release.apk'))..writeAsStringSync('dev');
      dev.setLastModifiedSync(DateTime.now());

      final config = BuildConfig(
        flavor: 'staging',
        mode: BuildMode.release,
      );

      final located = ApkLocator.locate(tempDir.path, config);
      expect(located, isNotNull);
      expect(p.basename(located!.path), equals('app-staging-release.apk'));
    });

    test('prefers matching ABI or universal APK over mismatched split ABIs', () {
      final apkDir = Directory(p.join(tempDir.path, 'build', 'app', 'outputs', 'flutter-apk'))
        ..createSync(recursive: true);

      File(p.join(apkDir.path, 'app-armeabi-v7a-release.apk')).writeAsStringSync('arm32');
      File(p.join(apkDir.path, 'app-arm64-v8a-release.apk')).writeAsStringSync('arm64');
      File(p.join(apkDir.path, 'app-release.apk')).writeAsStringSync('universal');

      final arm64Located = ApkLocator.locate(
        tempDir.path,
        const BuildConfig(mode: BuildMode.release, abi: BuildAbi.arm64V8a),
      );
      expect(p.basename(arm64Located!.path), equals('app-arm64-v8a-release.apk'));

      final universalLocated = ApkLocator.locate(
        tempDir.path,
        const BuildConfig(mode: BuildMode.release, abi: BuildAbi.universal),
      );
      expect(p.basename(universalLocated!.path), equals('app-release.apk'));
    });
  });
}
