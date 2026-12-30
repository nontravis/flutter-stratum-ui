import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_mark.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/trend_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';

const _minus = '\u2212';

/// The marks that keep right-to-left parts in place; they draw nothing.
final _directionMarks = RegExp('[\u200E\u2066\u2069]');
const _note = 'vs last month';
const _rising = <num>[1, 3, 2, 5];
const _gain = StratumNumberText(10, suffix: '%', decimals: 0);
const _loss = StratumNumberText(-10, suffix: '%', decimals: 0);
const _zero = StratumNumberText(0, suffix: '%', decimals: 0);
const _missing = StratumNumberText(null, suffix: '%');

const List<StratumTrendTextStyle> _badgeStyles = [
  StratumTrendTextStyle.subtle,
  StratumTrendTextStyle.filled,
];

Finder get _subject => find.byType(StratumTrendText);

Finder _inSubject(Finder matching) =>
    find.descendant(of: _subject, matching: matching);

Finder get _lineMark => _inSubject(find.byType(StratumSparkline));
Finder get _arrowMark => _inSubject(find.byType(Icon));
Finder get _badge =>
    _inSubject(find.byWidgetPredicate((widget) => widget is StratumBadge));

/// The painted text that shows [text].
Finder _textOf(String text) => _inSubject(
  find.byWidgetPredicate(
    (widget) => widget is RichText && _plain(widget) == text,
  ),
);

String _plain(RichText text) => text.text
    .toPlainText(includePlaceholders: false)
    .replaceAll(_directionMarks, '');

/// Every text the trend paints but the glyph of its arrow, in order.
List<String> _shown(WidgetTester tester) => [
  for (final text in tester.widgetList<RichText>(
    _inSubject(find.byType(RichText)),
  ))
    if (_plain(text) case final plain
        when find
            .ancestor(of: find.byWidget(text), matching: find.byType(Icon))
            .evaluate()
            .isEmpty)
      plain,
];

/// The styles of the parts of the text that shows [text], as painted.
List<TextStyle> _stylesOf(WidgetTester tester, String text) {
  final styles = <TextStyle>[];
  void visit(InlineSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span is! TextSpan) return;
    if (span.text case final part? when part != '\u200E') {
      styles.add(style);
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  visit(tester.widget<RichText>(_textOf(text)).text, const TextStyle());
  return styles;
}

Set<Color?> _colorsOf(WidgetTester tester, String text) => {
  for (final style in _stylesOf(tester, text)) style.color,
};

IconData? _arrow(WidgetTester tester) =>
    _arrowMark.evaluate().isEmpty ? null : tester.widget<Icon>(_arrowMark).icon;

StratumBadge _badgeOf(WidgetTester tester) =>
    tester.widget<StratumBadge>(_badge);

Widget _inLocale(String language, Widget child) => Localizations(
  locale: Locale(language),
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

Widget _scaled(double scale, Widget child) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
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

Color _textColorOf(StratumThemeData theme, StratumTrendColor color) =>
    switch (color) {
      StratumTrendColor.positive => theme.color.text.color.positive,
      StratumTrendColor.negative => theme.color.text.color.negative,
      StratumTrendColor.neutral => theme.color.text.defaults.secondary,
    };

/// The style [recipe] gives under the default test theme.
Future<TextStyle> _built(WidgetTester tester, StratumTextStyle recipe) async {
  late TextStyle style;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          style = recipe.build(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return style;
}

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

int _semanticsNodeCount(WidgetTester tester) =>
    find.semantics.byPredicate((_) => true).evaluate().length;

/// Where each character of the text that shows [text] stands, first to last.
List<double> _characterLefts(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(_textOf(text));
  final painted = paragraph.text.toPlainText();
  return [
    for (final (index, character) in painted.split('').indexed)
      if (!_directionMarks.hasMatch(character))
        paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: index, extentOffset: index + 1),
            )
            .first
            .left,
  ];
}

void main() {
  group('the mark', () {
    testWidgets('a line, an arrow, or nothing: one mark at a time', (
      tester,
    ) async {
      for (final style in StratumTrendTextStyle.values) {
        for (final mark in StratumTrendMark.values) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: _gain,
                values: _rising,
                mark: mark,
                note: _note,
                style: style,
              ),
            ),
          );
          final reason = '${style.name} ${mark.name}';
          expect(
            _lineMark,
            mark == StratumTrendMark.line ? findsOneWidget : findsNothing,
            reason: reason,
          );
          expect(
            _arrowMark,
            mark == StratumTrendMark.arrow ? findsOneWidget : findsNothing,
            reason: reason,
          );
          expect(_shown(tester), ['+10%', _note], reason: reason);
        }
      }
      expect(const StratumTrendText(number: _gain).mark, StratumTrendMark.line);
    });

    testWidgets('the line draws the values given', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumTrendText(number: _gain, values: _rising)),
      );
      expect(tester.widget<StratumSparkline>(_lineMark).values, _rising);
    });

    testWidgets('an empty list of values draws no line', (tester) async {
      for (final values in [
        <num>[],
        <num>[double.nan],
      ]) {
        await tester.pumpWidget(
          themedHost(StratumTrendText(number: _gain, values: values)),
        );
        expect(_lineMark, findsNothing);
        expect(
          tester.getTopLeft(_textOf('+10%')).dx,
          tester.getTopLeft(_subject).dx,
          reason: 'no room is left for it',
        );
      }
    });

    testWidgets("the arrow follows the number's sign and never the color, and "
        'a zero has none', (tester) async {
      const up = PhosphorIconsBold.arrowUp;
      const down = PhosphorIconsBold.arrowDown;
      for (final (number, expected) in [
        (_gain, up),
        (_loss, down),
        (_zero, null),
        (const StratumNumberText(-0.001), null),
        (
          const StratumNumberText.formatted(
            number: '5',
            sign: StratumNumberSign.plus,
          ),
          up,
        ),
        (
          const StratumNumberText.formatted(
            number: '5',
            sign: StratumNumberSign.minus,
          ),
          down,
        ),
        (
          const StratumNumberText.formatted(
            number: '0',
            decimal: '.00',
            sign: StratumNumberSign.plus,
          ),
          null,
        ),
      ]) {
        for (final style in StratumTrendTextStyle.values) {
          for (final color in StratumTrendColor.values) {
            await tester.pumpWidget(
              themedHost(
                StratumTrendText(
                  number: number,
                  mark: StratumTrendMark.arrow,
                  trendColor: color,
                  style: style,
                ),
              ),
            );
            expect(
              _arrow(tester),
              expected,
              reason:
                  '${number.value ?? number.number} ${style.name} '
                  '${color.name}',
            );
          }
        }
      }
    });
  });

  group('the number', () {
    testWidgets('the number is mono and shows its sign, but for zero, whatever '
        'the slot says of its look', (tester) async {
      final mono = await _built(tester, StratumTextStyle.number.s14.mono);
      final monoBadge = await _built(tester, StratumTextStyle.number.s12.mono);
      for (final (value, shown) in [
        (10, '+10%'),
        (
          -10,
          '$_minus'
              '10%',
        ),
        (0, '0%'),
      ]) {
        final number = StratumNumberText(
          value,
          decimals: 0,
          signDisplay: StratumNumberSignDisplay.never,
          fontSize: FontSize.s56,
          textColor: StratumNumberTextColor.tertiary,
          suffix: '%',
          showTrend: true,
        );
        for (final style in StratumTrendTextStyle.values) {
          await tester.pumpWidget(
            themedHost(StratumTrendText(number: number, style: style)),
          );
          expect(_shown(tester), [shown]);
          expect(_arrowMark, findsNothing);
          final expected = style == StratumTrendTextStyle.ghost
              ? mono
              : monoBadge;
          for (final part in _stylesOf(tester, shown)) {
            expect(part.fontFamily, expected.fontFamily);
            expect(part.fontSize, lessThanOrEqualTo(expected.fontSize!));
            expect(part.color, isNot(fakeTheme.color.text.defaults.tertiary));
          }
        }
      }
    });

    testWidgets('a zero the app wrote with a sign shows none', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTrendText(
            number: StratumNumberText.formatted(
              number: '0',
              sign: StratumNumberSign.plus,
              suffix: '%',
            ),
          ),
        ),
      );
      expect(_shown(tester), ['0%']);
    });

    testWidgets('the mark and the number take one color; the note keeps its '
        'own', (tester) async {
      for (final color in StratumTrendColor.values) {
        final expected = _textColorOf(fakeTheme, color);
        for (final mark in [StratumTrendMark.line, StratumTrendMark.arrow]) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: _gain,
                values: _rising,
                mark: mark,
                note: _note,
                trendColor: color,
              ),
            ),
          );
          expect(_colorsOf(tester, '+10%'), {expected});
          if (mark == StratumTrendMark.line) {
            expect(
              tester.widget<StratumSparkline>(_lineMark).trendColor,
              color,
            );
          } else {
            expect(tester.widget<Icon>(_arrowMark).color, expected);
          }
          expect(_colorsOf(tester, _note), {
            fakeTheme.color.text.defaults.secondary,
          });
        }
      }
    });

    testWidgets('sizes 14, 12, and 10, each with the line size and the gaps of '
        'the design', (tester) async {
      for (final (size, line, height, note, gap) in [
        (FontSize.s14, WidgetSize.medium, 24, StratumTextStyle.body.s14, 6),
        (FontSize.s12, WidgetSize.small, 16, StratumTextStyle.body.s12, 4),
        (
          FontSize.s10,
          WidgetSize.small,
          16,
          StratumTextStyle.body.s10.medium,
          4,
        ),
      ]) {
        final noteStyle = await _built(tester, note);
        final digits = await _built(
          tester,
          StratumTextStyle.number.copyWith(fontSize: size, isMono: true),
        );
        await tester.pumpWidget(
          themedHost(
            StratumTrendText(
              number: _gain,
              values: _rising,
              note: _note,
              fontSize: size,
            ),
          ),
        );
        expect(tester.widget<StratumSparkline>(_lineMark).size, line);
        expect(tester.getSize(_subject).height, height, reason: size.name);
        expect(_stylesOf(tester, '+10%')[1].fontSize, digits.fontSize);
        final shownNote = _stylesOf(tester, _note).single;
        expect(shownNote.fontSize, noteStyle.fontSize);
        expect(shownNote.fontWeight, noteStyle.fontWeight);
        final number = tester.getRect(_textOf('+10%'));
        expect(number.left - tester.getRect(_lineMark).right, 4);
        expect(tester.getRect(_textOf(_note)).left - number.right, gap);
      }
    });

    testWidgets('any other size, an empty text, and a range stop a debug '
        'build', (tester) async {
      for (final size in FontSize.values) {
        if (size.value <= FontSize.s14.value) continue;
        expect(
          () => StratumTrendText(number: _gain, fontSize: size),
          throwsAssertionNaming('StratumTrendText.fontSize'),
        );
      }
      expect(
        () => StratumTrendText(number: _gain, note: ''),
        throwsAssertionNaming('StratumTrendText.note'),
      );
      expect(
        () => StratumTrendText(number: _gain, semanticsLabel: ''),
        throwsAssertionNaming('StratumTrendText.semanticsLabel'),
      );
      for (final range in const [
        StratumNumberText.range(1, 2),
        StratumNumberText.range(1, null),
      ]) {
        await tester.pumpWidget(themedHost(StratumTrendText(number: range)));
        expect(
          tester.takeException(),
          isAssertionNaming('StratumTrendText.number'),
        );
      }
    });

    testWidgets('a compact number shows its short form with decimals as large '
        'as its digits', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTrendText(
            number: StratumNumberText(1234, isCompact: true),
          ),
        ),
      );
      expect(_shown(tester), ['+1.2K']);
      final [_, digits, decimals, unit] = _stylesOf(tester, '+1.2K');
      expect(decimals.fontSize, digits.fontSize);
      expect(unit.fontSize, lessThan(digits.fontSize!));
    });

    testWidgets('every part is bold while the platform asks for bold text', (
      tester,
    ) async {
      for (final style in StratumTrendTextStyle.values) {
        await tester.pumpWidget(
          themedHost(
            MediaQuery(
              data: const MediaQueryData(boldText: true),
              child: StratumTrendText(number: _gain, style: style),
            ),
          ),
        );
        for (final part in _stylesOf(tester, '+10%')) {
          expect(part.fontWeight, FontWeight.bold, reason: style.name);
        }
      }
    });
  });

  group('the badge', () {
    testWidgets('subtle and filled put the number in a badge, the arrow in it '
        'and the line outside', (tester) async {
      for (final style in _badgeStyles) {
        for (final (size, badgeSize, height, gap) in [
          (FontSize.s14, WidgetSize.medium, 20, 6),
          (FontSize.s12, WidgetSize.medium, 20, 6),
          (FontSize.s10, WidgetSize.small, 16, 4),
        ]) {
          Widget trend(StratumTrendMark mark) => themedHost(
            StratumTrendText(
              number: _gain,
              values: _rising,
              mark: mark,
              fontSize: size,
              style: style,
            ),
          );
          await tester.pumpWidget(trend(StratumTrendMark.line));
          final badge = _badgeOf(tester);
          expect(badge.label, '+10%');
          expect(badge.size, badgeSize);
          expect(
            badge.variant,
            style == StratumTrendTextStyle.subtle
                ? StratumBadgeVariant.subtle
                : StratumBadgeVariant.filled,
          );
          final box = tester.getRect(_badge);
          expect(box.height, height);
          expect(box.left - tester.getRect(_lineMark).right, gap);

          await tester.pumpWidget(trend(StratumTrendMark.arrow));
          expect(
            find.descendant(of: _badge, matching: _arrowMark),
            findsOneWidget,
          );
        }
      }
    });

    testWidgets('the badge is green, red, or gray', (tester) async {
      for (final (color, expected) in [
        (StratumTrendColor.positive, StratumBadgeColor.green),
        (StratumTrendColor.negative, StratumBadgeColor.red),
        (StratumTrendColor.neutral, StratumBadgeColor.gray),
      ]) {
        await tester.pumpWidget(
          themedHost(
            StratumTrendText(
              number: _gain,
              trendColor: color,
              style: StratumTrendTextStyle.subtle,
            ),
          ),
        );
        expect(_badgeOf(tester).badgeColor, expected);
      }
    });

    testWidgets('ghost has no badge', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumTrendText(number: _gain)),
      );
      expect(_shown(tester), ['+10%']);
      expect(_badge, findsNothing);
    });
  });

  group('the other states', () {
    testWidgets('with no number it shows two dashes and the note, with no mark '
        'and no badge, in every style', (tester) async {
      final plain = await _built(tester, StratumTextStyle.number.s14);
      final mono = await _built(tester, StratumTextStyle.number.s14.mono);
      expect(plain.fontFamily, isNot(mono.fontFamily));
      for (final style in StratumTrendTextStyle.values) {
        for (final mark in StratumTrendMark.values) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: _missing,
                values: _rising,
                mark: mark,
                note: _note,
                trendColor: StratumTrendColor.positive,
                style: style,
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(_shown(tester), ['--', _note]);
          expect(_colorsOf(tester, '--'), {
            fakeTheme.color.text.defaults.tertiary,
          });
          expect(_stylesOf(tester, '--').single.fontFamily, plain.fontFamily);
          expect(_lineMark, findsNothing);
          expect(_arrowMark, findsNothing);
          expect(_badge, findsNothing);
        }
      }
    });

    testWidgets('loading is one bar for the whole line, reading Loading', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (size, box) in [
        (FontSize.s14, const Size(166, 24)),
        (FontSize.s12, const Size(134, 16)),
        (FontSize.s10, const Size(113, 16)),
      ]) {
        for (final style in StratumTrendTextStyle.values) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: _gain,
                values: _rising,
                note: _note,
                semanticsLabel: 'Up a lot',
                fontSize: size,
                style: style,
                loading: true,
              ),
            ),
          );
          expect(_inSubject(find.byType(SkeletonShape)), findsOneWidget);
          expect(tester.getSize(_subject), box);
          expect(_shown(tester), isEmpty);
          expect(find.bySemanticsLabel(RegExp('.')), findsOneWidget);
          expect(find.bySemanticsLabel('Loading'), findsOneWidget);
        }
      }
      handle.dispose();
    });

    testWidgets('a number that loads makes the whole trend load', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTrendText(
            number: StratumNumberText(10, loading: true),
            note: _note,
          ),
        ),
      );
      expect(_inSubject(find.byType(SkeletonShape)), findsOneWidget);
      expect(_shown(tester), isEmpty);
    });

    testWidgets('a hidden number tells neither its value nor its direction', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final style in StratumTrendTextStyle.values) {
        for (final mark in StratumTrendMark.values) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: const StratumNumberText(
                  -1234,
                  isHidden: true,
                  isCompact: true,
                  isApproximate: true,
                ),
                values: _rising,
                mark: mark,
                note: _note,
                semanticsLabel: 'Down 1,234',
                trendColor: StratumTrendColor.negative,
                style: style,
              ),
            ),
          );
          expect(_shown(tester), ['••••', _note]);
          expect(_lineMark, findsNothing);
          expect(_arrowMark, findsNothing);
          if (style == StratumTrendTextStyle.ghost) {
            expect(_colorsOf(tester, '••••'), {
              fakeTheme.color.text.defaults.secondary,
            });
          } else {
            expect(_badgeOf(tester).badgeColor, StratumBadgeColor.gray);
          }
          expect(
            find.bySemanticsLabel('Amount hidden, $_note'),
            findsOneWidget,
          );
        }
      }
      handle.dispose();
    });
  });

  group('a range, which only a release build draws,', () {
    List<String> endsOf(StratumNumberText number) => [
      for (final end in StratumTrendText(
        number: number,
      ).shownEnds(const Locale('en')))
        '${end.sign}${end.number}${end.decimal}${end.compactUnit}',
    ];

    test('is one group of dots while hidden, an end missing or not', () {
      for (final range in const [
        StratumNumberText.range(10000, 20000, isHidden: true),
        StratumNumberText.range(10000, 20000, isHidden: true, isCompact: true),
        StratumNumberText.range(10000, null, isHidden: true),
        StratumNumberText.range(null, 20000, isHidden: true),
      ]) {
        expect(endsOf(range), ['••••']);
      }
    });

    test('shows both ends in the short form when compact', () {
      expect(
        endsOf(const StratumNumberText.range(1000, 20000, isCompact: true)),
        ['+1K', '+20K'],
      );
    });

    test('shows no data when an end is missing', () {
      expect(endsOf(const StratumNumberText.range(10000, null)), isEmpty);
      expect(endsOf(const StratumNumberText.range(null, 20000)), isEmpty);
    });
  });

  group('the room', () {
    testWidgets('the note goes to the next line when there is no room', (
      tester,
    ) async {
      Widget host(double width) => themedHost(
        SizedBox(
          width: width,
          child: const StratumTrendText(
            number: _gain,
            values: _rising,
            note: _note,
          ),
        ),
      );
      await tester.pumpWidget(host(600));
      expect(
        tester.getCenter(_textOf(_note)).dy,
        tester.getCenter(_textOf('+10%')).dy,
      );
      await tester.pumpWidget(host(200));
      expect(
        tester.getRect(_textOf(_note)).top,
        tester.getRect(_textOf('+10%')).bottom,
      );
      expect(
        tester.getRect(_textOf(_note)).left,
        tester.getRect(_lineMark).left,
      );
    });

    testWidgets('text scale: nothing is cut at twice the text size', (
      tester,
    ) async {
      for (final style in StratumTrendTextStyle.values) {
        for (final mark in [StratumTrendMark.line, StratumTrendMark.arrow]) {
          Widget host(double scale) => themedHost(
            _scaled(
              scale,
              SizedBox(
                width: 200,
                child: StratumTrendText(
                  number: _gain,
                  values: _rising,
                  mark: mark,
                  note: _note,
                  style: style,
                ),
              ),
            ),
          );
          await tester.pumpWidget(host(1));
          final height = tester.getSize(_subject).height;
          await tester.pumpWidget(host(2));
          final reason = '${style.name} ${mark.name}';
          expect(tester.takeException(), isNull, reason: reason);
          expect(
            tester.getSize(_subject).height,
            greaterThan(height),
            reason: reason,
          );
          for (final text in ['+10%', _note]) {
            expect(
              tester
                  .renderObject<RenderParagraph>(_textOf(text))
                  .didExceedMaxLines,
              isFalse,
              reason: '$reason $text',
            );
          }
          if (mark == StratumTrendMark.line) {
            expect(tester.getSize(_lineMark), const Size(32, 12));
          }
        }
      }
    });

    testWidgets('a number wider than its place shrinks whole', (tester) async {
      for (final style in StratumTrendTextStyle.values) {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 80,
              child: StratumTrendText(
                number: const StratumNumberText(123456789),
                values: _rising,
                style: style,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: style.name);
        final number = tester.getRect(_textOf('+123,456,789.00'));
        final trend = tester.getRect(_subject);
        expect(number.width, greaterThan(20), reason: style.name);
        expect(number.right, lessThanOrEqualTo(trend.right + 0.01));
        expect(
          tester
              .renderObject<RenderParagraph>(_textOf('+123,456,789.00'))
              .didExceedMaxLines,
          isFalse,
        );
      }
    });
  });

  testWidgets("right to left puts the mark at the start and keeps the number's "
      'parts in order', (tester) async {
    for (final style in StratumTrendTextStyle.values) {
      for (final mark in [StratumTrendMark.line, StratumTrendMark.arrow]) {
        for (final (number, shown) in const [
          (_gain, '+10%'),
          (
            StratumNumberText(10, prefix: 'د.إ', suffix: 'ألف', decimals: 0),
            '+د.إ10ألف',
          ),
        ]) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: number,
                values: _rising,
                mark: mark,
                note: _note,
                style: style,
              ),
              textDirection: TextDirection.rtl,
            ),
          );
          final reason = '${style.name} ${mark.name} $shown';
          final markRect = tester.getRect(
            mark == StratumTrendMark.line ? _lineMark : _arrowMark,
          );
          final text = tester.getRect(_textOf(shown));
          expect(
            markRect.left,
            greaterThanOrEqualTo(text.right),
            reason: reason,
          );
          expect(
            tester.getRect(_textOf(_note)).right,
            lessThan(text.left),
            reason: reason,
          );
          final lefts = _characterLefts(tester, shown);
          final digits = shown.indexOf('10');
          expect(lefts.first, lessThan(lefts[digits]), reason: reason);
          expect(lefts[digits], lessThan(lefts[digits + 1]), reason: reason);
          for (var i = 1; i < digits; i++) {
            expect(lefts[i], lessThan(lefts[digits]), reason: reason);
          }
          for (var i = digits + 2; i < shown.length; i++) {
            expect(lefts[i], greaterThan(lefts[digits + 1]), reason: reason);
          }
        }
      }
    }
  });

  group('StratumTrendText accessibility gate', () {
    testWidgets('contrast and labels: the number and the note hold the text '
        'floor', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(const StratumTrendText(number: _gain, note: _note)),
      );
      final page = fakeTheme.color.background.defaults.normal;
      for (final text in ['+10%', _note]) {
        final color = _colorsOf(tester, text).single!;
        expect(contrastRatio(color, page), greaterThanOrEqualTo(4.5));
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('screen reader: a reader hears one phrase', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (number, english, thai) in const [
        (
          _gain,
          'Up 10 percent, vs last month',
          'เพิ่มขึ้น 10 เปอร์เซ็นต์, vs last month',
        ),
        (
          _loss,
          'Down 10 percent, vs last month',
          'ลดลง 10 เปอร์เซ็นต์, vs last month',
        ),
        (_zero, '0 percent, vs last month', '0 เปอร์เซ็นต์, vs last month'),
        (_missing, 'No data, vs last month', 'ไม่มีข้อมูล, vs last month'),
        (
          StratumNumberText(1234, isCompact: true, unitLabel: 'baht'),
          'Up 1,234.00 baht, vs last month',
          'เพิ่มขึ้น 1,234.00 baht, vs last month',
        ),
      ]) {
        final trend = StratumTrendText(
          number: number,
          values: _rising,
          note: _note,
        );
        await _expectReading(tester, trend, english);
        await _expectReading(tester, trend, thai, language: 'th');
      }
      await _expectReading(
        tester,
        const StratumTrendText(number: _gain),
        'Up 10 percent',
      );
      await _expectReading(
        tester,
        const StratumTrendText(
          number: _gain,
          note: _note,
          semanticsLabel: 'Better than March',
        ),
        'Better than March',
      );
      handle.dispose();
    });

    testWidgets('screen reader: the mark and the badge add no node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const SizedBox.shrink()));
      final empty = _semanticsNodeCount(tester);
      for (final style in StratumTrendTextStyle.values) {
        for (final mark in StratumTrendMark.values) {
          await tester.pumpWidget(
            themedHost(
              StratumTrendText(
                number: _gain,
                values: _rising,
                mark: mark,
                note: _note,
                style: style,
              ),
            ),
          );
          expect(
            _semanticsNodeCount(tester),
            empty + 1,
            reason: '${style.name} ${mark.name}',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: only the listed grays, and the text '
        'of a badge, fall under the text floor', (tester) async {
      final under = <String, String>{};
      for (final (name, theme) in [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('high-contrast light', defaultThemeSet.highContrastLight!),
        ('high-contrast dark', defaultThemeSet.highContrastDark!),
      ]) {
        final page = theme.color.background.defaults.normal;
        for (final style in StratumTrendTextStyle.values) {
          for (final color in StratumTrendColor.values) {
            await tester.pumpWidget(
              _pageHost(
                StratumTrendText(
                  number: _gain,
                  trendColor: color,
                  style: style,
                ),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            var ground = page;
            if (style != StratumTrendTextStyle.ghost) {
              final box = tester.widgetList<DecoratedBox>(
                find.descendant(
                  of: _badge,
                  matching: find.byType(DecoratedBox),
                ),
              );
              final fill = box
                  .map((box) => box.decoration)
                  .whereType<StyleDecoration>()
                  .map((decoration) => decoration.color)
                  .nonNulls
                  .first;
              ground = Color.alphaBlend(fill, page);
            }
            final text = _colorsOf(tester, '+10%').single!;
            final ratio = contrastRatio(Color.alphaBlend(text, ground), ground);
            if (ratio < 4.5) {
              under['$name ${style.name} ${color.name}'] = ratio
                  .toStringAsFixed(2);
            }
          }
        }
        await tester.pumpWidget(
          _pageHost(const StratumTrendText(number: _missing), theme: theme),
        );
        await tester.pumpAndSettle();
        final dashes = contrastRatio(
          Color.alphaBlend(_colorsOf(tester, '--').single!, page),
          page,
        );
        if (dashes < 4.5) {
          under['$name missing'] = dashes.toStringAsFixed(2);
        }
      }
      expect(under, const {
        'light ghost neutral': '3.98',
        'light subtle neutral': '3.90',
        'light filled positive': '2.22',
        'light filled negative': '3.81',
        'light filled neutral': '2.60',
        'light missing': '1.83',
        'dark filled positive': '3.22',
        'dark missing': '2.25',
        'high-contrast light filled positive': '2.22',
        'high-contrast light filled negative': '3.81',
        'high-contrast light filled neutral': '2.60',
        'high-contrast dark filled positive': '3.22',
      });
    });

    testWidgets('color-only meaning: under high contrast a sign stands beside '
        'the color, a zero is neutral, and a number written with no sign stops '
        'a debug build', (tester) async {
      Widget host(StratumNumberText number) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: StratumTrendText(
              number: number,
              values: _rising,
              trendColor: StratumTrendColor.negative,
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(_loss));
      expect(_shown(tester).single, startsWith(_minus));

      await tester.pumpWidget(host(_zero));
      expect(
        tester.widget<StratumSparkline>(_lineMark).trendColor,
        StratumTrendColor.neutral,
      );
      expect(_colorsOf(tester, '0%'), {
        defaultThemeSet.highContrastLight!.color.text.defaults.secondary,
      });

      await tester.pumpWidget(
        host(const StratumNumberText.formatted(number: '5')),
      );
      expect(tester.takeException(), isAssertionNaming('only cue'));
    });

    testWidgets('theme look: the colors follow the theme', (tester) async {
      final looks = <Set<Color?>>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await tester.pumpWidget(
          themedHost(
            const StratumTrendText(
              number: _gain,
              trendColor: StratumTrendColor.positive,
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(_colorsOf(tester, '+10%'), {theme.color.text.color.positive});
        looks.add(_colorsOf(tester, '+10%'));
      }
      expect(looks.first, isNot(looks.last));
    });

    testWidgets('custom style: a passed field shows and the text keeps the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          const StratumTrendText(
            number: _gain,
            customStyle: WidgetStyle(backgroundColor: custom),
          ),
        ),
      );
      final box = tester.widget<DecoratedBox>(
        _inSubject(find.byType(DecoratedBox)).first,
      );
      expect((box.decoration as StyleDecoration).color, custom);
      expect(_colorsOf(tester, '+10%'), {
        fakeTheme.color.text.defaults.secondary,
      });
    });
  });

  group("a copy from a page's selection area holds the text on screen:", () {
    for (final style in StratumTrendTextStyle.values) {
      for (final (unit, direction) in [
        ('USD', TextDirection.ltr),
        ('د.إ', TextDirection.ltr),
        ('د.إ', TextDirection.rtl),
      ]) {
        testWidgets('${style.name}, unit $unit, ${direction.name}', (
          tester,
        ) async {
          String? selected;
          await tester.pumpWidget(
            MaterialApp(
              home: SelectionArea(
                onSelectionChanged: (content) => selected = content?.plainText,
                child: themedHost(
                  textDirection: direction,
                  StratumTrendText(
                    number: StratumNumberText(
                      1234.5,
                      suffix: unit,
                      showSuffixSpace: true,
                    ),
                    mark: StratumTrendMark.none,
                    style: style,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          tester
              .state<SelectableRegionState>(find.byType(SelectableRegion))
              .selectAll();
          await tester.pump();

          expect(selected, '+1,234.50 $unit');
        });
      }
    }
  });

  testWidgets("a page's selection area changes neither the room of a trend nor "
      'its one node', (tester) async {
    final handle = tester.ensureSemantics();
    for (final style in StratumTrendTextStyle.values) {
      final rooms = <Size>[];
      final heard = <List<String>>[];
      for (final hasArea in [false, true]) {
        final trend = themedHost(
          StratumTrendText(
            number: const StratumNumberText(
              1234.5,
              suffix: 'د.إ',
              showSuffixSpace: true,
            ),
            values: _rising,
            style: style,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(home: hasArea ? SelectionArea(child: trend) : trend),
        );
        await tester.pumpAndSettle();
        rooms.add(tester.getSize(_subject));
        heard.add([
          for (final node
              in find.semantics
                  .byPredicate((node) => node.label.isNotEmpty)
                  .evaluate())
            node.label,
        ]);
      }
      expect(rooms.last, rooms.first, reason: style.name);
      expect(heard.first, hasLength(1), reason: style.name);
      expect(heard.last, heard.first, reason: style.name);
    }
    handle.dispose();
  });
}
