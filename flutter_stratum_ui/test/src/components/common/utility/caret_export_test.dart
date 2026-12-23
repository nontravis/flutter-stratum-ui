// Imports the package barrel on purpose, to prove these symbols are public.
// ignore_for_file: stratum_lint/stratum_no_own_barrel_import
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StratumCaret and its two enums are public through '
      'package:stratum_ui', () {
    const caret = StratumCaret(
      style: StratumCaretGlyph.fill,
      direction: StratumCaretDirection.end,
    );

    expect(caret.style, StratumCaretGlyph.fill);
    expect(caret.direction, StratumCaretDirection.end);
  });
}
