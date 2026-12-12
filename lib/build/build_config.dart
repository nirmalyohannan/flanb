enum BuildMode {
  debug,
  profile,
  release;

  String get name => toString().split('.').last;

  static BuildMode fromString(String mode) {
    switch (mode.toLowerCase()) {
      case 'debug':
        return BuildMode.debug;
      case 'profile':
        return BuildMode.profile;
      case 'release':
      default:
        return BuildMode.release;
    }
  }
}

enum BuildAbi {
  universal(
    cliName: 'universal',
    displayName: 'Universal (All ABIs)',
    flutterTargetPlatform: null,
    androidAbiName: null,
  ),
  arm64V8a(
    cliName: 'arm64-v8a',
    displayName: 'arm64-v8a (64-bit ARM)',
    flutterTargetPlatform: 'android-arm64',
    androidAbiName: 'arm64-v8a',
  ),
  armeabiV7a(
    cliName: 'armeabi-v7a',
    displayName: 'armeabi-v7a (32-bit ARM)',
    flutterTargetPlatform: 'android-arm',
    androidAbiName: 'armeabi-v7a',
  ),
  x86_64(
    cliName: 'x86_64',
    displayName: 'x86_64 (64-bit x86)',
    flutterTargetPlatform: 'android-x64',
    androidAbiName: 'x86_64',
  );

  final String cliName;
  final String displayName;
  final String? flutterTargetPlatform;
  final String? androidAbiName;

  const BuildAbi({
    required this.cliName,
    required this.displayName,
    required this.flutterTargetPlatform,
    required this.androidAbiName,
  });

  static BuildAbi? tryFromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'universal':
      case 'all':
      case 'fat':
        return BuildAbi.universal;
      case 'arm64-v8a':
      case 'arm64':
      case 'android-arm64':
      case 'aarch64':
        return BuildAbi.arm64V8a;
      case 'armeabi-v7a':
      case 'armeabi':
      case 'armv7':
      case 'arm':
      case 'android-arm':
        return BuildAbi.armeabiV7a;
      case 'x86_64':
      case 'x86-64':
      case 'x64':
      case 'android-x64':
        return BuildAbi.x86_64;
      default:
        return null;
    }
  }

  static BuildAbi fromString(String value) {
    return tryFromString(value) ?? BuildAbi.universal;
  }
}

class BuildConfig {
  final String? flavor;
  final String entryPoint;
  final BuildMode mode;
  final BuildAbi abi;

  const BuildConfig({
    this.flavor,
    this.entryPoint = 'lib/main.dart',
    this.mode = BuildMode.release,
    this.abi = BuildAbi.universal,
  });

  List<String> toFlutterArgs() {
    final List<String> args = ['build', 'apk', '--${mode.name}'];

    if (flavor != null && flavor!.isNotEmpty) {
      args.addAll(['--flavor', flavor!]);
    }

    if (entryPoint.isNotEmpty) {
      args.addAll(['-t', entryPoint]);
    }

    if (abi.flutterTargetPlatform != null) {
      args.addAll(['--target-platform', abi.flutterTargetPlatform!]);
    }

    return args;
  }

  @override
  String toString() {
    return 'BuildConfig(flavor: $flavor, entryPoint: $entryPoint, mode: ${mode.name}, abi: ${abi.cliName})';
  }
}
