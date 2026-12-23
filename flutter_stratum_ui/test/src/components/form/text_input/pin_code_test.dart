import 'package:flutter_stratum_ui/src/components/form/text_input/pin_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('codeOf', () {
    test('keeps the ASCII digits, cut to the length', () {
      expect(codeOf('12 34-56 78', 6), '123456');
    });

    test("another script's digits are no digits here", () {
      expect(codeOf('๑๒3', 6), '3');
    });
  });

  group('codeAfterEdit', () {
    const cases = [
      (name: 'a typed Thai digit', before: '12', after: '12๓', code: '12'),
      (name: 'a typed digit', before: '12', after: '123', code: '123'),
      (
        name: 'a digit past the length',
        before: '123456',
        after: '1234567',
        code: '123456',
      ),
      (name: 'a delete', before: '12', after: '1', code: '1'),
      (name: 'typed letters', before: '12', after: '12ab', code: '12'),
      (
        name: 'autofill of the whole text',
        before: '12',
        after: '123456',
        code: '123456',
      ),
      (
        name: "a keyboard's suggestion shorter than a code",
        before: '12',
        after: '12789',
        code: '12789',
      ),
      (
        name: 'a whole code inserted',
        before: '12',
        after: '12987654',
        code: '987654',
      ),
    ];
    for (final (:name, :before, :after, :code) in cases) {
      test('$name gives $code', () {
        expect(codeAfterEdit(before, after, 6), code);
      });
    }
  });
}
