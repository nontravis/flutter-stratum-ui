import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_row.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_symbol_painter.dart';
import 'package:flutter_stratum_ui/src/src.dart';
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

Finder get _items =>
    find.descendant(of: _subject, matching: find.byType(StratumInkWell));

/// The symbol that holds primary focus, by its position in the row, else
/// null.
int? _focusedIndex(WidgetTester tester) {
  final node = FocusManager.instance.primaryFocus;
  if (node == null) return null;
  for (var i = 0; i < 5; i++) {
    if (tester.getRect(_symbols.at(i)).contains(node.rect.center)) return i;
  }
  return null;
}

/// The focus nodes of the five symbols, found from the symbol that holds
/// primary focus.
List<FocusNode> _symbolNodes() {
  final group = FocusManager.instance.primaryFocus!.ancestors.firstWhere(
    (node) => node.debugLabel == 'FocusGroup',
  );
  return group.traversalDescendants.toList();
}

/// The color of the ring each symbol's tap surface paints, the last
/// `drawDRRect` under its focus border.
List<Color> _ringColors(WidgetTester tester) => [
  for (var i = 0; i < 5; i++)
    () {
      late Color color;
      expect(
        tester.renderObject(
          find.descendant(
            of: _items.at(i),
            matching: find.byType(StratumFocusBorder),
          ),
        ),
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

/// The radio nodes of the row, in tree order: the nodes that sit in a
/// mutually exclusive group and carry a checked state.
List<SemanticsNode> _radios(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    final flags = node.getSemanticsData().flagsCollection;
    if (flags.isInMutuallyExclusiveGroup &&
        flags.isChecked != CheckedState.none) {
      found.add(node);
    }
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

/// The semantics nodes whose role is [role], in tree order.
List<SemanticsNode> _nodesWithRole(WidgetTester tester, SemanticsRole role) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().role == role) found.add(node);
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

List<String> _radioNames(WidgetTester tester) => [
  for (final node in _radios(tester)) node.getSemanticsData().label,
];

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

      testWidgets('a mouse over a symbol shows the arrow cursor', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 2)));

        expect(
          await cursorAt(tester, tester.getCenter(_symbols.at(1))),
          SystemMouseCursors.basic,
        );
      });

      test('a change callback collects from a symbol side of 24 px', () {
        expect(ratingCollects(hasOnChanged: true, side: 24), isTrue);
        expect(ratingCollects(hasOnChanged: true, side: 40), isTrue);
      });

      test('a change callback at the small step only shows', () {
        expect(ratingCollects(hasOnChanged: true, side: 16), isFalse);
        expect(ratingCollects(hasOnChanged: true, side: 23.9), isFalse);
      });

      test('no change callback only shows at every side', () {
        expect(ratingCollects(hasOnChanged: false, side: 40), isFalse);
        expect(ratingCollects(hasOnChanged: false, side: 24), isFalse);
      });

      testWidgets(
        'a change callback at the small step asserts, naming the size',
        (tester) async {
          await tester.pumpWidget(
            _host(_widget(size: WidgetSize.small, onChanged: (_) {})),
          );

          expect(tester.takeException(), isAssertionNaming('16.0'));
        },
      );

      testWidgets('a change callback under 24 px asserts, naming the size', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_widget(customSize: 23.9, onChanged: (_) {})),
        );

        expect(tester.takeException(), isAssertionNaming('23.9'));
      });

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
            '${style.name} at ${size.name}: five squares of $side px, no gap',
            (tester) async {
              await tester.pumpWidget(
                _host(_widget(score: 3, style: style, size: size)),
              );

              final rects = _rects(tester);
              for (final rect in rects) {
                expect(rect.size, Size.square(side));
              }
              for (var i = 1; i < 5; i++) {
                expect(
                  rects[i].left,
                  rects[i - 1].right,
                  reason: 'no gap before symbol $i',
                );
              }
              expect(tester.getSize(_subject), Size(side * 5, side));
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
        (WidgetSize.large, 200.0),
        (WidgetSize.medium, 120.0),
        (WidgetSize.small, 80.0),
      ]) {
        testWidgets(
          'a dot row at ${size.name} is $width px wide of square boxes',
          (tester) async {
            await tester.pumpWidget(
              _host(
                _widget(score: 5, style: StratumRatingStyle.dot, size: size),
              ),
            );

            expect(tester.getSize(_subject).width, width);
            for (final rect in _rects(tester)) {
              expect(rect.width, rect.height);
              expect(rect.width, width / 5);
            }
          },
        );
      }

      testWidgets('a medium dot box is 24 px', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              score: 5,
              style: StratumRatingStyle.dot,
              size: WidgetSize.medium,
            ),
          ),
        );

        expect(tester.getSize(_symbols.first), const Size.square(24));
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

      testWidgets(
        'text scale: 2x text at a custom size keeps the side and shows no '
        'overflow',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: _host(
                _widget(score: 4, label: '4.1', size: null, customSize: 30),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          for (final rect in _rects(tester)) {
            expect(rect.size, const Size.square(30));
          }
        },
      );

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
        'mouse cursor: a mouse over the row shows the arrow, not the hand',
        (tester) async {
          await tester.pumpWidget(_host(_widget(score: 3, label: '3.0')));

          expect(
            await cursorAt(tester, tester.getCenter(_symbols.at(0))),
            SystemMouseCursors.basic,
          );
          expect(
            await cursorAt(tester, tester.getCenter(find.text('3.0'))),
            SystemMouseCursors.basic,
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

      testWidgets('a medium dot takes a tap anywhere in its 24 px square', (
        tester,
      ) async {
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
        final box = tester.getRect(_symbols.at(2));
        expect(box.size, const Size.square(24));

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
      testWidgets(
        'Tab into a row at score 0 focuses the first symbol and selects none',
        (tester) async {
          final handle = tester.ensureSemantics();
          final before = _node('before');
          final log = <int>[];
          await tester.pumpWidget(
            _keyboardHost(_collecting(onChanged: log.add), before: before),
          );

          await _tabIn(tester, before);

          expect(_focusedIndex(tester), 0);
          expect(log, isEmpty);
          for (final radio in _radios(tester)) {
            expect(
              radio.getSemanticsData().flagsCollection.isChecked,
              CheckedState.isFalse,
            );
          }
          handle.dispose();
        },
      );

      testWidgets('Tab into a row at score 3 enters on the third symbol', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(score: 3, onChanged: log.add),
            before: before,
          ),
        );

        await _tabIn(tester, before);

        expect(_focusedIndex(tester), 2);
        expect(log, isEmpty);
      });

      testWidgets('Tab leaves the row after one stop', (tester) async {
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
        await _key(tester, LogicalKeyboardKey.tab);

        expect(after.hasPrimaryFocus, isTrue);
        expect(log, isEmpty);
      });

      testWidgets('the Right arrow moves to the next symbol and selects it', (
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
        expect(_focusedIndex(tester), 3);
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

      testWidgets(
        'the Left arrow moves to the previous symbol and selects it',
        (tester) async {
          final before = _node('before');
          final log = <int>[];
          await tester.pumpWidget(
            _keyboardHost(_controlled(log, score: 3), before: before),
          );
          await _tabIn(tester, before);

          await _key(tester, LogicalKeyboardKey.arrowLeft);

          expect(log, [2]);
          expect(_focusedIndex(tester), 1);
        },
      );

      testWidgets('arrows wrap past either end', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 5), before: before),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(log, [1]);
        expect(_focusedIndex(tester), 0);

        await _key(tester, LogicalKeyboardKey.arrowLeft);
        expect(log, [1, 5]);
        expect(_focusedIndex(tester), 4);
      });

      testWidgets('under right-to-left text the arrows follow the screen', (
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
        expect(_focusedIndex(tester), 2);

        await _key(tester, LogicalKeyboardKey.arrowLeft);
        expect(log, [4]);
        expect(_focusedIndex(tester), 3);

        await _key(tester, LogicalKeyboardKey.arrowRight);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(log, [4, 3, 2]);
        expect(_focusedIndex(tester), 1);
      });

      testWidgets('arrows wrap under right-to-left text too', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _controlled(log, score: 1),
            before: before,
            textDirection: TextDirection.rtl,
          ),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.arrowRight);

        expect(log, [5]);
        expect(_focusedIndex(tester), 4);
      });

      testWidgets('Home and End move focus and call no onChanged', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.end);
        expect(_focusedIndex(tester), 4);
        await _key(tester, LogicalKeyboardKey.home);
        expect(_focusedIndex(tester), 0);

        expect(log, isEmpty);
      });

      testWidgets('a programmatic focus on another symbol calls no onChanged', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);

        _symbolNodes()[4].requestFocus();
        await tester.pump();

        expect(_focusedIndex(tester), 4);
        expect(log, isEmpty);
      });

      testWidgets('a programmatic focus after an arrow press calls no '
          'onChanged', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(log, [4]);

        _symbolNodes()[0].requestFocus();
        await tester.pump();

        expect(log, [4]);
      });

      testWidgets('Space selects the focused symbol', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);
        await _key(tester, LogicalKeyboardKey.end);

        await _key(tester, LogicalKeyboardKey.space);

        expect(log, [5]);
      });

      testWidgets('Space on the selected symbol keeps the score', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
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
          'a tap moves focus to the tapped symbol, so the next arrow moves '
          'from it (${direction.name})',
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
            expect(_focusedIndex(tester), 2);

            await tester.tap(_symbols.at(0));
            await tester.pumpAndSettle();
            expect(log, [1]);
            expect(_focusedIndex(tester), 0);

            await _key(tester, key);
            await tester.pumpAndSettle();

            expect(log, expectedLog);
            expect(_focusedIndex(tester), 1);
          },
        );
      }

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

      testWidgets('a tap while focus is elsewhere leaves the focus alone', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        before.requestFocus();
        await tester.pump();

        await tester.tap(_symbols.at(1));
        await tester.pumpAndSettle();

        expect(log, [2]);
        expect(before.hasPrimaryFocus, isTrue);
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
        expect(_focusedIndex(tester), 2);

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
                side: 40,
                symbolGap: 0,
                labelGap: 0,
                collects: on,
                semanticLabel: 'Rate this place',
                itemName: (index) => 'Symbol ${index + 1}',
                onChanged: log.add,
                symbolBuilder: (index, selected, state) =>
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
        'the ring shows on the focused symbol after a key and not after a '
        'pointer press',
        (tester) async {
          final before = _node('before');
          await tester.pumpWidget(
            _keyboardHost(_collecting(score: 3), before: before),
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
    });

    group('names each item for a screen reader', () {
      testWidgets('one node holds the radio group role and the label', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 3)));

        final groups = _nodesWithRole(tester, SemanticsRole.radioGroup);
        expect(groups, hasLength(1));
        expect(groups.single.getSemanticsData().label, 'Rate this place');
        final inside = <SemanticsNode>[];
        void collect(SemanticsNode node) {
          inside.add(node);
          node.visitChildren((child) {
            collect(child);
            return true;
          });
        }

        collect(groups.single);
        expect(_radios(tester).where(inside.contains), hasLength(5));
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
        testWidgets('the ${style.name} symbols read their default names in '
            '${locale.languageCode}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(_collecting(style: style), locale: locale),
          );

          expect(_radioNames(tester), names);
          handle.dispose();
        });
      }

      testWidgets('item labels replace the default names', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_collecting(itemLabels: const ['a', 'b', 'c', 'd', 'e'])),
        );

        expect(_radioNames(tester), ['a', 'b', 'c', 'd', 'e']);
        handle.dispose();
      });

      testWidgets('exactly one radio is checked at score 3', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 3)));

        final checked = [
          for (final radio in _radios(tester))
            radio.getSemanticsData().flagsCollection.isChecked,
        ];
        expect(checked, [
          CheckedState.isFalse,
          CheckedState.isFalse,
          CheckedState.isTrue,
          CheckedState.isFalse,
          CheckedState.isFalse,
        ]);
        handle.dispose();
      });

      testWidgets('no radio is checked at score 0', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting()));

        final checked = [
          for (final radio in _radios(tester))
            radio.getSemanticsData().flagsCollection.isChecked,
        ];
        expect(checked, hasLength(5));
        expect(checked, everyElement(CheckedState.isFalse));
        handle.dispose();
      });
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

      testWidgets(
        'the tap surfaces draw no overlay of their own and one ring shows at '
        'a time',
        (tester) async {
          final before = _node('before');
          await tester.pumpWidget(
            _keyboardHost(_collecting(score: 2), before: before),
          );
          final surfaces = tester.widgetList<StratumInkWell>(_items);
          expect(surfaces, hasLength(5));
          expect(
            surfaces.every((surface) => surface.disabledPressAnimation),
            isTrue,
          );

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
      testWidgets('five disabled radios stay in the semantics tree', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 2, disabled: true)));

        final radios = _radios(tester);
        expect(radios, hasLength(5));
        for (final radio in radios) {
          expect(
            radio.getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        expect(_nodesWithRole(tester, SemanticsRole.radioGroup), hasLength(1));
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
        expect(_focusedIndex(tester), 1);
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
          expect(_focusedIndex(tester), 1);

          await tester.pumpWidget(host(disabled: true));
          await tester.pump();

          expect(_focusedIndex(tester), isNull);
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
        'text scale: 2x text keeps the symbols and shows no overflow',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: _host(_collecting(score: 4, label: '4.0')),
            ),
          );

          expect(tester.takeException(), isNull);
          for (final rect in _rects(tester)) {
            expect(rect.size, const Size.square(40));
          }
        },
      );

      for (final size in [WidgetSize.large, WidgetSize.medium]) {
        testWidgets(
          'target size: every ${size.name} symbol meets the 24 px guideline',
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

      testWidgets(
        'screen reader: the group and each radio read their role, name, and '
        'state',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_collecting(score: 2)));

          final group = _nodesWithRole(tester, SemanticsRole.radioGroup).single;
          expect(group.getSemanticsData().label, 'Rate this place');
          final radio = _radios(tester)[1].getSemanticsData();
          expect(radio.label, '2 stars');
          expect(radio.flagsCollection.isChecked, CheckedState.isTrue);
          expect(radio.flagsCollection.isEnabled, Tristate.isTrue);
          expect(radio.hasAction(SemanticsAction.focus), isTrue);
          expect(radio.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
          for (final each in _radios(tester)) {
            expect(each.getSemanticsData().flagsCollection.isButton, isFalse);
          }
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
        'color-only meaning: the number and the checked radio show under high '
        'contrast',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _highContrastHost(_collecting(score: 4, label: '4.0')),
          );

          expect(find.text('4.0'), findsOneWidget);
          final checked = [
            for (final radio in _radios(tester))
              radio.getSemanticsData().flagsCollection.isChecked,
          ];
          expect(
            checked.where((state) => state == CheckedState.isTrue),
            hasLength(1),
          );
          handle.dispose();
        },
      );

      testWidgets(
        'pointer and drag: a tap alone sets the score, with no drag',
        (tester) async {
          final log = <int>[];
          await tester.pumpWidget(_host(_collecting(onChanged: log.add)));

          await tester.tap(_symbols.at(2));

          expect(log, [3]);
        },
      );

      testWidgets(
        'mouse cursor: an enabled symbol shows the cursor of a plain ink well '
        'and a disabled one the forbidden cursor',
        (tester) async {
          final plain = await plainInkWellCursor(tester, _host);
          await tester.pumpWidget(_host(_collecting(score: 2)));
          expect(
            await cursorAt(tester, tester.getCenter(_symbols.at(1))),
            plain,
          );

          await tester.pumpWidget(_host(_collecting(score: 2, disabled: true)));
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
