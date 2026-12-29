import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/cut_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../chart_graph/chart_painted_text.dart';

const _code = '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123';
const _short = '0x6885…4123';
const StratumAddressTextLayout _full = StratumAddressTextLayout.full;
const _lightOpacity = 0.6;
const _textFloor = 4.5;

/// The test font draws every glyph, the ellipsis included, as a square of its
/// font size, and the theme draws mono text of 16 half a pixel larger.
const _glyph = 16.5;

/// One painted run of the code, with the style it inherits.
class _Run {
  const new(this.text, this.style);

  final String text;
  final TextStyle style;
}

Finder get _subject => find.byType(StratumAddressText);

Finder get _line =>
    find.descendant(of: find.byType(CutText), matching: find.byType(RichText));

List<_Run> _runs(WidgetTester tester) {
  final runs = <_Run>[];
  void visit(TextSpan span, TextStyle inherited) {
    final style = inherited.merge(span.style);
    if (span.text case final text?) runs.add(_Run(text, style));
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child as TextSpan, style);
    }
  }

  visit(tester.widget<RichText>(_line).text as TextSpan, const TextStyle());
  return runs;
}

/// What a screen reader reads for [code].
String _spelled(String code) => code.characters.join(' ');

String _shown(WidgetTester tester) =>
    _runs(tester).map((run) => run.text).join();

/// The text drawn in the semi-bold weight, one entry per run.
List<String> _strongRuns(WidgetTester tester) => [
  for (final run in _runs(tester))
    if (run.style.fontWeight == FontWeight.w600) run.text,
];

Set<Color?> _colors(WidgetTester tester) => {
  for (final run in _runs(tester)) run.style.color,
};

Widget _boxed(double glyphs, Widget child) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: glyphs * _glyph),
  child: child,
);

/// [child] on the page background of [theme], so contrast reads real colors.
Widget _pageHost(Widget child, {required StratumThemeData theme}) => themedHost(
  ColoredBox(color: theme.color.background.defaults.normal, child: child),
  theme: theme,
);

double _ratioOnPage(Color color, StratumThemeData theme) {
  final page = theme.color.background.defaults.normal;
  return contrastRatio(Color.alphaBlend(color, page), page);
}

/// The left edge of each of [parts], in the order [paragraph] holds them.
List<double> _leftsOf(RenderParagraph paragraph, List<String> parts) {
  final text = paragraph.text.toPlainText();
  var from = 0;
  return [
    for (final part in parts)
      () {
        final start = text.indexOf(part, from);
        from = start + part.length;
        return paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: from),
            )
            .map((box) => box.left)
            .reduce((a, b) => a < b ? a : b);
      }(),
  ];
}

/// Selects everything [child] shows and returns the selected text.
Future<String?> _selectAll(WidgetTester tester, Widget child) async {
  String? selected;
  await tester.pumpWidget(
    MaterialApp(
      home: SelectionArea(
        onSelectionChanged: (content) => selected = content?.plainText,
        child: themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [const Text('To: '), child],
          ),
        ),
      ),
    ),
  );
  tester
      .state<SelectableRegionState>(find.byType(SelectableRegion))
      .selectAll();
  await tester.pump();
  return selected;
}

void main() {
  group('short layout', () {
    testWidgets('the short layout shows the prefix, the start, and the end', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumAddressText(_code, prefix: '0x')),
      );

      expect(_shown(tester), _short);
    });

    testWidgets('a code with nothing left to cut shows whole', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumAddressText('0x68854123', prefix: '0x')),
      );
      expect(_shown(tester), '0x68854123');

      await tester.pumpWidget(themedHost(const StratumAddressText('4123')));
      expect(_shown(tester), '4123');
    });

    testWidgets('with less room than the short form the start goes first, then '
        'the prefix, and the end stays', (tester) async {
      for (final (glyphs, shown) in [
        (11.0, _short),
        (9.0, '0x68…4123'),
        (7.0, '0x…4123'),
        (6.0, '0…4123'),
        (2.0, '…4123'),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _boxed(glyphs, const StratumAddressText(_code, prefix: '0x')),
          ),
        );
        expect(_shown(tester), shown, reason: '$glyphs glyphs');
      }
    });
  });

  testWidgets('the full layout shows it all when it fits, else cuts just '
      'before the end', (tester) async {
    for (final (glyphs, shown) in [(42.0, _code), (12.0, '0x6885f…4123')]) {
      await tester.pumpWidget(
        themedHost(
          _boxed(
            glyphs,
            const StratumAddressText(_code, prefix: '0x', layout: _full),
          ),
        ),
      );
      expect(_shown(tester), shown);
    }
  });

  group('look', () {
    for (final (size, height) in [
      (FontSize.s10, 16.0),
      (FontSize.s12, 16.0),
      (FontSize.s14, 24.0),
      (FontSize.s16, 24.0),
    ]) {
      testWidgets('the start and the end are semi-bold in the primary color, '
          'the rest regular in the same color at 60% opacity: ${size.name}', (
        tester,
      ) async {
        late TextStyle strong;
        late TextStyle light;
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (context) {
                final body = StratumTextStyle.body.mono
                    .size(size.value)
                    .colorPrimary;
                strong = body.semiBold.build(context);
                light = body.regular.build(context);
                return StratumAddressText(_code, prefix: '0x', fontSize: size);
              },
            ),
          ),
        );

        expect(_strongRuns(tester), ['6885', '4123']);
        for (final run in _runs(tester)) {
          final isStrong = const {'6885', '4123'}.contains(run.text);
          final expected = isStrong ? strong : light;
          final StratumThemeData(:color) = fakeTheme;
          expect(run.style.fontFamily, expected.fontFamily);
          expect(run.style.fontWeight, expected.fontWeight);
          expect(run.style.fontSize, expected.fontSize);
          expect(
            run.style.color,
            isSameColorAs(
              isStrong
                  ? color.text.defaults.primary
                  : color.text.defaults.primary.withValues(
                      alpha: _lightOpacity,
                    ),
            ),
          );
        }
        expect(strong.fontFamily, contains('Mono'));
        expect(tester.getSize(_line).height, height);
      });
    }

    testWidgets('the default size is 16', (tester) async {
      await tester.pumpWidget(themedHost(const StratumAddressText(_code)));

      expect({for (final run in _runs(tester)) run.style.fontSize}, {_glyph});
    });

    testWidgets('the middle of a full code is light', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumAddressText(
            '0x6885abc4123',
            prefix: '0x',
            layout: _full,
          ),
        ),
      );

      expect(_shown(tester), '0x6885abc4123');
      expect(_strongRuns(tester), ['6885', '4123']);
    });

    testWidgets('a prefix the code does not start with is not drawn', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumAddressText(_code, prefix: 'bc1')),
      );

      expect(_shown(tester), '0x68…4123');
      expect(_strongRuns(tester), ['0x68', '4123']);
    });

    testWidgets('a start length of 0 draws no strong start', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumAddressText(_code, prefix: '0x', startLength: 0),
        ),
      );

      expect(_shown(tester), '0x…4123');
      expect(_strongRuns(tester), ['4123']);
    });

    testWidgets('the theme mode given to the code picks its colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay.wrap(
              child: const Center(
                child: StratumAddressText(_code, themeMode: ThemeMode.dark),
              ),
            ),
          ),
        ),
      );

      expect(
        _colors(tester),
        contains(defaultThemeSet.dark!.color.text.defaults.primary),
      );
    });

    testWidgets('a code of two-unit characters is never split', (tester) async {
      const code = '😀😁😂🤣😃😄😅😆😉😊';
      await tester.pumpWidget(themedHost(const StratumAddressText(code)));
      expect(_shown(tester), '😀😁😂🤣…😅😆😉😊');

      await tester.pumpWidget(
        themedHost(_boxed(7, const StratumAddressText(code))),
      );
      expect(_shown(tester), '😀😁…😅😆😉😊');
    });
  });

  group('wrong values', () {
    test('another size, an end length of 0, a start length below 0, and an '
        'empty code each stop a debug build', () {
      for (final size in FontSize.values) {
        final isDrawn = const {
          FontSize.s10,
          FontSize.s12,
          FontSize.s14,
          FontSize.s16,
        }.contains(size);
        expect(
          () => StratumAddressText(_code, fontSize: size),
          isDrawn ? returnsNormally : throwsAssertionError,
          reason: size.name,
        );
      }
      expect(
        () => StratumAddressText(_code, endLength: 0),
        throwsAssertionError,
      );
      expect(
        () => StratumAddressText(_code, startLength: -1),
        throwsAssertionError,
      );
      expect(() => StratumAddressText(''), throwsAssertionError);
    });

    test('an empty prefix, name, or label stops a debug build', () {
      for (final build in <Widget Function()>[
        () => StratumAddressText(_code, prefix: ''),
        () => StratumAddressText(_code, name: ''),
        () => StratumAddressText(_code, copyLabel: ''),
        () => StratumAddressText(_code, copiedLabel: ''),
        () => StratumAddressText(_code, copyFailedLabel: ''),
      ]) {
        expect(build, throwsAssertionError);
      }
    });

    testWidgets('a release build takes the nearest valid size and lengths', (
      tester,
    ) async {
      for (final size in [FontSize.s18, FontSize.s56]) {
        await tester.pumpWidget(
          themedHost(AddressTextBody(_code, fontSize: size)),
        );
        expect({for (final run in _runs(tester)) run.style.fontSize}, {_glyph});
      }

      await tester.pumpWidget(
        themedHost(const AddressTextBody(_code, startLength: -1, endLength: 0)),
      );
      expect(_shown(tester), '…3');

      await tester.pumpWidget(
        themedHost(
          const AddressTextBody(
            '',
            style: WidgetStyle(padding: EdgeInsets.all(8)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AddressTextBody)), Size.zero);
      expect(find.byType(RichText), findsNothing);
    });
  });

  testWidgets('a rebuild with the same values keeps the cut, and new values '
      'change it', (tester) async {
    CutSpanBuilder spanOf() =>
        tester.widget<CutText>(find.byType(CutText)).spanOf;
    // Not const: an identical widget would not rebuild.
    Widget code({int endLength = 4, StratumThemeData? theme}) => themedHost(
      StratumAddressText(_code, prefix: '0x', endLength: endLength),
      theme: theme,
    );

    await tester.pumpWidget(code());
    final first = spanOf();
    await tester.pumpWidget(code());
    expect(spanOf(), first);

    await tester.pumpWidget(code(endLength: 2));
    expect(_shown(tester), '0x6885…23');

    final dark = defaultThemeSet.dark!;
    await tester.pumpWidget(code(theme: dark));
    await tester.pumpAndSettle();
    expect(_shown(tester), _short);
    expect(_colors(tester), contains(dark.color.text.defaults.primary));
  });

  testWidgets('a cut code joins no selection, and a whole one does', (
    tester,
  ) async {
    expect(await _selectAll(tester, const StratumAddressText(_code)), 'To: ');

    const full = StratumAddressText(_code, layout: _full);
    expect(await _selectAll(tester, _boxed(12, full)), 'To: ');
    expect(await _selectAll(tester, _boxed(42, full)), 'To: $_code');
  });

  testWidgets('mouse cursor: only a code that can be selected shows the text '
      'cursor', (tester) async {
    Widget area(Widget code) => MaterialApp(
      home: SelectionArea(child: withCursorSentinel(themedHost(code))),
    );

    await tester.pumpWidget(
      area(const StratumAddressText(_code, copiesOnPress: false)),
    );
    expect(await cursorAt(tester, tester.getCenter(_line)), sentinelCursor);

    await tester.pumpWidget(
      area(
        _boxed(
          42,
          const StratumAddressText(_code, layout: _full, copiesOnPress: false),
        ),
      ),
    );
    expect(
      await cursorAt(tester, tester.getCenter(_line)),
      SystemMouseCursors.text,
    );
  });

  testWidgets('right-to-left letters and digits leave the parts in order, and '
      'the code read holds no mark and joins no selection', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (code, layout, parts) in [
      ('١٢٣٤٥٦٧٨٩', StratumAddressTextLayout.short, ['١٢٣٤', '…', '٦٧٨٩']),
      ('ابجدهوزحطي', _full, ['ابجد', 'هو', 'زحطي']),
    ]) {
      final subject = StratumAddressText(code, layout: layout);
      await tester.pumpWidget(themedHost(subject));

      final lefts = _leftsOf(tester.renderObject(_line), parts);
      expect(lefts, [...lefts]..sort(), reason: code);
      expect(find.bySemanticsLabel(_spelled(code)), findsOneWidget);
      expect(await _selectAll(tester, subject), 'To: ');
    }
    handle.dispose();
  });

  testWidgets(
    'the tooltip of a cut code reads left to right in a right-to-left '
    'app',
    (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumAddressText('1234 5678 9012'),
          textDirection: TextDirection.rtl,
        ),
      );

      await tester.longPress(_line);
      await tester.pump(const Duration(milliseconds: 500));

      final tooltip = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(StratumSimpleTooltip),
          matching: find.byType(RichText),
        ),
      );
      final lefts = _leftsOf(tooltip, ['1234', '5678', '9012']);
      expect(lefts, [...lefts]..sort());
      await tester.pumpAndSettle(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'the tooltip shows the parts of a code with right-to-left letters '
    'in the order on screen, and joins no selection',
    (tester) async {
      const subject = StratumAddressText(
        '\u0627\u0628\u062C\u062F\u0647\u0648\u06321234',
      );
      expect(await _selectAll(tester, subject), 'To: ');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(_line));
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();

      final tooltip = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(StratumSimpleTooltip),
          matching: find.byType(RichText),
        ),
      );
      final lefts = _leftsOf(tooltip, ['\u0627\u0628\u062C\u062F', '1234']);
      final isInOrder = lefts.first < lefts.last;
      final selected = await _selectAll(tester, subject);
      expect((isInOrder, selected), (true, 'To: '));
    },
  );

  testWidgets('the platform bold text setting draws every part bold, the ends '
      'still apart by color', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(boldText: true),
        child: themedHost(const StratumAddressText(_code, prefix: '0x')),
      ),
    );

    expect(
      {for (final run in _runs(tester)) run.style.fontWeight},
      {FontWeight.bold},
    );
    expect(_colors(tester), hasLength(2));
  });

  testWidgets('right-to-left keeps the parts in order at the start edge', (
    tester,
  ) async {
    await tester.pumpWidget(
      themedHost(
        const SizedBox(
          width: 400,
          child: StratumAddressText(_code, prefix: '0x'),
        ),
        textDirection: TextDirection.rtl,
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(_line);
    double leftOf(int offset) => paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: offset, extentOffset: offset + 1),
        )
        .single
        .left;
    final lefts = [for (var i = 0; i < _short.length; i++) leftOf(i)];
    expect(lefts, [...lefts]..sort());
    expect(
      tester.getTopRight(_line).dx,
      moreOrLessEquals(tester.getTopRight(_subject).dx),
    );
  });

  group('accessibility gate', () {
    testWidgets('contrast and labels: the start and the end hold the text '
        'floor, and no target goes unlabeled', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(
        _pageHost(const StratumAddressText(_code, prefix: '0x'), theme: theme),
      );

      for (final run in _runs(tester)) {
        if (run.style.fontWeight != FontWeight.w600) continue;
        expect(
          _ratioOnPage(run.style.color!, theme),
          greaterThanOrEqualTo(_textFloor),
        );
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text scale: twice the text size cuts the full code sooner '
        'with no overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _boxed(24, const StratumAddressText(_code, layout: _full)),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_shown(tester), '0x6885f…4123');
      expect(tester.getSize(_line).width, lessThanOrEqualTo(24 * _glyph));
    });

    testWidgets('contrast in every theme: only the light parts on a '
        'light page fall under the text floor', (tester) async {
      for (final (theme, lightRatio) in [
        (defaultThemeSet.light, '3.71'),
        (defaultThemeSet.dark!, null),
        (defaultThemeSet.highContrastLight!, '3.71'),
        (defaultThemeSet.highContrastDark!, null),
      ]) {
        await tester.pumpWidget(
          _pageHost(
            const StratumAddressText(_code, prefix: '0x'),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final StratumThemeData(:color) = theme;
        final primary = color.text.defaults.primary;
        for (final drawn in _colors(tester)) {
          final ratio = _ratioOnPage(drawn!, theme);
          if (drawn == primary || lightRatio == null) {
            expect(ratio, greaterThanOrEqualTo(_textFloor));
          } else {
            expect(ratio.toStringAsFixed(2), lightRatio);
          }
        }
      }
    });

    testWidgets('theme look: the colors follow the theme, with the copy button '
        'or without', (tester) async {
      for (final showCopyButton in [false, true]) {
        final looks = <Set<Color?>>[];
        for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
          await tester.pumpWidget(
            themedHost(
              StratumAddressText(
                _code,
                key: ValueKey(showCopyButton),
                showCopyButton: showCopyButton,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          looks.add(_colors(tester));
        }

        expect(looks.first.intersection(looks.last), isEmpty);
      }
    });

    testWidgets('custom style: a passed field shows and the text keeps the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          const StratumAddressText(
            _code,
            customStyle: WidgetStyle(backgroundColor: custom),
          ),
        ),
      );

      final boxes = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration)
          .whereType<StyleDecoration>();
      expect(boxes.single.color, custom);
      expect(_colors(tester), contains(fakeTheme.color.text.defaults.primary));
    });
  });
}
