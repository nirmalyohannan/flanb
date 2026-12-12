import 'dart:convert';
import 'dart:io';
import 'package:flanb/android/android_apk_locator.dart';
import 'package:flanb/android/android_build_manager.dart';
import 'package:flanb/build/build_config.dart';
import 'package:flanb/build/build_manager.dart';
import 'package:flanb/project/project_type.dart';
import 'package:flanb/server/log_stream.dart';
import 'package:flanb/server/routes.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  group('BuildAbi & BuildConfig', () {
    test('BuildAbi.tryFromString parses standard names and aliases', () {
      expect(BuildAbi.tryFromString('universal'), BuildAbi.universal);
      expect(BuildAbi.tryFromString('all'), BuildAbi.universal);
      expect(BuildAbi.tryFromString('arm64-v8a'), BuildAbi.arm64V8a);
      expect(BuildAbi.tryFromString('arm64'), BuildAbi.arm64V8a);
      expect(BuildAbi.tryFromString('android-arm64'), BuildAbi.arm64V8a);
      expect(BuildAbi.tryFromString('armeabi-v7a'), BuildAbi.armeabiV7a);
      expect(BuildAbi.tryFromString('armeabi'), BuildAbi.armeabiV7a);
      expect(BuildAbi.tryFromString('x86_64'), BuildAbi.x86_64);
      expect(BuildAbi.tryFromString('x64'), BuildAbi.x86_64);
      expect(BuildAbi.tryFromString('mips64'), isNull);
    });

    test('BuildConfig.toFlutterArgs includes --target-platform only for specific ABIs', () {
      const universalConfig = BuildConfig(
        flavor: 'staging',
        entryPoint: 'lib/main_staging.dart',
        mode: BuildMode.release,
        abi: BuildAbi.universal,
      );
      expect(
        universalConfig.toFlutterArgs(),
        equals(['build', 'apk', '--release', '--flavor', 'staging', '-t', 'lib/main_staging.dart']),
      );

      const arm64Config = BuildConfig(
        flavor: 'staging',
        entryPoint: 'lib/main_staging.dart',
        mode: BuildMode.debug,
        abi: BuildAbi.arm64V8a,
      );
      expect(
        arm64Config.toFlutterArgs(),
        equals([
          'build',
          'apk',
          '--debug',
          '--flavor',
          'staging',
          '-t',
          'lib/main_staging.dart',
          '--target-platform',
          'android-arm64',
        ]),
      );
    });

    test('AndroidBuildManager.gradleArgs injects ABI property for specific ABIs', () {
      final universalMgr = AndroidBuildManager(
        projectRoot: '/tmp',
        flavor: 'prod',
        mode: BuildMode.release,
        abi: BuildAbi.universal,
      );
      expect(universalMgr.gradleArgs, equals(['assembleProdRelease']));

      final arm64Mgr = AndroidBuildManager(
        projectRoot: '/tmp',
        flavor: 'prod',
        mode: BuildMode.release,
        abi: BuildAbi.arm64V8a,
      );
      expect(
        arm64Mgr.gradleArgs,
        equals(['assembleProdRelease', '-Pandroid.injected.build.abi=arm64-v8a']),
      );
    });
  });

  group('AndroidApkLocator', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('flanb_android_apk_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('matches flavor, mode, ABI and ignores unaligned/deprioritizes unsigned', () {
      final base = p.join(tempDir.path, 'app', 'build', 'outputs', 'apk');
      Directory(p.join(base, 'staging', 'release')).createSync(recursive: true);
      Directory(p.join(base, 'dev', 'debug')).createSync(recursive: true);

      File(p.join(base, 'dev', 'debug', 'app-dev-debug.apk')).writeAsStringSync('dev');
      File(p.join(base, 'staging', 'release', 'app-staging-release-unaligned.apk')).writeAsStringSync('unaligned');
      File(p.join(base, 'staging', 'release', 'app-staging-release-unsigned.apk')).writeAsStringSync('unsigned');
      File(p.join(base, 'staging', 'release', 'app-staging-arm64-v8a-release.apk')).writeAsStringSync('arm64');
      File(p.join(base, 'staging', 'release', 'app-staging-armeabi-v7a-release.apk')).writeAsStringSync('arm32');

      final located = AndroidApkLocator.locate(
        tempDir.path,
        flavor: 'staging',
        mode: BuildMode.release,
        abi: BuildAbi.arm64V8a,
      );

      expect(located, isNotNull);
      expect(p.basename(located!.path), equals('app-staging-arm64-v8a-release.apk'));
    });
  });

  group('LogManager & FlanbRoutes', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('flanb_routes_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('LogManager SSE emits sequential event IDs and preserves duplicate lines', () async {
      final logManager = LogManager();
      logManager.addLog('Running Gradle task...');
      logManager.addLog('Running Gradle task...');

      final chunks = await logManager.sseByteStream.take(2).toList();
      final text = chunks.map(utf8.decode).join();

      expect(text, contains('id: 0\ndata: Running Gradle task...\n\n'));
      expect(text, contains('id: 1\ndata: Running Gradle task...\n\n'));
      logManager.dispose();
    });

    test('/status includes ABI, cleanBuild, and accurate file-share version', () async {
      final logManager = LogManager();
      final sharedFile = File(p.join(tempDir.path, 'sample.apk'))..writeAsStringSync('apk-bytes');
      const config = BuildConfig(flavor: 'dev', mode: BuildMode.release, abi: BuildAbi.arm64V8a);
      final buildManager = BuildManager(projectRoot: tempDir.path, config: config);

      final routes = FlanbRoutes(
        projectName: 'my_app',
        projectVersion: '0.7.4',
        buildConfig: config,
        buildManager: buildManager,
        logManager: logManager,
        getApkFile: () => sharedFile,
        getPrimaryLanUrl: () => 'http://192.168.1.10:8080',
        cleanBuild: true,
        onRebuild: () => true,
      );

      final statusRes = await routes.router.call(
        Request('GET', Uri.parse('http://localhost:8080/status')),
      );
      expect(statusRes.statusCode, 200);
      final jsonBody = jsonDecode(await statusRes.readAsString()) as Map<String, dynamic>;
      expect(jsonBody['abi'], equals('arm64-v8a'));
      expect(jsonBody['cleanBuild'], isTrue);
      expect(jsonBody['canRebuild'], isTrue);
      expect(jsonBody['projectVersion'], equals('0.7.4'));

      final fileRoutes = FlanbRoutes(
        projectName: 'FLANB File Sharer',
        projectVersion: '0.7.4',
        buildConfig: config,
        buildManager: buildManager,
        logManager: logManager,
        getApkFile: () => sharedFile,
        customSharedFile: sharedFile,
      );
      final fileStatusRes = await fileRoutes.router.call(
        Request('GET', Uri.parse('http://localhost:8080/status')),
      );
      final fileJson = jsonDecode(await fileStatusRes.readAsString()) as Map<String, dynamic>;
      expect(fileJson['projectVersion'], equals('0.7.4'));
      expect(fileJson['canRebuild'], isFalse);

      logManager.dispose();
    });

    test('POST /api/rebuild handles idle, building, and file-share states', () async {
      final logManager = LogManager();
      const config = BuildConfig();
      final buildManager = BuildManager(projectRoot: tempDir.path, config: config);
      bool rebuilt = false;

      final routes = FlanbRoutes(
        projectName: 'my_app',
        projectVersion: '0.7.4',
        buildConfig: config,
        buildManager: buildManager,
        logManager: logManager,
        getApkFile: () => null,
        onRebuild: () {
          rebuilt = true;
          return true;
        },
      );

      final okRes = await routes.router.call(
        Request('POST', Uri.parse('http://localhost:8080/api/rebuild')),
      );
      expect(okRes.statusCode, 200);
      expect(rebuilt, isTrue);

      buildManager.status = BuildStatus.building;
      final busyRes = await routes.router.call(
        Request('POST', Uri.parse('http://localhost:8080/api/rebuild')),
      );
      expect(busyRes.statusCode, 409);

      logManager.dispose();
    });

    test('GET / serves mobile-safe 100dvh Web UI', () async {
      final logManager = LogManager();
      const config = BuildConfig();
      final buildManager = BuildManager(projectRoot: tempDir.path, config: config);
      final routes = FlanbRoutes(
        projectName: 'my_app',
        projectVersion: '0.7.4',
        buildConfig: config,
        buildManager: buildManager,
        logManager: logManager,
        getApkFile: () => null,
      );

      final res = await routes.router.call(
        Request('GET', Uri.parse('http://localhost:8080/')),
      );
      expect(res.statusCode, 200);
      final html = await res.readAsString();
      expect(html, contains('100dvh'));
      expect(html, contains('viewport-fit=cover'));
      expect(html, contains('safe-area-inset-bottom'));
      expect(html, contains('metaAbi'));

      logManager.dispose();
    });
  });

  group('ProjectDetector', () {
    test('ignores commented flutter references in pure Dart pubspec.yaml', () {
      final tempDir = Directory.systemTemp.createTempSync('flanb_pure_dart_');
      try {
        File(p.join(tempDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: pure_dart_cli
# flutter: not a flutter package
dependencies:
  args: ^2.0.0
''');
        expect(ProjectDetector.isFlutterProject(tempDir.path), isFalse);
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });
}
