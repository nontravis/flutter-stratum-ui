import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/cut_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The test font draws every glyph, the ellipsis included, as a square of its
/// font size.
const _small = TextStyle(fontSize: 10);
const _large = TextStyle(fontSize: 20);
const _head = 'abcdefgh';
const _tail = 'end';
const _whole = '$_head$_tail';

/// 190 wide whole; cut, 20 for each kept character and 40 for the rest.
const _wholeWidth = 190.0;
const _threeKeptWidth = 110.0;
const _noneKeptWidth = 45.0;
const _tooNarrow = 5.0;
const _roomy = 400.0;

const _weightedFamily = 'CutTextRoboto';

/// Loads [_weightedFamily], wider in bold, from the Roboto files every Flutter
/// SDK caches.
Future<void> _loadWeightedFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) fail('FLUTTER_ROOT is unset; run under flutter test.');
  final loader = FontLoader(_weightedFamily);
  for (final face in ['Regular', 'Bold']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
    );
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

TextSpan _twoSizes(int kept) => TextSpan(
  children: [
    TextSpan(text: _head.substring(0, kept), style: _large),
    TextSpan(text: kept == _head.length ? _tail : '…$_tail'),
  ],
);

TextSpan _oneRun(int kept) => TextSpan(
  text: kept == _head.length ? _whole : '${_head.substring(0, kept)}…$_tail',
);

int _fit(double maxWidth) => fitCut(
  most: _head.length,
  spanOf: (kept) => TextSpan(style: _small, children: [_twoSizes(kept)]),
  maxWidth: maxWidth,
  scaler: TextScaler.noScaling,
  direction: TextDirection.ltr,
);

Widget _cutText({
  CutSpanBuilder spanOf = _twoSizes,
  TextStyle style = _small,
  bool isAlwaysCut = false,
  TextDirection? textDirection,
  String? semanticsLabel,
}) => CutText(
  text: _whole,
  most: _head.length,
  spanOf: spanOf,
  isAlwaysCut: isAlwaysCut,
  style: style,
  textDirection: textDirection,
  semanticsLabel: semanticsLabel,
);

Widget _boxed(double width, Widget child) => themedHost(
  ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width),
    child: child,
  ),
);

String _shown(WidgetTester tester) =>
    tester.widget<RichText>(find.byType(RichText)).text.toPlainText();

Future<void> _restMouseOnText(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(find.byType(CutText)));
  await tester.pump(tooltipHoverDelay);
  await tester.pumpAndSettle();
}

final Finder _wholeInTooltip = find.descendant(
  of: find.byType(StratumSimpleTooltip),
  matching: find.text(_whole),
);

void main() {
  testWidgets('the longest text that fits shows', (tester) async {
    expect(_fit(_wholeWidth), _head.length);
    expect(_fit(_wholeWidth - 1), _head.length - 1);
    expect(_fit(_threeKeptWidth), 3);

    await tester.pumpWidget(_boxed(_threeKeptWidth, _cutText()));

    expect(_shown(tester), 'abc…end');
  });

  testWidgets('nothing fits: zero is kept and nothing throws', (tester) async {
    expect(_fit(_tooNarrow), 0);

    await tester.pumpWidget(_boxed(_tooNarrow, _cutText()));

    expect(_shown(tester), '…end');
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unbounded width keeps it whole', (tester) async {
    await tester.pumpWidget(
      _boxed(
        _threeKeptWidth,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _cutText(),
        ),
      ),
    );

    expect(_shown(tester), _whole);
  });

  testWidgets('the widest it asks for is the whole text and the narrowest is '
      'none', (tester) async {
    await tester.pumpWidget(_boxed(_threeKeptWidth, _cutText()));
    final box = tester.renderObject<RenderBox>(find.byType(CutText));

    expect(box.getMaxIntrinsicWidth(double.infinity), _wholeWidth);
    expect(box.getMinIntrinsicWidth(double.infinity), 0);
  });

  testWidgets('its dry baseline is the baseline it paints', (tester) async {
    const baselineTop = 60.0;
    for (final width in [_roomy, _threeKeptWidth, _noneKeptWidth]) {
      await tester.pumpWidget(
        _boxed(
          width,
          Baseline(
            baseline: baselineTop,
            baselineType: TextBaseline.alphabetic,
            child: _cutText(),
          ),
        ),
      );
      final box = tester.renderObject<RenderBox>(find.byType(CutText));
      final textTop =
          tester.getTopLeft(find.byType(CutText)).dy -
          tester.getTopLeft(find.byType(Baseline)).dy;

      expect(
        box.getDryBaseline(box.constraints, TextBaseline.alphabetic),
        moreOrLessEquals(baselineTop - textTop),
        reason: 'width $width',
      );
    }
  });

  testWidgets('a cut that drops the larger run asks for the height it draws', (
    tester,
  ) async {
    for (final (width, height) in [
      (_roomy, _large.fontSize!),
      (_noneKeptWidth, _small.fontSize!),
    ]) {
      await tester.pumpWidget(
        _boxed(width, IntrinsicHeight(child: _cutText())),
      );
      final box = tester.renderObject<RenderBox>(find.byType(CutText));

      expect(box.size.height, height, reason: 'width $width');
      expect(box.getMinIntrinsicHeight(width), height, reason: 'width $width');
    }
  });

  testWidgets('the platform bold text setting cuts a text that fits only at '
      'its own weight', (tester) async {
    await tester.runAsync(_loadWeightedFont);
    const style = TextStyle(fontFamily: _weightedFamily, fontSize: 20);
    final painter = TextPainter(
      text: const TextSpan(text: _whole, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final regularWidth = painter.width;
    painter.dispose();

    for (final (bold, shown) in [(false, _whole), (true, 'abcdef…$_tail')]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(boldText: bold),
          child: _boxed(regularWidth, _cutText(spanOf: _oneRun, style: style)),
        ),
      );

      expect(_shown(tester), shown, reason: 'bold $bold');
    }
  });

  testWidgets('a cut text opens its whole text in a tooltip, and a whole one '
      'opens none', (tester) async {
    await tester.pumpWidget(_boxed(_threeKeptWidth, _cutText()));
    await _restMouseOnText(tester);
    expect(_wholeInTooltip, findsOneWidget);

    await tester.pumpWidget(_boxed(_roomy, _cutText()));
    await tester.pumpAndSettle();
    expect(_wholeInTooltip, findsNothing);
  });

  testWidgets('isAlwaysCut opens it with room to spare', (tester) async {
    await tester.pumpWidget(_boxed(_roomy, _cutText(isAlwaysCut: true)));
    await _restMouseOnText(tester);

    expect(_wholeInTooltip, findsOneWidget);
  });

  testWidgets('one unstyled run draws a plain text, and styled runs draw a '
      'rich one', (tester) async {
    Text drawn() => tester.widget<Text>(find.byType(Text));

    await tester.pumpWidget(_boxed(_roomy, _cutText(spanOf: _oneRun)));
    expect(drawn().data, _whole);

    await tester.pumpWidget(_boxed(_roomy, _cutText()));
    expect(drawn().data, isNull);
    expect(drawn().textSpan, _twoSizes(_head.length));

    await tester.pumpWidget(
      _boxed(
        _roomy,
        _cutText(
          spanOf: (_) => const TextSpan(text: _whole, style: _large),
        ),
      ),
    );
    expect(drawn().textSpan?.style, _large);
  });

  testWidgets('a cut text reads whole, or as the label it is given', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_boxed(_threeKeptWidth, _cutText()));
    expect(find.bySemanticsLabel(_whole), findsOneWidget);

    await tester.pumpWidget(
      _boxed(_threeKeptWidth, _cutText(semanticsLabel: 'Spoken')),
    );
    expect(find.bySemanticsLabel('Spoken'), findsOneWidget);
    expect(find.bySemanticsLabel(_whole), findsNothing);
    handle.dispose();
  });

  testWidgets('its own text direction wins over the one around it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _boxed(_threeKeptWidth, _cutText(textDirection: TextDirection.rtl)),
    );

    expect(
      tester.widget<RichText>(find.byType(RichText)).textDirection,
      TextDirection.rtl,
    );
  });
}
