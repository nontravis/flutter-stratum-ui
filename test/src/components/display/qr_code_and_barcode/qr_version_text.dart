import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_test/flutter_test.dart';

const _alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789-._~';

/// Text of [length] characters that varies from one position to the next, so
/// the code holds no repeated pattern a decoder could lean on.
String _textOf(int length) => String.fromCharCodes([
  for (var i = 0; i < length; i++) _alphabet.codeUnitAt((i * 7 + i ~/ 5) % 40),
]);

/// The shortest text that makes the encoder pick [version], found by bisecting
/// the length; the picked version is asserted, so a changed encoder fails here.
String qrTextForVersion(int version, {required bool hasLogo}) {
  final size = 17 + 4 * version;
  int sizeAt(int length) =>
      qrMatrixOf(_textOf(length), hasLogo: hasLogo)?.size ?? 1 << 20;
  var low = 1;
  var high = 3000;
  while (low < high) {
    final mid = (low + high) ~/ 2;
    if (sizeAt(mid) >= size) {
      high = mid;
    } else {
      low = mid + 1;
    }
  }
  expect(sizeAt(low), size, reason: 'a text that forces version $version');
  return _textOf(low);
}
