import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemMouseCursors;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../chart_graph/chart_painted_text.dart';

const _minus = '\u2212';
const StratumNumberTextColor _positive = StratumNumberTextColor.positive;
const StratumNumberTextColor _negative = StratumNumberTextColor.negative;

/// The mark that keeps right-to-left parts in place; it draws nothing.
const _leftToRightMark = '\u200E';

/// The descent of the test font, as a share of its size.
const _testFontDescent = 0.25;

/// One painted text of the number, with the style it inherits.
class _Part {
  const new(this.text, this.style, this.start);

  final String text;
  final TextStyle style;

  /// Its first character in the paragraph.
  final int start;
}

Finder get _subject => find.byType(StratumNumberText);

Finder get _line =>
    find.descendant(of: _subject, matching: find.byType(RichText)).first;

Finder get _skeletonBar =>
    find.descendant(of: _subject, matching: find.byType(SkeletonShape));

Finder get _arrow => find.descendant(of: _subject, matching: find.byType(Icon));

/// The number whose every small part shows.
Widget _full({
  FontSize fontSize = FontSize.s16,
  StratumNumberTextColor textColor = StratumNumberTextColor.primary,
  bool isMono = false,
}) => StratumNumberText(
  -1234.5,
  fontSize: fontSize,
  textColor: textColor,
  prefix: '฿',
  suffix: 'BTC',
  showSuffixSpace: true,
  isApproximate: true,
  isMono: isMono,
);

List<_Part> _parts(WidgetTester tester) {
  final parts = <_Part>[];
  var offset = 0;
  void visit(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span is! TextSpan) {
      offset += 1;
      return;
    }
    if (span.text case final text?) {
      if (text != _leftToRightMark) parts.add(_Part(text, style, offset));
      offset += text.length;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(tester.widget<RichText>(_line).text, const TextStyle());
  return parts;
}

String _shown(WidgetTester tester) =>
    _parts(tester).map((part) => part.text).join();

Set<Color?> _colors(WidgetTester tester) => {
  for (final part in _parts(tester)) part.style.color,
};

IconData? _arrowGlyph(WidgetTester tester) =>
    _arrow.evaluate().isEmpty ? null : tester.widget<Icon>(_arrow).icon;

/// Where each part shows inside the line, in reading order.
List<Rect> _partRects(WidgetTester tester) {
  final paragraph = tester.renderObject<RenderParagraph>(_line);
  return [
    for (final part in _parts(tester))
      paragraph
          .getBoxesForSelection(
            TextSelection(
              baseOffset: part.start,
              extentOffset: part.start + part.text.length,
            ),
          )
          .map((box) => box.toRect())
          .reduce((a, b) => a.expandToInclude(b)),
  ];
}

double _baselineOf(WidgetTester tester, _Part part) {
  final box = tester
      .renderObject<RenderParagraph>(_line)
      .getBoxesForSelection(
        TextSelection(
          baseOffset: part.start,
          extentOffset: part.start + part.text.length,
        ),
      )
      .single
      .toRect();
  final size = part.style.fontSize!;
  return box.bottom - (box.height - size) / 2 - size * _testFontDescent;
}

/// The built number style of [size], as the theme gives it.
Future<TextStyle> _themeStyle(
  WidgetTester tester,
  FontSize size, {
  bool isMono = false,
}) async {
  late TextStyle style;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          style = StratumTextStyle.number
              .copyWith(fontSize: size, isMono: isMono)
              .build(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return style;
}

Widget _inLocale(String language, Widget child, {String? country}) =>
    Localizations(
      locale: Locale(language, country),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: child,
    );

/// [child] on the page background of [theme], so contrast reads real colors.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

Future<void> _expectReading(
  WidgetTester tester,
  Widget child,
  String expected, {
  String language = 'en',
}) async {
  await tester.pumpWidget(themedHost(_inLocale(language, child)));
  await tester.pump();
  expect(find.semantics.byLabel(expected), findsOne, reason: expected);
  expect(
    tester.getSemantics(find.bySemanticsLabel(expected)),
    matchesSemantics(label: expected),
  );
}

Future<Size> _sizeOf(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(themedHost(child));
  return tester.getSize(_subject);
}

/// The height on screen of the baseline [paragraph] paints on.
double _paintedBaseline(RenderParagraph paragraph) => paragraph
    .localToGlobal(
      Offset(
        0,
        paragraph.getDryBaseline(
          paragraph.constraints,
          TextBaseline.alphabetic,
        )!,
      ),
    )
    .dy;

int _semanticsNodeCount(WidgetTester tester) =>
    find.semantics.byPredicate((_) => true).evaluate().length;

Finder get _bubble => find.byType(StratumSimpleTooltip);

/// The text the open tooltip draws.
String _bubbleText(WidgetTester tester) =>
    tester.widget<StratumSimpleTooltip>(_bubble).text!;

/// Rests a mouse on the number until a tooltip is due.
Future<TestGesture> _rest(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(_subject));
  await tester.pump(tooltipHoverDelay);
  await tester.pump();
  return mouse;
}

/// Where [part] of the open tooltip's text is drawn.
Rect _bubbleRect(WidgetTester tester, String part) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: _bubble, matching: find.byType(RichText)),
  );
  final start = paragraph.text.toPlainText().indexOf(part);
  return paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + part.length),
      )
      .map((box) => box.toRect())
      .reduce((a, b) => a.expandToInclude(b));
}

void main() {
  group('the look', () {
    for (final (size, decimal, small) in [
      (FontSize.s56, FontSize.s36, FontSize.s24),
      (FontSize.s24, FontSize.s16, FontSize.s16),
      (FontSize.s16, FontSize.s12, FontSize.s12),
      (FontSize.s10, FontSize.s10, FontSize.s10),
    ]) {
      testWidgets("each part shows in its step on the number's baseline: "
          '${size.name}', (tester) async {
        final numberSize = (await _themeStyle(tester, size)).fontSize;
        final decimalSize = (await _themeStyle(tester, decimal)).fontSize;
        final smallSize = (await _themeStyle(tester, small)).fontSize;
        await tester.pumpWidget(themedHost(_full(fontSize: size)));

        final parts = _parts(tester);
        expect(
          [for (final part in parts) (part.text, part.style.fontSize)],
          [
            ('~', smallSize),
            (_minus, smallSize),
            ('฿', smallSize),
            ('1,234', numberSize),
            ('.50', decimalSize),
            ('BTC', smallSize),
          ],
        );
        final baseline = tester
            .renderObject<RenderParagraph>(_line)
            .getDryBaseline(const BoxConstraints(), TextBaseline.alphabetic)!;
        for (final part in parts) {
          expect(
            _baselineOf(tester, part),
            closeTo(baseline, 0.6),
            reason: part.text,
          );
        }
      });
    }

    testWidgets('the compact unit shows small with no gap before it', (
      tester,
    ) async {
      final small = (await _themeStyle(tester, FontSize.s12)).fontSize;
      await tester.pumpWidget(
        themedHost(const StratumNumberText(1234, isCompact: true)),
      );

      expect(_shown(tester), '1.2K');
      expect(_parts(tester).last.text, 'K');
      expect(_parts(tester).last.style.fontSize, small);
    });

    testWidgets('the decimals of a compact number share the size and color of '
        'its digits, and only the unit is small', (tester) async {
      final large = await _themeStyle(tester, FontSize.s16);
      final small = await _themeStyle(tester, FontSize.s12);
      for (final (value, expected) in [
        (1200, ['฿', '1', '.2', 'K']),
        (950.7, ['฿', '950', '.7']),
      ]) {
        await tester.pumpWidget(
          themedHost(StratumNumberText(value, isCompact: true, prefix: '฿')),
        );
        final parts = _parts(tester);
        expect([for (final part in parts) part.text], expected);
        final digits = parts[1].style;
        expect(digits.fontSize, large.fontSize);
        expect(parts[2].style.fontSize, large.fontSize, reason: '$value');
        expect(parts[2].style.color, digits.color, reason: '$value');
        for (final other in [parts.first, if (parts.length > 3) parts.last]) {
          expect(other.style.fontSize, small.fontSize, reason: other.text);
          expect(other.style.color, isNot(digits.color), reason: other.text);
        }
      }
    });

    testWidgets('a missing part takes no room', (tester) async {
      final style = await _themeStyle(tester, FontSize.s16);
      await tester.pumpWidget(
        themedHost(Text('1,234', style: style, softWrap: false)),
      );
      final bare = tester.getSize(find.text('1,234'));

      await tester.pumpWidget(
        themedHost(const StratumNumberText(1234, decimals: 0)),
      );

      expect(tester.getSize(_subject), bare);
    });

    for (final (size, height) in [
      (FontSize.s56, 72.0),
      (FontSize.s24, 32.0),
      (FontSize.s16, 24.0),
      (FontSize.s10, 16.0),
    ]) {
      testWidgets('small parts and the arrow leave the line height as it is: '
          '${size.name}', (tester) async {
        for (final number in [
          StratumNumberText(5, decimals: 0, fontSize: size),
          _full(fontSize: size),
          StratumNumberText(5, showTrend: true, fontSize: size),
          StratumNumberText(null, fontSize: size),
        ]) {
          await tester.pumpWidget(themedHost(number));
          expect(tester.getSize(_subject).height, height);
        }
      });
    }

    testWidgets('a theme with tall small lines leaves the line height as it '
        'is', (tester) async {
      final typography = fakeTheme.typography;
      final number = typography.types[FontType.number]!;
      final theme = fakeStratumTheme(
        typography: typography.copyWith(
          types: {
            ...typography.types,
            FontType.number: number.copyWith(
              sizes: {
                ...number.sizes,
                FontSize.s12: number.sizes[FontSize.s56]!,
              },
            ),
          },
        ),
      );
      await tester.pumpWidget(themedHost(_full(), theme: theme));
      expect(tester.getSize(_subject).height, 24);
    });

    testWidgets('the default is size 16 in the primary color, with small '
        'parts in the secondary color', (tester) async {
      final size = (await _themeStyle(tester, FontSize.s16)).fontSize;
      await tester.pumpWidget(themedHost(_full()));

      final text = fakeTheme.color.text.defaults;
      for (final part in _parts(tester)) {
        final isNumber = part.text == '1,234';
        expect(
          part.style.color,
          isNumber ? text.primary : text.secondary,
          reason: part.text,
        );
        if (isNumber) expect(part.style.fontSize, size);
      }
    });

    testWidgets('any other color colors every part', (tester) async {
      final text = fakeTheme.color.text;
      for (final (textColor, color) in [
        (StratumNumberTextColor.secondary, text.defaults.secondary),
        (StratumNumberTextColor.tertiary, text.defaults.tertiary),
        (_positive, text.color.positive),
        (_negative, text.color.negative),
      ]) {
        await tester.pumpWidget(themedHost(_full(textColor: textColor)));
        expect(_colors(tester), {color}, reason: textColor.name);
      }

      await tester.pumpWidget(
        themedHost(
          const StratumNumberText(5, textColor: _positive, showTrend: true),
        ),
      );
      expect(tester.widget<Icon>(_arrow).color, text.color.positive);
    });

    testWidgets("mono puts every part in the number type's mono font", (
      tester,
    ) async {
      final plain = await _themeStyle(tester, FontSize.s16);
      final mono = await _themeStyle(tester, FontSize.s16, isMono: true);
      expect(mono.fontFamily, isNot(plain.fontFamily));

      for (final (isMono, family) in [
        (false, plain.fontFamily),
        (true, mono.fontFamily),
      ]) {
        await tester.pumpWidget(themedHost(_full(isMono: isMono)));
        expect(
          {for (final part in _parts(tester)) part.style.fontFamily},
          {family},
        );
      }
    });

    testWidgets('digits are tabular with and without mono', (tester) async {
      for (final isMono in [false, true]) {
        await tester.pumpWidget(themedHost(_full(isMono: isMono)));
        for (final part in _parts(tester)) {
          expect(part.style.fontFeatures, const [
            FontFeature.tabularFigures(),
          ], reason: '${part.text}, mono $isMono');
        }
      }
    });

    testWidgets('every part is bold while the platform asks for bold text', (
      tester,
    ) async {
      for (final number in [
        _full(),
        const StratumNumberText.range(1, 2, prefix: '฿'),
        const StratumNumberText(null),
      ]) {
        await tester.pumpWidget(
          themedHost(
            MediaQuery(
              data: const MediaQueryData(boldText: true),
              child: number,
            ),
          ),
        );
        expect(
          {for (final part in _parts(tester)) part.style.fontWeight},
          {FontWeight.bold},
        );
      }
    });

    testWidgets('the suffix space stands before the suffix only when on', (
      tester,
    ) async {
      for (final (size, gap) in [(FontSize.s56, 8.0), (FontSize.s16, 4.0)]) {
        final widths = <double>[];
        for (final showSuffixSpace in [false, true]) {
          await tester.pumpWidget(
            themedHost(
              StratumNumberText(
                5,
                suffix: 'BTC',
                fontSize: size,
                showSuffixSpace: showSuffixSpace,
              ),
            ),
          );
          widths.add(tester.getSize(_subject).width);
        }
        expect(widths.last - widths.first, closeTo(gap, 0.01));
      }

      await tester.pumpWidget(
        themedHost(const StratumNumberText(5, decimals: 0)),
      );
      final bare = tester.getSize(_subject);
      await tester.pumpWidget(
        themedHost(
          const StratumNumberText(5, decimals: 0, showSuffixSpace: true),
        ),
      );
      expect(tester.getSize(_subject), bare);
    });

    testWidgets('the theme mode given to the number picks its colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: StratumNumberText(5, themeMode: ThemeMode.dark),
            ),
          ),
        ),
      );

      final dark = defaultThemeSet.dark!.color.text.defaults;
      expect(_colors(tester), {dark.primary, dark.secondary});
    });
  });

  group('a missing value', () {
    for (final (name, number) in [
      (
        'null',
        const StratumNumberText(
          null,
          prefix: '฿',
          suffix: 'BTC',
          isApproximate: true,
          showTrend: true,
          textColor: _positive,
        ),
      ),
      (
        'not a number',
        const StratumNumberText(double.nan, prefix: '฿', showTrend: true),
      ),
      (
        'no written number',
        const StratumNumberText.formatted(
          number: null,
          decimal: '.00',
          sign: StratumNumberSign.minus,
          showTrend: true,
        ),
      ),
      (
        'a range with no start',
        const StratumNumberText.range(null, 5, prefix: '฿'),
      ),
      (
        'a range with no end',
        const StratumNumberText.range(
          5,
          null,
          prefix: '฿',
          isApproximate: true,
          textColor: _negative,
        ),
      ),
    ]) {
      testWidgets('a missing value shows two dashes alone, in the tertiary '
          'color: $name', (tester) async {
        await tester.pumpWidget(themedHost(number));

        expect(tester.takeException(), isNull);
        expect(_shown(tester), '--');
        expect(_colors(tester), {fakeTheme.color.text.defaults.tertiary});
        expect(_arrow, findsNothing);
      });
    }
  });

  group('the arrow', () {
    for (final (name, number, glyph) in [
      (
        '5',
        const StratumNumberText(5, showTrend: true, textColor: _positive),
        PhosphorIconsBold.arrowUp,
      ),
      (
        '-5',
        const StratumNumberText(-5, showTrend: true, textColor: _negative),
        PhosphorIconsBold.arrowDown,
      ),
      (
        '-5 in the positive color',
        const StratumNumberText(-5, showTrend: true, textColor: _positive),
        PhosphorIconsBold.arrowDown,
      ),
      ('0', const StratumNumberText(0, showTrend: true), null),
      ('5 with the trend off', const StratumNumberText(5), null),
      (
        'a written plus',
        const StratumNumberText.formatted(
          number: '5',
          sign: StratumNumberSign.plus,
          showTrend: true,
        ),
        PhosphorIconsBold.arrowUp,
      ),
      (
        'a written minus',
        const StratumNumberText.formatted(
          number: '5',
          sign: StratumNumberSign.minus,
          showTrend: true,
        ),
        PhosphorIconsBold.arrowDown,
      ),
      (
        'written with no sign',
        const StratumNumberText.formatted(number: '5', showTrend: true),
        null,
      ),
    ]) {
      testWidgets('the arrow follows the value, whatever the color: $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(number));
        expect(_arrowGlyph(tester), glyph);
      });
    }

    for (final (size, side, gap) in [
      (FontSize.s56, 40.0, 4.0),
      (FontSize.s16, 12.0, 2.0),
    ]) {
      testWidgets('the arrow stands on the baseline before the number: '
          '${size.name}', (tester) async {
        await tester.pumpWidget(
          themedHost(StratumNumberText(5, decimals: 0, fontSize: size)),
        );
        final bare = tester.getSize(_subject).width;
        await tester.pumpWidget(
          themedHost(
            StratumNumberText(5, decimals: 0, fontSize: size, showTrend: true),
          ),
        );

        final line = tester.getRect(_line);
        final arrow = tester.getRect(_arrow);
        expect(line.width - bare, closeTo(side + gap, 0.01));
        expect(arrow.size, Size.square(side));
        expect(arrow.left, closeTo(line.left, 0.01));
        // The glyph ends 57/64 down its box.
        expect(
          arrow.top + side * 57 / 64,
          closeTo(line.top + _baselineOf(tester, _parts(tester).last), 0.6),
        );
      });
    }

    testWidgets('the about mark stands first, before the arrow', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const StratumNumberText(
            1.25,
            suffix: '%',
            signDisplay: StratumNumberSignDisplay.always,
            isApproximate: true,
            showTrend: true,
          ),
        ),
      );

      final parts = _parts(tester);
      expect(
        [for (final part in parts) part.text],
        ['~', '+', '1', '.25', '%'],
      );
      // The arrow and its gap are the two places between them.
      expect(parts[0].start, 0);
      expect(parts[1].start, 3);
    });
  });

  testWidgets('a range shows both ends with prefix and suffix and no arrow', (
    tester,
  ) async {
    final size = (await _themeStyle(tester, FontSize.s16)).fontSize;
    await tester.pumpWidget(
      themedHost(
        const StratumNumberText.range(
          10000,
          20000,
          prefix: '฿',
          suffix: 'M',
          decimals: 0,
          isApproximate: true,
        ),
      ),
    );

    expect(_shown(tester), '~฿10,000M - ฿20,000M');
    expect(_arrow, findsNothing);
    final dash = _parts(tester).singleWhere((part) => part.text == ' - ');
    expect(dash.style.fontSize, size);
    expect(dash.style.color, fakeTheme.color.text.defaults.secondary);
  });

  group('a positive or negative color', () {
    for (final (name, number) in [
      ('5', const StratumNumberText(5, textColor: _positive)),
      (
        '-5 with its sign off',
        const StratumNumberText(
          -5,
          textColor: _negative,
          signDisplay: StratumNumberSignDisplay.never,
        ),
      ),
      (
        'written with no sign',
        const StratumNumberText.formatted(
          number: '5',
          textColor: _positive,
          showTrend: true,
        ),
      ),
    ]) {
      testWidgets('with neither a sign nor an arrow stops a debug build: '
          '$name', (tester) async {
        await tester.pumpWidget(themedHost(number));
        expect(
          tester.takeException(),
          isAssertionError.having(
            (error) => '${error.message}',
            'message',
            allOf(
              contains('sign'),
              contains('showTrend'),
              contains('another color'),
            ),
          ),
        );
      });
    }

    testWidgets('with a sign or an arrow stops nothing', (tester) async {
      for (final number in const [
        StratumNumberText(-5, textColor: _negative),
        StratumNumberText(
          -5,
          textColor: _negative,
          signDisplay: StratumNumberSignDisplay.never,
          showTrend: true,
        ),
        StratumNumberText.range(-5, 5, textColor: _negative),
      ]) {
        await tester.pumpWidget(themedHost(number));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('a zero', () {
    final zeros =
        <String, Widget Function(StratumNumberTextColor, {bool trend})>{
          '0': (color, {trend = false}) =>
              StratumNumberText(0, textColor: color, showTrend: trend),
          '-0.001 at 2 decimals': (color, {trend = false}) =>
              StratumNumberText(-0.001, textColor: color, showTrend: trend),
          '0.04 compact': (color, {trend = false}) => StratumNumberText(
            0.04,
            isCompact: true,
            textColor: color,
            showTrend: trend,
          ),
          'written zeros': (color, {trend = false}) =>
              StratumNumberText.formatted(
                number: '0',
                decimal: '.00',
                sign: StratumNumberSign.minus,
                textColor: color,
                showTrend: trend,
              ),
          'a range of two zeros': (color, {trend = false}) =>
              StratumNumberText.range(0, 0, textColor: color),
        };
    for (final MapEntry(key: name, value: build) in zeros.entries) {
      testWidgets('takes the primary look, with no arrow and no stop: $name', (
        tester,
      ) async {
        final text = fakeTheme.color.text.defaults;
        for (final color in [_positive, _negative]) {
          for (final trend in [false, true]) {
            await tester.pumpWidget(themedHost(build(color, trend: trend)));

            expect(tester.takeException(), isNull);
            expect(_arrow, findsNothing);
            for (final part in _parts(tester)) {
              expect(
                part.style.color,
                part.text == '0' ? text.primary : text.secondary,
                reason: '${part.text}, ${color.name}, trend $trend',
              );
            }
          }
        }
      });
    }

    testWidgets('a range with one end other than zero keeps its color', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumNumberText.range(-5, 0, textColor: _negative)),
      );
      expect(_colors(tester), {fakeTheme.color.text.color.negative});
    });

    testWidgets('a written number with no sign keeps its color, as it is no '
        'zero', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumNumberText.formatted(
            number: '10,000',
            decimal: '.00',
            textColor: StratumNumberTextColor.secondary,
          ),
        ),
      );
      expect(_shown(tester), '10,000.00');
      expect(_colors(tester), {fakeTheme.color.text.defaults.secondary});
    });
  });

  group('each word of a reading has its own override', () {
    const always = StratumNumberSignDisplay.always;
    for (final (word, number, english, thai) in [
      (
        'minus',
        const StratumNumberText(-1, suffix: '%', minusLabel: 'Own'),
        'Own 1.00 percent',
        'Own 1.00 เปอร์เซ็นต์',
      ),
      (
        'plus',
        const StratumNumberText(
          1,
          suffix: '%',
          signDisplay: always,
          plusLabel: 'Own',
        ),
        'Own 1.00 percent',
        'Own 1.00 เปอร์เซ็นต์',
      ),
      (
        'up',
        const StratumNumberText(
          1,
          suffix: '%',
          showTrend: true,
          upLabel: 'Own',
        ),
        'Own 1.00 percent',
        'Own 1.00 เปอร์เซ็นต์',
      ),
      (
        'down',
        const StratumNumberText.formatted(
          number: '1',
          sign: StratumNumberSign.minus,
          suffix: '%',
          showTrend: true,
          downLabel: 'Own',
        ),
        'Own 1 percent',
        'Own 1 เปอร์เซ็นต์',
      ),
      (
        'about',
        const StratumNumberText(
          -1,
          suffix: '%',
          isApproximate: true,
          aboutLabel: 'Own',
        ),
        'Own Minus 1.00 percent',
        'Own ลบ 1.00 เปอร์เซ็นต์',
      ),
      (
        'percent',
        const StratumNumberText(-1, suffix: '%', percentLabel: 'Own'),
        'Minus 1.00 Own',
        'ลบ 1.00 Own',
      ),
      (
        'range',
        const StratumNumberText.range(
          1,
          2,
          decimals: 0,
          suffix: '%',
          rangeLabel: 'Own',
        ),
        '1 Own 2 percent',
        '1 Own 2 เปอร์เซ็นต์',
      ),
      (
        'no data',
        const StratumNumberText(null, noDataLabel: 'Own'),
        'Own',
        'Own',
      ),
      (
        'hidden',
        const StratumNumberText(5, isHidden: true, hiddenLabel: 'Own'),
        'Own',
        'Own',
      ),
      (
        'loading',
        const StratumNumberText(5, loading: true, loadingLabel: 'Own'),
        'Own',
        'Own',
      ),
    ]) {
      testWidgets(word, (tester) async {
        final handle = tester.ensureSemantics();
        await _expectReading(tester, number, english);
        await _expectReading(tester, number, thai, language: 'th');
        handle.dispose();
      });
    }
  });

  for (final (name, country, number) in [
    ('Latin letters', null, _full()),
    (
      'Arabic digits in a range',
      'EG',
      const StratumNumberText.range(10, 20, prefix: '฿'),
    ),
    (
      'a prefix and a suffix in Arabic letters',
      null,
      const StratumNumberText.range(-10, 20, prefix: 'د.إ', suffix: 'ألف'),
    ),
  ]) {
    testWidgets('right-to-left keeps the parts in order and puts the number at '
        'the start edge: $name', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          themedHost(
            _inLocale(
              'ar',
              country: country,
              Directionality(
                textDirection: direction,
                child: Center(child: SizedBox(width: 800, child: number)),
              ),
            ),
          ),
        );

        final rects = _partRects(tester);
        for (final (index, rect) in rects.indexed.skip(1)) {
          expect(
            rect.left,
            greaterThanOrEqualTo(rects[index - 1].right - 0.01),
            reason: '${direction.name}, ${_parts(tester)[index].text}',
          );
        }
        final origin = tester.getTopLeft(_line).dx;
        final host = tester.getRect(_subject);
        if (direction == TextDirection.ltr) {
          expect(origin + rects.first.left, closeTo(host.left, 0.01));
        } else {
          expect(origin + rects.last.right, closeTo(host.right, 0.01));
        }
      }
    });
  }

  group('a hidden amount', () {
    testWidgets('a hidden amount shows four dots whatever its length', (
      tester,
    ) async {
      final color = fakeTheme.color.text.defaults;
      final looks = <(Size, List<(String, TextStyle)>)>[];
      for (final value in [-5, 5000000]) {
        final size = await _sizeOf(
          tester,
          StratumNumberText(
            value,
            isHidden: true,
            isCompact: true,
            isApproximate: true,
            showTrend: true,
            textColor: _negative,
            prefix: '฿',
            suffix: 'BTC',
            showSuffixSpace: true,
          ),
        );
        expect(_arrow, findsNothing);
        looks.add((
          size,
          [for (final part in _parts(tester)) (part.text, part.style)],
        ));
      }

      final (size, parts) = looks.first;
      expect(looks.last.$1, size);
      expect(looks.last.$2, parts);
      expect(
        [for (final (text, style) in parts) (text, style.color)],
        [
          ('฿', color.secondary),
          ('••••', color.primary),
          ('BTC', color.secondary),
        ],
      );
      final numberStyle = await _themeStyle(tester, FontSize.s16);
      expect(parts[1].$2.fontSize, numberStyle.fontSize);
    });

    for (final (name, number) in [
      (
        'a range',
        const StratumNumberText.range(10, 20, prefix: '฿', isHidden: true),
      ),
      (
        'a written number',
        const StratumNumberText.formatted(
          number: '10,000',
          decimal: '.00',
          sign: StratumNumberSign.minus,
          prefix: '฿',
          isHidden: true,
        ),
      ),
    ]) {
      testWidgets('shows one group of dots: $name', (tester) async {
        await tester.pumpWidget(themedHost(number));
        expect(_shown(tester), '฿••••');
      });
    }

    testWidgets('a hidden amount reads its hidden words and nothing else', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const number = StratumNumberText(
        5000,
        isHidden: true,
        textColor: _negative,
        unitLabel: 'baht',
        semanticsLabel: 'Balance 5,000 baht',
      );
      for (final (language, words) in [
        ('en', 'Amount hidden'),
        ('th', 'ซ่อนจำนวนเงินไว้'),
      ]) {
        await _expectReading(tester, number, words, language: language);
        final leaks = find.semantics.byPredicate(
          (node) => node.toString().contains(RegExp('5,?000|baht')),
        );
        expect(leaks, findsNothing);
      }
      handle.dispose();
    });
  });

  group('a loading number', () {
    for (final (size, isMono, scale) in [
      (FontSize.s16, false, 1.0),
      (FontSize.s18, false, 1.0),
      (FontSize.s48, false, 1.0),
      (FontSize.s24, true, 2.0),
    ]) {
      testWidgets("a loading number holds the line height and the sample's "
          'width: ${size.name}, mono $isMono, scale $scale', (tester) async {
        Widget host(Widget child) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: child,
        );
        final sample = await _sizeOf(
          tester,
          host(
            StratumNumberText(
              10000,
              prefix: '฿',
              fontSize: size,
              isMono: isMono,
            ),
          ),
        );

        final loading = await _sizeOf(
          tester,
          host(
            StratumNumberText(5, fontSize: size, isMono: isMono, loading: true),
          ),
        );

        expect(loading.width, closeTo(sample.width, 0.01));
        expect(loading.height, closeTo(sample.height, 0.01));
        expect(tester.getSize(_skeletonBar).width, loading.width);
      });
    }

    testWidgets('a loading number sits on the same baseline as its value, so '
        'the text beside it stays', (tester) async {
      final style = await _themeStyle(tester, FontSize.s36);
      Future<Rect> besideOf({required bool loading}) async {
        await tester.pumpWidget(
          themedHost(
            RowLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('Total', style: style),
                StratumNumberText(
                  10000,
                  prefix: '฿',
                  fontSize: FontSize.s56,
                  loading: loading,
                ),
              ],
            ),
          ),
        );
        return tester.getRect(find.text('Total'));
      }

      expect(
        await besideOf(loading: true),
        rectMoreOrLessEquals(await besideOf(loading: false), epsilon: 0.01),
      );
    });

    testWidgets('a loading number with too little room takes the height its '
        'value shrinks to', (tester) async {
      Future<Size> sizeOf({required bool loading}) => _sizeOf(
        tester,
        SizedBox(
          width: 120,
          child: StratumNumberText(
            10000,
            prefix: '฿',
            fontSize: FontSize.s56,
            loading: loading,
          ),
        ),
      );

      final loading = await sizeOf(loading: true);
      expect(tester.getRect(_skeletonBar).width, closeTo(120, 0.01));
      final value = await sizeOf(loading: false);

      expect(loading.width, value.width);
      expect(loading.height, closeTo(value.height, 0.01));
    });

    testWidgets('keeps its width at the start edge of a wider place', (
      tester,
    ) async {
      const number = StratumNumberText(5, loading: true);
      final width = (await _sizeOf(tester, number)).width;
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          themedHost(
            const SizedBox(width: 400, child: number),
            textDirection: direction,
          ),
        );
        final bar = tester.getRect(_skeletonBar);
        final host = tester.getRect(_subject);
        expect(bar.width, width);
        switch (direction) {
          case TextDirection.ltr:
            expect(bar.left, host.left);
          case TextDirection.rtl:
            expect(bar.right, host.right);
        }
      }
    });

    testWidgets('reads that it loads, never the label given for the number', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const number = StratumNumberText(
        5,
        loading: true,
        semanticsLabel: 'Balance',
      );
      await _expectReading(tester, number, 'Loading');
      await _expectReading(tester, number, 'กำลังโหลด', language: 'th');
      handle.dispose();
    });
  });

  testWidgets('a number both loading and hidden loads, and one both hidden '
      'and missing hides', (tester) async {
    final handle = tester.ensureSemantics();
    await _expectReading(
      tester,
      const StratumNumberText(5, loading: true, isHidden: true),
      'Loading',
    );
    expect(_skeletonBar, findsOneWidget);
    expect(
      find.descendant(of: _subject, matching: find.byType(RichText)),
      findsNothing,
    );

    await _expectReading(
      tester,
      const StratumNumberText(null, isHidden: true),
      'Amount hidden',
    );
    expect(_shown(tester), '••••');
    handle.dispose();
  });

  group('a number with too little room', () {
    const number = StratumNumberText(
      10000,
      prefix: '฿',
      fontSize: FontSize.s56,
    );

    for (final scale in [1.0, 2.0]) {
      testWidgets('a number with too little room shrinks whole on one line: '
          'text scale $scale', (tester) async {
        Widget host(Widget child) => themedHost(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: child,
          ),
        );
        await tester.pumpWidget(
          host(const OverflowBox(maxWidth: double.infinity, child: number)),
        );
        final natural = tester.getSize(_subject);
        expect(natural.width, greaterThan(120));

        await tester.pumpWidget(
          host(const SizedBox(width: 120, child: number)),
        );

        expect(tester.takeException(), isNull);
        final shrunk = tester.getRect(_subject);
        expect(shrunk.width, 120);
        expect(
          shrunk.height,
          closeTo(natural.height * 120 / natural.width, 0.01),
        );
        expect(_shown(tester), '฿10,000.00');
        final paragraph = tester.renderObject<RenderParagraph>(_line);
        final painted = MatrixUtils.transformRect(
          paragraph.getTransformTo(null),
          _partRects(tester).reduce((a, b) => a.expandToInclude(b)),
        );
        expect(painted.left, closeTo(shrunk.left, 0.01));
        expect(painted.right, closeTo(shrunk.right, 0.01));
      });
    }

    testWidgets('a number with room keeps its size', (tester) async {
      final natural = await _sizeOf(
        tester,
        const RowLayout(mainAxisSize: MainAxisSize.min, children: [number]),
      );
      final roomy = await _sizeOf(
        tester,
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: natural.width + 1),
          child: number,
        ),
      );
      expect(roomy, natural);
    });

    testWidgets('a shrunk number keeps its baseline on the line beside it', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          RowLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Total', style: await _themeStyle(tester, FontSize.s36)),
              const SizedBox(width: 120, child: number),
            ],
          ),
        ),
      );

      expect(tester.getSize(_subject).width, 120);
      final beside = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Total'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        _paintedBaseline(tester.renderObject<RenderParagraph>(_line)),
        closeTo(_paintedBaseline(beside), 0.5),
      );
    });
  });

  group('a compact number', () {
    const price = StratumNumberText(1234, isCompact: true, prefix: '฿');
    const full = '฿1,234.00';

    testWidgets('a compact number shows its full form on a mouse rest', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(price));
      expect(_bubble, findsNothing);

      await _rest(tester);

      expect(_bubbleText(tester), full);
    });

    testWidgets('pointer and drag: a touch long press shows the full number', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(price));

      await tester.longPress(_subject);
      await tester.pump();

      expect(_bubbleText(tester), full);
      await tester.pumpAndSettle(tooltipTouchHold);
    });

    testWidgets('keyboard and focus: the focus of a pressable row around it '
        'shows the full number', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: ContainerLayout(
                  interaction: Interaction(onTap: () {}),
                  child: price,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      expect(_bubbleText(tester), full);
    });

    testWidgets('keyboard and focus: a compact number adds no Tab stop', (
      tester,
    ) async {
      final before = FocusNode();
      final after = FocusNode();
      addTearDown(before.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: RowLayout(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Focus(
                      focusNode: before,
                      autofocus: true,
                      child: const SizedBox.square(dimension: 10),
                    ),
                    price,
                    Focus(
                      focusNode: after,
                      child: const SizedBox.square(dimension: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(before.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(after.hasPrimaryFocus, isTrue);
    });

    testWidgets('mouse cursor: a compact number keeps the arrow', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(price));

      expect(
        await cursorAt(tester, tester.getCenter(_subject)),
        SystemMouseCursors.basic,
      );
    });

    testWidgets('screen reader: the full number is heard once with its '
        'tooltip open', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(price));
      await _rest(tester);
      expect(_bubble, findsOneWidget);

      final heard = find.semantics.byPredicate(
        (node) => node.toString().contains('1,234'),
      );
      expect(heard, findsOne);
      handle.dispose();
    });

    for (final (name, number) in [
      ('only zeros', const StratumNumberText(950, isCompact: true)),
      (
        'a zero after a decimal',
        const StratumNumberText(950.5, isCompact: true),
      ),
      (
        'nothing, as the full form shows fewer decimals',
        const StratumNumberText(950.3, isCompact: true, decimals: 0),
      ),
      (
        'nothing, as the full form rounds up to fewer decimals',
        const StratumNumberText(950.7, isCompact: true, decimals: 0),
      ),
      (
        'nothing, as a small full form rounds up to fewer decimals',
        const StratumNumberText(2.5, isCompact: true, decimals: 0),
      ),
      (
        'a group mark alone, in a language whose compact thousand has no unit',
        _inLocale('de', const StratumNumberText(1000, isCompact: true)),
      ),
    ]) {
      testWidgets('a compact number that lost $name opens no tooltip', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(number));

        await _rest(tester);

        expect(_bubble, findsNothing);
      });
    }

    testWidgets('a compact number that dropped a digit other than 0 opens its '
        'full form', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumNumberText(950.25, isCompact: true)),
      );

      await _rest(tester);

      expect(_bubbleText(tester), '950.25');
    });

    testWidgets('a unit before the digits counts as a unit', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _inLocale('sw', const StratumNumberText(1000, isCompact: true)),
        ),
      );

      await _rest(tester);

      expect(_bubbleText(tester), '1,000.00');
    });

    testWidgets('a compact range shows both full ends', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumNumberText.range(
            950,
            5678,
            isCompact: true,
            prefix: '฿',
          ),
        ),
      );

      await _rest(tester);

      expect(_bubbleText(tester), '฿950.00 - ฿5,678.00');
    });

    testWidgets('right-to-left digits and letters keep their order in the '
        'tooltip', (tester) async {
      // One letter, so the range stays on one line of the bubble.
      const currency = 'ر';
      final format = NumberFormat.decimalPatternDigits(
        locale: 'ar_EG',
        decimalDigits: 0,
      );
      await tester.pumpWidget(
        themedHost(
          _inLocale(
            'ar',
            country: 'EG',
            const Directionality(
              textDirection: TextDirection.rtl,
              child: StratumNumberText.range(
                1234,
                5678,
                isCompact: true,
                decimals: 0,
                prefix: currency,
              ),
            ),
          ),
        ),
      );

      await _rest(tester);

      final from = _bubbleRect(tester, format.format(1234));
      final to = _bubbleRect(tester, format.format(5678));
      expect(to.top, from.top);
      expect(from.right, lessThanOrEqualTo(to.left));
      expect(_bubbleRect(tester, currency).right, lessThanOrEqualTo(from.left));
    });

    for (final (name, number, parts) in [
      (
        'a range',
        const StratumNumberText.range(950, 5678, isCompact: true, prefix: '฿'),
        ['฿', '950.00', ' - ', '5,678.00'],
      ),
      (
        'a negative number',
        const StratumNumberText(-1234, isCompact: true, prefix: '฿'),
        [_minus, '฿', '1,234.00'],
      ),
      (
        'a number with a suffix',
        const StratumNumberText(
          1234,
          isCompact: true,
          suffix: 'BTC',
          showSuffixSpace: true,
        ),
        ['1,234.00', 'BTC'],
      ),
    ]) {
      testWidgets('in a right-to-left app the tooltip of $name keeps its '
          'parts in order', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Directionality(textDirection: TextDirection.rtl, child: number),
          ),
        );

        await _rest(tester);

        final rects = [for (final part in parts) _bubbleRect(tester, part)];
        for (var i = 1; i < rects.length; i++) {
          final before = rects[i - 1];
          final after = rects[i];
          expect(
            before.bottom <= after.top ||
                (before.top == after.top && before.right <= after.left),
            isTrue,
            reason: '${parts[i - 1]} $before, then ${parts[i]} $after',
          );
        }
      });
    }

    testWidgets('the color stop of a range names no prop a range lacks', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumNumberText.range(0, 5, textColor: _positive)),
      );

      final message = '${tester.takeException()}';
      expect(message, contains('Use another color'));
      expect(message, isNot(contains('showTrend')));
    });

    testWidgets('hiding a number closes its open tooltip at once', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(price));
      final mouse = await _rest(tester);
      expect(_bubble, findsOneWidget);

      await tester.pumpWidget(
        themedHost(
          const StratumNumberText(
            1234,
            isCompact: true,
            prefix: '฿',
            isHidden: true,
          ),
        ),
      );
      expect(_bubble, findsNothing);

      await mouse.moveTo(Offset.zero);
      await tester.pump(tooltipHoverDelay);
      await mouse.moveTo(tester.getCenter(_subject));
      await tester.pump(tooltipHoverDelay);
      await tester.pump();
      expect(_bubble, findsNothing);
    });
  });

  test('an empty prefix, suffix, number text, or word stops a debug build', () {
    for (final build in <Widget Function()>[
      () => StratumNumberText(1, prefix: ''),
      () => StratumNumberText(1, suffix: ''),
      () => StratumNumberText(1, unitLabel: ''),
      () => StratumNumberText(1, semanticsLabel: ''),
      () => StratumNumberText(1, noDataLabel: ''),
      () => StratumNumberText(1, hiddenLabel: ''),
      () => StratumNumberText(1, loadingLabel: ''),
      () => StratumNumberText(1, minusLabel: ''),
      () => StratumNumberText(1, plusLabel: ''),
      () => StratumNumberText(1, upLabel: ''),
      () => StratumNumberText(1, downLabel: ''),
      () => StratumNumberText(1, aboutLabel: ''),
      () => StratumNumberText(1, percentLabel: ''),
      () => StratumNumberText.formatted(number: ''),
      () => StratumNumberText.formatted(number: '1', decimal: ''),
      () => StratumNumberText.formatted(number: '1', prefix: ''),
      () => StratumNumberText.range(1, 2, suffix: ''),
      () => StratumNumberText.range(1, 2, rangeLabel: ''),
    ]) {
      expect(build, throwsAssertionError);
    }
  });

  group('StratumNumberText accessibility gate', () {
    testWidgets('contrast and labels: every part holds the text floor', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final page = fakeTheme.color.background.defaults.normal;
      await tester.pumpWidget(_pageHost(_full()));

      expect(_colors(tester), hasLength(2));
      for (final color in _colors(tester)) {
        expect(contrastRatio(color!, page), greaterThanOrEqualTo(4.5));
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text scale: twice the text size grows every part, the arrow, '
        'and the gaps', (tester) async {
      Widget host(double scale) => themedHost(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: const StratumNumberText(
            -5,
            suffix: 'BTC',
            showSuffixSpace: true,
            showTrend: true,
          ),
        ),
      );
      await tester.pumpWidget(host(1));
      final size = tester.getSize(_subject);
      final arrow = tester.getRect(_arrow);

      await tester.pumpWidget(host(2));

      expect(tester.takeException(), isNull);
      final scaled = tester.getRect(_arrow);
      expect(scaled.width, closeTo(arrow.width * 2, 0.01));
      expect(tester.getSize(_subject).width, closeTo(size.width * 2, 1));
      expect(tester.getSize(_subject).height, greaterThan(size.height));
      final baseline =
          tester.getRect(_line).top +
          tester
              .renderObject<RenderParagraph>(_line)
              .getDryBaseline(const BoxConstraints(), TextBaseline.alphabetic)!;
      expect(scaled.top + scaled.height * 57 / 64, closeTo(baseline, 0.6));
    });

    testWidgets('screen reader: the number is one node with no role', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const SizedBox.shrink()));
      final empty = _semanticsNodeCount(tester);

      const gain = StratumNumberText(
        1.25,
        suffix: '%',
        signDisplay: StratumNumberSignDisplay.always,
        showTrend: true,
      );
      await tester.pumpWidget(themedHost(gain));
      expect(_semanticsNodeCount(tester), empty + 1);

      await _expectReading(tester, gain, 'Up 1.25 percent');
      await _expectReading(
        tester,
        gain,
        'เพิ่มขึ้น 1.25 เปอร์เซ็นต์',
        language: 'th',
      );
      handle.dispose();
    });

    testWidgets('screen reader: a compact number reads in full, with the '
        'unit name', (tester) async {
      final handle = tester.ensureSemantics();
      await _expectReading(
        tester,
        const StratumNumberText(
          1234,
          isCompact: true,
          prefix: '฿',
          unitLabel: 'baht',
        ),
        '1,234.00 baht',
      );
      await _expectReading(
        tester,
        const StratumNumberText.range(1234, 5678, isCompact: true, decimals: 0),
        '1,234 to 5,678',
      );
      handle.dispose();
    });

    testWidgets("screen reader: the app's label takes the place of the whole "
        'reading', (tester) async {
      final handle = tester.ensureSemantics();
      for (final number in const [
        StratumNumberText(-5, semanticsLabel: 'Balance', minusLabel: 'Own'),
        StratumNumberText.formatted(number: '5', semanticsLabel: 'Balance'),
        StratumNumberText.range(1, 2, semanticsLabel: 'Balance'),
        StratumNumberText(null, semanticsLabel: 'Balance'),
      ]) {
        await _expectReading(tester, number, 'Balance');
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: only the listed grays fall under '
        'the text floor', (tester) async {
      for (final theme in [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ]) {
        expectListedTextGapRatios(theme);
        final page = theme.color.background.defaults.normal;
        final gaps = listedTextGaps(theme);
        for (final textColor in StratumNumberTextColor.values) {
          await tester.pumpWidget(
            _pageHost(_full(textColor: textColor), theme: theme),
          );
          await tester.pumpAndSettle();
          for (final color in _colors(tester)) {
            if (gaps.contains(color)) continue;
            expect(
              contrastRatio(Color.alphaBlend(color!, page), page),
              greaterThanOrEqualTo(4.5),
              reason: textColor.name,
            );
          }
        }
      }
    });

    testWidgets('color-only meaning: under high contrast a sign or an arrow '
        'stands beside the color', (tester) async {
      await tester.pumpWidget(
        _highContrastHost(const StratumNumberText(-5, textColor: _negative)),
      );
      expect(_shown(tester), startsWith(_minus));

      await tester.pumpWidget(
        _highContrastHost(
          const StratumNumberText(5, textColor: _positive, showTrend: true),
        ),
      );
      expect(_arrowGlyph(tester), PhosphorIconsBold.arrowUp);
    });

    testWidgets('theme look: the colors follow the theme', (tester) async {
      final looks = <Set<Color?>>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await tester.pumpWidget(themedHost(_full(), theme: theme));
        await tester.pumpAndSettle();
        final StratumColorTextDefaultsTokens(:primary, :secondary) =
            theme.color.text.defaults;
        expect(_colors(tester), {primary, secondary});
        looks.add(_colors(tester));
      }
      expect(looks.first, isNot(looks.last));
    });

    testWidgets('custom style: a passed field shows and the text keeps the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          const StratumNumberText(
            5,
            customStyle: WidgetStyle(backgroundColor: custom),
          ),
        ),
      );

      final box = tester.widget<DecoratedBox>(
        find
            .descendant(of: _subject, matching: find.byType(DecoratedBox))
            .first,
      );
      expect((box.decoration as StyleDecoration).color, custom);
      final text = fakeTheme.color.text.defaults;
      expect(_colors(tester), {text.primary, text.secondary});
    });
  });
}
