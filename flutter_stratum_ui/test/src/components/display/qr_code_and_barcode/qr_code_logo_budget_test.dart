// zxing2 keeps the codeword layout in its source tree, so this file imports
// its src/ files; pubspec.yaml pins zxing2 to the exact version they match.
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zxing2/qrcode.dart';
import 'package:zxing2/src/common/bit_matrix.dart';
import 'package:zxing2/src/qrcode/decoder/bit_matrix_parser.dart';
import 'package:zxing2/src/qrcode/decoder/data_block.dart';
import 'package:zxing2/src/qrcode/decoder/version.dart';

import 'qr_version_text.dart';

/// The share of a block's correctable codewords a logo may use; the rest stays
/// for camera noise.
const _safeShare = 0.75;

/// The logo's share of the card's width at the versions below 20 %.
const _lowerShares = {1: 0.1, 2: 0.15, 3: 0.185, 13: 0.19};

BitMatrix _bitsOf(QrMatrix matrix, Set<int> flipped) {
  final bits = BitMatrix(matrix.size);
  for (var y = 0; y < matrix.size; y++) {
    for (var x = 0; x < matrix.size; x++) {
      if (matrix.isDark(x, y) != flipped.contains(y * matrix.size + x)) {
        bits.set(x, y);
      }
    }
  }
  return bits;
}

List<DataBlock> _blocksOf(BitMatrix bits, Version version) {
  final parser = BitMatrixParser(bits);
  final level = parser.readFormatInformation().errorCorrectionLevel;
  return DataBlock.getDataBlocks(parser.readCodewords(), version, level);
}

/// The most codewords of one block that a cleared module touches.
int _touchedCodewords(QrMatrix matrix, Rect cleared, Version version) {
  final flipped = {
    for (var y = 0; y < matrix.size; y++)
      for (var x = 0; x < matrix.size; x++)
        if (cleared.overlaps(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1)))
          y * matrix.size + x,
  };
  final whole = _blocksOf(_bitsOf(matrix, {}), version);
  final touched = _blocksOf(_bitsOf(matrix, flipped), version);
  var worst = 0;
  for (var i = 0; i < whole.length; i++) {
    var count = 0;
    for (var j = 0; j < whole[i].codewords.length; j++) {
      if (whole[i].codewords[j] != touched[i].codewords[j]) count++;
    }
    if (count > worst) worst = count;
  }
  return worst;
}

void main() {
  group('StratumQrCode logo budget', () {
    test('the cleared square at every version touches no more codewords of a '
        'block than the safe share of what level H corrects', () {
      for (var number = 1; number <= 40; number++) {
        final matrix = qrMatrixOf(
          qrTextForVersion(number, hasLogo: true),
          hasLogo: true,
        )!;
        final version = Version.getVersionForNumber(number);
        final correctable =
            version
                .getECBlocksForLevel(ErrorCorrectionLevel.h)
                .ecCodewordsPerBlock ~/
            2;
        expect(
          qrLogoShareOf(matrix.size),
          _lowerShares[number] ?? 0.2,
          reason: 'version $number',
        );
        expect(
          _touchedCodewords(matrix, qrLogoClearRectOf(matrix.size), version),
          lessThanOrEqualTo((_safeShare * correctable).floor()),
          reason: 'version $number',
        );
      }
    });
  });
}
