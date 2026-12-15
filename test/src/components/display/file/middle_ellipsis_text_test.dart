import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The test font draws every glyph, the ellipsis included, as a square of its
/// font size, so a width of N * [_glyph] holds N characters.
const double _glyph = 10;
const _style = TextStyle(fontSize: _glyph);
const _name = 'quarterly-budget-report.xlsx';

String _fit(
  String name,
  double width, {
  TextScaler scaler = TextScaler.noScaling,
  TextDirection direction = TextDirection.ltr,
}) => middleEllipsize(name, width, _style, scaler, direction);

double _widthOf(String text, {double scale = 1}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: _style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.linear(scale),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

Widget _host(
  Widget child, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: themedHost(child, textDirection: direction),
);

Widget _boxed(String name, double width) => SizedBox(
  width: width,
  child: MiddleEllipsisText(name, style: _style),
);

String _shown(WidgetTester tester) =>
    tester.widget<Text>(find.byType(Text)).data!;

void main() {
  group('middleEllipsize', () {
    test('long name shortens in the middle and keeps the extension', () {
      final shown = _fit(_name, 100);

      expect(shown, 'qu…rt.xlsx');
      expect(_widthOf(shown), lessThanOrEqualTo(100));
    });

    test('fitting name stays whole', () {
      expect(_fit('budget.xlsx', 110), 'budget.xlsx');
      expect(_fit('budget.xlsx', 200), 'budget.xlsx');
      expect(_fit('', 100), '');
    });

    test('name with no extension keeps its head and its tail', () {
      final shown = _fit('averyveryverylongname', 100);

      expect(shown, 'avery…name');
      expect(_widthOf(shown), lessThanOrEqualTo(100));
    });

    test('name that is only an extension shortens without losing its dot', () {
      final shown = _fit('.environment', 50);

      expect(shown, startsWith('.'));
      expect(shown, contains('…'));
      expect(_widthOf(shown), lessThanOrEqualTo(50));
      expect(_fit('.env', 100), '.env');
    });

    test('width smaller than the ellipsis keeps the ellipsis and the '
        'extension without an error', () {
      expect(_fit(_name, 5), '….xlsx');
      expect(_fit(_name, 0), '….xlsx');
      expect(_fit(_name, -4), '….xlsx');
      expect(_fit('averyveryverylongname', 5), '…');
    });

    test('unbounded width keeps the whole name', () {
      expect(_fit(_name, double.infinity), _name);
    });

    test('text scale 2.0 keeps fewer characters', () {
      final shown = _fit(_name, 200, scaler: const TextScaler.linear(2));

      expect(shown, 'qu…rt.xlsx');
      expect(_widthOf(shown, scale: 2), lessThanOrEqualTo(200));
    });

    test('right-to-left direction shortens a name without an error', () {
      const name = 'דוח-רבעוני-ארוך-מאוד.pdf';
      final shown = _fit(name, 100, direction: TextDirection.rtl);

      expect(shown, contains('…'));
      expect(shown, endsWith('.pdf'));
      expect(_widthOf(shown), lessThanOrEqualTo(100));
    });

    test('a character of two code units is never split', () {
      final shown = _fit('😀😀😀😀😀😀😀😀.png', 60);

      expect(shown.runes.every((rune) => rune != 0xFFFD), isTrue);
      expect(shown, endsWith('….png'));
    });
  });

  group('MiddleEllipsisText', () {
    testWidgets('long name shortens in the middle', (tester) async {
      await tester.pumpWidget(_host(_boxed(_name, 100)));

      expect(_shown(tester), 'qu…rt.xlsx');
      expect(tester.takeException(), isNull);
      expect(tester.widget<Text>(find.byType(Text)).maxLines, 1);
    });

    testWidgets('fitting name stays whole', (tester) async {
      await tester.pumpWidget(_host(_boxed('budget.xlsx', 200)));

      expect(_shown(tester), 'budget.xlsx');
    });

    testWidgets('shortened name reads in full', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_boxed(_name, 100)));

      expect(find.bySemanticsLabel(_name), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a name shortened in the middle shows its full name with the '
        'extension after a rest', (tester) async {
      final bubble = find.descendant(
        of: find.byType(StratumSimpleTooltip),
        matching: find.text(_name),
      );
      await tester.pumpWidget(_host(_boxed(_name, 100)));
      await tester.pump();
      expect(bubble, findsNothing);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(Text)));
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();

      expect(bubble, findsOneWidget);
    });

    testWidgets('a name that fits opens nothing', (tester) async {
      await tester.pumpWidget(_host(_boxed('budget.xlsx', 200)));
      await tester.pump();

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(Text)));
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();

      expect(find.byType(StratumSimpleTooltip), findsNothing);
    });

    testWidgets('a wider box shows more of the name', (tester) async {
      await tester.pumpWidget(_host(_boxed(_name, 100)));
      final narrow = _shown(tester).length;
      await tester.pumpWidget(_host(_boxed(_name, 160)));

      expect(_shown(tester).length, greaterThan(narrow));
    });

    testWidgets('text scale 2.0: no clip and no overflow error', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_boxed('budget.xlsx', 150)));
      expect(_shown(tester), 'budget.xlsx');

      await tester.pumpWidget(_host(_boxed('budget.xlsx', 150), scale: 2));

      expect(tester.takeException(), isNull);
      expect(_shown(tester), contains('…'));
      expect(tester.getSize(find.byType(Text)).width, lessThanOrEqualTo(150));
    });

    testWidgets('intrinsic size: the file row lays out inside an intrinsic '
        'height and an intrinsic width', (tester) async {
      const file = StratumFile(
        name: 'quarterly-budget-report-final-version-2026.xlsx',
      );
      for (final wrap in <Widget Function(Widget)>[
        (child) => IntrinsicHeight(child: child),
        (child) => IntrinsicWidth(child: child),
      ]) {
        await tester.pumpWidget(_host(SizedBox(width: 200, child: wrap(file))));

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StratumFile)).width,
          lessThanOrEqualTo(200),
        );
      }
    });

    testWidgets('intrinsic size: the widest the text asks for is the whole '
        'name, the narrowest is none', (tester) async {
      await tester.pumpWidget(
        _host(
          const Align(
            child: IntrinsicWidth(
              child: MiddleEllipsisText(_name, style: _style),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(MiddleEllipsisText)).width,
        _name.length * _glyph,
      );
      expect(_shown(tester), _name);
    });

    testWidgets('a box narrower than the ellipsis throws nothing', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_boxed(_name, 4)));

      expect(tester.takeException(), isNull);
    });

    testWidgets('right-to-left direction shortens the name', (tester) async {
      await tester.pumpWidget(
        _host(
          _boxed('דוח-רבעוני-ארוך-מאוד.pdf', 100),
          direction: TextDirection.rtl,
        ),
      );

      expect(_shown(tester), contains('…'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the platform bold text setting measures at the bold weight', (
      tester,
    ) async {
      FontWeight? measuredWeight() {
        final box = find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_IntrinsicSafeBox',
        );
        // The measuring box is private; its style is the measuring style.
        return ((tester.widget(box) as dynamic).style as TextStyle).fontWeight;
      }

      for (final bold in [false, true]) {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(boldText: bold),
            child: themedHost(_boxed(_name, 120)),
          ),
        );
        expect(measuredWeight() == FontWeight.bold, bold, reason: 'bold $bold');
      }
    });
  });
}
