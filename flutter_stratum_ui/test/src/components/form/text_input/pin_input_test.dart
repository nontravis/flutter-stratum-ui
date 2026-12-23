import 'package:flutter/foundation.dart'
    show FlutterMemoryAllocations, ObjectDisposed, ObjectEvent;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Verification code';
const _dot = '•';
const _defaultLength = 6;
const _minLength = 4;
const _maxLength = 8;
const _cellMaxWidth = 48.0;
const _cellHeight = 58.0;
const _cellGap = 12.0;
const _tolerance = 0.5;
const _wideParent = 600.0;
const _narrowParent = 240.0;
const _phoneWidth = 360.0;

/// The width that six cells of the widest size and their gaps fill.
const _exactParent = 348.0;

Widget _host(
  Widget child, {
  double width = _wideParent,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: SizedBox(width: width, child: child),
  ),
  textDirection: textDirection,
);

StratumPinInput _field({
  int length = _defaultLength,
  String code = '',
  bool secure = true,
  StratumFieldStyle style = StratumFieldStyle.outline,
}) {
  final controller = TextEditingController(text: code);
  addTearDown(controller.dispose);
  return StratumPinInput(
    semanticLabel: _label,
    length: length,
    controller: controller,
    secure: secure,
    style: style,
  );
}

/// The fake theme with a 24 point header line taller than a cell.
StratumThemeData _tallLineTheme() {
  const type = '{ weight: 400, sizes: { s24: { spaceHeight: 40 } } }';
  final document = loadYaml('''
typography:
  fonts:
    plain: { family: Roboto }
  families:
    default:
      header: plain
      paragraph: plain
      body: plain
      table: plain
      number: plain
      code: plain
      mono: plain
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

Finder get _subject => find.byType(StratumPinInput);

Finder get _cells => find.descendant(
  of: find.byType(PinInputCells),
  matching: find.byType(ContainerLayout),
);

List<Rect> _cellRects(WidgetTester tester) => [
  for (var index = 0; index < _cells.evaluate().length; index++)
    tester.getRect(_cells.at(index)),
];

Finder _textIn(int cell) =>
    find.descendant(of: _cells.at(cell), matching: find.byType(Text));

/// [count] cells of [width] each, 12 apart on one line, centered in the field.
void _expectCenteredRow(
  WidgetTester tester, {
  required int count,
  required double width,
}) {
  final rects = _cellRects(tester);
  final field = tester.getRect(_subject);
  expect(rects, hasLength(count));
  for (final rect in rects) {
    expect(rect.width, closeTo(width, _tolerance));
    expect(rect.top, closeTo(rects.first.top, _tolerance));
  }
  for (var index = 1; index < count; index++) {
    final gap = rects[index].left - rects[index - 1].right;
    expect(gap, closeTo(_cellGap, _tolerance));
  }
  expect(
    rects.first.left - field.left,
    closeTo(field.right - rects.last.right, _tolerance),
  );
}

/// Every cell is as high as the first one; returns that height.
double _sharedCellHeight(WidgetTester tester) {
  final rects = _cellRects(tester);
  for (final rect in rects) {
    expect(rect.height, closeTo(rects.first.height, _tolerance));
  }
  return rects.first.height;
}

void main() {
  group('StratumPinInput', () {
    testWidgets('draws as many cells as the length, six when unset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumPinInput(semanticLabel: _label)),
      );
      expect(_cells, findsNWidgets(_defaultLength));

      for (final length in [_minLength, _maxLength]) {
        await tester.pumpWidget(_host(_field(length: length)));
        expect(_cells, findsNWidgets(length));
      }
    });

    test('a length out of range asserts', () {
      for (final length in [_minLength, _maxLength]) {
        expect(
          StratumPinInput(semanticLabel: _label, length: length).length,
          length,
        );
      }
      for (final length in [_minLength - 1, _maxLength + 1]) {
        expect(
          () => StratumPinInput(semanticLabel: _label, length: length),
          throwsAssertionError,
        );
      }
    });

    test('an empty semantic label asserts', () {
      final label = String.fromCharCodes(const []);

      expect(() => StratumPinInput(semanticLabel: label), throwsAssertionError);
    });

    testWidgets(
      'cells share a wide, an exact, and a narrow parent equally in one '
      'centered row',
      (tester) async {
        for (final (parent, cell) in [
          (_wideParent, _cellMaxWidth),
          (_exactParent, _cellMaxWidth),
          (_narrowParent, 30.0),
        ]) {
          await tester.pumpWidget(_host(_field(), width: parent));

          _expectCenteredRow(tester, count: _defaultLength, width: cell);
        }
      },
    );

    testWidgets('the smallest and largest length fit a phone width', (
      tester,
    ) async {
      for (final (length, cell) in [
        (_minLength, _cellMaxWidth),
        (_maxLength, 34.5),
      ]) {
        await tester.pumpWidget(
          _host(_field(length: length), width: _phoneWidth),
        );

        _expectCenteredRow(tester, count: length, width: cell);
      }
    });

    testWidgets('a cell keeps its drawn height at unscaled text', (
      tester,
    ) async {
      for (final style in StratumFieldStyle.values) {
        await tester.pumpWidget(_host(_field(style: style, code: '42')));

        expect(_sharedCellHeight(tester), closeTo(_cellHeight, _tolerance));
      }
    });

    testWidgets('lays out inside an intrinsic-width parent', (tester) async {
      await tester.pumpWidget(themedHost(IntrinsicWidth(child: _field())));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, closeTo(_exactParent, _tolerance));
      _expectCenteredRow(tester, count: _defaultLength, width: _cellMaxWidth);
    });

    testWidgets('a secure field draws a dot per digit and no digit', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_field(code: '427')));

      expect(find.text(_dot), findsNWidgets(3));
      for (final digit in ['4', '2', '7']) {
        expect(find.text(digit), findsNothing);
      }
    });

    testWidgets('a field that sets no secure flag draws dots', (tester) async {
      final controller = TextEditingController(text: '427');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(StratumPinInput(semanticLabel: _label, controller: controller)),
      );

      expect(find.text(_dot), findsNWidgets(3));
      for (final digit in ['4', '2', '7']) {
        expect(find.text(digit), findsNothing);
      }
    });

    testWidgets('a swapped controller drives the row in place of the old one', (
      tester,
    ) async {
      final first = TextEditingController(text: '1');
      final second = TextEditingController(text: '22');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      Widget field(TextEditingController controller) => _host(
        StratumPinInput(
          semanticLabel: _label,
          controller: controller,
          secure: false,
        ),
      );
      await tester.pumpWidget(field(first));

      await tester.pumpWidget(field(second));
      expect(find.text('2'), findsNWidgets(2));
      expect(find.text('1'), findsNothing);

      first.text = '333';
      await tester.pump();
      expect(find.text('3'), findsNothing);

      second.text = '4444';
      await tester.pump();
      expect(find.text('4'), findsNWidgets(4));
    });

    testWidgets("an outside controller disposes the field's own one", (
      tester,
    ) async {
      final outside = TextEditingController();
      addTearDown(outside.dispose);
      await tester.pumpWidget(
        _host(const StratumPinInput(semanticLabel: _label)),
      );
      final disposed = <Object>[];
      void record(ObjectEvent event) {
        if (event is ObjectDisposed && event.object is TextEditingController) {
          disposed.add(event.object);
        }
      }

      FlutterMemoryAllocations.instance.addListener(record);
      addTearDown(
        () => FlutterMemoryAllocations.instance.removeListener(record),
      );

      await tester.pumpWidget(
        _host(StratumPinInput(semanticLabel: _label, controller: outside)),
      );

      expect(disposed, hasLength(1));
      expect(disposed.single, isNot(same(outside)));
    });

    testWidgets('a theme line taller than the cell grows the cells', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _wideParent,
            child: _field(code: '42'),
          ),
          theme: _tallLineTheme(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_sharedCellHeight(tester), greaterThan(_cellHeight));
    });

    testWidgets('a plain field draws each digit', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          StratumPinInput(
            semanticLabel: _label,
            controller: controller,
            secure: false,
          ),
        ),
      );

      controller.text = '427';
      await tester.pump();

      for (final (cell, digit) in ['4', '2', '7'].indexed) {
        expect(tester.widget<Text>(_textIn(cell)).data, digit);
      }
      expect(find.text(_dot), findsNothing);
    });

    testWidgets('an empty cell draws only its box', (tester) async {
      await tester.pumpWidget(_host(_field(code: '42')));

      for (var cell = 2; cell < _defaultLength; cell++) {
        expect(_textIn(cell), findsNothing);
      }
      expect(_cells, findsNWidgets(_defaultLength));
    });

    testWidgets('the first digit stays leftmost under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _field(code: '427', secure: false),
          textDirection: TextDirection.rtl,
        ),
      );

      final first = tester.getCenter(find.text('4')).dx;
      final second = tester.getCenter(find.text('2')).dx;
      final third = tester.getCenter(find.text('7')).dx;
      expect(first, lessThan(second));
      expect(second, lessThan(third));
      expect(first, closeTo(_cellRects(tester).first.center.dx, _tolerance));
    });

    testWidgets('text scale: digits and cells grow with no overflow', (
      tester,
    ) async {
      var digit = 0.0;
      var cell = 0.0;
      for (final scale in [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          _host(_field(code: '42', secure: false), textScale: scale),
        );

        final drawnDigit = tester.getRect(find.text('4')).height;
        final drawnCell = _sharedCellHeight(tester);
        expect(tester.takeException(), isNull);
        expect(drawnDigit, greaterThan(digit));
        expect(drawnCell, greaterThan(cell));
        digit = drawnDigit;
        cell = drawnCell;
      }
    });

    testWidgets('text scale: outline and shaded cells grow to one height', (
      tester,
    ) async {
      final heights = <double>[];
      for (final style in StratumFieldStyle.values) {
        await tester.pumpWidget(_host(_field(style: style), textScale: 2));
        heights.add(_sharedCellHeight(tester));
      }

      expect(heights.first, greaterThan(_cellHeight));
      expect(heights.last, closeTo(heights.first, _tolerance));
    });

    testWidgets('a digit wider than its cell shrinks to fit', (tester) async {
      await tester.pumpWidget(
        _host(
          _field(length: _maxLength, code: '888888', secure: false),
          width: _narrowParent,
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      _sharedCellHeight(tester);
      final cells = _cellRects(tester);
      for (var index = 0; index < 6; index++) {
        final digit = tester.getRect(_textIn(index));
        expect(digit.left, greaterThanOrEqualTo(cells[index].left));
        expect(digit.right, lessThanOrEqualTo(cells[index].right));
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: _textIn(index), matching: find.byType(RichText)),
        );
        final wholeGlyph = paragraph.getMaxIntrinsicWidth(double.infinity);
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(wholeGlyph - _tolerance),
        );
        expect(digit.width, lessThan(wholeGlyph));
      }
    });
  });
}
