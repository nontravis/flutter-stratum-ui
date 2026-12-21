import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_emoji_rating_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/rating/stratum_rating_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/emoji_rating.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_face_painter.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_row.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/semantics_probes.dart';

/// The space between two faces: `space.2xs` at every size.
const double _gap = 8;

Finder get _subject => find.byType(StratumEmojiRating);

Finder get _faces => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is RatingFacePainter,
);

Widget _widget({
  int? score,
  String? semanticLabel,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  bool disabled = false,
  ValueChanged<int>? onChanged,
  List<String>? itemLabels,
  StratumEmojiRatingCustomStyle? customStyle,
  StratumRatingMetrics? metrics,
  ThemeMode? themeMode,
}) => StratumEmojiRating(
  score: score ?? 0,
  semanticLabel: semanticLabel,
  itemLabels: itemLabels,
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

/// Every fill color [box] paints, in paint order: the disc, the features,
/// and for the grinning face the teeth.
List<Color> _fillsOf(RenderObject box) {
  final fills = <Color>[];
  try {
    expect(
      box,
      paints..something((method, arguments) {
        if (method != #drawPath && method != #drawCircle) return false;
        final paint = arguments.whereType<Paint>().first;
        if (paint.style == PaintingStyle.fill) fills.add(paint.color);
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return fills;
}

/// The color of the disc each face paints, in index order.
List<Color> _discs(WidgetTester tester) => [
  for (final box in tester.renderObjectList(_faces)) _fillsOf(box).first,
];

/// The color the features of each face paint, in index order.
List<Color> _parts(WidgetTester tester) => [
  for (final box in tester.renderObjectList(_faces)) _fillsOf(box)[1],
];

/// The color of the first stroke each face paints, in index order.
List<Color> _strokes(WidgetTester tester) => [
  for (final box in tester.renderObjectList(_faces))
    () {
      Color? stroke;
      try {
        expect(
          box,
          paints..something((method, arguments) {
            if (stroke != null) return false;
            if (method != #drawCircle) return false;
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

/// The center and radius of the disc [box] paints.
({Offset center, double radius}) _disc(RenderObject box) {
  Offset? center;
  double? radius;
  try {
    expect(
      box,
      paints..something((method, arguments) {
        if (method != #drawCircle || center != null) return false;
        center = arguments[0] as Offset;
        radius = arguments[1] as double;
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return (center: center!, radius: radius!);
}

/// Every path [box] paints, in paint order: the features, then for the
/// grinning face the teeth.
List<Path> _paths(RenderObject box) {
  final found = <Path>[];
  try {
    expect(
      box,
      paints..something((method, arguments) {
        if (method == #drawPath) found.add(arguments.first as Path);
        return false;
      }),
    );
  } on TestFailure {
    // The matcher never accepts: it only collects.
  }
  return found;
}

/// The features path [box] paints, the first path it draws.
Path _features(RenderObject box) => _paths(box).first;

Color _selectedDisc(StratumThemeData theme) =>
    theme.color.misc.ratingEmojiSelected;

Color _unselectedDisc(StratumThemeData theme) =>
    theme.color.background.control.progress;

/// The one node a screen reader reads for the row.
SemanticsNode _phrase(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

List<Rect> _rects(WidgetTester tester) => [
  for (var i = 0; i < 5; i++) tester.getRect(_faces.at(i)),
];

/// A row that collects: [onChanged] defaults to a no-op, and the group is
/// named "How was it".
Widget _collecting({
  int score = 0,
  ValueChanged<int>? onChanged,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  bool disabled = false,
  List<String>? itemLabels,
}) => _widget(
  score: score,
  semanticLabel: 'How was it',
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
  textDirection: textDirection,
);

FocusNode _node(String label) {
  final node = FocusNode(debugLabel: label);
  addTearDown(node.dispose);
  return node;
}

Finder get _items =>
    find.descendant(of: _subject, matching: find.byType(StratumInkWell));

/// The face that holds primary focus, by its position in the row, else null.
int? _focusedIndex(WidgetTester tester) {
  final node = FocusManager.instance.primaryFocus;
  if (node == null) return null;
  for (var i = 0; i < 5; i++) {
    if (tester.getRect(_faces.at(i)).contains(node.rect.center)) return i;
  }
  return null;
}

/// The color of the ring each face's tap surface paints, the last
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

/// How many faces show a ring.
int _rings(WidgetTester tester) =>
    _ringColors(tester).where((color) => color.a > 0).length;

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

List<CheckedState> _checked(WidgetTester tester) => [
  for (final radio in _radios(tester))
    radio.getSemanticsData().flagsCollection.isChecked,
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
  WidgetSize? size = WidgetSize.large,
  double? customSize,
}) {
  var value = score;
  return StatefulBuilder(
    builder: (context, setState) => _collecting(
      score: value,
      size: size,
      customSize: customSize,
      onChanged: (next) {
        log.add(next);
        setState(() => value = next);
      },
    ),
  );
}

/// The disc colors a row of [picked] shows: the picked face selected, the
/// others not, never the faces before it.
void _expectPicked(List<Color> discs, int picked, [StratumThemeData? theme]) {
  final data = theme ?? fakeTheme;
  for (var i = 0; i < 5; i++) {
    expect(
      discs[i],
      isSameColorAs(
        i + 1 == picked ? _selectedDisc(data) : _unselectedDisc(data),
      ),
      reason: 'face $i',
    );
  }
}

/// A 1 px grid of which points of a square of [side] the [path] covers, as
/// text.
String _coverage(Path path, double side) {
  final rows = StringBuffer();
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      rows.write(path.contains(Offset(x + 0.5, y + 0.5)) ? '#' : '.');
    }
    rows.writeln();
  }
  return rows.toString();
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

void main() {
  group('StratumEmojiRating shows a feeling', () {
    group('marks one face as picked', () {
      for (var score = 0; score <= 5; score++) {
        testWidgets(
          'score $score shows ${score == 0 ? 'no face' : 'face $score alone'} '
          'picked',
          (tester) async {
            await tester.pumpWidget(_host(_widget(score: score)));

            final discs = _discs(tester);
            expect(discs, hasLength(5));
            _expectPicked(discs, score);
          },
        );
      }

      testWidgets('no score given shows five unpicked faces', (tester) async {
        await tester.pumpWidget(_host(const StratumEmojiRating()));

        expect(
          _discs(tester),
          everyElement(isSameColorAs(_unselectedDisc(fakeTheme))),
        );
      });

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

      test('a score outside 0 to 5 clamps for a release build', () {
        expect(clampRatingScore(7), 5);
        expect(clampRatingScore(-1), 0);
        expect(clampRatingScore(3), 3);
      });

      test('an item labels list of another length asserts, naming it', () {
        expect(
          () => _collecting(itemLabels: const ['a', 'b']),
          throwsAssertionNaming('itemLabels'),
        );
      });
    });

    group('draws the five Figma faces', () {
      testWidgets('the picked face takes the selected colors, the others not', (
        tester,
      ) async {
        // The dark theme is the one whose two feature colors differ.
        final dark = defaultThemeSet.dark!;
        expect(
          dark.color.misc.ratingEmojiParts,
          isNot(isSameColorAs(dark.color.misc.ratingEmojiSelectedParts)),
        );
        await tester.pumpWidget(_host(_widget(score: 2), theme: dark));

        final parts = _parts(tester);
        final strokes = _strokes(tester);
        for (var i = 0; i < 5; i++) {
          expect(
            parts[i],
            isSameColorAs(
              i == 1
                  ? dark.color.misc.ratingEmojiSelectedParts
                  : dark.color.misc.ratingEmojiParts,
            ),
            reason: 'face $i parts',
          );
          expect(
            strokes[i],
            isSameColorAs(
              i == 1
                  ? dark.color.border.control.solid
                  : dark.color.border.control.shaded,
            ),
            reason: 'face $i stroke',
          );
        }
      });

      testWidgets('the large grinning teeth take the page background', (
        tester,
      ) async {
        final dark = defaultThemeSet.dark!;
        expect(
          dark.color.background.defaults.normal,
          isNot(isSameColorAs(dark.transparent.white.p100)),
        );
        await tester.pumpWidget(_host(_widget(score: 5), theme: dark));

        final fills = _fillsOf(tester.renderObject(_faces.at(4)));
        expect(fills, hasLength(3));
        expect(
          fills.last,
          isSameColorAs(dark.color.background.defaults.normal),
        );
        for (final i in [0, 1, 2, 3]) {
          expect(_fillsOf(tester.renderObject(_faces.at(i))), hasLength(2));
        }
      });

      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        testWidgets('the ${size.name} grinning teeth are white', (
          tester,
        ) async {
          final dark = defaultThemeSet.dark!;
          await tester.pumpWidget(
            _host(_widget(score: 5, size: size), theme: dark),
          );

          final fills = _fillsOf(tester.renderObject(_faces.at(4)));
          expect(fills, hasLength(3));
          expect(fills.last, isSameColorAs(dark.transparent.white.p100));
          expect(
            fills.last,
            isNot(isSameColorAs(dark.color.background.defaults.normal)),
          );
        });
      }

      for (final (face, index, features) in [
        ('angry', 0, const Rect.fromLTWH(8, 16, 23.998, 16.5)),
        ('frowning', 1, const Rect.fromLTWH(11.5, 12, 17, 18)),
        ('neutral', 2, const Rect.fromLTWH(11, 15, 18, 13)),
        ('smiling', 3, const Rect.fromLTWH(11.5, 12, 17, 18)),
        ('grinning', 4, const Rect.fromLTWH(9, 12, 22, 21)),
      ]) {
        testWidgets(
          'the large $face face draws its features in its Figma box',
          (tester) async {
            await tester.pumpWidget(_host(_widget(score: 3)));

            final bounds = _tightBounds(
              _features(tester.renderObject(_faces.at(index))),
            );
            expect(bounds.left, closeTo(features.left, 0.02));
            expect(bounds.top, closeTo(features.top, 0.02));
            expect(bounds.width, closeTo(features.width, 0.02));
            expect(bounds.height, closeTo(features.height, 0.02));
          },
        );
      }

      testWidgets('the large grinning teeth fill their Figma box', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 5)));

        final paths = _paths(tester.renderObject(_faces.at(4)));
        expect(paths, hasLength(2));
        final bounds = _tightBounds(paths.last);
        expect(bounds.left, closeTo(11, 0.02));
        expect(bounds.top, closeTo(24, 0.02));
        expect(bounds.width, closeTo(18, 0.02));
        expect(bounds.height, closeTo(4, 0.02));
      });

      for (final (size, side, features) in [
        (WidgetSize.large, 40.0, const Rect.fromLTWH(11.5, 12, 17, 18)),
        (WidgetSize.medium, 24.0, const Rect.fromLTWH(7.28, 7.56, 9.44, 10)),
        (WidgetSize.small, 16.0, const Rect.fromLTWH(5.17, 5.33, 5.67, 6)),
      ]) {
        testWidgets(
          'the smiling face at ${size.name} draws its disc and features in '
          'its Figma boxes',
          (tester) async {
            await tester.pumpWidget(_host(_widget(score: 4, size: size)));

            final box = tester.renderObject(_faces.at(3));
            final disc = _disc(box);
            final inner = switch (size) {
              WidgetSize.large => 36.0,
              WidgetSize.medium => 20.0,
              _ => 12.0,
            };
            expect(disc.center, Offset(side / 2, side / 2));
            expect(disc.radius, closeTo(inner / 2, 0.001));
            final bounds = _tightBounds(_features(box));
            expect(bounds.left, closeTo(features.left, 0.02));
            expect(bounds.top, closeTo(features.top, 0.02));
            expect(bounds.width, closeTo(features.width, 0.02));
            expect(bounds.height, closeTo(features.height, 0.02));
          },
        );
      }

      testWidgets('a custom size scales the face in its step box', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_widget(score: 4, size: null, customSize: 30)),
        );

        final box = tester.renderObject(_faces.at(3));
        expect(_disc(box).radius, closeTo(12.5, 0.001));
        final bounds = _tightBounds(_features(box));
        expect(bounds.left, closeTo(9.1, 0.03));
        expect(bounds.top, closeTo(9.45, 0.03));
        expect(bounds.width, closeTo(11.8, 0.03));
        expect(bounds.height, closeTo(12.5, 0.03));
      });

      testWidgets('the first face sits at the start edge in either direction', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 1)));
        final ltr = _rects(tester);
        expect(ltr.first.left, lessThan(ltr.last.left));

        await tester.pumpWidget(
          _host(_widget(score: 1), textDirection: TextDirection.rtl),
        );
        final rtl = _rects(tester);
        expect(rtl.first.left, greaterThan(rtl.last.left));
        expect(_discs(tester).first, isSameColorAs(_selectedDisc(fakeTheme)));
      });
    });

    group('reads the picked feeling', () {
      for (final (locale, names) in [
        (
          const Locale('en'),
          ['Very dissatisfied', 'Dissatisfied', 'Neutral', 'Satisfied'],
        ),
        (const Locale('th'), ['ไม่พอใจมาก', 'ไม่พอใจ', 'เฉย ๆ', 'พอใจ']),
      ]) {
        for (var picked = 1; picked <= 4; picked++) {
          testWidgets(
            'face $picked reads ${names[picked - 1]} in ${locale.languageCode}',
            (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                _host(_widget(score: picked), locale: locale),
              );

              final label = names[picked - 1];
              expect(_phrase(tester, label), matchesSemantics(label: label));
              expect(find.bySemanticsLabel(label), findsOneWidget);
              handle.dispose();
            },
          );
        }
      }

      for (final (locale, name) in [
        (const Locale('en'), 'Very satisfied'),
        (const Locale('th'), 'พอใจมาก'),
      ]) {
        testWidgets('face 5 reads $name in ${locale.languageCode}', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_widget(score: 5), locale: locale));

          expect(_phrase(tester, name), matchesSemantics(label: name));
          handle.dispose();
        });
      }

      testWidgets('an empty semantic label reads the picked feeling', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_widget(score: 4, semanticLabel: '')));

        expect(
          _phrase(tester, 'Satisfied'),
          matchesSemantics(label: 'Satisfied'),
        );
        handle.dispose();
      });

      for (final (locale, name) in [
        (const Locale('en'), 'Not rated'),
        (const Locale('th'), 'ยังไม่ได้ให้คะแนน'),
      ]) {
        testWidgets('score 0 reads $name in ${locale.languageCode}', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_widget(), locale: locale));

          expect(_phrase(tester, name), matchesSemantics(label: name));
          handle.dispose();
        });
      }

      testWidgets('a semantic label replaces what the node reads', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_widget(score: 4, semanticLabel: 'Checkout feeling')),
        );

        expect(
          _phrase(tester, 'Checkout feeling'),
          matchesSemantics(label: 'Checkout feeling'),
        );
        expect(find.bySemanticsLabel('Satisfied'), findsNothing);
        handle.dispose();
      });

      testWidgets('item labels replace the picked face name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_widget(score: 2, itemLabels: const ['a', 'b', 'c', 'd', 'e'])),
        );

        expect(_phrase(tester, 'b'), matchesSemantics(label: 'b'));
        handle.dispose();
      });

      testWidgets('the row adds one semantics node and no face adds its own', (
        tester,
      ) async {
        final withRating = await semanticsNodeCountBeside(
          tester,
          _widget(score: 4),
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
          _widget(score: 4, disabled: true),
        );
        final without = await semanticsNodeCountBeside(
          tester,
          const SizedBox.shrink(),
        );

        expect(withRating - without, 1);
      });

      testWidgets('a disabled row still reads its feeling as disabled', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_widget(score: 2, disabled: true)));

        expect(
          _phrase(tester, 'Dissatisfied'),
          matchesSemantics(label: 'Dissatisfied', hasEnabledState: true),
        );
        handle.dispose();
      });
    });

    group('takes no input without a change callback', () {
      testWidgets('hovering a face draws no hover look', (tester) async {
        await tester.pumpWidget(_host(_widget(score: 2)));
        final idle = _discs(tester);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(_faces.at(3)));
        await tester.pumpAndSettle();

        expect(_discs(tester), orderedEquals(idle));
        await mouse.removePointer();
      });

      testWidgets('pressing a face draws no press look and keeps the pick', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 4)));
        final idle = _discs(tester);

        final touch = await tester.startGesture(tester.getCenter(_faces.at(0)));
        await tester.pump(const Duration(milliseconds: 50));
        expect(_discs(tester), orderedEquals(idle));
        await touch.up();
        await tester.pumpAndSettle();

        expect(_discs(tester), orderedEquals(idle));
        expect(find.byType(StratumInkWell), findsNothing);
      });

      testWidgets('Tab passes over a row at score 0 to the next focus stop', (
        tester,
      ) async {
        final before = _node('before');
        final after = _node('after');
        await tester.pumpWidget(
          _keyboardHost(_widget(), before: before, after: after),
        );

        await _tabIn(tester, before);

        expect(after.hasPrimaryFocus, isTrue);
      });

      testWidgets('mouse cursor: a mouse over a face shows the arrow cursor', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(score: 2)));

        expect(
          await cursorAt(tester, tester.getCenter(_faces.at(1))),
          SystemMouseCursors.basic,
        );
      });

      test('a change callback collects from a face side of 24 px', () {
        expect(
          ratingCollects(hasOnChanged: true, box: const Size.square(24)),
          isTrue,
        );
        expect(
          ratingCollects(hasOnChanged: true, box: const Size.square(40)),
          isTrue,
        );
      });

      test('a change callback under 24 px only shows', () {
        expect(
          ratingCollects(hasOnChanged: true, box: const Size.square(16)),
          isFalse,
        );
        expect(
          ratingCollects(hasOnChanged: true, box: const Size.square(23.9)),
          isFalse,
        );
      });

      testWidgets(
        'a change callback at the small size asserts, naming the size',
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
    });

    group('sizes each face and hugs the row', () {
      for (final (size, side) in [
        (WidgetSize.large, 40.0),
        (WidgetSize.medium, 24.0),
        (WidgetSize.small, 16.0),
      ]) {
        testWidgets(
          '${size.name} draws five squares of $side px with an $_gap px gap',
          (tester) async {
            await tester.pumpWidget(_host(_widget(score: 3, size: size)));

            final rects = _rects(tester);
            for (final rect in rects) {
              expect(rect.size, Size.square(side));
            }
            for (var i = 1; i < 5; i++) {
              expect(
                rects[i].left - rects[i - 1].right,
                _gap,
                reason: 'gap before face $i',
              );
            }
            expect(tester.getSize(_subject), Size(side * 5 + _gap * 4, side));
          },
        );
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

          expect(tester.getSize(_faces.first), Size.square(step));
        });
      }

      testWidgets('no size given draws the side of the theme default size', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(size: null)));
        final fallback = const StratumEmojiRating().resolveDefaultSize(
          tester.element(_subject),
        );

        expect(
          tester.getSize(_faces.first),
          Size.square(StratumRatingMetrics.sideOf(fallback)),
        );
      });

      for (final custom in [30.0, 39.9, 40.0, 15.0]) {
        testWidgets('a $custom px custom size keeps its side and the gap', (
          tester,
        ) async {
          await tester.pumpWidget(_host(_widget(score: 4, customSize: custom)));

          final rects = _rects(tester);
          for (final rect in rects) {
            expect(rect.width, closeTo(custom, 1e-9));
            expect(rect.height, closeTo(custom, 1e-9));
          }
          expect(rects[1].left - rects[0].right, closeTo(_gap, 1e-9));
          final row = tester.getSize(_subject);
          expect(row.width, closeTo(custom * 5 + _gap * 4, 1e-9));
          expect(row.height, closeTo(custom, 1e-9));
        });
      }

      testWidgets('a custom size wins over the size', (tester) async {
        await tester.pumpWidget(
          _host(_widget(size: WidgetSize.large, customSize: 30)),
        );

        expect(tester.getSize(_faces.first), const Size.square(30));
      });

      testWidgets('metrics replace the side and the gap of the step', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            StratumEmojiRating(
              size: WidgetSize.large,
              metrics: StratumRatingMetrics.resolve(
                WidgetSize.medium,
                28,
              ).copyWith(symbolGap: 3),
            ),
          ),
        );

        final rects = _rects(tester);
        expect(rects.first.size, const Size.square(28));
        expect(rects[1].left - rects[0].right, 3);
      });

      testWidgets('a custom size wins the side over metrics, which keep '
          'their gap', (tester) async {
        await tester.pumpWidget(
          _host(
            _widget(
              customSize: 30,
              metrics: StratumRatingMetrics.resolve(
                WidgetSize.medium,
                24,
              ).copyWith(symbolGap: 3),
            ),
          ),
        );

        final rects = _rects(tester);
        expect(rects.first.size, const Size.square(30));
        expect(rects[1].left - rects[0].right, 3);
      });
    });

    testWidgets('a dark themeMode reads the gap of the dark theme', (
      tester,
    ) async {
      final dark = fakeTheme.copyWith(
        themeMode: ThemeMode.dark,
        space: {
          ...fakeTheme.space,
          '2xs': const StratumByWindowSize.all(StratumDimension.fixed(13)),
        },
      );
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme, dark: dark),
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: _widget(themeMode: ThemeMode.dark)),
          ),
        ),
      );

      final rects = _rects(tester);
      expect(rects[1].left - rects[0].right, 13);
    });

    testWidgets('a dark themeMode draws the dark look under a light app', (
      tester,
    ) async {
      final light = defaultThemeSet.light;
      final dark = defaultThemeSet.dark!;
      expect(
        dark.color.misc.ratingEmojiParts,
        isNot(isSameColorAs(light.color.misc.ratingEmojiParts)),
      );

      await tester.pumpWidget(
        _defaultThemeHost(_widget(themeMode: ThemeMode.dark)),
      );

      expect(
        _parts(tester),
        everyElement(isSameColorAs(dark.color.misc.ratingEmojiParts)),
      );
    });

    group('accessibility gate', () {
      testWidgets('screen reader: the node reads the picked feeling alone', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_widget(score: 4)));

        expect(
          _phrase(tester, 'Satisfied'),
          matchesSemantics(label: 'Satisfied'),
        );
        handle.dispose();
      });

      testWidgets('text scale: 2x text keeps the faces and shows no overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(_widget(score: 4)),
          ),
        );

        expect(tester.takeException(), isNull);
        for (final rect in _rects(tester)) {
          expect(rect.size, const Size.square(40));
        }
      });

      testWidgets(
        'text scale: 2x text at a custom size keeps the side and shows no '
        'overflow',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: _host(_widget(score: 4, size: null, customSize: 30)),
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
          // The dark theme is the one whose two feature colors differ.
          final dark = defaultThemeSet.dark!;
          const red = Color(0xFFFF0000);
          const green = Color(0xFF00FF00);
          const blue = Color(0xFF0000FF);
          await tester.pumpWidget(
            _host(
              _widget(
                score: 2,
                customStyle: const StratumEmojiRatingCustomStyle(
                  selectedFill: red,
                ),
              ),
              theme: dark,
            ),
          );
          var discs = _discs(tester);
          expect(discs[1], isSameColorAs(red));
          expect(discs[0], isSameColorAs(_unselectedDisc(dark)));
          expect(
            _parts(tester)[1],
            isSameColorAs(dark.color.misc.ratingEmojiSelectedParts),
          );
          expect(
            _strokes(tester)[1],
            isSameColorAs(dark.color.border.control.solid),
          );

          await tester.pumpWidget(
            _host(
              _widget(
                score: 2,
                customStyle: const StratumEmojiRatingCustomStyle(
                  unselectedFill: green,
                  selectedStroke: blue,
                  selectedParts: red,
                  unselectedParts: blue,
                ),
              ),
              theme: dark,
            ),
          );
          await tester.pumpAndSettle();
          discs = _discs(tester);
          expect(discs[0], isSameColorAs(green));
          expect(discs[1], isSameColorAs(_selectedDisc(dark)));
          expect(_strokes(tester)[1], isSameColorAs(blue));
          expect(
            _strokes(tester)[0],
            isSameColorAs(dark.color.border.control.shaded),
          );
          expect(_parts(tester)[1], isSameColorAs(red));
          expect(_parts(tester)[0], isSameColorAs(blue));
        },
      );

      testWidgets('custom style: a set stroke of the unpicked faces shows', (
        tester,
      ) async {
        const blue = Color(0xFF0000FF);
        await tester.pumpWidget(
          _host(
            _widget(
              score: 1,
              customStyle: const StratumEmojiRatingCustomStyle(
                unselectedStroke: blue,
              ),
            ),
          ),
        );

        final strokes = _strokes(tester);
        expect(strokes[0], isSameColorAs(fakeTheme.color.border.control.solid));
        expect(strokes[1], isSameColorAs(blue));
      });

      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_widget(score: 4)));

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
            await tester.pumpWidget(_host(_widget(score: 4), theme: theme));
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        },
      );

      testWidgets(
        'color-only meaning: the five faces differ by shape under high '
        'contrast',
        (tester) async {
          await tester.pumpWidget(_highContrastHost(_widget(score: 4)));

          final shapes = [
            for (final box in tester.renderObjectList(_faces))
              _coverage(_features(box), 40),
          ];
          expect(shapes.toSet(), hasLength(5));
          expect(shapes, everyElement(contains('#')));
        },
      );

      testWidgets('theme look: the unpicked disc follows the theme', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_widget(), theme: defaultThemeSet.light));
        final light = _discs(tester).first;
        await tester.pumpWidget(_host(_widget(), theme: defaultThemeSet.dark));
        await tester.pumpAndSettle();
        final dark = _discs(tester).first;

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
          await tester.pumpWidget(_host(withCursorSentinel(_widget(score: 3))));

          expect(
            await cursorAt(tester, tester.getCenter(_faces.at(0))),
            sentinelCursor,
          );
        },
      );
    });
  });

  group('StratumEmojiRating collects a feeling', () {
    testWidgets('an emoji row takes no drag', (tester) async {
      final log = <int>[];
      await tester.pumpWidget(_host(_collecting(onChanged: log.add)));

      final gesture = await tester.startGesture(tester.getCenter(_faces.at(0)));
      await gesture.moveTo(tester.getCenter(_faces.at(2)));
      await gesture.moveTo(tester.getCenter(_faces.at(4)));
      await gesture.up();

      expect(log, isEmpty);
    });

    group('picks a face by a tap', () {
      for (var position = 1; position <= 5; position++) {
        testWidgets('a tap on face $position calls onChanged with it', (
          tester,
        ) async {
          final log = <int>[];
          await tester.pumpWidget(_host(_collecting(onChanged: log.add)));

          await tester.tap(_faces.at(position - 1));

          expect(log, [position]);
        });
      }

      testWidgets('a tap on face 4 at pick 2 marks face 4 alone', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(_host(_controlled(log, score: 2)));

        await tester.tap(_faces.at(3));
        await tester.pumpAndSettle();

        expect(log, [4]);
        _expectPicked(_discs(tester), 4);
      });

      testWidgets('a tap on the picked face calls nothing and keeps the pick', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 3, onChanged: log.add)),
        );

        await tester.tap(_faces.at(2));
        await tester.pumpAndSettle();

        expect(log, isEmpty);
        _expectPicked(_discs(tester), 3);
      });

      testWidgets('a row at score 0 marks no face and reads no radio checked', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting()));

        _expectPicked(_discs(tester), 0);
        expect(_checked(tester), everyElement(CheckedState.isFalse));
        handle.dispose();
      });
    });

    group('keeps the tap area to the face', () {
      testWidgets('a tap outside the faces does nothing', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 2, onChanged: log.add)),
        );
        final first = tester.getRect(_faces.first);
        final last = tester.getRect(_faces.last);

        await tester.tapAt(first.topCenter - const Offset(0, 2));
        await tester.tapAt(last.bottomCenter + const Offset(0, 2));
        await tester.tapAt(first.centerLeft - const Offset(2, 0));

        expect(log, isEmpty);
      });

      testWidgets('a tap in the gap between two faces does nothing', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(score: 2, onChanged: log.add)),
        );
        final left = tester.getRect(_faces.at(0));

        await tester.tapAt(left.centerRight + const Offset(_gap / 2, 0));

        expect(log, isEmpty);
      });

      testWidgets('a medium face takes a tap anywhere in its 24 px square', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(size: WidgetSize.medium, onChanged: log.add)),
        );
        final box = tester.getRect(_faces.at(2));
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
        testWidgets('on ${platform.name} the tap box stays the drawn face', (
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
            tester.getRect(_faces.last).right -
                tester.getRect(_faces.first).left,
            24 * 5 + _gap * 4,
          );
          await tester.tapAt(tester.getRect(_faces.at(1)).center);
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

        await tester.tap(_faces.at(4));

        expect(log, [5]);
      });

      testWidgets('the medium size takes a tap', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_collecting(size: WidgetSize.medium, onChanged: log.add)),
        );

        await tester.tap(_faces.at(0));

        expect(log, [1]);
      });

      testWidgets('a custom size of 24 puts the faces in the Tab order', (
        tester,
      ) async {
        final before = _node('before');
        await tester.pumpWidget(
          _keyboardHost(
            _collecting(size: null, customSize: 24),
            before: before,
          ),
        );

        await _tabIn(tester, before);

        expect(_focusedIndex(tester), 0);
      });
    });

    group('moves and selects by keys', () {
      testWidgets(
        'Tab into a row at score 0 focuses the first face and picks none',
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
          expect(_checked(tester), everyElement(CheckedState.isFalse));
          handle.dispose();
        },
      );

      testWidgets('Tab into a row with the third face picked enters on it', (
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

      testWidgets('the Right arrow moves to the next face and picks it alone', (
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
        _expectPicked(_discs(tester), 4);
      });

      testWidgets('the Left arrow moves to the previous face and picks it', (
        tester,
      ) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.arrowLeft);

        expect(log, [2]);
        expect(_focusedIndex(tester), 1);
      });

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

      testWidgets('Space picks the focused face', (tester) async {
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

      testWidgets('Space on the picked face keeps the pick', (tester) async {
        final before = _node('before');
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_controlled(log, score: 3), before: before),
        );
        await _tabIn(tester, before);

        await _key(tester, LogicalKeyboardKey.space);

        expect(log, isEmpty);
      });

      testWidgets(
        'the ring shows on the focused face after a key and not after a '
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
          await mouse.addPointer(location: tester.getCenter(_faces.at(0)));
          await mouse.down(tester.getCenter(_faces.at(0)));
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
        expect(groups.single.getSemanticsData().label, 'How was it');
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
              StratumEmojiRating(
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
        await tester.pumpWidget(_host(const StratumEmojiRating(score: 2)));

        expect(tester.takeException(), isNull);
      });

      for (final (locale, names) in [
        (
          const Locale('en'),
          [
            'Very dissatisfied',
            'Dissatisfied',
            'Neutral',
            'Satisfied',
            'Very satisfied',
          ],
        ),
        (
          const Locale('th'),
          ['ไม่พอใจมาก', 'ไม่พอใจ', 'เฉย ๆ', 'พอใจ', 'พอใจมาก'],
        ),
      ]) {
        testWidgets('the faces read their feelings in ${locale.languageCode}', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_collecting(), locale: locale));

          expect(_radioNames(tester), names);
          handle.dispose();
        });
      }

      testWidgets('item labels replace the face names', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_collecting(itemLabels: const ['a', 'b', 'c', 'd', 'e'])),
        );

        expect(_radioNames(tester), ['a', 'b', 'c', 'd', 'e']);
        handle.dispose();
      });

      testWidgets('exactly one radio is checked, the picked face', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_collecting(score: 3)));

        expect(_checked(tester), [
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

        expect(_checked(tester), hasLength(5));
        expect(_checked(tester), everyElement(CheckedState.isFalse));
        handle.dispose();
      });
    });

    group('shows hover and press on one face', () {
      testWidgets('only the hovered face takes the hovered look', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 2)));
        final idle = _discs(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_faces.at(3)));
        await tester.pumpAndSettle();

        final discs = _discs(tester);
        expect(discs[3], isSameColorAs(_hovered(idle[3])));
        for (final i in [0, 1, 2, 4]) {
          expect(discs[i], isSameColorAs(idle[i]), reason: 'face $i');
        }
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
                score: 1,
                semanticLabel: 'How was it',
                onChanged: (_) {},
                customStyle: const StratumEmojiRatingCustomStyle(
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

          await mouse.moveTo(tester.getCenter(_faces.at(0)));
          await tester.pumpAndSettle();
          expect(_discs(tester)[0], isSameColorAs(_hovered(red)));
          expect(_discs(tester)[3], isSameColorAs(green));

          await mouse.moveTo(tester.getCenter(_faces.at(3)));
          await mouse.down(tester.getCenter(_faces.at(3)));
          await tester.pumpAndSettle();
          expect(_discs(tester)[3], isSameColorAs(_pressed(green)));
          expect(_discs(tester)[0], isSameColorAs(red));

          await mouse.up();
          await mouse.removePointer();
        },
      );

      testWidgets('a hovered picked face blends over the selected fill', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 4)));
        final idle = _discs(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_faces.at(3)));
        await tester.pumpAndSettle();

        final discs = _discs(tester);
        expect(discs[3], isSameColorAs(_hovered(_selectedDisc(fakeTheme))));
        for (final i in [0, 1, 2, 4]) {
          expect(discs[i], isSameColorAs(idle[i]), reason: 'face $i');
        }
        await mouse.removePointer();
      });

      testWidgets('only the pressed face takes the pressed look', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 2)));
        final idle = _discs(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(_faces.at(4)));

        await mouse.down(tester.getCenter(_faces.at(4)));
        await tester.pumpAndSettle();

        final discs = _discs(tester);
        expect(discs[4], isSameColorAs(_pressed(idle[4])));
        for (final i in [0, 1, 2, 3]) {
          expect(discs[i], isSameColorAs(idle[i]), reason: 'face $i');
        }
        await mouse.up();
        await tester.pumpAndSettle();
        expect(_discs(tester)[4], isNot(isSameColorAs(_pressed(idle[4]))));
        await mouse.removePointer();
      });

      testWidgets('the faces before the hovered one keep their look', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 1)));
        final idle = _discs(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_faces.at(4)));
        await tester.pumpAndSettle();

        expect(_discs(tester).take(4), orderedEquals(idle.take(4)));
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
        'a new pick moves each disc, stroke, and feature color along the sine '
        'curve over the fast duration',
        (tester) async {
          await tester.pumpWidget(_host(_collecting(score: 2), theme: slow));
          final strokeBefore = _strokes(tester)[2];

          await tester.pumpWidget(_host(_collecting(score: 3), theme: slow));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          // The theme's sine curve a quarter of the way through the duration.
          final along = slow.animation.fast.curve!.transform(0.25);
          expect(
            _discs(tester)[2],
            isSameColorAs(
              PremultipliedColorTween(
                begin: _unselectedDisc(slow),
                end: _selectedDisc(slow),
              ).transform(along)!,
              threshold: 0.01,
            ),
          );
          expect(
            _discs(tester)[1],
            isSameColorAs(
              PremultipliedColorTween(
                begin: _selectedDisc(slow),
                end: _unselectedDisc(slow),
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
          _expectPicked(_discs(tester), 3, slow);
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
              final begin = [for (final fill in _discs(tester)) lumaOf(fill)];

              await tester.pumpWidget(
                _host(_collecting(score: to), theme: theme),
              );
              final frames = <List<double>>[];
              for (var elapsed = 0; elapsed <= 400; elapsed += 16) {
                await tester.pump(
                  Duration(milliseconds: elapsed == 0 ? 0 : 16),
                );
                frames.add([for (final fill in _discs(tester)) lumaOf(fill)]);
              }
              await tester.pump(const Duration(milliseconds: 400));
              final end = [for (final fill in _discs(tester)) lumaOf(fill)];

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
                    reason: 'face $index luma ${frame[index]}',
                  );
                }
              }
            },
          );
        }
      }

      testWidgets('a new pick moves the feature color along the curve too', (
        tester,
      ) async {
        // The dark theme is the one whose two feature colors differ.
        final slowDark = motionTheme(
          fast: const Duration(milliseconds: 400),
          theme: defaultThemeSet.dark,
        );
        final plain = slowDark.color.misc.ratingEmojiParts;
        final picked = slowDark.color.misc.ratingEmojiSelectedParts;
        expect(plain, isNot(isSameColorAs(picked)));
        await tester.pumpWidget(_host(_collecting(score: 2), theme: slowDark));

        await tester.pumpWidget(_host(_collecting(score: 3), theme: slowDark));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final along = slowDark.animation.fast.curve!.transform(0.25);
        expect(
          _parts(tester)[2],
          isSameColorAs(
            PremultipliedColorTween(
              begin: plain,
              end: picked,
            ).transform(along)!,
            threshold: 0.01,
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(_parts(tester)[2], isSameColorAs(picked));
        expect(_parts(tester)[1], isSameColorAs(plain));
      });

      testWidgets('a hover moves the disc along the curve too', (tester) async {
        await tester.pumpWidget(_host(_collecting(score: 2), theme: slow));
        final idle = _discs(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);

        await mouse.moveTo(tester.getCenter(_faces.at(3)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          _discs(tester)[3],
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

            final settled = isSameColorAs(_selectedDisc(slow));
            expect(_discs(tester)[3], reduced ? settled : isNot(settled));
          },
        );
      }

      testWidgets('three picks within one duration settle on the last', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_collecting(score: 1), theme: slow));

        await tester.pumpWidget(_host(_collecting(score: 5), theme: slow));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpWidget(_host(_collecting(score: 2), theme: slow));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        _expectPicked(_discs(tester), 2, slow);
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

        await tester.tap(_faces.at(4), warnIfMissed: false);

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

        await tester.tap(_faces.at(4));
        await _tabIn(tester, before);

        expect(log, [5]);
        expect(_focusedIndex(tester), 1);
      });
    });

    group('accessibility gate', () {
      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_collecting(score: 4)));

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

      testWidgets('text scale: 2x text keeps the faces and shows no overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(_collecting(score: 4)),
          ),
        );

        expect(tester.takeException(), isNull);
        for (final rect in _rects(tester)) {
          expect(rect.size, const Size.square(40));
        }
      });

      for (final size in [WidgetSize.large, WidgetSize.medium]) {
        testWidgets(
          'target size: every ${size.name} face meets the 24 px guideline',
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
          expect(group.getSemanticsData().label, 'How was it');
          final radio = _radios(tester)[1].getSemanticsData();
          expect(radio.label, 'Dissatisfied');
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
                _collecting(score: 4),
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
        'color-only meaning: the picked radio and the five face shapes show '
        'under high contrast',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_highContrastHost(_collecting(score: 4)));

          expect(
            _checked(tester).where((state) => state == CheckedState.isTrue),
            hasLength(1),
          );
          final shapes = [
            for (final box in tester.renderObjectList(_faces))
              _coverage(_features(box), 40),
          ];
          expect(shapes.toSet(), hasLength(5));
          handle.dispose();
        },
      );

      testWidgets('pointer and drag: a tap alone picks a face, with no drag', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(_host(_collecting(onChanged: log.add)));

        await tester.tap(_faces.at(2));

        expect(log, [3]);
      });

      testWidgets(
        'mouse cursor: an enabled face shows the cursor of a plain ink well '
        'and a disabled one the forbidden cursor',
        (tester) async {
          final plain = await plainInkWellCursor(tester, _host);
          await tester.pumpWidget(
            _host(withCursorSentinel(_collecting(score: 2))),
          );
          expect(await cursorAt(tester, tester.getCenter(_faces.at(1))), plain);

          await tester.pumpWidget(
            _host(withCursorSentinel(_collecting(score: 2, disabled: true))),
          );
          expect(
            await cursorAt(tester, tester.getCenter(_faces.at(1))),
            SystemMouseCursors.forbidden,
          );
        },
      );

      testWidgets('theme look: the hovered disc follows the theme', (
        tester,
      ) async {
        Future<void> expectHoverOverIdle(StratumThemeData theme) async {
          await tester.pumpWidget(_host(_collecting(), theme: theme));
          await tester.pumpAndSettle();
          final idle = _discs(tester).first;
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(_faces.at(0)));
          await tester.pumpAndSettle();

          expect(_discs(tester).first, isSameColorAs(_hovered(idle, theme)));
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
