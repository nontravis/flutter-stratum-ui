import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Verification code';
const _error = 'Incorrect code';
const _longError =
    'The code you entered does not match the code in the text message we sent';
const _reference = 'ABCD';
const _referenceLine = 'Reference: ABCD';
const _code = '427';
const _wideParent = 600.0;
const _narrowParent = 240.0;
const _cellHeight = 58.0;
const _gap = 12.0;
const _rowFloor = 24.0;
const _tolerance = 0.5;

/// WCAG 1.4.3: 4.5:1, or 3:1 from 18 point (24 px) text up.
const _normalTextRatio = 4.5;
const _largeTextRatio = 3.0;

Widget _host(
  Widget child, {
  double width = _wideParent,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
  Locale locale = const Locale('en'),
}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
  theme: theme,
);

StratumPinInput _field({
  String? errorText,
  String? reference,
  String Function(String reference)? referenceLabel,
  String code = '',
  bool secure = true,
  StratumFieldStyle style = StratumFieldStyle.outline,
}) {
  final controller = TextEditingController(text: code);
  addTearDown(controller.dispose);
  return StratumPinInput(
    semanticLabel: _label,
    controller: controller,
    secure: secure,
    errorText: errorText,
    reference: reference,
    referenceLabel: referenceLabel,
    style: style,
  );
}

Finder get _subject => find.byType(StratumPinInput);

Finder get _cells => find.descendant(
  of: find.byType(PinInputCells),
  matching: find.byType(ContainerLayout),
);

/// The fill and the border color the cell at [index] paints.
(Color, Color) _paintedCell(WidgetTester tester, int index) {
  final fills = <Color>[];
  final borders = <Color>[];
  expect(
    tester.renderObject(_cells.at(index)),
    paints..everything((method, arguments) {
      if (method == #drawRRect) fills.add((arguments[1] as Paint).color);
      if (method == #drawDRRect) borders.add((arguments[2] as Paint).color);
      return true;
    }),
  );
  return (fills.single, borders.single);
}

double _lineHeight(WidgetTester tester, String text) {
  final style = tester.widget<Text>(find.text(text)).style!;
  final scaler = MediaQuery.textScalerOf(tester.element(find.text(text)));
  return scaler.scale(style.fontSize!) * style.height!;
}

double _contrast(Color ink, Color page) {
  final shown = Color.alphaBlend(ink, page).computeLuminance();
  final back = page.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('StratumPinInput error and reference', () {
    testWidgets('an error turns every cell negative, the shaded fill kept', (
      tester,
    ) async {
      for (final style in StratumFieldStyle.values) {
        await tester.pumpWidget(
          _host(_field(style: style, errorText: _error, code: _code)),
        );
        await tester.pumpAndSettle();

        final colors = StratumTheme.of(tester.element(_subject)).color;
        final fill = style == StratumFieldStyle.shaded
            ? colors.background.control.inputShaded
            : colors.background.subtle.negative;
        expect(_cells, findsNWidgets(6));
        for (var index = 0; index < 6; index++) {
          final (painted, border) = _paintedCell(tester, index);
          final reason = '${style.name} cell $index';
          expect(painted, isSameColorAs(fill), reason: reason);
          expect(
            border,
            isSameColorAs(colors.border.color.negative),
            reason: reason,
          );
        }
      }
    });

    testWidgets('the error text shows alone, centered below the row', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_field(errorText: _error)));

      final texts = tester.widgetList<Text>(
        find.descendant(of: _subject, matching: find.byType(Text)),
      );
      expect(texts.map((text) => text.data), [_error]);
      final line = tester.getRect(find.text(_error));
      final field = tester.getRect(_subject);
      expect(line.center.dx, closeTo(field.center.dx, _tolerance));
      expect(
        line.center.dy,
        closeTo(field.top + _cellHeight + _gap + _rowFloor / 2, _tolerance),
      );
      expect(
        texts.single.style!.color,
        StratumTheme.of(tester.element(_subject)).color.text.color.negative,
      );
    });

    testWidgets('the two lines take their type styles', (tester) async {
      await tester.pumpWidget(
        _host(_field(errorText: _error, reference: _reference)),
      );

      final context = tester.element(_subject);
      final color = StratumTheme.of(context).color.text.color.negative;
      // The theme's window scale adds 0.5 to each size at the test window.
      for (final (text, type, size, lineHeight) in [
        (_error, StratumTextStyle.paragraph.s14.color(color), 14.5, 24.0),
        (_referenceLine, StratumTextStyle.body.s12.colorSecondary, 12.5, 16.0),
      ]) {
        final style = tester.widget<Text>(find.text(text)).style!;
        expect(style, type.build(context), reason: text);
        expect(style.fontSize, size, reason: text);
        expect(
          style.fontSize! * style.height!,
          closeTo(lineHeight, _tolerance),
          reason: text,
        );
      }
    });

    testWidgets('the error row keeps its floor under a shorter line', (
      tester,
    ) async {
      for (final errorText in [null, _error]) {
        await tester.pumpWidget(
          _host(_field(errorText: errorText), textScale: 0.8),
        );

        expect(
          tester.getSize(_subject).height,
          closeTo(_cellHeight + _gap + _rowFloor, _tolerance),
          reason: 'error: $errorText',
        );
      }
    });

    testWidgets('a one-line error moves neither the cells nor the reference', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(
          _host(_field(reference: _reference), textScale: scale),
        );
        final cell = tester.getRect(_cells.first);
        final reference = tester.getRect(find.text(_referenceLine));
        if (scale == 1) {
          expect(
            reference.top - cell.bottom,
            closeTo(_gap + _rowFloor + _gap, _tolerance),
          );
        }

        await tester.pumpWidget(
          _host(
            _field(errorText: _error, reference: _reference),
            textScale: scale,
          ),
        );

        expect(
          tester.getSize(find.text(_error)).height,
          closeTo(_lineHeight(tester, _error), _tolerance),
          reason: 'one line at $scale',
        );
        expect(tester.getRect(_cells.first), cell, reason: 'at $scale');
        expect(
          tester.getRect(find.text(_referenceLine)),
          reference,
          reason: 'at $scale',
        );
      }
    });

    testWidgets('a wrapped error grows its row', (tester) async {
      await tester.pumpWidget(
        _host(_field(reference: _reference), width: _narrowParent),
      );
      final before = tester.getRect(find.text(_referenceLine));

      await tester.pumpWidget(
        _host(
          _field(errorText: _longError, reference: _reference),
          width: _narrowParent,
        ),
      );

      final line = tester.getRect(find.text(_longError));
      final reference = tester.getRect(find.text(_referenceLine));
      expect(line.height, greaterThan(_rowFloor));
      expect(reference.top, greaterThan(before.top));
      expect(reference.top, closeTo(line.bottom + _gap, _tolerance));
    });

    testWidgets('the reference line reads the built-in text in English and '
        'Thai', (tester) async {
      for (final (language, line) in [
        ('en', _referenceLine),
        ('th', 'อ้างอิง: ABCD'),
      ]) {
        await tester.pumpWidget(
          _host(_field(reference: _reference), locale: Locale(language)),
        );
        await tester.pumpAndSettle();

        expect(find.text(line), findsOneWidget, reason: language);
      }
    });

    testWidgets('a reference builder replaces the whole line', (tester) async {
      await tester.pumpWidget(
        _host(
          _field(
            reference: _reference,
            referenceLabel: (reference) => 'Ref $reference',
          ),
        ),
      );

      expect(find.text('Ref ABCD'), findsOneWidget);
      expect(find.textContaining(_referenceLine), findsNothing);
    });

    testWidgets('no reference draws no line', (tester) async {
      await tester.pumpWidget(_host(_field()));

      expect(find.textContaining('Reference'), findsNothing);
      expect(
        tester.getSize(_subject).height,
        closeTo(_cellHeight + _gap + _rowFloor, _tolerance),
      );
    });

    test('an empty error text or reference asserts', () {
      final empty = String.fromCharCodes(const []);

      expect(
        () => StratumPinInput(semanticLabel: _label, errorText: empty),
        throwsAssertionError,
      );
      expect(
        () => StratumPinInput(semanticLabel: _label, reference: empty),
        throwsAssertionError,
      );
    });

    testWidgets('a builder that returns empty text asserts', (tester) async {
      await tester.pumpWidget(
        _host(_field(reference: _reference, referenceLabel: (_) => '')),
      );

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('both lines stay centered under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _field(errorText: _error, reference: _reference),
          textDirection: TextDirection.rtl,
        ),
      );

      final center = tester.getCenter(_subject).dx;
      for (final line in [_error, _referenceLine]) {
        expect(
          tester.getCenter(find.text(line)).dx,
          closeTo(center, _tolerance),
          reason: line,
        );
      }
    });

    testWidgets('text scale: the error and reference lines wrap with no '
        'overflow', (tester) async {
      const reference = 'ABCD-EFGH-IJKL-MNOP';
      await tester.pumpWidget(
        _host(
          _field(errorText: _longError, reference: reference),
          width: _narrowParent,
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      final field = tester.getRect(_subject);
      for (final text in [_longError, 'Reference: $reference']) {
        final line = tester.getRect(find.text(text));
        expect(
          line.height,
          greaterThan(_lineHeight(tester, text) * 1.5),
          reason: text,
        );
        expect(line.left, greaterThanOrEqualTo(field.left), reason: text);
        expect(line.right, lessThanOrEqualTo(field.right), reason: text);
        expect(line.bottom, lessThanOrEqualTo(field.bottom), reason: text);
      }
    });

    testWidgets('contrast in every theme: digits, error, and reference', (
      tester,
    ) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        for (final (style, errorText) in [
          for (final style in StratumFieldStyle.values)
            for (final errorText in [null, _error]) (style, errorText),
        ]) {
          await tester.pumpWidget(
            _host(
              _field(
                style: style,
                errorText: errorText,
                reference: _reference,
                code: '4',
                secure: false,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();

          final page = theme.color.background.defaults.normal;
          final (fill, _) = _paintedCell(tester, 0);
          // The editor holds the same digit, so it is read from its cell.
          final digit = find.descendant(of: _cells, matching: find.text('4'));
          final pairs = [
            ('4', digit, Color.alphaBlend(fill, page), _largeTextRatio),
            (_referenceLine, find.text(_referenceLine), page, _normalTextRatio),
            if (errorText != null)
              (errorText, find.text(errorText), page, _normalTextRatio),
          ];
          for (final (text, finder, back, minimum) in pairs) {
            final ink = tester.widget<Text>(finder).style!.color!;
            final ratio = _contrast(ink, back);
            if (ratio < minimum) {
              low.add(
                '$name ${style.name} '
                '${errorText == null ? 'plain' : 'negative'}: '
                '"$text" ${ratio.toStringAsFixed(2)}:1',
              );
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }

      // The reference line takes Figma's `text.default.secondary`, which the
      // light theme keeps as drawn: 3.98:1 on the light page. Nothing else may
      // fall short.
      expect(low, [
        for (final style in StratumFieldStyle.values)
          for (final state in ['plain', 'negative'])
            'light ${style.name} $state: "$_referenceLine" 3.98:1',
      ]);
    });
  });
}
