import 'package:flutter_stratum_ui/src/components/form/common/number_editor.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

/// [typed] replacing [before] in a field whose decimal point and minus sign
/// follow [decimals] and [negatives], as the formatters leave it.
String _entered(
  String typed, {
  String before = '',
  bool decimals = false,
  bool negatives = false,
}) {
  final formatters = numberInputFormatters(
    takesDecimalPoint: (text) => decimals || text.contains('.'),
    takesMinus: () => negatives,
  );
  final old = TextEditingValue(text: before);
  var value = TextEditingValue(
    text: typed,
    selection: TextSelection.collapsed(offset: typed.length),
  );
  for (final formatter in formatters) {
    value = formatter.formatEditUpdate(old, value);
  }
  return value.text;
}

/// One text typed into a field set up by the flags, and the text it leaves.
class _Case {
  const new(
    this.name,
    this.typed,
    this.shows, {
    this.before = '',
    this.decimals = false,
    this.negatives = false,
  });

  final String name;
  final String typed;
  final String shows;
  final String before;
  final bool decimals;
  final bool negatives;
}

const _cases = [
  _Case('letters drop', '1a2b', '12'),
  _Case('a whole field drops the point', '1.5', '15'),
  _Case('a decimal field keeps one point', '1.2.3', '1.2', decimals: true),
  _Case(
    'a point already typed keeps the point for the next digit',
    '2.7',
    '2.7',
    before: '2.',
  ),
  _Case(
    'a comma is the point while the text has no point',
    '1,5',
    '1.5',
    decimals: true,
  ),
  _Case(
    'a comma beside a point is a grouping mark',
    '1,000.5',
    '1000.5',
    decimals: true,
  ),
  _Case(
    'a comma after a point is a grouping mark',
    '1.000,5',
    '1.0005',
    decimals: true,
  ),
  _Case('a minus sign drops without negatives', '-4', '4'),
  _Case('a minus sign stays first with negatives', '-4', '-4', negatives: true),
  _Case('a second minus sign drops', '-4-', '-4', negatives: true),
];

void main() {
  group('numberInputFormatters', () {
    for (final entry in _cases) {
      test('input: ${entry.name}', () {
        expect(
          _entered(
            entry.typed,
            before: entry.before,
            decimals: entry.decimals,
            negatives: entry.negatives,
          ),
          entry.shows,
        );
      });
    }
  });

  group('isDecimalField', () {
    for (final (step, min, max, decimal) in <(num, num?, num?, bool)>[
      (1, null, null, false),
      (0.1, null, null, true),
      (1, 0.5, null, true),
      (1, null, 9.5, true),
      (2, -4, 10, false),
    ]) {
      test('step $step, min $min, max $max takes decimals: $decimal', () {
        expect(isDecimalField(step: step, min: min, max: max), decimal);
      });
    }
  });

  group('formatNumber and parseNumber', () {
    test('a whole number shows no point and a fractional one its decimals', () {
      expect(formatNumber(4.0), '4');
      expect(formatNumber(2.5), '2.5');
      expect(formatNumber(double.nan), '');
      expect(formatNumber(double.infinity), '');
    });

    test('an empty, unreadable, or infinite text reads no number', () {
      expect(parseNumber(''), isNull);
      expect(parseNumber('-'), isNull);
      expect(parseNumber('Infinity'), isNull);
      expect(parseNumber('2.'), 2);
    });
  });

  group('NumberEditor', () {
    for (final unit in [null, 'guests']) {
      testWidgets('screen reader: with unit $unit an emptied text reads no '
          'value and no step value, and the typed number reads both', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            Overlay.wrap(
              child: NumberEditor(
                value: 3,
                onChanged: (_) {},
                min: null,
                max: null,
                step: 1,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.left,
                semanticsLabel: 'Count',
                unit: unit,
                builder: (context, editable) => editable,
              ),
            ),
          ),
        );
        final editable = find.byType(EditableText);
        final suffix = unit == null ? '' : ' $unit';
        await tester.enterText(editable, '');
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          tester.getSemantics(editable),
          isSemantics(value: '', increasedValue: '', decreasedValue: ''),
        );
        await tester.enterText(editable, '8');
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          tester.getSemantics(editable),
          isSemantics(value: '8$suffix', increasedValue: '4$suffix'),
        );
        handle.dispose();
      });
    }
  });
}
