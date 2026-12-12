import 'package:flanb/server/qr_generator.dart';
import 'package:test/test.dart';

void main() {
  group('QrGenerator Tests', () {
    test('renderTerminalQr produces non-empty UTF-8 block output', () {
      final result = QrGenerator.renderTerminalQr('http://192.168.1.10:8080');
      expect(result, isNotEmpty);
      expect(result, anyOf(contains('█'), contains('▀'), contains('▄')));
    });

    test('renderSvgQr produces valid SVG QR markup without error fallback', () {
      final result = QrGenerator.renderSvgQr('http://192.168.1.10:8080');
      expect(result, startsWith('<svg '));
      expect(result, endsWith('</svg>'));
      expect(result, contains('<rect '));
      expect(result, isNot(contains('QR Error')));
    });
  });
}
