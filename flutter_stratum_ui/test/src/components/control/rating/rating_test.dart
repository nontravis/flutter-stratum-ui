import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_row.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_symbol_painter.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/semantics_probes.dart';

Finder get _subject => find.byType(StratumRating);

Finder get _symbols => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is RatingSymbolPainter,
);

Finder get _label => find.descendant(of: _subject, matching: find.byType(Text));

Widget _widget({
  int? score,
  String? label,
  String? semanticLabel,
  StratumRatingStyle style = StratumRatingStyle.star,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  bool disabled = false,
  ValueChanged<int>? onChanged,
  List<String>? itemLabels,
  StratumRatingCustomStyle? customStyle,
  StratumRatingMetrics? metrics,
  ThemeMode? themeMode,
}) => StratumRating(
  score: score ?? 0,
  label: label,
  semanticLabel: semanticLabel,
  itemLabels: itemLabels,
  style: style,
  size: size,
  customSize: customSize,
  disabled: disabled,
  onChanged: onChanged,
  customStyle: customStyle,
  metrics: metrics,
  themeMode: themeMode,
);

/// [child] under [theme] and [locale], on the page background of [theme].
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  Widget content = ColoredBox(
    color: data.color.background.defaults.normal,
    child: child,
  );
  if (locale != null) {
    content = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: content,
    );
  }
  return themedHost(content, theme: data, textDirection: textDirection);
}

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] under the package default theme set, light.
Widget _defaultThemeHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// The color of the first fill each symbol paints, in index order.
List<Color> _fills(WidgetTester tester) => [
  for (final box in tester.renderObjectList(_symbols)) _firstFill(box),
];

Color _firstFill(RenderObject box) {
  Color? fill;
  try {
    expect(
      box,
      paints..something((method, arguments) {
        if (fill != null) return false;
        if (method != #drawPath && method != #drawCircle) return false;
        final paint = arguments.whereType<Paint>().first;
        if (paint.style == PaintingStyle.fill) fill = paint.color;
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return fill!;
}

Path _firstPath(RenderObject box) {
  Path? first;
  try {
    expect(
      box,
      paints..something((method, arguments) {
        if (method != #drawPath) return false;
        first ??= arguments.first as Path;
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return first!;
}

Rect _firstPathBounds(RenderObject box) {
  Rect? bounds;
  try {
    expect(
      box,
      paints..something((method, arguments) {
        if (method != #drawPath) return false;
        bounds ??= _tightBounds(arguments.first as Path);
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return bounds!;
}

Color _selectedFill(StratumThemeData theme, StratumRatingStyle style) =>
    switch (style) {
      StratumRatingStyle.star => theme.color.misc.ratingStar,
      StratumRatingStyle.heart => theme.color.icon.color.negative,
      StratumRatingStyle.dot => theme.color.icon.color.brand,
    };

Color _unselectedFill(StratumThemeData theme) =>
    theme.color.background.control.progress;

/// The one node a screen reader reads for the row.
SemanticsNode _phrase(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

/// The font size the number text of [style] draws in the row.
double? _numberSize(WidgetTester tester, StratumTextStyle style) =>
    style.build(tester.element(_subject)).fontSize;

List<Rect> _rects(WidgetTester tester) => [
  for (var i = 0; i < 5; i++) tester.getRect(_symbols.at(i)),
];

/// A row that collects: [onChanged] defaults to a no-op, and the group is
/// named "Rate this place".
Widget _collecting({
  int score = 0,
  ValueChanged<int>? onChanged,
  StratumRatingStyle style = StratumRatingStyle.star,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  bool disabled = false,
  String? label,
  List<String>? itemLabels,
}) => _widget(
  score: score,
  label: label,
  semanticLabel: 'Rate this place',
  style: style,
  size: size,
  customSize: customSize,
  disabled: disabled,
  onChanged: onChanged ?? (_) {},
  itemLabels: itemLabels,
);

/// [child] between a focusable box before it and, with [after], one after
/// it, under the app's default Tab, arrow, and activation keys, in a focused
/// scope so the first key press reaches the keys.
Widget _keyboardHost(
  Widget child, {
  required FocusNode before,
  FocusNode? after,
  StratumThemeData? theme,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(
              focusNode: before,
              child: const SizedBox(width: 10, height: 10),
            ),
            child,
            if (after != null)
              Focus(
                focusNode: after,
                child: const SizedBox(width: 10, height: 10),
              ),
          ],
        ),
      ),
    ),
  ),
  theme: theme,
  locale: locale,
  textDirection: textDirection,
);

FocusNode _node(String label) {
  final node = FocusNode(debugLabel: label);
  addTearDown(node.dispose);
  return node;
}

/// The focus border around each of the five symbol boxes, in order.
Finder get _items =>
    find.descendant(of: _subject, matching: find.byType(StratumFocusBorder));

/// Whether the collecting row, one focus node, holds primary focus.
bool _rowFocused() =>
    FocusManager.instance.primaryFocus?.debugLabel == 'RatingSlider';

/// The color of the ring each symbol box paints, the last `drawDRRect` under
/// its focus border.
List<Color> _ringColors(WidgetTester tester) => [
  for (var i = 0; i < 5; i++)
    () {
      late Color color;
      expect(
        tester.renderObject(_items.at(i)),
        paints..everything((method, arguments) {
          if (method == #drawDRRect) {
            color = arguments.whereType<Paint>().single.color;
          }
          return true;
        }),
      );
      return color;
    }(),
];

/// A symbol's focus border box and the two edges of its ring, in the focus
/// border's own coordinates.
class _Ring {
  const new({required this.box, required this.inner, required this.outer});

  final Rect box;
  final Rect inner;
  final Rect outer;

  /// How far the ring's inner edge sits outside [box], per side.
  EdgeInsets get gap => EdgeInsets.fromLTRB(
    box.left - inner.left,
    box.top - inner.top,
    inner.right - box.right,
    inner.bottom - box.bottom,
  );

  /// How far the ring's outer edge sits outside its inner edge, per side.
  EdgeInsets get stroke => EdgeInsets.fromLTRB(
    inner.left - outer.left,
    inner.top - outer.top,
    outer.right - inner.right,
    outer.bottom - inner.bottom,
  );
}

/// The ring the symbol at [index] paints, the last `drawDRRect` under its
/// focus border.
_Ring _ring(WidgetTester tester, int index) {
  late Rect inner;
  late Rect outer;
  final box = tester.renderObject<RenderBox>(_items.at(index));
  expect(
    box,
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        final rrects = arguments.whereType<RRect>().toList();
        outer = rrects[0].outerRect;
        inner = rrects[1].outerRect;
      }
      return true;
    }),
  );
  return _Ring(box: Offset.zero & box.size, inner: inner, outer: outer);
}

/// How many symbols show a ring.
int _rings(WidgetTester tester) =>
    _ringColors(tester).where((color) => color.a > 0).length;

/// The color of the first stroke each symbol paints, in index order.
List<Color> _strokes(WidgetTester tester) => [
  for (final box in tester.renderObjectList(_symbols))
    () {
      Color? stroke;
      try {
        expect(
          box,
          paints..something((method, arguments) {
            if (stroke != null) return false;
            if (method != #drawPath && method != #drawCircle) return false;
            final paint = arguments.whereType<Paint>().first;
            if (paint.style == PaintingStyle.stroke) stroke = paint.color;
            return false;
          }),
        );
      } on TestFailure {
        // The matcher never accepts: it only collects.
      }
      return stroke!;
    }(),
];

/// The slider nodes of the row, in tree order.
List<SemanticsNode> _sliders(WidgetTester tester) =>
    _nodesWhere(tester, (data) => data.flagsCollection.isSlider);

/// The nodes that sit in a mutually exclusive group, such as radios.
List<SemanticsNode> _radios(WidgetTester tester) => _nodesWhere(
  tester,
  (data) => data.flagsCollection.isInMutuallyExclusiveGroup,
);

List<SemanticsNode> _nodesWhere(
  WidgetTester tester,
  bool Function(SemanticsData data) test,
) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (test(node.getSemanticsData())) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The one slider node of the row.
SemanticsData _slider(WidgetTester tester) =>
    _sliders(tester).single.getSemanticsData();

/// [base] with the hover or press overlay of the theme blended over it.
Color _hovered(Color base, [StratumThemeData? theme]) =>
    Color.alphaBlend((theme ?? fakeTheme).color.state.hoverStrong, base);

Color _pressed(Color base, [StratumThemeData? theme]) =>
    Color.alphaBlend((theme ?? fakeTheme).color.state.pressStrong, base);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// Focuses [before], then Tab into the row.
Future<void> _tabIn(WidgetTester tester, FocusNode before) async {
  before.requestFocus();
  await tester.pump();
  await _key(tester, LogicalKeyboardKey.tab);
}

/// A row of [score] that a tap or key changes in place, logging each call.
Widget _controlled(
  List<int> log, {
  int score = 0,
  StratumRatingStyle style = StratumRatingStyle.star,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  String? label,
  List<String>? itemLabels,
}) {
  var value = score;
  return StatefulBuilder(
    builder: (context, setState) => _collecting(
      score: value,
      style: style,
      size: size,
      customSize: customSize,
      label: label,
      itemLabels: itemLabels,
      onChanged: (next) {
        log.add(next);
        setState(() => value = next);
      },
    ),
  );
}

void main() {
  group('StratumRating shows a score', () {
    group('fills the symbols for the score', () {
      for (final style in StratumRatingStyle.values) {
        for (var score = 0; score <= 5; score++) {
          testWidgets(
            '${style.name} with score $score fills the first $score symbols',
            (tester) async {
              await tester.pumpWidget(
                _host(_widget(score: score, style: style)),
              );

              final fills = _fills(tester);
              expect(fills, hasLength(5));
              for (var i = 0; i < 5; i++) {
                expect(
                  fills[i],
                  isSameColorAs(
                    i < score
                        ? _selectedFill(fakeTheme, style)
                        : _unselectedFill(fakeTheme),
                  ),
                  reason: 'symbol $i',
                );
              }
            },
          );
        }
      }

      testWidgets(
        'no score given shows five unselected symbols and no number',
        (tester) async {
          await tester.pumpWidget(_host(const StratumRating()));

          expect(
            _fills(tester),
            everyElement(isSameColorAs(_unselectedFill(fakeTheme))),
          );
          expect(_label, findsNothing);
        },
      );

      testWidgets('a score above 5 fails an assertion that names it', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 7)));

        expect(tester.takeException(), isAssertionNaming('7'));
      });

      testWidgets('a score under 0 fails an assertion that names it', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: -2)));

        expect(tester.takeException(), isAssertionNaming('-2'));
      });

      test('clampRatingScore keeps a score from 0 to 5 as it is', () {
        for (var score = 0; score <= 5; score++) {
          expect(clampRatingScore(score), score);
        }
      });

      test('clampRatingScore clamps a score outside 0 to 5', () {
        expect(clampRatingScore(-1), 0);
        expect(clampRatingScore(9), 5);
      });

      test('a score outside 0 to 5 asserts and names it', () {
        expect(
          () => assertRatingScoreInRange(owner: 'Rating', score: 7),
          throwsAssertionNaming('7'),
        );
        expect(
          () => assertRatingScoreInRange(owner: 'Rating', score: -1),
          throwsAssertionNaming('-1'),
        );
      });

      for (final (style, size, custom, expected) in [
        (
          StratumRatingStyle.star,
          WidgetSize.large,
          null,
          const Rect.fromLTWH(3.33, 3.33, 33.33, 31.67),
        ),
        (
          StratumRatingStyle.heart,
          WidgetSize.large,
          null,
          const Rect.fromLTWH(5, 8.33, 30, 24.2),
        ),
        (
          StratumRatingStyle.star,
          WidgetSize.medium,
          null,
          const Rect.fromLTWH(2, 2, 20, 19),
        ),
        (
          StratumRatingStyle.heart,
          WidgetSize.medium,
          null,
          const Rect.fromLTWH(3, 5, 18, 14.52),
        ),
        (
          StratumRatingStyle.star,
          WidgetSize.small,
          null,
          const Rect.fromLTWH(2, 2, 12, 12),
        ),
        (
          StratumRatingStyle.heart,
          WidgetSize.small,
          null,
          const Rect.fromLTWH(2, 3, 12, 10.24),
        ),
        (
          StratumRatingStyle.star,
          WidgetSize.large,
          30.0,
          const Rect.fromLTWH(2.5, 2.5, 25, 23.75),
        ),
      ]) {
        testWidgets(
          '${style.name} at ${size.name}, custom $custom: its Figma box',
          (tester) async {
            await tester.pumpWidget(
              _host(
                _widget(score: 5, style: style, size: size, customSize: custom),
              ),
            );

            final bounds = _firstPathBounds(
              tester.renderObject(_symbols.first),
            );
            expect(bounds.left, closeTo(expected.left, 0.02));
            expect(bounds.top, closeTo(expected.top, 0.02));
            expect(bounds.width, closeTo(expected.width, 0.02));
            expect(bounds.height, closeTo(expected.height, 0.02));
          },
        );
      }

      testWidgets('the small star is its own squatter drawing', (tester) async {
        await tester.pumpWidget(
          _host(_widget(score: 5, size: WidgetSize.small)),
        );

        final path = _firstPath(tester.renderObject(_symbols.first));
        // The inner vertex of the small star, which the large star lacks.
        final metrics = path.computeMetrics().single;
        var nearest = double.infinity;
        for (var at = 0.0; at <= metrics.length; at += 0.002) {
          final point = metrics.getTangentForOffset(at)!.position;
          nearest = nearest < (point - const Offset(9.78, 6.06)).distance
              ? nearest
              : (point - const Offset(9.78, 6.06)).distance;
        }
        expect(nearest, lessThan(0.02));
      });

      testWidgets(
        'the first symbol sits at the start edge in either text direction',
        (tester) async {
          await tester.pumpWidget(_host(_widget(score: 1)));
          final ltr = _rects(tester);
          expect(ltr.first.left, lessThan(ltr.last.left));

          await tester.pumpWidget(
            _host(_widget(score: 1), textDirection: TextDirection.rtl),
          );
          final rtl = _rects(tester);
          expect(rtl.first.left, greaterThan(rtl.last.left));
          expect(
            _fills(tester).first,
            isSameColorAs(_selectedFill(fakeTheme, StratumRatingStyle.star)),
          );
        },
      );
    });

    group('shows the label as the number', () {
      testWidgets('a label shows its text after the symbols', (tester) async {
        await tester.pumpWidget(_host(_widget(score: 4, label: '4.1')));

        expect(
          find.descendant(of: _subject, matching: find.text('4.1')),
          findsOneWidget,
        );
        expect(
          tester.getRect(find.text('4.1')).left,
          greaterThanOrEqualTo(_rects(tester).last.right),
        );
      });

      testWidgets('no label shows the symbols alone', (tester) async {
        await tester.pumpWidget(_host(_widget(score: 4)));

        expect(_label, findsNothing);
        expect(tester.getRect(_subject).right, _rects(tester).last.right);
      });

      testWidgets('an empty label shows no number and no gap, and the phrase '
          'reads the score', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_widget(score: 4, label: '')));

        expect(_label, findsNothing);
        expect(tester.getRect(_subject).right, _rects(tester).last.right);
        expect(
          _phrase(tester, 'Rated 4 out of 5'),
          matchesSemantics(label: 'Rated 4 out of 5'),
        );
        handle.dispose();
      });

      for (final (size, text) in [
        (WidgetSize.large, StratumTextStyle.number.s24),
        (WidgetSize.medium, StratumTextStyle.number.s14),
        (WidgetSize.small, StratumTextStyle.number.s12),
      ]) {
        testWidgets('the ${size.name} step sets the label in its number text', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(_widget(score: 4, label: '4.1', size: size)),
          );

          expect(
            tester.widget<Text>(_label).style!.fontSize,
            _numberSize(tester, text),
          );
        });
      }
    });

    group('reads one phrase for the row', () {
      testWidgets(
        'a label is read in the phrase once, with no symbol read alone',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_widget(score: 4, label: '4.1')));

          expect(
            _phrase(tester, 'Rated 4.1 out of 5'),
            matchesSemantics(label: 'Rated 4.1 out of 5'),
          );
          expect(find.bySemanticsLabel(RegExp('Rated')), findsOneWidget);
          expect(find.bySemanticsLabel('4.1'), findsNothing);
          handle.dispose();
        },
      );

      testWidgets('the row adds one semantics node', (tester) async {
        final withRating = await semanticsNodeCountBeside(
          tester,
          _widget(score: 4, label: '4.1'),
        );
        final without = await semanticsNodeCountBeside(
          tester,
          const SizedBox.shrink(),
        );

        expect(withRating - without, 1);
      });

      testWidgets('a disabled row adds one semantics node', (tester) async {
        final withRating = await semanticsNodeCountBeside(
          tester,
          _widget(score: 4, label: '4.1', disabled: true),
        );
        final without = await semanticsNodeCountBeside(
          tester,
          const SizedBox.shrink(),
        );

        expect(withRating - without, 1);
      });

      testWidgets('an empty semantic label reads the built-in phrase', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_widget(score: 4, label: '4.1', semanticLabel: '')),
        );

        expect(
          _phrase(tester, 'Rated 4.1 out of 5'),
          matchesSemantics(label: 'Rated 4.1 out of 5'),
        );
        handle.dispose();
      });

      testWidgets('no label reads the score in the phrase', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_widget(score: 4)));

        expect(
          _phrase(tester, 'Rated 4 out of 5'),
          matchesSemantics(label: 'Rated 4 out of 5'),
        );
        handle.dispose();
      });

      testWidgets('no score given reads a score of 0', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const StratumRating()));

        expect(
          _phrase(tester, 'Rated 0 out of 5'),
          matchesSemantics(label: 'Rated 0 out of 5'),
        );
        handle.dispose();
      });

      testWidgets('a Thai app reads the phrase in Thai', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_widget(score: 4, label: '4.1'), locale: const Locale('th')),
        );

        expect(
          _phrase(tester, 'ให้คะแนน 4.1 จาก 5'),
          matchesSemantics(label: 'ให้คะแนน 4.1 จาก 5'),
        );
        handle.dispose();
      });

      testWidgets('a semantic label replaces the phrase', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            _widget(score: 4, label: '4.1', semanticLabel: 'Review average'),
          ),
        );

        expect(
          _phrase(tester, 'Review average'),
          matchesSemantics(label: 'Review average'),
        );
        expect(find.bySemanticsLabel(RegExp('Rated')), findsNothing);
        handle.dispose();
      });

      testWidgets(
        'a disabled row still reads its phrase and reads as disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_widget(score: 2, disabled: true)));

          final node = _phrase(tester, 'Rated 2 out of 5');
          expect(
            node,
            matchesSemantics(label: 'Rated 2 out of 5', hasEnabledState: true),
          );
          handle.dispose();
        },
      );
    });

    group('takes no input without a change callback', () {
      testWidgets('hovering a symbol draws no hover look', (tester) async {
        await tester.pumpWidget(_host(_widget(score: 2)));
        final idle = _fills(tester);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(_symbols.at(3)));
        await tester.pumpAndSettle();

        expect(_fills(tester), orderedEquals(idle));
        await mouse.removePointer();
      });

      testWidgets('pressing a symbol draws no press look and keeps the score', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 2)));
        final idle = _fills(tester);

        final touch = await tester.startGesture(
          tester.getCenter(_symbols.at(4)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(_fills(tester), orderedEquals(idle));
        await touch.up();
        await tester.pumpAndSettle();

        expect(_fills(tester), orderedEquals(idle));
        expect(find.byType(StratumInkWell), findsNothing);
      });

      testWidgets('Tab passes over the row to the next focus stop', (
        tester,
      ) async {
        final after = FocusNode();
        addTearDown(after.dispose);
        await tester.pumpWidget(
          _host(
            Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: FocusScope(
                  autofocus: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _widget(score: 2),
                      Focus(
                        focusNode: after,
                        child: const SizedBox(width: 10, height: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(after.hasPrimaryFocus, isTrue);
      });

      testWidgets(
        'mouse cursor: a mouse over a symbol shows the arrow cursor',
        (tester) async {
          await tester.pumpWidget(_host(_widget(score: 2)));

          expect(
            await cursorAt(tester, tester.getCenter(_symbols.at(1))),
            SystemMouseCursors.basic,
          );
        },
      );

      test('a change callback collects from a box height of 24 px', () {
        for (final box in const [
          Size(18, 24),
          Size(24, 24),
          Size(30, 40),
          Size(40, 40),
        ]) {
          expect(ratingCollects(hasOnChanged: true, box: box), isTrue);
        }
      });

      test('a change callback on a box under 24 px high only shows', () {
        for (final box in const [
          Size(12, 16),
          Size(16, 16),
          Size(17.925, 23.9),
          Size(40, 23.9),
        ]) {
          expect(ratingCollects(hasOnChanged: true, box: box), isFalse);
        }
      });

      test('no change callback only shows at every side', () {
        expect(
          ratingCollects(hasOnChanged: false, box: const Size(18, 24)),
          isFalse,
        );
        expect(
          ratingCollects(hasOnChanged: false, box: const Size(30, 40)),
          isFalse,
        );
      });

      testWidgets(
        'a medium dot row with onChanged takes a tap and a Tab stop',
        (tester) async {
          final before = _node('before');
          final log = <int>[];
          await tester.pumpWidget(
            _keyboardHost(
              _collecting(
                style: StratumRatingStyle.dot,
                size: WidgetSize.medium,
                onChanged: log.add,
              ),
              before: before,
            ),
          );

          await tester.tap(_symbols.at(2));
          expect(log, [3]);

          await _tabIn(tester, before);

          expect(tester.takeException(), isNull);
          expect(_rowFocused(), isTrue);
        },
      );

      for (final style in StratumRatingStyle.values) {
        testWidgets(
          'a custom ${style.name} size of 24 collects and of 23.9 asserts '
          'naming its box',
          (tester) async {
            final log = <int>[];
            await tester.pumpWidget(
              _host(
                _collecting(
                  style: style,
                  size: null,
                  customSize: 24,
                  onChanged: log.add,
                ),
              ),
            );
            await tester.tap(_symbols.at(1));
            expect(log, [2]);

            await tester.pumpWidget(
              _host(
                _widget(
                  style: style,
                  size: null,
                  customSize: 23.9,
                  onChanged: (_) {},
                ),
              ),
            );

            expect(tester.takeException(), isAssertionNaming('23.9'));
          },
        );
      }

      testWidgets('a small dot row with onChanged asserts naming its box', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            _widget(
              style: StratumRatingStyle.dot,
              size: WidgetSize.small,
              onChanged: (_) {},
            ),
          ),
        );

        expect(tester.takeException(), isAssertionNaming('16.0'));
      });

      for (final style in [StratumRatingStyle.star, StratumRatingStyle.heart]) {
        testWidgets(
          'a medium ${style.name} row with onChanged still collects',
          (tester) async {
            final log = <int>[];
            await tester.pumpWidget(
              _host(
                _collecting(
                  style: style,
                  size: WidgetSize.medium,
                  onChanged: log.add,
                ),
              ),
            );

            await tester.tap(_symbols.at(2));

            expect(tester.takeException(), isNull);
            expect(log, [3]);
          },
        );
      }

      testWidgets(
        'a change callback at the small step asserts, naming the size',
        (tester) async {
          await tester.pumpWidget(
            _host(_widget(size: WidgetSize.small, onChanged: (_) {})),
          );

          expect(tester.takeException(), isAssertionNaming('16.0'));
        },
      );

      testWidgets('an item labels list of another length asserts, naming it', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(Builder(builder: (_) => _widget(itemLabels: const ['a', 'b']))),
        );

        expect(tester.takeException(), isAssertionNaming('itemLabels'));
      });

      test('a name missing from a short item labels list falls to the '
          'built-in name for a release build', () {
        const names = ['a', 'b'];

        expect(ratingItemLabel(names, 1), 'b');
        expect(ratingItemLabel(names, 2), isNull);
        expect(ratingItemLabel(null, 0), isNull);
      });
    });

    group('sizes each symbol and hugs the row', () {
      for (final style in StratumRatingStyle.values) {
        for (final (size, side) in [
          (WidgetSize.large, 40.0),
          (WidgetSize.medium, 24.0),
          (WidgetSize.small, 16.0),
        ]) {
          testWidgets(
            '${style.name} at ${size.name}: five boxes of $side px height, no '
            'gap',
            (tester) async {
              await tester.pumpWidget(
                _host(_widget(score: 3, style: style, size: size)),
              );

              final boxWidth = style == StratumRatingStyle.dot
                  ? side * 3 / 4
                  : side;
              final rects = _rects(tester);
              for (final rect in rects) {
                expect(rect.size, Size(boxWidth, side));
              }
              for (var i = 1; i < 5; i++) {
                expect(
                  rects[i].left,
                  rects[i - 1].right,
                  reason: 'no gap before symbol $i',
                );
              }
              expect(tester.getSize(_subject), Size(boxWidth * 5, side));
            },
          );
        }
      }

      for (final (size, step) in [
        (WidgetSize.extraTiny, 16.0),
        (WidgetSize.tiny, 16.0),
        (WidgetSize.huge, 40.0),
        (WidgetSize.extraHuge, 40.0),
      ]) {
        testWidgets('${size.name} draws the nearest Figma side of $step px', (
          tester,
        ) async {
          await tester.pumpWidget(_host(_widget(size: size)));

          expect(tester.getSize(_symbols.first), Size.square(step));
        });
      }

      testWidgets('no size given draws the side of the theme default size', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(size: null)));
        final fallback = const StratumRating().resolveDefaultSize(
          tester.element(_subject),
        );

        expect(
          tester.getSize(_symbols.first),
          Size.square(StratumRatingMetrics.sideOf(fallback)),
        );
      });

      for (final (custom, gap, text) in [
        (30.0, 8.0, StratumTextStyle.number.s14),
        (39.9, 8.0, StratumTextStyle.number.s14),
        (40.0, 16.0, StratumTextStyle.number.s24),
        (15.0, 4.0, StratumTextStyle.number.s12),
      ]) {
        testWidgets(
          'a $custom px custom size keeps its side and its step gap',
          (tester) async {
            await tester.pumpWidget(
              _host(_widget(score: 4, label: '4.1', customSize: custom)),
            );

            expect(tester.getSize(_symbols.first), Size.square(custom));
            expect(
              tester.getRect(find.text('4.1')).left - _rects(tester).last.right,
              gap,
            );
            expect(
              tester.widget<Text>(_label).style!.fontSize,
              _numberSize(tester, text),
            );
            expect(tester.getRect(_subject).left, _rects(tester).first.left);
            expect(
              tester.getRect(_subject).right,
              tester.getRect(find.text('4.1')).right,
            );
          },
        );
      }

      testWidgets('a custom size wins over the size', (tester) async {
        await tester.pumpWidget(
          _host(_widget(size: WidgetSize.large, customSize: 30)),
        );

        expect(tester.getSize(_symbols.first), const Size.square(30));
      });

      testWidgets('metrics replace the side, the gaps, and the number text of '
          'the step', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              score: 4,
              label: '4.1',
              metrics: StratumRatingMetrics.resolve(WidgetSize.medium, 28)
                  .copyWith(
                    symbolGap: 3,
                    labelGap: 11,
                    labelStyle: StratumTextStyle.number.s12,
                  ),
            ),
          ),
        );

        final rects = _rects(tester);
        expect(rects.first.size, const Size.square(28));
        expect(rects[1].left - rects[0].right, 3);
        expect(tester.getRect(find.text('4.1')).left - rects.last.right, 11);
        expect(
          tester.widget<Text>(_label).style!.fontSize,
          _numberSize(tester, StratumTextStyle.number.s12),
        );
      });

      testWidgets('a custom size wins the side over metrics, which keep their '
          'gaps and text', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              score: 4,
              label: '4.1',
              customSize: 30,
              metrics: StratumRatingMetrics.resolve(WidgetSize.medium, 24)
                  .copyWith(
                    symbolGap: 3,
                    labelGap: 11,
                    labelStyle: StratumTextStyle.number.s12,
                  ),
            ),
          ),
        );

        final rects = _rects(tester);
        expect(rects.first.size, const Size.square(30));
        expect(rects[1].left - rects[0].right, 3);
        expect(tester.getRect(find.text('4.1')).left - rects.last.right, 11);
        expect(
          tester.widget<Text>(_label).style!.fontSize,
          _numberSize(tester, StratumTextStyle.number.s12),
        );
      });

      for (final (size, width) in [
        (WidgetSize.large, 150.0),
        (WidgetSize.medium, 90.0),
        (WidgetSize.small, 60.0),
      ]) {
        testWidgets(
          'a dot row at ${size.name} is $width px wide of 3:4 boxes',
          (tester) async {
            await tester.pumpWidget(
              _host(
                _widget(score: 5, style: StratumRatingStyle.dot, size: size),
              ),
            );

            expect(tester.getSize(_subject).width, width);
            for (final rect in _rects(tester)) {
              expect(rect.width, rect.height * 3 / 4);
              expect(rect.width, width / 5);
            }
          },
        );
      }

      testWidgets('a medium dot box is 18 by 24 px', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              score: 5,
              style: StratumRatingStyle.dot,
              size: WidgetSize.medium,
            ),
          ),
        );

        expect(tester.getSize(_symbols.first), const Size(18, 24));
      });

      testWidgets('a custom size of 32 draws a dot box of 24 by 32 with the '
          'medium gap and text', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              score: 3,
              label: '3.0',
              style: StratumRatingStyle.dot,
              customSize: 32,
            ),
          ),
        );

        expect(tester.getSize(_symbols.first), const Size(24, 32));
        expect(
          tester.getRect(find.text('3.0')).left - _rects(tester).last.right,
          8,
        );
        expect(
          tester.widget<Text>(_label).style!.fontSize,
          _numberSize(tester, StratumTextStyle.number.s14),
        );
      });

      for (final (style, box) in [
        (StratumRatingStyle.dot, const Size(22.5, 30)),
        (StratumRatingStyle.star, const Size.square(30)),
      ]) {
        testWidgets(
          'a custom ${style.name} of 30 shares the medium gap and text',
          (tester) async {
            await tester.pumpWidget(
              _host(
                _widget(score: 3, label: '3.0', style: style, customSize: 30),
              ),
            );

            expect(tester.getSize(_symbols.first), box);
            expect(
              tester.getRect(find.text('3.0')).left - _rects(tester).last.right,
              8,
            );
            expect(
              tester.widget<Text>(_label).style!.fontSize,
              _numberSize(tester, StratumTextStyle.number.s14),
            );
          },
        );
      }

      testWidgets('a dot row with metrics of side 40 draws 30 by 40 boxes', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            _widget(
              style: StratumRatingStyle.dot,
              metrics: StratumRatingMetrics.resolve(
                WidgetSize.medium,
                24,
              ).copyWith(side: 40),
            ),
          ),
        );

        expect(tester.getSize(_symbols.first), const Size(30, 40));
      });

      testWidgets('a large dot paints a 20 px circle centered in its 30 by 40 '
          'box', (tester) async {
        await tester.pumpWidget(
          _host(_widget(score: 5, style: StratumRatingStyle.dot)),
        );

        expect(
          tester.renderObject(_symbols.first),
          paints..circle(x: 15, y: 20, radius: 10),
        );
      });

      testWidgets('a large dot row hugs its boxes and its label', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_widget(score: 3, label: '3.0', style: StratumRatingStyle.dot)),
        );

        expect(
          tester.getSize(_subject).width,
          150 + 16 + tester.getSize(find.text('3.0')).width,
        );
      });
    });

    testWidgets('a dark themeMode draws the dark look under a light app', (
      tester,
    ) async {
      final light = defaultThemeSet.light;
      final dark = defaultThemeSet.dark!;
      expect(
        dark.color.background.control.progress,
        isNot(isSameColorAs(light.color.background.control.progress)),
      );
      expect(
        dark.color.text.defaults.primary,
        isNot(isSameColorAs(light.color.text.defaults.primary)),
      );

      await tester.pumpWidget(
        _defaultThemeHost(
          _widget(score: 2, label: '4.1', themeMode: ThemeMode.dark),
        ),
      );

      expect(
        _fills(tester).last,
        isSameColorAs(dark.color.background.control.progress),
      );
      expect(
        tester.widget<Text>(_label).style!.color,
        isSameColorAs(dark.color.text.defaults.primary),
      );
    });

    group('accessibility gate', () {
      testWidgets('screen reader: the node reads one phrase and no role', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_widget(score: 4, label: '4.1')));

        expect(
          _phrase(tester, 'Rated 4.1 out of 5'),
          matchesSemantics(label: 'Rated 4.1 out of 5'),
        );
        handle.dispose();
      });

      testWidgets('text scale: 2x text grows the label, symbols keep size', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 4, label: '4.1')));
        final labelWidth = tester.getSize(find.text('4.1')).width;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(_widget(score: 4, label: '4.1')),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.text('4.1')).width, greaterThan(labelWidth));
        for (final rect in _rects(tester)) {
          expect(rect.size, const Size.square(40));
        }
      });

      testWidgets(
        'text scale: a long label at 2x text wraps inside a 300 px host and '
        'the symbols keep their size',
        (tester) async {
          const label = '4.1 (2,310 reviews)';
          Widget scaled(Widget child) => MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(child),
          );
          await tester.pumpWidget(scaled(_widget(score: 4, label: '4.1')));
          final oneLine = tester.getSize(find.text('4.1')).height;

          await tester.pumpWidget(
            scaled(
              SizedBox(width: 300, child: _widget(score: 4, label: label)),
            ),
          );

          expect(tester.takeException(), isNull);
          for (final rect in _rects(tester)) {
            expect(rect.size, const Size.square(40));
          }
          final text = tester.widget<Text>(find.text(label));
          expect(text.overflow, isNot(TextOverflow.ellipsis));
          expect(text.maxLines, isNull);
          expect(tester.getSize(find.text(label)).height, greaterThan(oneLine));
          expect(tester.getRect(_subject).width, lessThanOrEqualTo(300));
        },
      );

      for (final (name, wrap) in <(String, Widget Function(Widget))>[
        ('IntrinsicWidth', (child) => IntrinsicWidth(child: child)),
        (
          'a Table column of intrinsic width',
          (child) => Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            children: [
              TableRow(children: [child]),
            ],
          ),
        ),
      ]) {
        testWidgets(
          'text scale: a labeled row inside $name measures its symbols, gap, '
          'and label',
          (tester) async {
            const label = '4.1 (2,310 reviews)';
            await tester.pumpWidget(
              _host(wrap(_widget(score: 4, label: label))),
            );

            expect(tester.takeException(), isNull);
            final lengths = StratumRatingMetrics.resolve(WidgetSize.large, 40);
            expect(
              tester.getSize(_subject).width,
              closeTo(
                5 * 40 +
                    4 * lengths.symbolGap +
                    lengths.labelGap +
                    tester.getSize(find.text(label)).width,
                0.01,
              ),
            );
            expect(tester.getSize(find.text(label)).height, lessThan(40));
          },
        );
      }

      testWidgets(
        'text scale: a long label with no width bound stays on one line',
        (tester) async {
          const label = '4.1 (2,310 reviews)';
          await tester.pumpWidget(_host(_widget(score: 4, label: '4.1')));
          final oneLine = tester.getSize(find.text('4.1')).height;

          await tester.pumpWidget(
            _host(
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _widget(score: 4, label: label),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.text(label)).height, oneLine);
          expect(
            tester.getRect(_subject).right,
            closeTo(tester.getRect(find.text(label)).right, 0.01),
          );
        },
      );

      for (final (style, side, box) in [
        (StratumRatingStyle.star, 30.0, const Size.square(30)),
        (StratumRatingStyle.dot, 32.0, const Size(24, 32)),
      ]) {
        testWidgets(
          'text scale: 2x text at a custom ${style.name} size keeps the box '
          'and shows no overflow',
          (tester) async {
            await tester.pumpWidget(
              MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                child: _host(
                  _widget(
                    score: 4,
                    label: '4.1',
                    style: style,
                    size: null,
                    customSize: side,
                  ),
                ),
              ),
            );

            expect(tester.takeException(), isNull);
            for (final rect in _rects(tester)) {
              expect(rect.size, box);
            }
          },
        );
      }

      testWidgets(
        'custom style: one set field shows and the others keep the theme '
        'default',
        (tester) async {
          const red = Color(0xFFFF0000);
          const green = Color(0xFF00FF00);
          const blue = Color(0xFF0000FF);
          await tester.pumpWidget(
            _host(
              _widget(
                score: 2,
                label: '2.0',
                customStyle: const StratumRatingCustomStyle(selectedFill: red),
              ),
            ),
          );
          var fills = _fills(tester);
          expect(fills[0], isSameColorAs(red));
          expect(fills[1], isSameColorAs(red));
          expect(fills[2], isSameColorAs(_unselectedFill(fakeTheme)));
          expect(
            _strokes(tester).first,
            isSameColorAs(fakeTheme.color.border.control.solid),
          );

          await tester.pumpWidget(
            _host(
              _widget(
                score: 2,
                label: '2.0',
                customStyle: const StratumRatingCustomStyle(
                  unselectedFill: green,
                  selectedStroke: blue,
                  labelColor: red,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          fills = _fills(tester);
          expect(
            fills[0],
            isSameColorAs(_selectedFill(fakeTheme, StratumRatingStyle.star)),
          );
          expect(fills[2], isSameColorAs(green));
          expect(_strokes(tester)[0], isSameColorAs(blue));
          expect(
            _strokes(tester)[2],
            isSameColorAs(fakeTheme.color.border.control.shaded),
          );
          expect(tester.widget<Text>(_label).style!.color, red);
        },
      );

      testWidgets(
        'custom style: a set stroke of the unselected symbols shows',
        (tester) async {
          const blue = Color(0xFF0000FF);
          await tester.pumpWidget(
            _host(
              _widget(
                score: 1,
                customStyle: const StratumRatingCustomStyle(
                  unselectedStroke: blue,
                ),
              ),
            ),
          );

          final strokes = _strokes(tester);
          expect(
            strokes[0],
            isSameColorAs(fakeTheme.color.border.control.solid),
          );
          expect(strokes[1], isSameColorAs(blue));
        },
      );

      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_widget(score: 4, label: '4.1')));

          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets(
        'contrast in every theme: text contrast passes in every bundled theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          final themes = [
            defaultThemeSet.light,
            defaultThemeSet.dark,
            defaultThemeSet.highContrastLight,
            defaultThemeSet.highContrastDark,
          ].nonNulls;
          for (final theme in themes) {
            await tester.pumpWidget(
              _host(_widget(score: 4, label: '4.1'), theme: theme),
            );
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        },
      );

      testWidgets('color-only meaning: the number shows under high contrast', (
        tester,
      ) async {
        await tester.pumpWidget(
          _highContrastHost(_widget(score: 4, label: '4.1')),
        );

        expect(find.text('4.1'), findsOneWidget);
      });

      testWidgets('theme look: the unselected fill follows the theme', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(), theme: defaultThemeSet.light));
        final light = _fills(tester).first;
        await tester.pumpWidget(_host(_widget(), theme: defaultThemeSet.dark));
        await tester.pumpAndSettle();
        final dark = _fills(tester).first;

        expect(
          light,
          isSameColorAs(
            defaultThemeSet.light.color.background.control.progress,
          ),
        );
        expect(
          dark,
          isSameColorAs(
            defaultThemeSet.dark!.color.background.control.progress,
          ),
        );
        expect(light, isNot(isSameColorAs(dark)));
      });

      testWidgets(
        'mouse cursor: a mouse over the row shows none of its own, not the '
        'hand',
        (tester) async {
          await tester.pumpWidget(
            _host(withCursorSentinel(_widget(score: 3, label: '3.0'))),
          );

          expect(
            await cursorAt(tester, tester.getCenter(_symbols.at(0))),
            sentinelCursor,
          );
          expect(
            await cursorAt(tester, tester.getCenter(find.text('3.0'))),
            sentinelCursor,
          );
        },
      );
    });
  });

  group('StratumRating collects a score', () {
    group('sets the score by a tap', () {
      for (var position = 1; position <= 5; position++) {
        testWidgets('a tap on symbol $position calls onChanged with it', (
          tester,
        ) async {
          final log = <int>[];
          await tester.pumpWidget(_host(_collecting(onChanged: log.add)));

          await tester.tap(_symbols.at(position - 1));

          expect(log, [position]);
        });
      }

      testWidgets('a tap on the selected symbol calls nothing', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 3, onChanged: log.add)),
        );

        await tester.tap(_symbols.at(2));
        await tester.pumpAndSettle();

        expect(log, isEmpty);
        expect(
          _fills(tester).take(3),
          everyElement(
            isSameColorAs(_selectedFill(fakeTheme, StratumRatingStyle.star)),
          ),
        );
      });

      testWidgets('a tap on the fourth symbol at score 2 fills four symbols', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(_host(_controlled(log, score: 2)));

        await tester.tap(_symbols.at(3));
        await tester.pumpAndSettle();

        expect(log, [4]);
        final fills = _fills(tester);
        for (var i = 0; i < 5; i++) {
          expect(
            fills[i],
            isSameColorAs(
              i < 4
                  ? _selectedFill(fakeTheme, StratumRatingStyle.star)
                  : _unselectedFill(fakeTheme),
            ),
            reason: 'symbol $i',
          );
        }
      });
    });

    group('picks a score by a drag', () {
      Widget dots(
        List<int> calls, {
        int score = 0,
        bool disabled = false,
        String? label,
        StratumRatingMetrics? metrics,
      }) => _widget(
        score: score,
        label: label,
        semanticLabel: 'Rate this place',
        style: StratumRatingStyle.dot,
        size: WidgetSize.medium,
        disabled: disabled,
        onChanged: calls.add,
        metrics: metrics,
      );

      Offset center(WidgetTester tester, int index) =>
          tester.getCenter(_symbols.at(index));

      /// A touch or mouse drag from [from] to [to] in two moves, still held.
      Future<TestGesture> dragTo(
        WidgetTester tester,
        Offset from,
        Offset to, {
        PointerDeviceKind kind = PointerDeviceKind.touch,
      }) async {
        final gesture = await tester.startGesture(from, kind: kind);
        await gesture.moveTo(Offset.lerp(from, to, 0.5)!);
        await gesture.moveTo(to);
        await tester.pump();
        return gesture;
      }

      /// The symbols filled selected, the pressed one under its press overlay.
      int selectedCount(WidgetTester tester) {
        final selected = _selectedFill(fakeTheme, StratumRatingStyle.dot);
        final looks = [selected, _pressed(selected)].map((c) => c.toARGB32());
        return _fills(tester).where((f) => looks.contains(f.toARGB32())).length;
      }

      testWidgets(
        'a drag from the first box to the fourth calls onChanged once with 4 '
        'on lift',
        (tester) async {
          final calls = <int>[];
          await tester.pumpWidget(_host(dots(calls)));

          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 3),
          );
          expect(calls, isEmpty);
          await gesture.up();

          expect(calls, [4]);
        },
      );

      testWidgets('a drag fills up to the box under the pointer as it moves', (
        tester,
      ) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls)));

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 2),
        );
        await tester.pumpAndSettle();

        expect(selectedCount(tester), 3);
        expect(calls, isEmpty);
        await gesture.up();
      });

      testWidgets(
        'a drag past the last box picks 5 and past the first picks 1',
        (tester) async {
          final calls = <int>[];
          await tester.pumpWidget(_host(dots(calls, score: 2)));

          final toEnd = await dragTo(
            tester,
            center(tester, 1),
            center(tester, 4) + const Offset(60, 0),
          );
          await toEnd.up();
          expect(calls, [5]);

          calls.clear();
          await tester.pumpWidget(_host(dots(calls, score: 2)));
          final toStart = await dragTo(
            tester,
            center(tester, 3),
            center(tester, 0) - const Offset(60, 0),
          );
          await toStart.up();
          expect(calls, [1]);
        },
      );

      testWidgets('a lift on the selected score calls nothing', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls, score: 3)));

        final gesture = await dragTo(
          tester,
          center(tester, 1),
          center(tester, 2),
        );
        await gesture.up();

        expect(calls, isEmpty);
      });

      testWidgets('a cancelled drag restores the score and calls nothing', (
        tester,
      ) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls, score: 2)));

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 4),
        );
        await tester.pumpAndSettle();
        expect(selectedCount(tester), 5);
        await gesture.cancel();
        await tester.pumpAndSettle();

        expect(calls, isEmpty);
        expect(selectedCount(tester), 2);
        expect(_rowFocused(), isFalse);
      });

      testWidgets(
        'the press look follows the box under the pointer in a drag',
        (tester) async {
          final calls = <int>[];
          await tester.pumpWidget(_host(dots(calls)));

          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 3),
          );
          await tester.pumpAndSettle();

          final selected = _selectedFill(fakeTheme, StratumRatingStyle.dot);
          final fills = _fills(tester);
          for (var i = 0; i < 4; i++) {
            expect(
              fills[i],
              isSameColorAs(i == 3 ? _pressed(selected) : selected),
              reason: 'symbol $i',
            );
          }
          await gesture.up();
        },
      );

      testWidgets('a right-to-left row picks from the right', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(
          _host(dots(calls), textDirection: TextDirection.rtl),
        );
        expect(center(tester, 0).dx, greaterThan(center(tester, 3).dx));

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 3),
        );
        await gesture.up();

        expect(calls, [4]);
      });

      testWidgets(
        'a drag on a row inside a horizontal scroll view picks and does not '
        'scroll',
        (tester) async {
          final calls = <int>[];
          final controller = ScrollController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _host(
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: controller,
                child: SizedBox(
                  width: 1600,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: dots(calls),
                  ),
                ),
              ),
            ),
          );

          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 3),
          );
          await gesture.up();

          expect(calls, [4]);
          expect(controller.offset, 0);
        },
      );

      testWidgets(
        'a vertical drag on a row inside a vertical list scrolls and picks '
        'nothing',
        (tester) async {
          final calls = <int>[];
          final controller = ScrollController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _host(
              ListView(
                controller: controller,
                children: [
                  Align(alignment: Alignment.topLeft, child: dots(calls)),
                  const SizedBox(height: 3000),
                ],
              ),
            ),
          );

          final start = center(tester, 2);
          final gesture = await dragTo(
            tester,
            start,
            start - const Offset(0, 120),
          );
          await gesture.up();

          expect(calls, isEmpty);
          expect(controller.offset, greaterThan(0));
        },
      );

      testWidgets('a mouse drag picks like a touch drag', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls)));

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 3),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.up();

        expect(calls, [4]);
      });

      testWidgets('a drag that starts on the label picks nothing', (
        tester,
      ) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls, label: '3.0')));

        final gesture = await dragTo(
          tester,
          tester.getCenter(find.text('3.0')),
          center(tester, 0),
        );
        await gesture.up();

        expect(calls, isEmpty);
        expect(selectedCount(tester), 0);
      });

      testWidgets('a drag maps by box and gap', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(
          _host(
            dots(
              calls,
              metrics: StratumRatingMetrics.resolve(
                WidgetSize.medium,
                24,
              ).copyWith(symbolGap: 8),
            ),
          ),
        );

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 3),
        );
        await gesture.up();

        expect(calls, [4]);
      });

      testWidgets(
        "a second pointer's lift or cancel leaves the live drag and its pick",
        (tester) async {
          final lifts = <(String, Future<void> Function(TestGesture))>[
            ('lift', (g) => g.up()),
            ('cancel', (g) => g.cancel()),
          ];
          for (final (name, end) in lifts) {
            final calls = <int>[];
            await tester.pumpWidget(_host(dots(calls)));
            final first = await dragTo(
              tester,
              center(tester, 0),
              center(tester, 3),
            );
            final second = await tester.startGesture(
              center(tester, 1),
              pointer: name == 'lift' ? 901 : 902,
            );
            await end(second);
            await tester.pump();

            final selected = _selectedFill(fakeTheme, StratumRatingStyle.dot);
            expect(
              _fills(tester)[3],
              isSameColorAs(_pressed(selected)),
              reason: 'press look after a second pointer $name',
            );
            await first.up();
            await tester.pumpAndSettle();

            expect(calls, [4], reason: 'second pointer $name');
          }
        },
      );

      testWidgets('a mouse drag lifted over a box shows that box hovered', (
        tester,
      ) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls)));
        final idle = _fills(tester);

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 3),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.up();
        await tester.pumpAndSettle();

        final fills = _fills(tester);
        expect(fills[3], isSameColorAs(_hovered(idle[3])));
        for (final i in [0, 1, 2, 4]) {
          expect(fills[i], isSameColorAs(idle[i]), reason: 'symbol $i');
        }
      });

      testWidgets('a secondary-button press shows no press look and picks '
          'nothing', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls)));
        final idle = _fills(tester);

        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
        await mouse.down(center(tester, 2));
        await tester.pumpAndSettle();
        final fills = _fills(tester);
        expect(fills[2], isSameColorAs(_hovered(idle[2])));
        for (final i in [0, 1, 3, 4]) {
          expect(fills[i], isSameColorAs(idle[i]), reason: 'symbol $i');
        }

        await mouse.up();
        await tester.pumpAndSettle();
        expect(calls, isEmpty);
      });

      group('a point inside a gap', () {
        Future<void> expectSplitAtGapMiddle(
          WidgetTester tester, {
          required TextDirection direction,
        }) async {
          final calls = <int>[];
          await tester.pumpWidget(
            _host(
              dots(
                calls,
                metrics: StratumRatingMetrics.resolve(
                  WidgetSize.medium,
                  24,
                ).copyWith(symbolGap: 8),
              ),
              textDirection: direction,
            ),
          );
          final rects = [
            tester.getRect(_symbols.at(0)),
            tester.getRect(_symbols.at(1)),
          ];
          final (left, right) = rects[0].left < rects[1].left
              ? (rects[0], rects[1])
              : (rects[1], rects[0]);
          final middle = Offset((left.right + right.left) / 2, left.center.dy);
          final scoreOfLeft = direction == TextDirection.ltr ? 1 : 2;

          await tester.tapAt(middle - const Offset(1, 0));
          await tester.pumpAndSettle();
          await tester.tapAt(middle + const Offset(1, 0));
          await tester.pumpAndSettle();

          expect(calls, [scoreOfLeft, 3 - scoreOfLeft]);
        }

        testWidgets('maps to the nearest box in a left-to-right row', (
          tester,
        ) async {
          await expectSplitAtGapMiddle(tester, direction: TextDirection.ltr);
        });

        testWidgets('maps to the nearest box in a right-to-left row', (
          tester,
        ) async {
          await expectSplitAtGapMiddle(tester, direction: TextDirection.rtl);
        });
      });

      testWidgets("a drag lifted just inside a box picks that box's whole "
          'score', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(
          _host(
            _widget(
              score: 0,
              semanticLabel: 'Rate this place',
              style: StratumRatingStyle.dot,
              size: WidgetSize.large,
              onChanged: calls.add,
            ),
          ),
        );
        final edge = tester.getRect(_symbols.at(2)).left;
        final y = tester.getCenter(_symbols.at(2)).dy;

        for (final (lift, picked) in [(edge + 1, 3), (edge - 1, 2)]) {
          calls.clear();
          final gesture = await tester.startGesture(center(tester, 0));
          await gesture.moveTo(Offset(lift, y));
          await gesture.up();
          await tester.pumpAndSettle();

          expect(calls, [picked], reason: 'lift at $lift');
        }
      });

      testWidgets('a drag gives pointer focus with no ring', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls)));
        expect(_rowFocused(), isFalse);

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 3),
        );
        await gesture.up();
        await tester.pumpAndSettle();

        expect(_rowFocused(), isTrue);
        expect(_rings(tester), 0);
      });

      testWidgets('a row with no callback and a disabled row take no drag', (
        tester,
      ) async {
        final calls = <int>[];
        for (final row in [
          _widget(
            score: 2,
            style: StratumRatingStyle.dot,
            size: WidgetSize.medium,
          ),
          dots(calls, score: 2, disabled: true),
        ]) {
          await tester.pumpWidget(_host(row));
          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 4),
          );
          await tester.pumpAndSettle();
          expect(selectedCount(tester), 2);
          await gesture.up();
          await tester.pumpAndSettle();
          expect(selectedCount(tester), 2);
        }

        expect(calls, isEmpty);
      });

      testWidgets('a dragged row stays one slider with no scroll action', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final calls = <int>[];
        await tester.pumpWidget(_host(dots(calls)));

        final gesture = await dragTo(
          tester,
          center(tester, 0),
          center(tester, 3),
        );
        final slider = _slider(tester);

        expect(_sliders(tester), hasLength(1));
        expect(slider.hasAction(SemanticsAction.scrollLeft), isFalse);
        expect(slider.hasAction(SemanticsAction.scrollRight), isFalse);
        await gesture.up();
        handle.dispose();
      });

      group('crossfade', () {
        final slow = motionTheme(fast: const Duration(milliseconds: 400));

        Color fourthFill(WidgetTester tester) => _fills(tester)[3];

        testWidgets('a drag move jumps the fill with no crossfade', (
          tester,
        ) async {
          await tester.pumpWidget(_host(dots([]), theme: slow));

          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 3),
          );

          final selected = _selectedFill(slow, StratumRatingStyle.dot);
          expect(
            fourthFill(tester),
            anyOf(
              isSameColorAs(selected),
              isSameColorAs(_pressed(selected, slow)),
            ),
          );
          await gesture.up();
        });

        testWidgets('the fill restored after a cancelled drag crossfades', (
          tester,
        ) async {
          await tester.pumpWidget(_host(dots([], score: 1), theme: slow));
          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 3),
          );
          final dragged = fourthFill(tester);

          await gesture.cancel();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));

          final along = slow.animation.fast.curve!.transform(0.5);
          expect(
            fourthFill(tester),
            isSameColorAs(
              PremultipliedColorTween(
                begin: dragged,
                end: _unselectedFill(slow),
              ).transform(along)!,
              threshold: 0.01,
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(fourthFill(tester), isSameColorAs(_unselectedFill(slow)));
        });

        testWidgets('under reduced motion the restored fill jumps', (
          tester,
        ) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: _host(dots([], score: 1), theme: slow),
            ),
          );
          final gesture = await dragTo(
            tester,
            center(tester, 0),
            center(tester, 3),
          );

          await gesture.cancel();
          await tester.pump();

          expect(fourthFill(tester), isSameColorAs(_unselectedFill(slow)));
        });
      });
    });

    group('keeps the tap area to the symbol', () {
      testWidgets('a tap just outside the row does nothing', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 2, label: '2.0', onChanged: log.add)),
        );
        final first = tester.getRect(_symbols.first);
        final last = tester.getRect(_symbols.last);

        await tester.tapAt(first.topCenter - const Offset(0, 2));
        await tester.tapAt(last.bottomCenter + const Offset(0, 2));
        await tester.tapAt(first.centerLeft - const Offset(2, 0));
        await tester.tapAt(tester.getCenter(find.text('2.0')));

        expect(log, isEmpty);
      });

      testWidgets('a large dot takes a tap anywhere in its 30 by 40 box', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(
            _collecting(
              style: StratumRatingStyle.dot,
              size: WidgetSize.large,
              onChanged: log.add,
            ),
          ),
        );
        final box = tester.getRect(_symbols.at(2));
        expect(box.size, const Size(30, 40));

        for (final corner in [
          box.topLeft + const Offset(1, 1),
          box.topRight + const Offset(-1, 1),
          box.bottomLeft + const Offset(1, -1),
          box.bottomRight + const Offset(-1, -1),
        ]) {
          await tester.tapAt(corner);
        }

        expect(log, [3, 3, 3, 3]);
      });

      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        testWidgets('on ${platform.name} the tap box stays the drawn symbol', (
          tester,
        ) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final log = <int>[];
          await tester.pumpWidget(
            _host(_collecting(size: WidgetSize.medium, onChanged: log.add)),
          );

          expect(tester.getSize(_items.first), const Size.square(24));
          expect(
            tester.getRect(_symbols.last).right -
                tester.getRect(_symbols.first).left,
            120,
          );
          await tester.tapAt(tester.getRect(_symbols.at(1)).center);
          expect(log, [2]);
        });
      }
    });

    group('collects from 24 px', () {
      testWidgets('a custom size of exactly 24 takes a tap', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(size: null, customSize: 24, onChanged: log.add)),
        );

        await tester.tap(_symbols.at(4));

        expect(log, [5]);
      });
    });

    group('moves and selects by keys', () {
      testWidgets('a large dot row with onChanged takes a Tab stop', (
        tester,
      ) async {
        final before = _node('before');
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(style: StratumRatingStyle.dot, onChanged: (_) {}),
            before: before,
          ),
        );

        await _tabIn(tester, before);

        expect(_rowFocused(), isTrue);
      });

      testWidgets('a rating row is one Tab stop', (tester) async {
        final before = _node('before');
        final after = _node('after');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(score: 3, onChanged: log.add),
            before: before,
            after: after,
          ),
        );

        await _tabIn(tester, before);
        expect(_rowFocused(), isTrue);
        await _key(tester, LogicalKeyboardKey.tab);

        expect(after.hasPrimaryFocus, isTrue);
        expect(log, isEmpty);
      });

      testWidgets('Tab into a row calls no onChanged', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(score: 3, onChanged: log.add),
            before: before,
          ),
        );

        await _tabIn(tester, before);

        expect(log, isEmpty);
      });

      testWidgets('the right and up arrows raise the score by one', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();

        expect(log, [4]);
        final fills = _fills(tester);
        for (var i = 0; i < 5; i++) {
          expect(
            fills[i],
            isSameColorAs(
              i < 4
                  ? _selectedFill(fakeTheme, StratumRatingStyle.star)
                  : _unselectedFill(fakeTheme),
            ),
            reason: 'symbol $i',
          );
        }

        final fresh = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(fresh, score: 3), before: before),
        );
        await _tabIn(tester, before);
        await _key(tester, LogicalKeyboardKey.arrowUp);

        expect(fresh, [4]);
      });

      testWidgets('the left and down arrows lower the score by one', (
        tester,
      ) async {
        for (final key in [
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.arrowDown,
        ]) {
          final before = _node('before');
          final log = <int>[];
          await tester.pumpWidget(
            _keyboardHost(_controlled(log, score: 3), before: before),
          );
          await _tabIn(tester, before);

          await _key(tester, key);

          expect(log, [2], reason: key.keyLabel);
        }
      });

      testWidgets('right to left swaps the left and right arrows', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _controlled(log, score: 3),
            before: before,
            textDirection: TextDirection.rtl,
          ),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.arrowLeft);
        expect(log, [4]);

        await _key(tester, LogicalKeyboardKey.arrowRight);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(log, [4, 3, 2]);
      });

      for (final (score, key, textDirection, expected) in [
        (5, LogicalKeyboardKey.arrowRight, TextDirection.ltr, <int>[]),
        (1, LogicalKeyboardKey.arrowLeft, TextDirection.ltr, <int>[]),
        (0, LogicalKeyboardKey.arrowLeft, TextDirection.ltr, <int>[]),
        (0, LogicalKeyboardKey.arrowRight, TextDirection.ltr, [1]),
        (5, LogicalKeyboardKey.arrowLeft, TextDirection.rtl, <int>[]),
        (1, LogicalKeyboardKey.arrowRight, TextDirection.rtl, <int>[]),
      ]) {
        testWidgets('an arrow past either end calls nothing: score $score, '
            '${key.keyLabel}, ${textDirection.name}', (tester) async {
          final before = _node('before');
          final log = <int>[];
          await tester.pumpWidget(
            _keyboardHost(
              _collecting(score: score, onChanged: log.add),
              before: before,
              textDirection: textDirection,
            ),
          );
          await _tabIn(tester, before);

          await _key(tester, key);

          expect(log, expected);
          expect(_rowFocused(), isTrue);
        });
      }

      testWidgets('space selects nothing on a rating', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(score: 2, onChanged: log.add),
            before: before,
          ),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.space);

        expect(log, isEmpty);
      });

      for (final (direction, key, expectedLog) in [
        (TextDirection.ltr, LogicalKeyboardKey.arrowRight, [1, 2]),
        (TextDirection.rtl, LogicalKeyboardKey.arrowLeft, [1, 2]),
      ]) {
        testWidgets(
          'a tap moves focus to the row, so the next arrow moves from the '
          'tapped score (${direction.name})',
          (tester) async {
            final before = _node('before');
            final log = <int>[];
            await tester.pumpWidget(
              _keyboardHost(
                _controlled(log, score: 3),
                before: before,
                textDirection: direction,
              ),
            );
            await _tabIn(tester, before);

            await tester.tap(_symbols.at(0));
            await tester.pumpAndSettle();
            expect(log, [1]);

            await _key(tester, key);
            await tester.pumpAndSettle();

            expect(log, expectedLog);
          },
        );
      }

      testWidgets('a tap gives pointer focus with no ring', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log), before: before),
        );
        before.requestFocus();
        await tester.pump();

        await tester.tap(_symbols.at(3));
        await tester.pumpAndSettle();

        expect(log, [4]);
        expect(_rowFocused(), isTrue);
        expect(_rings(tester), 0);
      });

      testWidgets('a tap while the row holds focus shows no ring and selects '
          'once', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);
        await tester.pumpAndSettle();
        expect(_rings(tester), 1);

        await tester.tap(_symbols.at(4));
        await tester.pumpAndSettle();

        expect(log, [5]);
        expect(_rings(tester), 0);
      });

      testWidgets('a callback that moves focus on wins over a tap, as after '
          'an arrow key', (tester) async {
        final before = _node('before');
        final next = _node('next');
        var score = 3;
        await tester.pumpWidget(
          _keyboardHost(
            StatefulBuilder(
              builder: (context, setState) => _collecting(
                score: score,
                onChanged: (value) {
                  setState(() => score = value);
                  next.requestFocus();
                },
              ),
            ),
            before: before,
            after: next,
          ),
        );
        await _tabIn(tester, before);
        expect(_rowFocused(), isTrue);

        await tester.tap(_symbols.at(0));
        await tester.pumpAndSettle();

        expect(score, 1);
        expect(next.hasPrimaryFocus, isTrue);
      });

      testWidgets('a tap after the row layout stopped collecting with focus '
          'inside leaves the focus alone', (tester) async {
        final before = _node('before');
        final collects = ValueNotifier(true);
        addTearDown(collects.dispose);
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            ValueListenableBuilder<bool>(
              valueListenable: collects,
              builder: (context, on, child) => RatingRow(
                score: 3,
                symbolSize: const Size.square(40),
                symbolGap: 0,
                labelGap: 0,
                collects: on,
                semanticLabel: 'Rate this place',
                itemName: (index) => 'Symbol ${index + 1}',
                onChanged: log.add,
                symbolBuilder: (index, selected, state, _) =>
                    const SizedBox.square(dimension: 40),
              ),
            ),
            before: before,
          ),
        );
        await _tabIn(tester, before);
        expect(before.hasFocus, isFalse);

        collects.value = false;
        await tester.pumpAndSettle();
        collects.value = true;
        await tester.pumpAndSettle();
        before.requestFocus();
        await tester.pump();
        await tester.tap(find.byType(StratumInkWell).at(4));
        await tester.pumpAndSettle();

        expect(log, [5]);
        expect(before.hasPrimaryFocus, isTrue);
      });

      testWidgets(
        'the keyboard focus border sits on the selected box, else the first',
        (tester) async {
          Future<_Ring> focusedRing(int score, int index) async {
            final before = _node('before');
            await tester.pumpWidget(
              _keyboardHost(_collecting(score: score), before: before),
            );
            await _tabIn(tester, before);
            await tester.pumpAndSettle();
            expect(_rings(tester), 1);
            expect(_ringColors(tester)[index].a, greaterThan(0));
            return _ring(tester, index);
          }

          final selected = await focusedRing(3, 2);
          final first = await focusedRing(0, 0);

          expect(selected.box.size, tester.getSize(_symbols.at(2)));
          expect(first.box.size, tester.getSize(_symbols.at(0)));
          expect(selected.gap, isNot(EdgeInsets.zero));
          expect(first.gap, selected.gap);
          expect(first.stroke, selected.stroke);
        },
      );

      testWidgets(
        'the ring shows on the selected box after a key and not after a '
        'pointer press',
        (tester) async {
          final before = _node('before');
          await tester.pumpWidget(
            _keyboardHost(_controlled(<int>[], score: 3), before: before),
          );
          await tester.pumpAndSettle();
          expect(_rings(tester), 0);

          await _tabIn(tester, before);
          await tester.pumpAndSettle();
          expect(_rings(tester), 1);
          expect(_ringColors(tester)[2].a, greaterThan(0));

          await _key(tester, LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
          expect(_rings(tester), 1);
          expect(_ringColors(tester)[3].a, greaterThan(0));

          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: tester.getCenter(_symbols.at(0)));
          await mouse.down(tester.getCenter(_symbols.at(0)));
          await mouse.up();
          await tester.pumpAndSettle();
          expect(_rings(tester), 0);
          await mouse.removePointer();
        },
      );

      testWidgets('a tap anywhere in a box picks it', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(_host(_collecting(onChanged: log.add)));

        for (var index = 0; index < 5; index++) {
          final box = tester.getRect(_symbols.at(index));
          await tester.tapAt(box.centerLeft + const Offset(1, 0));
          await tester.tapAt(box.centerRight - const Offset(1, 0));
        }

        expect(log, [1, 1, 2, 2, 3, 3, 4, 4, 5, 5]);
      });

      testWidgets('a tap anywhere in a box picks it under right to left', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(
            _collecting(onChanged: log.add),
            textDirection: TextDirection.rtl,
          ),
        );

        final first = tester.getRect(_symbols.at(0));
        final last = tester.getRect(_symbols.at(4));
        expect(first.left, greaterThan(last.left));
        await tester.tapAt(first.centerRight - const Offset(1, 0));
        await tester.tapAt(last.centerLeft + const Offset(1, 0));

        expect(log, [1, 5]);
      });
    });

    group('names each item for a screen reader', () {
      testWidgets('a collecting rating is one slider named by its semantic '
          'label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 3)));

        final slider = _slider(tester);
        expect(slider.label, 'Rate this place');
        expect(slider.value, '3 stars');
        expect(slider.hasAction(SemanticsAction.increase), isTrue);
        expect(slider.hasAction(SemanticsAction.decrease), isTrue);
        expect(_radios(tester), isEmpty);
        expect(
          _nodesWhere(tester, (data) => data.role == SemanticsRole.radioGroup),
          isEmpty,
        );
        handle.dispose();
      });

      testWidgets('the slider value is empty at score 0', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting()));

        final slider = _slider(tester);
        expect(slider.value, isEmpty);
        expect(slider.hasAction(SemanticsAction.increase), isTrue);
        expect(slider.hasAction(SemanticsAction.decrease), isFalse);
        handle.dispose();
      });

      testWidgets('a custom item label is the slider value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            _collecting(score: 3, itemLabels: const ['a', 'b', 'c', 'd', 'e']),
          ),
        );

        final slider = _slider(tester);
        expect(slider.value, 'c');
        expect(slider.increasedValue, 'd');
        expect(slider.decreasedValue, 'b');
        handle.dispose();
      });

      testWidgets('the number beside the symbols is not a node of its own', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 4, label: '4.0')));

        expect(find.bySemanticsLabel('4.0'), findsNothing);
        expect(_slider(tester).label, 'Rate this place');
        handle.dispose();
      });

      testWidgets('increase and decrease change the score by one', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 3, onChanged: log.add)),
        );
        final slider = find.semantics.byLabel('Rate this place');

        tester.semantics.performAction(slider, SemanticsAction.increase);
        tester.semantics.performAction(slider, SemanticsAction.decrease);

        expect(log, [4, 2]);
        handle.dispose();
      });

      testWidgets('increase at 5 and decrease at 1 are not offered', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 5)));
        final top = _slider(tester);
        await tester.pumpWidget(_host(_collecting(score: 1)));
        final bottom = _slider(tester);

        expect(top.hasAction(SemanticsAction.increase), isFalse);
        expect(top.hasAction(SemanticsAction.decrease), isTrue);
        expect(bottom.hasAction(SemanticsAction.decrease), isFalse);
        expect(bottom.hasAction(SemanticsAction.increase), isTrue);
        handle.dispose();
      });

      for (final semanticLabel in [null, '']) {
        testWidgets('a collecting row with the label '
            '${semanticLabel == null ? 'unset' : 'empty'} asserts, naming it', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              StratumRating(
                size: WidgetSize.large,
                semanticLabel: semanticLabel,
                onChanged: (_) {},
              ),
            ),
          );

          expect(tester.takeException(), isAssertionNaming('semanticLabel'));
        });
      }

      testWidgets('a row that only shows asks for no label', (tester) async {
        await tester.pumpWidget(_host(const StratumRating(score: 2)));

        expect(tester.takeException(), isNull);
      });

      for (final (style, locale, names) in [
        (
          StratumRatingStyle.star,
          const Locale('en'),
          ['1 star', '2 stars', '3 stars', '4 stars', '5 stars'],
        ),
        (
          StratumRatingStyle.heart,
          const Locale('en'),
          ['1 heart', '2 hearts', '3 hearts', '4 hearts', '5 hearts'],
        ),
        (
          StratumRatingStyle.dot,
          const Locale('en'),
          ['1 of 5', '2 of 5', '3 of 5', '4 of 5', '5 of 5'],
        ),
        (
          StratumRatingStyle.star,
          const Locale('th'),
          ['1 ดาว', '2 ดาว', '3 ดาว', '4 ดาว', '5 ดาว'],
        ),
        (
          StratumRatingStyle.heart,
          const Locale('th'),
          ['1 หัวใจ', '2 หัวใจ', '3 หัวใจ', '4 หัวใจ', '5 หัวใจ'],
        ),
        (
          StratumRatingStyle.dot,
          const Locale('th'),
          ['1 จาก 5', '2 จาก 5', '3 จาก 5', '4 จาก 5', '5 จาก 5'],
        ),
      ]) {
        testWidgets('the ${style.name} slider reads its default names in '
            '${locale.languageCode}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(_collecting(style: style, score: 3), locale: locale),
          );

          final slider = _slider(tester);
          expect(slider.value, names[2]);
          expect(slider.increasedValue, names[3]);
          expect(slider.decreasedValue, names[1]);
          handle.dispose();
        });
      }
    });

    group('shows hover and press on one symbol', () {
      testWidgets('only the hovered symbol takes the hovered look', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 2)));
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_symbols.at(3)));
        await tester.pumpAndSettle();

        final fills = _fills(tester);
        expect(fills[3], isSameColorAs(_hovered(idle[3])));
        for (final i in [0, 1, 2, 4]) {
          expect(fills[i], isSameColorAs(idle[i]), reason: 'symbol $i');
        }
        await mouse.removePointer();
      });

      testWidgets('a hovered selected symbol blends over the selected fill', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 4)));
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_symbols.at(1)));
        await tester.pumpAndSettle();

        final fills = _fills(tester);
        expect(
          fills[1],
          isSameColorAs(
            _hovered(_selectedFill(fakeTheme, StratumRatingStyle.star)),
          ),
        );
        expect(fills[0], isSameColorAs(idle[0]));
        expect(fills[2], isSameColorAs(idle[2]));
        await mouse.removePointer();
      });

      testWidgets('only the pressed symbol takes the pressed look', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 2)));
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(_symbols.at(4)));

        await mouse.down(tester.getCenter(_symbols.at(4)));
        await tester.pumpAndSettle();

        final fills = _fills(tester);
        expect(fills[4], isSameColorAs(_pressed(idle[4])));
        for (final i in [0, 1, 2, 3]) {
          expect(fills[i], isSameColorAs(idle[i]), reason: 'symbol $i');
        }
        await mouse.up();
        await tester.pumpAndSettle();
        expect(_fills(tester)[4], isNot(isSameColorAs(_pressed(idle[4]))));
        await mouse.removePointer();
      });

      testWidgets(
        'custom style: a custom fill is the base the hover and press looks '
        'blend over',
        (tester) async {
          const red = Color(0xFFFF0000);
          const green = Color(0xFF00FF00);
          await tester.pumpWidget(
            _host(
              _widget(
                score: 2,
                semanticLabel: 'Rate this place',
                onChanged: (_) {},
                customStyle: const StratumRatingCustomStyle(
                  selectedFill: red,
                  unselectedFill: green,
                ),
              ),
            ),
          );
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);

          await mouse.moveTo(tester.getCenter(_symbols.at(0)));
          await tester.pumpAndSettle();
          expect(_fills(tester)[0], isSameColorAs(_hovered(red)));
          expect(_fills(tester)[3], isSameColorAs(green));

          await mouse.moveTo(tester.getCenter(_symbols.at(3)));
          await mouse.down(tester.getCenter(_symbols.at(3)));
          await tester.pumpAndSettle();
          expect(_fills(tester)[3], isSameColorAs(_pressed(green)));
          expect(_fills(tester)[0], isSameColorAs(red));

          await mouse.up();
          await mouse.removePointer();
        },
      );

      testWidgets('the symbols before the hovered one keep their look', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 1)));
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_symbols.at(4)));
        await tester.pumpAndSettle();

        expect(_fills(tester).take(4), orderedEquals(idle.take(4)));
        await mouse.removePointer();
      });

      testWidgets('a disabled row shows no hover or press look on any box', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 2, disabled: true)));
        await tester.pumpAndSettle();
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_symbols.at(3)));
        await mouse.down(tester.getCenter(_symbols.at(3)));
        await tester.pumpAndSettle();

        expect(_fills(tester), orderedEquals(idle));
        await mouse.up();
        await mouse.removePointer();
      });

      testWidgets('a row hovered and pressed while it turns disabled drops '
          'both looks', (tester) async {
        Widget host({required bool disabled}) =>
            _host(_collecting(score: 2, disabled: disabled));
        await tester.pumpWidget(host(disabled: false));
        await tester.pumpAndSettle();
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(_symbols.at(3)));
        await mouse.down(tester.getCenter(_symbols.at(3)));
        await tester.pumpAndSettle();
        expect(_fills(tester)[3], isNot(isSameColorAs(idle[3])));

        await tester.pumpWidget(host(disabled: true));
        await tester.pumpAndSettle();
        expect(_fills(tester), orderedEquals(idle));

        await mouse.up();
        await mouse.moveTo(Offset.zero);
        await tester.pumpWidget(host(disabled: false));
        await tester.pumpAndSettle();

        expect(_fills(tester), orderedEquals(idle));
        await mouse.removePointer();
      });

      testWidgets(
        'the row draws no overlay of its own and one ring shows at a time',
        (tester) async {
          final before = _node('before');
          await tester.pumpWidget(
            _keyboardHost(_collecting(score: 2), before: before),
          );
          expect(find.byType(StratumInkWell), findsNothing);

          await _tabIn(tester, before);
          await tester.pumpAndSettle();

          expect(_rings(tester), 1);
        },
      );
    });

    group('crossfades each change', () {
      final slow = motionTheme(fast: const Duration(milliseconds: 400));

      testWidgets(
        'a new score moves each fill and stroke along the sine curve over the '
        'fast duration',
        (tester) async {
          await tester.pumpWidget(_host(_collecting(score: 2), theme: slow));
          final strokeBefore = _strokes(tester)[2];

          await tester.pumpWidget(_host(_collecting(score: 3), theme: slow));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          // The theme's sine curve a quarter of the way through the duration.
          final along = slow.animation.fast.curve!.transform(0.25);
          expect(
            _fills(tester)[2],
            isSameColorAs(
              PremultipliedColorTween(
                begin: _unselectedFill(slow),
                end: _selectedFill(slow, StratumRatingStyle.star),
              ).transform(along)!,
              threshold: 0.01,
            ),
          );
          expect(
            _strokes(tester)[2],
            isSameColorAs(
              PremultipliedColorTween(
                begin: strokeBefore,
                end: slow.color.border.control.solid,
              ).transform(along)!,
              threshold: 0.01,
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(
            _fills(tester)[2],
            isSameColorAs(_selectedFill(slow, StratumRatingStyle.star)),
          );
        },
      );

      for (final (mode, base) in [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
      ]) {
        for (final (from, to) in [(2, 3), (3, 2)]) {
          testWidgets(
            'a change from $from to $to fades through no frame darker or '
            'lighter than both ends on the $mode theme',
            (tester) async {
              final theme = motionTheme(
                fast: const Duration(milliseconds: 400),
                theme: base,
              );
              final page = theme.color.background.defaults.normal;
              double lumaOf(Color fill) =>
                  Color.alphaBlend(fill, page).computeLuminance();
              await tester.pumpWidget(
                _host(_collecting(score: from), theme: theme),
              );
              final begin = [for (final fill in _fills(tester)) lumaOf(fill)];

              await tester.pumpWidget(
                _host(_collecting(score: to), theme: theme),
              );
              final frames = <List<double>>[];
              for (var elapsed = 0; elapsed <= 400; elapsed += 16) {
                await tester.pump(
                  Duration(milliseconds: elapsed == 0 ? 0 : 16),
                );
                frames.add([for (final fill in _fills(tester)) lumaOf(fill)]);
              }
              await tester.pump(const Duration(milliseconds: 400));
              final end = [for (final fill in _fills(tester)) lumaOf(fill)];

              expect(begin[2], isNot(closeTo(end[2], 0.01)));
              for (final frame in frames) {
                for (var index = 0; index < frame.length; index++) {
                  final low = begin[index] < end[index]
                      ? begin[index]
                      : end[index];
                  final high = begin[index] < end[index]
                      ? end[index]
                      : begin[index];
                  expect(
                    frame[index],
                    inInclusiveRange(low - 0.002, high + 0.002),
                    reason: 'symbol $index luma ${frame[index]}',
                  );
                }
              }
            },
          );
        }
      }

      testWidgets('a hover moves the fill along the curve too', (tester) async {
        await tester.pumpWidget(_host(_collecting(score: 2), theme: slow));
        final idle = _fills(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_symbols.at(3)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          _fills(tester)[3],
          isSameColorAs(
            PremultipliedColorTween(
              begin: idle[3],
              end: _hovered(idle[3], slow),
            ).transform(0.5)!,
            threshold: 0.01,
          ),
        );
        await mouse.removePointer();
      });

      for (final (source, app, platform) in [
        ('no', false, false),
        ('app', true, false),
        ('platform', false, true),
      ]) {
        final reduced = app || platform;
        testWidgets(
          'reduced motion: with $source reduced motion one frame after the '
          'change ${reduced ? 'shows' : 'still moves to'} the settled fill',
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            Widget host(int score) => MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: _host(_collecting(score: score), theme: slow),
            );
            await tester.pumpWidget(host(1));

            await tester.pumpWidget(host(4));
            await tester.pump();

            final settled = isSameColorAs(
              _selectedFill(slow, StratumRatingStyle.star),
            );
            expect(_fills(tester)[3], reduced ? settled : isNot(settled));
          },
        );
      }

      testWidgets('three scores within one duration settle on the last', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 1), theme: slow));

        await tester.pumpWidget(_host(_collecting(score: 5), theme: slow));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpWidget(_host(_collecting(score: 2), theme: slow));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        final fills = _fills(tester);
        for (var i = 0; i < 5; i++) {
          expect(
            fills[i],
            isSameColorAs(
              i < 2
                  ? _selectedFill(slow, StratumRatingStyle.star)
                  : _unselectedFill(slow),
            ),
            reason: 'symbol $i',
          );
        }
        expect(
          _strokes(tester)[4],
          isSameColorAs(slow.color.border.control.shaded),
        );
      });
    });

    group('refuses input while disabled', () {
      testWidgets('a disabled slider stays in the semantics tree and reads '
          'disabled', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 2, disabled: true)));

        final slider = _slider(tester);
        expect(slider.flagsCollection.isEnabled, Tristate.isFalse);
        expect(slider.hasAction(SemanticsAction.increase), isFalse);
        expect(slider.hasAction(SemanticsAction.decrease), isFalse);
        handle.dispose();
      });

      testWidgets('the row dims to the disabled opacity', (tester) async {
        await tester.pumpWidget(_host(_collecting(score: 2, disabled: true)));
        await tester.pumpAndSettle();

        final fade = tester.widget<AnimatedOpacity>(
          find
              .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
              .first,
        );
        expect(fade.opacity, fakeTheme.opacity.disabled);
      });

      testWidgets('a tap calls nothing', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 2, disabled: true, onChanged: log.add)),
        );

        await tester.tap(_symbols.at(4), warnIfMissed: false);

        expect(log, isEmpty);
      });

      testWidgets('Tab passes over the row and no key acts', (tester) async {
        final before = _node('before');
        final after = _node('after');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(score: 2, disabled: true, onChanged: log.add),
            before: before,
            after: after,
          ),
        );

        await _tabIn(tester, before);
        expect(after.hasPrimaryFocus, isTrue);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        await _key(tester, LogicalKeyboardKey.space);

        expect(log, isEmpty);
      });

      testWidgets('the row takes input again when enabled', (tester) async {
        final before = _node('before');
        final log = <int>[];
        Widget host({required bool disabled}) => _keyboardHost(
          _collecting(score: 2, disabled: disabled, onChanged: log.add),
          before: before,
        );
        await tester.pumpWidget(host(disabled: true));
        await tester.pumpWidget(host(disabled: false));
        await tester.pumpAndSettle();

        await tester.tap(_symbols.at(4));
        await _tabIn(tester, before);

        expect(log, [5]);
        expect(_rowFocused(), isTrue);
      });

      testWidgets(
        'focus leaves the row when disabled turns on and no key acts',
        (tester) async {
          final before = _node('before');
          final log = <int>[];
          Widget host({required bool disabled}) => _keyboardHost(
            _collecting(score: 2, disabled: disabled, onChanged: log.add),
            before: before,
          );
          await tester.pumpWidget(host(disabled: false));
          await _tabIn(tester, before);
          expect(_rowFocused(), isTrue);

          await tester.pumpWidget(host(disabled: true));
          await tester.pump();

          expect(_rowFocused(), isFalse);
          await _key(tester, LogicalKeyboardKey.arrowRight);
          await _key(tester, LogicalKeyboardKey.space);
          expect(log, isEmpty);
        },
      );
    });

    group('accessibility gate', () {
      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_collecting(score: 4, label: '4.0')));

          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets(
        'keyboard and focus: Tab reaches the row and the focused look differs '
        'from idle',
        (tester) async {
          final before = _node('before');
          await tester.pumpWidget(
            _keyboardHost(_collecting(score: 3), before: before),
          );
          await tester.pumpAndSettle();
          final idle = _ringColors(tester)[2];

          await _tabIn(tester, before);
          await tester.pumpAndSettle();

          expect(_ringColors(tester)[2], isNot(isSameColorAs(idle)));
          expect(
            _ringColors(tester)[2],
            isSameColorAs(fakeTheme.focus.outsideColor),
          );
        },
      );

      testWidgets(
        'keyboard and focus: the focus border of a large dot follows its 3:4 '
        'box',
        (tester) async {
          Future<_Ring> focusedRing(StratumRatingStyle style) async {
            final before = _node('before');
            await tester.pumpWidget(
              _keyboardHost(
                _collecting(score: 3, style: style),
                before: before,
              ),
            );
            await _tabIn(tester, before);
            await tester.pumpAndSettle();
            return _ring(tester, 2);
          }

          final star = await focusedRing(StratumRatingStyle.star);
          final dot = await focusedRing(StratumRatingStyle.dot);

          expect(tester.getSize(_symbols.at(2)), const Size(30, 40));
          expect(dot.gap, star.gap);
          expect(dot.stroke, star.stroke);
          expect(dot.gap, isNot(EdgeInsets.zero));
          expect(dot.stroke, isNot(EdgeInsets.zero));
        },
      );

      testWidgets(
        'keyboard and focus: Tab enters a medium dot row and its ring wraps '
        'the selected box with the star insets',
        (tester) async {
          Future<_Ring> focusedRing(StratumRatingStyle style) async {
            final before = _node('before');
            await tester.pumpWidget(
              _keyboardHost(
                _collecting(score: 3, style: style, size: WidgetSize.medium),
                before: before,
              ),
            );
            await _tabIn(tester, before);
            await tester.pumpAndSettle();
            expect(_rowFocused(), isTrue);
            return _ring(tester, 2);
          }

          final star = await focusedRing(StratumRatingStyle.star);
          final dot = await focusedRing(StratumRatingStyle.dot);

          expect(dot.box.size, const Size(18, 24));
          expect(dot.gap, star.gap);
          expect(dot.stroke, star.stroke);
          expect(dot.gap, isNot(EdgeInsets.zero));
          expect(_ringColors(tester)[2].a, greaterThan(0));
          expect(_rings(tester), 1);
        },
      );

      for (final (style, box) in [
        (StratumRatingStyle.star, const Size.square(40)),
        (StratumRatingStyle.dot, const Size(30, 40)),
      ]) {
        testWidgets(
          'text scale: 2x text keeps the ${style.name} symbols and shows no '
          'overflow',
          (tester) async {
            await tester.pumpWidget(
              MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                child: _host(_collecting(score: 4, label: '4.0', style: style)),
              ),
            );

            expect(tester.takeException(), isNull);
            for (final rect in _rects(tester)) {
              expect(rect.size, box);
            }
          },
        );
      }

      for (final size in [WidgetSize.large, WidgetSize.medium]) {
        testWidgets(
          'target size: every ${size.name} symbol meets the tap target '
          'guideline',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(_host(_collecting(size: size)));

            await expectLater(
              tester,
              meetsGuideline(
                const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
              ),
            );
            handle.dispose();
          },
        );
      }

      for (final size in [WidgetSize.medium, WidgetSize.large]) {
        testWidgets(
          'target size: a ${size.name} dot row leaves no symbol tap node and '
          'is one slider as high as the floor and as wide as its boxes',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(_collecting(style: StratumRatingStyle.dot, size: size)),
            );

            await expectLater(
              tester,
              meetsGuideline(
                const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
              ),
            );
            final sliders = _sliders(tester);
            expect(sliders, hasLength(1));
            final boxes = _rects(tester);
            expect(sliders.single.rect.height, greaterThanOrEqualTo(24));
            expect(
              sliders.single.rect.width,
              greaterThanOrEqualTo(boxes.last.right - boxes.first.left),
            );
            handle.dispose();
          },
        );
      }

      testWidgets(
        'screen reader: the slider reads its role, name, value, and state',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_collecting(score: 2)));

          final slider = _slider(tester);
          expect(slider.label, 'Rate this place');
          expect(slider.value, '2 stars');
          expect(slider.flagsCollection.isEnabled, Tristate.isTrue);
          expect(slider.flagsCollection.isFocused, Tristate.isFalse);
          expect(slider.hasAction(SemanticsAction.focus), isTrue);
          expect(slider.flagsCollection.isButton, isFalse);
          handle.dispose();
        },
      );

      testWidgets(
        'screen reader: a dot slider reads its item name and a disabled one '
        'reads as disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(
              _collecting(
                score: 3,
                style: StratumRatingStyle.dot,
                size: WidgetSize.medium,
              ),
            ),
          );

          final slider = _slider(tester);
          expect(slider.flagsCollection.isSlider, isTrue);
          expect(slider.label, 'Rate this place');
          expect(slider.value, '3 of 5');
          expect(slider.flagsCollection.isEnabled, Tristate.isTrue);

          await tester.pumpWidget(
            _host(
              _collecting(
                score: 3,
                style: StratumRatingStyle.dot,
                size: WidgetSize.medium,
                disabled: true,
              ),
            ),
          );

          final disabled = _slider(tester);
          expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
          expect(disabled.value, '3 of 5');
          handle.dispose();
        },
      );

      testWidgets(
        'contrast in every theme: text contrast and the ring color hold in '
        'every bundled theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          final themes = [
            defaultThemeSet.light,
            defaultThemeSet.dark,
            defaultThemeSet.highContrastLight,
            defaultThemeSet.highContrastDark,
          ].nonNulls;
          for (final theme in themes) {
            final before = _node('before');
            await tester.pumpWidget(
              _keyboardHost(
                _collecting(score: 4, label: '4.0'),
                before: before,
                theme: theme,
              ),
            );
            await _tabIn(tester, before);
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            expect(
              _ringColors(tester)[3],
              isSameColorAs(theme.focus.outsideColor),
            );
          }
          handle.dispose();
        },
      );

      testWidgets(
        'color-only meaning: the number and the slider value show under high '
        'contrast',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _highContrastHost(_collecting(score: 4, label: '4.0')),
          );

          expect(find.text('4.0'), findsOneWidget);
          expect(_slider(tester).value, '4 stars');
          handle.dispose();
        },
      );

      testWidgets(
        'pointer and drag: a single tap sets every score a drag sets',
        (tester) async {
          final log = <int>[];
          await tester.pumpWidget(
            _host(
              _collecting(
                style: StratumRatingStyle.dot,
                size: WidgetSize.medium,
                onChanged: log.add,
              ),
            ),
          );

          for (var box = 0; box < 5; box++) {
            await tester.tap(_symbols.at(box));
          }

          expect(log, [1, 2, 3, 4, 5]);
        },
      );

      testWidgets(
        'mouse cursor: an enabled symbol shows the cursor of a plain ink well '
        'and a disabled one the forbidden cursor',
        (tester) async {
          final plain = await plainInkWellCursor(tester, _host);
          await tester.pumpWidget(
            _host(withCursorSentinel(_collecting(score: 2))),
          );
          expect(
            await cursorAt(tester, tester.getCenter(_symbols.at(1))),
            plain,
          );

          await tester.pumpWidget(
            _host(withCursorSentinel(_collecting(score: 2, disabled: true))),
          );
          expect(
            await cursorAt(tester, tester.getCenter(_symbols.at(1))),
            SystemMouseCursors.forbidden,
          );
        },
      );

      testWidgets('theme look: the hovered fill follows the theme', (
        tester,
      ) async {
        Future<void> expectHoverOverIdle(StratumThemeData theme) async {
          await tester.pumpWidget(_host(_collecting(), theme: theme));
          await tester.pumpAndSettle();
          final idle = _fills(tester).first;
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(_symbols.at(0)));
          await tester.pumpAndSettle();

          expect(_fills(tester).first, isSameColorAs(_hovered(idle, theme)));
          expect(
            theme.color.state.hoverStrong,
            isNot(isSameColorAs(const Color(0x00000000))),
          );
          await mouse.removePointer();
        }

        await expectHoverOverIdle(defaultThemeSet.light);
        await expectHoverOverIdle(defaultThemeSet.dark!);
        expect(
          defaultThemeSet.light.color.state.hoverStrong,
          isNot(isSameColorAs(defaultThemeSet.dark!.color.state.hoverStrong)),
        );
      });
    });
  });

  for (final (name, release) in <(String, Future<void> Function(TestGesture))>[
    ('lift', (gesture) => gesture.up()),
    ('cancel', (gesture) => gesture.cancel()),
  ]) {
    testWidgets('a $name after the rating left the tree does nothing', (
      tester,
    ) async {
      final picked = <int>[];
      await tester.pumpWidget(_host(_collecting(onChanged: picked.add)));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumRating)),
      );
      await tester.pump();

      await tester.pumpWidget(_host(const SizedBox.shrink()));
      await release(gesture);

      expect(tester.takeException(), isNull);
      expect(picked, isEmpty);
    });
  }
}

/// The bounds of the outline of [path], by walking it every 0.002 px; the
/// control points of a curve may lie outside it.
Rect _tightBounds(Path path) {
  Rect? bounds;
  for (final metric in path.computeMetrics()) {
    for (var at = 0.0; at <= metric.length; at += 0.002) {
      final point = metric.getTangentForOffset(at)!.position;
      bounds = (bounds ?? Rect.fromPoints(point, point)).expandToInclude(
        Rect.fromPoints(point, point),
      );
    }
  }
  return bounds!;
}
