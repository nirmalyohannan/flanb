import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../build/build_config.dart';
import '../tunnel/tunnel_provider.dart';
import 'output.dart';

class Prompts {
  /// Shared broadcast stream over [stdin] that pauses when no prompt is active
  /// so multiple interactive prompts and rebuild listeners never throw
  /// "Stream has already been listened to".
  static final Stream<List<int>> _stdinBroadcast = stdin.asBroadcastStream(
    onListen: (subscription) {
      if (subscription.isPaused) {
        subscription.resume();
      }
    },
    onCancel: (subscription) => subscription.pause(),
  );

  static Future<void> Function()? onInterrupt;

  /// Renders a list selection menu and captures arrow key inputs (↑ / ↓) or numbers.
  static Future<T> selectFromList<T>({
    required String title,
    required List<T> choices,
    required String Function(T choice) displayItem,
    int defaultIndex = 0,
  }) async {
    if (choices.isEmpty) {
      throw ArgumentError('Choices list cannot be empty.');
    }

    bool hasTerminal = false;
    try {
      hasTerminal = stdin.hasTerminal;
    } catch (_) {
      hasTerminal = false;
    }

    if (!hasTerminal) {
      return _selectFromListFallback(
        title: title,
        choices: choices,
        displayItem: displayItem,
        defaultIndex: defaultIndex,
      );
    }

    int selectedIndex = defaultIndex.clamp(0, choices.length - 1);
    bool originalLine = true;
    bool originalEcho = true;

    try {
      originalLine = stdin.lineMode;
      originalEcho = stdin.echoMode;
    } catch (_) {}

    final completer = Completer<T>();
    StreamSubscription<List<int>>? subscription;

    try {
      stdin.lineMode = false;
      stdin.echoMode = false;

      print('\n${CliOutput.cyan}? $title${CliOutput.reset} ${CliOutput.dim}(Use ↑/↓ arrows, Enter to confirm)${CliOutput.reset}');
      _renderMenu(choices, selectedIndex, displayItem);

      subscription = _stdinBroadcast.listen(
        (List<int> chunk) async {
          if (completer.isCompleted) return;

          int i = 0;
          while (i < chunk.length && !completer.isCompleted) {
            final byte = chunk[i];

            if (byte == 3) {
              // Ctrl+C
              completer.completeError(_UserInterruptedException());
              return;
            } else if (byte == 10 || byte == 13) {
              // Enter key
              completer.complete(choices[selectedIndex]);
              return;
            } else if (byte == 27) {
              // ANSI escape sequence: ESC [ A (up) / ESC [ B (down)
              if (i + 2 < chunk.length && chunk[i + 1] == 91) {
                final code = chunk[i + 2];
                if (code == 65 && selectedIndex > 0) {
                  selectedIndex--;
                  _renderMenu(choices, selectedIndex, displayItem, isUpdate: true);
                } else if (code == 66 && selectedIndex < choices.length - 1) {
                  selectedIndex++;
                  _renderMenu(choices, selectedIndex, displayItem, isUpdate: true);
                }
                i += 3;
                continue;
              }
            } else if (byte >= 49 && byte <= 57) {
              // Number keys 1-9
              final index = byte - 49;
              if (index < choices.length) {
                selectedIndex = index;
                _renderMenu(choices, selectedIndex, displayItem, isUpdate: true);
                completer.complete(choices[selectedIndex]);
                return;
              }
            }
            i++;
          }
        },
        onError: (Object error) {
          if (!completer.isCompleted) {
            completer.completeError(error);
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete(choices[selectedIndex]);
          }
        },
      );

      final result = await completer.future;
      print('');
      return result;
    } on _UserInterruptedException {
      try {
        stdin.lineMode = originalLine;
        stdin.echoMode = originalEcho;
      } catch (_) {}
      print('\nShutting down FLANB...');
      await onInterrupt?.call();
      exit(0);
    } catch (_) {
      return _selectFromListFallback(
        title: title,
        choices: choices,
        displayItem: displayItem,
        defaultIndex: defaultIndex,
      );
    } finally {
      await subscription?.cancel();
      try {
        stdin.lineMode = originalLine;
        stdin.echoMode = originalEcho;
      } catch (_) {}
    }
  }

  /// Numbered input fallback for non-raw mode terminals.
  static Future<T> _selectFromListFallback<T>({
    required String title,
    required List<T> choices,
    required String Function(T choice) displayItem,
    int defaultIndex = 0,
  }) async {
    print('\n${CliOutput.cyan}? $title${CliOutput.reset}');

    for (int i = 0; i < choices.length; i++) {
      final isDefault = i == defaultIndex;
      final defaultMark = isDefault ? ' ${CliOutput.dim}(default)${CliOutput.reset}' : '';
      print('  ${CliOutput.bold}[${i + 1}]${CliOutput.reset} ${displayItem(choices[i])}$defaultMark');
    }

    stdout.write('${CliOutput.cyan}Enter selection [1-${choices.length}] (default ${defaultIndex + 1}): ${CliOutput.reset}');
    final input = (await _readLineFromStdin())?.trim();

    if (input == null || input.isEmpty) {
      return choices[defaultIndex];
    }

    final parsedIndex = int.tryParse(input);
    if (parsedIndex != null && parsedIndex >= 1 && parsedIndex <= choices.length) {
      return choices[parsedIndex - 1];
    }

    print('${CliOutput.yellow}Invalid choice "$input", using default (${defaultIndex + 1}).${CliOutput.reset}');
    return choices[defaultIndex];
  }

  /// Selects a flavor from discovered flavors. Returns null if user chooses default/no flavor.
  static Future<String?> selectFlavor(List<String> discoveredFlavors, {String? initialFlavor}) async {
    if (discoveredFlavors.isEmpty) return null;

    final options = ['No flavor (default)', ...discoveredFlavors];
    int defaultIdx = 0;
    if (initialFlavor != null && initialFlavor.isNotEmpty) {
      final found = options.indexOf(initialFlavor);
      if (found != -1) defaultIdx = found;
    }

    final selected = await selectFromList<String>(
      title: 'Select Android Flavor:',
      choices: options,
      displayItem: (item) => item,
      defaultIndex: defaultIdx,
    );

    return selected == 'No flavor (default)' ? null : selected;
  }

  /// Selects a Dart entrypoint from discovered candidates.
  static Future<String> selectEntrypoint(List<String> discoveredEntrypoints) async {
    if (discoveredEntrypoints.isEmpty) return 'lib/main.dart';
    if (discoveredEntrypoints.length == 1) return discoveredEntrypoints.first;

    return selectFromList<String>(
      title: 'Select Dart Entry Point:',
      choices: discoveredEntrypoints,
      displayItem: (item) => item,
      defaultIndex: 0,
    );
  }

  /// Selects build mode (Debug, Profile, Release).
  static Future<BuildMode> selectBuildMode() {
    final modes = [BuildMode.release, BuildMode.debug, BuildMode.profile];
    return selectFromList<BuildMode>(
      title: 'Select Build Mode:',
      choices: modes,
      displayItem: (mode) {
        switch (mode) {
          case BuildMode.release:
            return 'Release (optimised for deployment)';
          case BuildMode.debug:
            return 'Debug (faster build, larger binary)';
          case BuildMode.profile:
            return 'Profile (for performance testing)';
        }
      },
      defaultIndex: 0,
    );
  }

  /// Selects build mode for Native Android (Release or Debug only).
  static Future<BuildMode> selectAndroidBuildMode() {
    final modes = [BuildMode.release, BuildMode.debug];
    return selectFromList<BuildMode>(
      title: 'Select Build Mode (Native Android):',
      choices: modes,
      displayItem: (mode) {
        switch (mode) {
          case BuildMode.release:
            return 'Release (optimised for deployment)';
          case BuildMode.debug:
            return 'Debug (faster build, larger binary)';
          case BuildMode.profile:
            return 'Profile (for performance testing)';
        }
      },
      defaultIndex: 0,
    );
  }

  /// Selects target Android ABI (Universal or specific architecture).
  static Future<BuildAbi> selectAbi() {
    final abis = [
      BuildAbi.universal,
      BuildAbi.arm64V8a,
      BuildAbi.armeabiV7a,
      BuildAbi.x86_64,
    ];
    return selectFromList<BuildAbi>(
      title: 'Select Target Android ABI:',
      choices: abis,
      displayItem: (abi) {
        switch (abi) {
          case BuildAbi.universal:
            return 'Universal (all ABIs — works on any device)';
          case BuildAbi.arm64V8a:
            return 'arm64-v8a (64-bit ARM — modern devices, smaller APK)';
          case BuildAbi.armeabiV7a:
            return 'armeabi-v7a (32-bit ARM — older devices)';
          case BuildAbi.x86_64:
            return 'x86_64 (64-bit x86 — emulators & ChromeOS)';
        }
      },
      defaultIndex: 0,
    );
  }

  /// Prompts user whether to perform a Clean Build before building.
  static Future<bool> selectCleanBuild() {
    final choices = [false, true];
    return selectFromList<bool>(
      title: 'Perform Clean Build before building? (pub cache clean, rm lockfile, pub get)',
      choices: choices,
      displayItem: (choice) {
        return choice
            ? 'Yes (clean cache, delete pubspec.lock & run pub get)'
            : 'No (incremental build, faster)';
      },
      defaultIndex: 0,
    );
  }

  /// Prompts user to select a tunnel provider from available discovered options.
  static Future<TunnelProvider> selectTunnelProvider(List<TunnelProvider> availableProviders) async {
    if (availableProviders.length <= 1) return TunnelProvider.none;

    return selectFromList<TunnelProvider>(
      title: 'Select Public Tunnel Service:',
      choices: availableProviders,
      displayItem: (provider) {
        if (provider == TunnelProvider.none) {
          return 'No Tunnel (Local LAN Server only)';
        }
        return '${provider.displayName}${provider.executableName != null ? ' (${provider.executableName})' : ''}';
      },
      defaultIndex: 0,
    );
  }

  /// Listens non-blockingly for terminal keypresses after a build completes or fails.
  /// Returns [RebuildAction.rebuildSameConfig] for 'r' / 'Ctrl+r' (or [externalAction]),
  /// [RebuildAction.restartConfig] for 'c', or [RebuildAction.exit] for Ctrl+C.
  static Future<RebuildAction> listenForRebuildAction({
    Future<RebuildAction>? externalAction,
  }) async {
    CliOutput.printRebuildPrompt();

    bool hasTerminal = false;
    try {
      hasTerminal = stdin.hasTerminal;
    } catch (_) {
      hasTerminal = false;
    }

    if (!hasTerminal) {
      return await _listenForRebuildActionFallback(externalAction: externalAction);
    }

    bool originalEcho = true;
    bool originalLine = true;

    try {
      originalEcho = stdin.echoMode;
      originalLine = stdin.lineMode;
    } catch (_) {}

    final completer = Completer<RebuildAction>();
    StreamSubscription<List<int>>? subscription;

    if (externalAction != null) {
      unawaited(
        externalAction.then((action) {
          if (!completer.isCompleted) {
            print('');
            completer.complete(action);
          }
        }).catchError((_) {}),
      );
    }

    try {
      stdin.echoMode = false;
      stdin.lineMode = false;

      subscription = _stdinBroadcast.listen((List<int> event) {
        for (final byte in event) {
          if (byte == 114 || byte == 82 || byte == 18) {
            // 'r', 'R', or Ctrl+R
            print('');
            if (!completer.isCompleted) {
              completer.complete(RebuildAction.rebuildSameConfig);
            }
            break;
          } else if (byte == 99 || byte == 67) {
            // 'c' or 'C'
            print('');
            if (!completer.isCompleted) {
              completer.complete(RebuildAction.restartConfig);
            }
            break;
          } else if (byte == 3) {
            // Ctrl+C
            print('');
            if (!completer.isCompleted) {
              completer.complete(RebuildAction.exit);
            }
            break;
          }
        }
      });

      return await completer.future;
    } catch (_) {
      return await _listenForRebuildActionFallback(externalAction: externalAction);
    } finally {
      await subscription?.cancel();
      try {
        stdin.lineMode = originalLine;
        stdin.echoMode = originalEcho;
      } catch (_) {}
    }
  }

  static Future<RebuildAction> _listenForRebuildActionFallback({
    Future<RebuildAction>? externalAction,
  }) async {
    stdout.write('${CliOutput.cyan}Enter choice [r=rebuild, c=change config]: ${CliOutput.reset}');
    final completer = Completer<RebuildAction>();

    if (externalAction != null) {
      unawaited(
        externalAction.then((action) {
          if (!completer.isCompleted) {
            print('');
            completer.complete(action);
          }
        }).catchError((_) {}),
      );
    }

    final lineFuture = _readLineFromStdin().then((line) {
      if (!completer.isCompleted) {
        if (line == null) {
          completer.complete(RebuildAction.exit);
        } else {
          final input = line.trim().toLowerCase();
          if (input == 'c' || input == 'change') {
            completer.complete(RebuildAction.restartConfig);
          } else {
            completer.complete(RebuildAction.rebuildSameConfig);
          }
        }
      }
    });
    unawaited(lineFuture);

    return completer.future;
  }

  /// Reads one line from [_stdinBroadcast] without creating a second `stdin.listen`.
  static Future<String?> _readLineFromStdin() async {
    final completer = Completer<String?>();
    final bytes = <int>[];
    StreamSubscription<List<int>>? sub;

    sub = _stdinBroadcast.listen(
      (chunk) {
        for (final byte in chunk) {
          if (byte == 10) {
            final line = utf8.decode(bytes, allowMalformed: true);
            if (!completer.isCompleted) {
              completer.complete(line);
            }
            return;
          } else if (byte != 13) {
            bytes.add(byte);
          }
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          if (bytes.isEmpty) {
            completer.complete(null);
          } else {
            completer.complete(utf8.decode(bytes, allowMalformed: true));
          }
        }
      },
      onError: (_) {
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      },
    );

    try {
      return await completer.future;
    } finally {
      await sub.cancel();
    }
  }

  static void _renderMenu<T>(
    List<T> choices,
    int selectedIndex,
    String Function(T choice) displayItem, {
    bool isUpdate = false,
  }) {
    if (isUpdate) {
      // Clear previous menu lines: move cursor up and clear down
      stdout.write('\x1B[${choices.length}A');
    }

    int terminalWidth = 80;
    try {
      if (stdout.hasTerminal) {
        terminalWidth = stdout.terminalColumns;
      }
    } catch (_) {}

    const prefixVisibleWidth = 4; // '  ❯ ' or '    '
    final maxTextWidth = (terminalWidth - prefixVisibleWidth).clamp(10, 1000);

    for (int i = 0; i < choices.length; i++) {
      final isSelected = i == selectedIndex;
      final prefix = isSelected ? '  ${CliOutput.cyan}❯ ' : '    ';
      final text = _truncatePlainText(displayItem(choices[i]), maxTextWidth);
      final color = isSelected ? '${CliOutput.cyan}${CliOutput.bold}' : '';

      // ANSI: \x1B[1G (move cursor to col 1) + \x1B[0J (clear down)
      stdout.write('\x1B[1G\x1B[0J$color$prefix$text${CliOutput.reset}\n');
    }
  }

  static String _truncatePlainText(String text, int maxWidth) {
    if (text.length <= maxWidth) return text;
    if (maxWidth <= 3) return text.substring(0, maxWidth);
    return '${text.substring(0, maxWidth - 3)}...';
  }
}

class _UserInterruptedException implements Exception {}

enum RebuildAction {
  rebuildSameConfig,
  restartConfig,
  exit,
}
