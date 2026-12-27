import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode_painter.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'expired_blur_probe.dart';

const _data = 'STRATUM-42';
const _ean = '5901234123457';
const _quietUnits = 10;
const _barHeight = 80.0;
const _errorBoxInset = 11.0;
const _parentWidth = 320.0;
const _dialogWidth = 400.0;

Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double textScale = 1,
}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    child: Directionality(textDirection: TextDirection.ltr, child: child),
  ),
);

Widget _inParent(Widget barcode, {double textScale = 1}) => _host(
  Center(
    child: SizedBox(width: _parentWidth, child: barcode),
  ),
  textScale: textScale,
);

Widget _inIntrinsicWidth(Widget barcode) =>
    _host(Center(child: IntrinsicWidth(child: barcode)));

Widget _inDialog(Widget barcode, {double textScale = 1}) => _host(
  Center(
    child: IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: _dialogWidth, height: 10),
          barcode,
        ],
      ),
    ),
  ),
  textScale: textScale,
);

Finder get _glyph => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is BarcodePainter,
);
Finder get _frame => find.byType(CodeStateFrame);
Finder get _errorText => find.text("Can't show code");
Finder get _stateContent => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == '_StateContent',
);

/// The height the state content takes: from its icon to [last], plus the
/// paddings around them.
double _contentHeight(WidgetTester tester, Finder last) {
  final theme = StratumTheme.of(
    tester.element(find.byType(StratumBarcode)),
    themeMode: ThemeMode.light,
  );
  return tester.getBottomLeft(last).dy -
      tester.getTopLeft(find.byType(Icon).first).dy +
      2 * (theme.space.sm + theme.space.xs2);
}

/// The height the error look takes: the content in its box, then the box's
/// inset from the code's area.
double _errorHeight(WidgetTester tester) =>
    tester.getSize(_stateContent).height + 2 * _errorBoxInset;

/// The frame height of the plain code look, which the state looks keep.
Future<double> _codeLookHeight(
  WidgetTester tester,
  Widget Function(Widget, {double textScale}) place, {
  bool showText = true,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    place(
      StratumBarcode(data: _data, showText: showText),
      textScale: textScale,
    ),
  );
  final height = tester.getSize(_frame).height;
  await tester.pumpWidget(const SizedBox());
  return height;
}

BarcodePainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(_glyph).painter! as BarcodePainter;

/// What the glyph paints: the one path of the bars in bar units, the origin
/// it is moved to, and the units' scale along x and y.
class _Painted {
  const new(this.path, this.origin, this.scale);

  final Path path;
  final Offset origin;
  final Offset scale;
}

_Painted _painted(WidgetTester tester) {
  Offset? origin;
  Offset? scale;
  Path? path;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      switch (method) {
        case #translate:
          origin = Offset(arguments[0] as double, arguments[1] as double);
        case #scale:
          scale = Offset(arguments[0] as double, arguments[1] as double);
        case #drawPath:
          path = arguments[0] as Path;
      }
      return true;
    }),
  );
  return _Painted(path!, origin!, scale!);
}

void main() {
  group('StratumBarcode', () {
    testWidgets('draws code128 when no type is picked', (tester) async {
      await tester.pumpWidget(_inParent(const StratumBarcode(data: _data)));

      expect(
        _painter(tester).line,
        same(barLineOf(_data, StratumBarcodeType.code128)),
      );
    });

    testWidgets('draws the picked type', (tester) async {
      await tester.pumpWidget(
        _inParent(
          const StratumBarcode(data: _ean, type: StratumBarcodeType.ean13),
        ),
      );

      final line = barLineOf(_ean, StratumBarcodeType.ean13)!;
      expect(_painter(tester).line, same(line));
      expect(line.totalUnits, 95);
    });

    for (final (name, data, type) in <(String, String?, StratumBarcodeType)>[
      ('an EAN-13 of the wrong length', '12345', StratumBarcodeType.ean13),
      ('null data', null, StratumBarcodeType.code128),
      ('empty data', '', StratumBarcodeType.code128),
      ('data past the length limit', 'A' * 1001, StratumBarcodeType.code128),
      ('Thai letters', 'สวัสดี', StratumBarcodeType.code128),
      ('an emoji', '😀', StratumBarcodeType.code128),
      ('full-width digits', '１２３４', StratumBarcodeType.code128),
      ('Arabic-Indic digits', '١٢٣٤', StratumBarcodeType.code128),
      ('a lone surrogate', '\uD800', StratumBarcodeType.code128),
    ]) {
      testWidgets('unfit data shows the error look and never throws: $name', (
        tester,
      ) async {
        await tester.pumpWidget(
          _inParent(StratumBarcode(data: data, type: type)),
        );

        expect(tester.takeException(), isNull);
        expect(_errorText, findsOneWidget);
        expect(_glyph, findsNothing);
      });
    }

    testWidgets('keeps the quiet zone on both ends', (tester) async {
      await tester.pumpWidget(_inParent(const StratumBarcode(data: _data)));

      final line = barLineOf(_data, StratumBarcodeType.code128)!;
      final drawn = _painted(tester);
      final unit = _parentWidth / (line.totalUnits + 2 * _quietUnits);
      final bounds = drawn.path.getBounds();
      expect(drawn.scale.dx, closeTo(unit, 1e-9));
      expect(drawn.origin.dx + bounds.left * unit, closeTo(10 * unit, 1e-9));
      expect(
        _parentWidth - (drawn.origin.dx + bounds.right * unit),
        closeTo(10 * unit, 1e-9),
      );
    });

    testWidgets('fills the parent width with the default bar height', (
      tester,
    ) async {
      await tester.pumpWidget(_inParent(const StratumBarcode(data: _data)));

      expect(tester.getSize(_glyph), const Size(_parentWidth, _barHeight));
      expect(tester.getSize(_frame).width, _parentWidth);
    });

    testWidgets('custom width alone keeps the bar height', (tester) async {
      await tester.pumpWidget(
        _inParent(const StratumBarcode(data: _data, customWidth: 200)),
      );

      expect(tester.getSize(_glyph), const Size(200, _barHeight));
    });

    testWidgets('custom height alone fills the width', (tester) async {
      await tester.pumpWidget(
        _inParent(const StratumBarcode(data: _data, customHeight: 50)),
      );

      expect(tester.getSize(_glyph), const Size(_parentWidth, 50));
    });

    testWidgets('shows the text under the bars by default', (tester) async {
      await tester.pumpWidget(_inParent(const StratumBarcode(data: _data)));

      final text = find.text(
        barLineOf(_data, StratumBarcodeType.code128)!.text,
      );
      expect(text, findsOneWidget);
      expect(
        tester.getTopLeft(text).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(_glyph).dy),
      );
    });

    testWidgets('omits the text when showText is false', (tester) async {
      await tester.pumpWidget(
        _inParent(const StratumBarcode(data: _data, showText: false)),
      );

      expect(find.byType(Text), findsNothing);
      expect(tester.getSize(_frame).height, _barHeight);
    });

    testWidgets('text keeps the body token in the light mode', (tester) async {
      await tester.pumpWidget(
        _host(
          const Center(
            child: SizedBox(
              width: _parentWidth,
              child: StratumBarcode(data: _data),
            ),
          ),
          mode: ThemeMode.dark,
        ),
      );

      final text = find.text(
        barLineOf(_data, StratumBarcodeType.code128)!.text,
      );
      expect(
        tester.widget<Text>(text).style,
        StratumTextStyle.body.s14.regular.lightTheme.build(
          tester.element(text),
        ),
      );
    });

    testWidgets('a larger text scale enlarges the text and keeps the bars', (
      tester,
    ) async {
      await tester.pumpWidget(_inParent(const StratumBarcode(data: _data)));
      final text = find.text(
        barLineOf(_data, StratumBarcodeType.code128)!.text,
      );
      final textHeight = tester.getSize(text).height;
      final frameHeight = tester.getSize(_frame).height;

      await tester.pumpWidget(
        _inParent(const StratumBarcode(data: _data), textScale: 2),
      );

      expect(tester.getSize(text).height, greaterThan(textHeight));
      expect(tester.getSize(_glyph), const Size(_parentWidth, _barHeight));
      expect(tester.getSize(_frame).height, greaterThan(frameHeight));
    });

    testWidgets('takes its natural width in a row with no width limit', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const Row(children: [StratumBarcode(data: _data)])),
      );

      expect(tester.takeException(), isNull);
      final line = barLineOf(_data, StratumBarcodeType.code128)!;
      expect(
        tester.getSize(_glyph),
        Size((line.totalUnits + 2 * _quietUnits) * 2, _barHeight),
      );
    });

    testWidgets('a narrow expired barcode blurs its readable text past reading '
        'though its bars give a small blur', (tester) async {
      await tester.pumpWidget(
        _inParent(
          const StratumBarcode(
            data: _ean,
            type: StratumBarcodeType.ean13,
            expired: true,
            customWidth: 100,
          ),
        ),
      );

      final line = barLineOf(_ean, StratumBarcodeType.ean13)!;
      final narrowest =
          tester.getSize(_glyph).width / (line.totalUnits + 2 * _quietUnits);
      final fontSize = tester
          .widget<Text>(find.text(line.text))
          .style!
          .fontSize!;
      final sigma = expectExpiredBlurPainted(tester);
      expect(sigma, greaterThan(2 * narrowest));
      expect(sigma, greaterThanOrEqualTo(0.3 * fontSize));
    });

    testWidgets('custom width above the parent width shrinks the card', (
      tester,
    ) async {
      await tester.pumpWidget(
        _inParent(const StratumBarcode(data: _data, customWidth: 500)),
      );

      expect(tester.getSize(_frame).width, _parentWidth);
      expect(tester.getSize(_glyph), const Size(_parentWidth, _barHeight));
    });

    for (final (hostName, place, width)
        in <(String, Widget Function(Widget, {double textScale}), double)>[
          ('a parent with a width', _inParent, _parentWidth),
          ('a dialog sized by its widest child', _inDialog, _dialogWidth),
        ]) {
      testWidgets('the code look fills the width of $hostName', (tester) async {
        await tester.pumpWidget(place(const StratumBarcode(data: _data)));

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_glyph), Size(width, _barHeight));
      });

      testWidgets('the error look keeps the code look height in $hostName', (
        tester,
      ) async {
        final code = await _codeLookHeight(tester, place);
        await tester.pumpWidget(place(const StratumBarcode()));

        expect(tester.takeException(), isNull);
        final content = _errorHeight(tester);
        expect(tester.getSize(_stateContent).width, width - 2 * _errorBoxInset);
        expect(tester.getSize(_frame), Size(width, math.max(code, content)));
      });

      testWidgets('the expired look blurs the bars and text by at least one '
          'narrowest bar in $hostName', (tester) async {
        await tester.pumpWidget(
          place(const StratumBarcode(data: _data, expired: true)),
        );

        final blur = find.byType(ExpiredCodeBlur);
        final bars = find.descendant(
          of: blur,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint && widget.painter is BarcodePainter,
          ),
        );
        expect(bars, findsOneWidget);
        expect(
          find.descendant(of: blur, matching: find.text(_data)),
          findsOneWidget,
        );
        final line = barLineOf(_data, StratumBarcodeType.code128)!;
        final narrowest =
            tester.getSize(bars).width / (line.totalUnits + 2 * _quietUnits);
        expect(
          expectExpiredBlurPainted(tester),
          greaterThanOrEqualTo(narrowest),
        );
      });

      testWidgets('the expired look caches the bars and text in one repaint '
          'boundary under the blur in $hostName', (tester) async {
        await tester.pumpWidget(
          place(const StratumBarcode(data: _data, expired: true)),
        );

        final blur = find.byType(ExpiredCodeBlur);
        final boundary = find
            .ancestor(
              of: find.text(_data),
              matching: find.byType(RepaintBoundary),
            )
            .first;
        expect(find.descendant(of: blur, matching: boundary), findsOneWidget);
        expect(
          find.descendant(
            of: boundary,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint && widget.painter is BarcodePainter,
            ),
          ),
          findsOneWidget,
        );
      });

      testWidgets('the expired look keeps the code look height in $hostName', (
        tester,
      ) async {
        final code = await _codeLookHeight(tester, place);
        await tester.pumpWidget(
          place(
            StratumBarcode(data: _data, expired: true, onRefreshPressed: () {}),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Code expired'), findsOneWidget);
        expect(tester.getSize(_glyph).width, width);
        final content = _contentHeight(tester, find.byType(StratumButton));
        expect(tester.getSize(_stateContent), Size(width, content));
        expect(tester.getSize(_frame), Size(width, math.max(code, content)));
      });

      testWidgets('the loading look keeps the code look height in $hostName', (
        tester,
      ) async {
        final code = await _codeLookHeight(tester, place);
        await tester.pumpWidget(
          place(const StratumBarcode(data: _data, loading: true)),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_frame), Size(width, code));
        expect(
          tester.getSize(find.byType(StratumSquareSkeleton)),
          Size(width, code),
        );
        expect(_glyph, findsNothing);
      });
    }

    for (final (name, barcode) in <(String, StratumBarcode)>[
      ('loading', const StratumBarcode(data: _data, loading: true)),
      ('expired', const StratumBarcode(data: _data, expired: true)),
    ]) {
      testWidgets(
        'the $name look keeps the code look width in a host sized by its '
        'content',
        (tester) async {
          await tester.pumpWidget(
            _inIntrinsicWidth(const StratumBarcode(data: _data)),
          );
          final code = tester.getSize(_frame).width;
          await tester.pumpWidget(const SizedBox());

          await tester.pumpWidget(_inIntrinsicWidth(barcode));

          expect(tester.takeException(), isNull);
          expect(tester.getSize(_frame).width, code);
        },
      );
    }

    for (final (showText, textScale) in [(true, 2.0), (false, 1.0)]) {
      testWidgets(
        'loading and code looks have the same height with showText $showText '
        'at text scale $textScale',
        (tester) async {
          final code = await _codeLookHeight(
            tester,
            _inParent,
            showText: showText,
            textScale: textScale,
          );
          await tester.pumpWidget(
            _inParent(
              StratumBarcode(data: _data, showText: showText, loading: true),
              textScale: textScale,
            ),
          );

          expect(tester.getSize(_frame).height, code);
        },
      );
    }

    for (final (showText, textScale) in [
      (true, 1.0),
      (true, 2.0),
      (false, 1.0),
    ]) {
      testWidgets(
        'error and code looks have the same height with showText $showText '
        'at text scale $textScale',
        (tester) async {
          final code = await _codeLookHeight(
            tester,
            _inParent,
            showText: showText,
            textScale: textScale,
          );
          await tester.pumpWidget(
            _inParent(StratumBarcode(showText: showText), textScale: textScale),
          );

          final content = _errorHeight(tester);
          expect(tester.getSize(_frame).height, math.max(code, content));
        },
      );
    }

    testWidgets(
      'the blank text that sizes the loading look is not selectable',
      (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        Widget selectable(StratumBarcode barcode) => _host(
          Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Center(
                  child: SizedBox(
                    width: _parentWidth,
                    child: SelectableRegion(
                      focusNode: focus,
                      selectionControls: emptyTextSelectionControls,
                      child: barcode,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        await tester.pumpWidget(selectable(const StratumBarcode(data: _data)));
        final shown = find.text(
          barLineOf(_data, StratumBarcodeType.code128)!.text,
        );
        expect(SelectionContainer.maybeOf(tester.element(shown)), isNotNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          selectable(const StratumBarcode(data: _data, loading: true)),
        );
        expect(
          SelectionContainer.maybeOf(tester.element(find.text(' '))),
          isNull,
        );
      },
    );
  });
}
