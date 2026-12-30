import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('qrMatrixOf', () {
    test('picks a larger version with a logo', () {
      expect(qrMatrixOf('abcdefghij', hasLogo: false)?.size, 21);
      expect(qrMatrixOf('abcdefghij', hasLogo: true)?.size, 25);
    });

    test('draws the three finder patterns', () {
      final matrix = qrMatrixOf('abcdefghij', hasLogo: false)!;
      final last = matrix.size - 7;
      for (final origin in [(0, 0), (last, 0), (0, last)]) {
        for (var y = 0; y < 7; y++) {
          for (var x = 0; x < 7; x++) {
            final isRing = x == 0 || x == 6 || y == 0 || y == 6;
            final isCore = x >= 2 && x <= 4 && y >= 2 && y <= 4;
            expect(
              matrix.isDark(origin.$1 + x, origin.$2 + y),
              isRing || isCore,
              reason: 'finder at $origin, module ($x, $y)',
            );
          }
        }
      }
    });

    test('puts the always-dark module at its own row and column', () {
      final matrix = qrMatrixOf('abcdefghij', hasLogo: false)!;
      const version = 1;
      expect(matrix.isDark(8, 4 * version + 9), isTrue);
      expect(matrix.isDark(4 * version + 9, 8), isFalse);
    });

    test('returns null past the capacity of the logo level', () {
      final data = 'a' * 2000;
      expect(qrMatrixOf(data, hasLogo: true), isNull);
      expect(qrMatrixOf(data, hasLogo: false), isNotNull);
    });

    test('returns null past the engine maximum', () {
      final data = 'a' * 3000;
      expect(qrMatrixOf(data, hasLogo: false), isNull);
    });

    test('rejects an oversized payload without running the encode', () {
      final watch = Stopwatch()..start();
      expect(qrMatrixOf('a' * 5000000, hasLogo: false), isNull);
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('encodes non-ASCII data as UTF-8', () {
      for (final data in ['สวัสดี', '😀', '١٢٣', '\uD800']) {
        expect(
          () => qrMatrixOf(data, hasLogo: false),
          returnsNormally,
          reason: data,
        );
        expect(qrMatrixOf(data, hasLogo: false), isNotNull, reason: data);
      }
    });

    test('returns null without throwing when the encode overflows', () {
      for (final hasLogo in [false, true]) {
        expect(() => qrMatrixOf('ก' * 700, hasLogo: hasLogo), returnsNormally);
      }
      expect(qrMatrixOf('ก' * 700, hasLogo: true), isNull);
    });

    test('keeps the result of each of 50 distinct codes rebuilt twice', () {
      final first = [
        for (var i = 0; i < 50; i++) qrMatrixOf('ticket-$i', hasLogo: false),
      ];
      final second = [
        for (var i = 0; i < 50; i++) qrMatrixOf('ticket-$i', hasLogo: false),
      ];
      for (var i = 0; i < 50; i++) {
        expect(identical(first[i], second[i]), isTrue, reason: 'ticket-$i');
      }
    });
  });

  group('barLineOf', () {
    test('returns null for unfit data', () {
      expect(barLineOf('12345', StratumBarcodeType.ean13), isNull);
      expect(barLineOf('5901234123458', StratumBarcodeType.ean13), isNull);
      expect(barLineOf('5901234123457', StratumBarcodeType.ean13), isNotNull);
    });

    test('returns null for data the type cannot encode, never throwing', () {
      for (final data in ['สวัสดี', '😀', '１２３４', '١٢٣٤', '\uD800', '\u0E35']) {
        expect(
          () => barLineOf(data, StratumBarcodeType.code128),
          returnsNormally,
          reason: data,
        );
        expect(barLineOf(data, StratumBarcodeType.code128), isNull);
      }
    });

    test('returns null past the length limit of the type', () {
      expect(barLineOf('A' * 1000, StratumBarcodeType.code128), isNotNull);
      expect(barLineOf('A' * 1001, StratumBarcodeType.code128), isNull);
    });

    test('adds the check digit to a code one digit short', () {
      final line = barLineOf('590123412345', StratumBarcodeType.ean13);
      expect(line, isNotNull);
      expect(line!.text, '5901234123457');
    });

    test('measures bars in narrow-bar units and keeps the printed text', () {
      final line = barLineOf('5901234123457', StratumBarcodeType.ean13)!;
      expect(line.text, '5901234123457');
      expect(line.totalUnits, closeTo(95, 1e-6));
      expect(line.bars.first.$1, 0);
      expect(line.bars.last.$1 + line.bars.last.$2, closeTo(95, 1e-6));
      for (final (start, width) in line.bars) {
        expect(start, closeTo(start.roundToDouble(), 1e-6));
        expect(width, closeTo(width.roundToDouble(), 1e-6));
        expect(width, greaterThanOrEqualTo(1));
      }
    });

    test('keeps the ITF-14 frame apart from its data bars', () {
      final line = barLineOf('12345678901231', StratumBarcodeType.itf14)!;

      expect(line.frameUnits, closeTo(2.44, 0.01));
      for (final (start, width) in line.bars) {
        expect(start, greaterThan(line.frameUnits));
        expect(start + width, lessThan(line.totalUnits - line.frameUnits));
        expect(width, greaterThanOrEqualTo(1 - 1e-6));
      }
      expect(
        barLineOf('5901234123457', StratumBarcodeType.ean13)!.frameUnits,
        0,
      );
    });

    test('evicts the least recently used result past its capacity', () {
      final kept = barLineOf('kept', StratumBarcodeType.code128);
      final evicted = barLineOf('evicted', StratumBarcodeType.code128);
      for (var i = 0; i < 63; i++) {
        barLineOf('fill$i', StratumBarcodeType.code128);
        if (i == 61) barLineOf('kept', StratumBarcodeType.code128);
      }
      expect(
        identical(kept, barLineOf('kept', StratumBarcodeType.code128)),
        isTrue,
      );
      expect(
        identical(evicted, barLineOf('evicted', StratumBarcodeType.code128)),
        isFalse,
      );
    });

    test('returns the same instance for the same input', () {
      final first = barLineOf('HELLO', StratumBarcodeType.code128);
      expect(first, isNotNull);
      expect(
        identical(first, barLineOf('HELLO', StratumBarcodeType.code128)),
        isTrue,
      );
    });
  });
}
