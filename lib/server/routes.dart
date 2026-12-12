import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../build/build_config.dart';
import '../build/build_manager.dart';
import '../web/embedded_web.dart';
import 'log_stream.dart';
import 'qr_generator.dart';

class FlanbRoutes {
  final String projectName;
  final String projectVersion;
  final BuildConfig buildConfig;
  final BuildManager buildManager;
  final LogManager logManager;
  final File? Function() getApkFile;
  final String? Function()? getTunnelUrl;
  final String? Function()? getPrimaryLanUrl;
  final File? customSharedFile;
  final bool cleanBuild;
  final bool Function()? onRebuild;
  final bool Function()? canRebuild;

  FlanbRoutes({
    required this.projectName,
    required this.projectVersion,
    required this.buildConfig,
    required this.buildManager,
    required this.logManager,
    required this.getApkFile,
    this.getTunnelUrl,
    this.getPrimaryLanUrl,
    this.customSharedFile,
    this.cleanBuild = false,
    this.onRebuild,
    this.canRebuild,
  });

  String? get activeTunnelUrl => getTunnelUrl?.call();
  String? get activePrimaryLanUrl => getPrimaryLanUrl?.call();

  /// Builds RFC 6266 / RFC 5987 compliant Content-Disposition header.
  /// Uses a safe ASCII fallback for older clients and URI percent-encoding
  /// (`filename*=UTF-8''...`) to safely support full UTF-8 & Unicode filenames.
  static String buildContentDisposition(String fileName) {
    final safeAsciiName = fileName
        .replaceAll('"', '_')
        .replaceAll(RegExp(r'[^\x20-\x7E]'), '_');
    final encodedUtf8Name = Uri.encodeComponent(fileName);
    return 'attachment; filename="$safeAsciiName"; filename*=UTF-8\'\'$encodedUtf8Name';
  }

  Router get router {
    final app = Router();

    // Serve web dashboard HTML
    app.get('/', (Request request) {
      return Response.ok(
        embeddedWebHtml,
        headers: {'content-type': 'text/html; charset=utf-8'},
      );
    });

    // Serve JSON build / file share status
    app.get('/status', (Request request) {
      final currentTunnel = activeTunnelUrl;
      final currentLan = activePrimaryLanUrl;

      if (customSharedFile != null && customSharedFile!.existsSync()) {
        final fileName = p.basename(customSharedFile!.path);
        final fileSize = customSharedFile!.lengthSync();

        final data = {
          'isFileSharing': true,
          'status': 'serving',
          'projectName': 'FLANB File Sharer',
          'projectVersion': projectVersion,
          'fileName': fileName,
          'fileSize': fileSize,
          'apkAvailable': true,
          'apkName': fileName,
          'apkSize': fileSize,
          'tunnelUrl': currentTunnel,
          'primaryLanUrl': currentLan,
          'serverMode': (currentTunnel != null && currentTunnel.isNotEmpty)
              ? 'Public Tunnel'
              : 'Local LAN Server',
          'canRebuild': false,
        };

        return Response.ok(
          jsonEncode(data),
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      final apkFile = getApkFile();
      final apkExists = apkFile != null && apkFile.existsSync();

      final data = {
        'isFileSharing': false,
        'status': buildManager.status.name,
        'projectName': projectName,
        'projectVersion': projectVersion,
        'flavor': buildConfig.flavor ?? 'default',
        'entryPoint': buildConfig.entryPoint,
        'mode': buildConfig.mode.name,
        'abi': buildConfig.abi.cliName,
        'abiLabel': buildConfig.abi.displayName,
        'cleanBuild': cleanBuild,
        'buildStartTime': buildManager.startTime?.millisecondsSinceEpoch,
        'buildEndTime': buildManager.endTime?.millisecondsSinceEpoch,
        'apkAvailable': apkExists,
        'apkName': apkExists ? p.basename(apkFile.path) : null,
        'apkSize': apkExists ? apkFile.lengthSync() : null,
        'tunnelUrl': currentTunnel,
        'primaryLanUrl': currentLan,
        'serverMode': (currentTunnel != null && currentTunnel.isNotEmpty)
            ? 'Public Tunnel'
            : 'Local LAN Server',
        'canRebuild': canRebuild?.call() ?? (onRebuild != null),
      };

      return Response.ok(
        jsonEncode(data),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    // Trigger rebuild from Web UI
    app.post('/api/rebuild', (Request request) {
      if (customSharedFile != null) {
        return Response(
          400,
          body: jsonEncode({'ok': false, 'error': 'Rebuild is not available in file sharing mode.'}),
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (buildManager.status == BuildStatus.building) {
        return Response(
          409,
          body: jsonEncode({'ok': false, 'error': 'Build is already in progress.'}),
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      final triggered = onRebuild?.call() ?? false;
      if (!triggered) {
        return Response(
          409,
          body: jsonEncode({'ok': false, 'error': 'Rebuild trigger is unavailable in the current state.'}),
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      return Response.ok(
        jsonEncode({'ok': true}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    // Serve all historical logs in JSON format
    app.get('/api/logs', (Request request) {
      return Response.ok(
        jsonEncode(logManager.history),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    // Serve SSE live build log stream (Stream<List<int>>)
    app.get('/logs', (Request request) {
      return Response.ok(
        logManager.sseByteStream,
        headers: {
          'content-type': 'text/event-stream; charset=utf-8',
          'cache-control': 'no-cache, no-transform',
          'connection': 'keep-alive',
          'x-accel-buffering': 'no',
        },
      );
    });

    // Serve SVG QR code for the given target URL (defaults to /download)
    app.get('/qr', (Request request) {
      final params = request.requestedUri.queryParameters;
      final queryUrl = params['url'];
      final target = params['target'];
      final page = params['page'];
      final currentTunnel = activeTunnelUrl;
      final currentLan = activePrimaryLanUrl;
      final suffix = page == 'dashboard' ? '' : '/download';

      String targetUrl;
      if (queryUrl != null && queryUrl.isNotEmpty) {
        targetUrl = queryUrl;
      } else if (target == 'lan' && currentLan != null && currentLan.isNotEmpty) {
        targetUrl = '$currentLan$suffix';
      } else if (target == 'tunnel' && currentTunnel != null && currentTunnel.isNotEmpty) {
        targetUrl = '$currentTunnel$suffix';
      } else if (currentTunnel != null && currentTunnel.isNotEmpty) {
        targetUrl = '$currentTunnel$suffix';
      } else if (currentLan != null && currentLan.isNotEmpty) {
        targetUrl = '$currentLan$suffix';
      } else {
        targetUrl = request.requestedUri.resolve(suffix.isEmpty ? '/' : suffix).toString();
      }

      final svgContent = QrGenerator.renderSvgQr(targetUrl);

      return Response.ok(
        svgContent,
        headers: {
          'content-type': 'image/svg+xml; charset=utf-8',
          'cache-control': 'no-store',
        },
      );
    });

    // Stream APK or custom shared file download
    app.get('/download', (Request request) {
      final targetFile = customSharedFile ?? getApkFile();

      if (targetFile == null || !targetFile.existsSync()) {
        return Response.notFound(
          'File not found. Make sure the file exists or the build succeeded.',
        );
      }

      final fileName = p.basename(targetFile.path);
      final fileSize = targetFile.lengthSync();

      return Response.ok(
        targetFile.openRead(),
        headers: {
          'content-type': 'application/octet-stream',
          'content-disposition': buildContentDisposition(fileName),
          'content-length': fileSize.toString(),
        },
      );
    });

    return app;
  }
}
