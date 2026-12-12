import 'dart:async';
import 'dart:convert';

class LogManager {
  final List<String> _history = [];
  final StreamController<int> _controller = StreamController<int>.broadcast();

  List<String> get history => List.unmodifiable(_history);

  void addLog(String message) {
    final index = _history.length;
    _history.add(message);
    if (!_controller.isClosed) {
      _controller.add(index);
    }
  }

  /// Returns a byte stream (`Stream<List<int>>`) properly formatted for Server-Sent Events (SSE).
  Stream<List<int>> get sseByteStream async* {
    int nextIndex = 0;

    // Replay existing history safely even if concurrent addLog calls occur.
    while (nextIndex < _history.length) {
      final index = nextIndex;
      final line = _history[index];
      nextIndex++;
      yield utf8.encode(_formatSseData(line, id: index));
    }

    // Stream incoming logs as byte chunks
    await for (final _ in _controller.stream) {
      while (nextIndex < _history.length) {
        final index = nextIndex;
        final line = _history[index];
        nextIndex++;
        yield utf8.encode(_formatSseData(line, id: index));
      }
    }
  }

  /// Formats a log line into valid SSE protocol data format with a sequential event ID.
  String _formatSseData(String line, {int? id}) {
    // Replace newlines inside a single line to prevent breaking SSE field boundaries
    final sanitized = line.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final sublines = sanitized.split('\n');
    final buffer = StringBuffer();
    if (id != null) {
      buffer.write('id: $id\n');
    }
    for (final sub in sublines) {
      buffer.write('data: $sub\n');
    }
    buffer.write('\n');
    return buffer.toString();
  }

  void dispose() {
    _controller.close();
  }
}
