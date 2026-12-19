import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_group.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion_header.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

Finder get _group => find.byType(StratumAccordionGroup);
Finder get _rows => find.byType(StratumAccordion);
Finder get _headers => find.byType(AccordionHeader);

StratumColorTokens get _tokens => fakeTheme.color;

StratumAccordion _row(
  int number, {
  StratumAccordionStyle? style,
  WidgetSize? size,
  bool open = false,
}) => StratumAccordion.text(
  label: 'Question $number',
  content: 'Answer $number',
  helperText: 'Help $number',
  initiallyExpanded: open,
  style: style,
  size: size,
);

List<StratumAccordion> _rowsOf(int count, {bool open = false}) => [
  for (var number = 1; number <= count; number++) _row(number, open: open),
];

Widget _groupOf(
  List<StratumAccordion> children, {
  StratumAccordionStyle? style,
  WidgetSize? size,
}) => StratumAccordionGroup(style: style, size: size, children: children);

/// [child] on the page background of [theme], else the light theme: text
/// contrast reads against the surface an app paints behind the group.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under an app, so Tab reaches the focus traversal.
Widget _appHost(Widget child) =>
    MaterialApp(home: Material(child: themedHost(child)));

/// A widget test that runs on a desktop platform: the drawn lengths are the
/// desktop ones, since a phone grows the small header to its tap target.
void desktopTest(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await body(tester);
    });

/// The fill row [index] paints behind its header and body, null when none.
Color? _fillOf(WidgetTester tester, int index) {
  final row = _rows.at(index);
  final surface = find
      .descendant(of: row, matching: find.byType(DecoratedBox))
      .evaluate()
      .toSet();
  final header = find
      .descendant(of: _headers.at(index), matching: find.byType(DecoratedBox))
      .evaluate()
      .toSet();
  return surface
      .where((element) => !header.contains(element))
      .map((element) => (element.widget as DecoratedBox).decoration)
      .whereType<StyleDecoration>()
      .firstOrNull
      ?.color;
}

/// The border colors of every box in the group that paints a border.
List<Color> _borders(WidgetTester tester) => find
    .descendant(of: _group, matching: find.byType(DecoratedBox))
    .evaluate()
    .map((element) => (element.widget as DecoratedBox).decoration)
    .whereType<BoxDecoration>()
    .map((decoration) => decoration.border)
    .whereType<Border>()
    .map((border) => border.top.color)
    .toList();

/// The 1 px lines of [color] the group paints between its rows.
int _dividers(WidgetTester tester, Color color) => find
    .descendant(of: _group, matching: find.byType(DecoratedBox))
    .evaluate()
    .where((element) {
      final decoration = (element.widget as DecoratedBox).decoration;
      final box = element.renderObject! as RenderBox;
      return decoration is StyleDecoration &&
          box.size.height == 1 &&
          decoration.color?.toARGB32() == color.toARGB32();
    })
    .length;

/// The space between the bottom of row [index] and the top of the next.
double _gapAfter(WidgetTester tester, int index) =>
    tester.getTopLeft(_rows.at(index + 1)).dy -
    tester.getBottomLeft(_rows.at(index)).dy;

/// The index of the header whose focus node holds primary focus, else null.
int? _focusedHeader(WidgetTester tester) {
  for (var index = 0; index < _headers.evaluate().length; index++) {
    final focused = find.descendant(
      of: _headers.at(index),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Focus && (widget.focusNode?.hasPrimaryFocus ?? false),
      ),
    );
    if (focused.evaluate().isNotEmpty) return index;
  }
  return null;
}

void main() {
  group('StratumAccordionGroup rows', () {
    desktopTest('three children lay out as three rows in order', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_groupOf(_rowsOf(3))));
      expect(_rows, findsNWidgets(3));
      final tops = [
        for (var number = 1; number <= 3; number++)
          tester.getTopLeft(find.text('Question $number')).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(tops.toSet(), hasLength(3));
    });

    desktopTest('twenty children lay out as twenty rows', (tester) async {
      await tester.pumpWidget(
        themedHost(SingleChildScrollView(child: _groupOf(_rowsOf(20)))),
      );
      expect(_rows, findsNWidgets(20));
      expect(find.text('Question 20'), findsOneWidget);
    });

    desktopTest('an empty group lays out, holds no focus node, and throws '
        'nothing', (tester) async {
      await tester.pumpWidget(_appHost(_groupOf(const [])));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_group), Size.zero);
      final nodes = tester.widgetList<Focus>(
        find.descendant(of: _group, matching: find.byType(Focus)),
      );
      expect(nodes.where((focus) => focus.canRequestFocus), isEmpty);
    });
  });

  group('StratumAccordionGroup open state', () {
    desktopTest('opening row 1 then row 2 leaves both open', (tester) async {
      await tester.pumpWidget(themedHost(_groupOf(_rowsOf(3))));
      expect(find.text('Answer 1'), findsNothing);
      await tester.tap(find.text('Question 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Question 2'));
      await tester.pumpAndSettle();
      expect(find.text('Answer 1'), findsOneWidget);
      expect(find.text('Answer 2'), findsOneWidget);
      expect(find.text('Answer 3'), findsNothing);
    });
  });

  group('StratumAccordionGroup style and size', () {
    desktopTest('the group style and size win over a row that passes shaded '
        'and large', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _groupOf(
            [
              for (var number = 1; number <= 3; number++)
                _row(
                  number,
                  style: StratumAccordionStyle.shaded,
                  size: WidgetSize.large,
                ),
            ],
            style: StratumAccordionStyle.outline,
            size: WidgetSize.small,
          ),
        ),
      );
      for (var index = 0; index < 3; index++) {
        expect(tester.getSize(_headers.at(index)).height, 40);
        expect(
          _fillOf(tester, index),
          isSameColorAs(_tokens.background.control.input),
        );
      }
    });

    desktopTest('a group with no style draws a row that passes shaded as '
        'simple', (tester) async {
      await tester.pumpWidget(
        themedHost(_groupOf([_row(1, style: StratumAccordionStyle.shaded)])),
      );
      expect(_fillOf(tester, 0), isNull);
      expect(_borders(tester), isEmpty);
    });

    desktopTest('an outline group paints one outer border and a divider '
        'between rows and no border on a row', (tester) async {
      await tester.pumpWidget(
        themedHost(_groupOf(_rowsOf(3), style: StratumAccordionStyle.outline)),
      );
      final border = _tokens.border.defaults.normal;
      final borders = _borders(tester);
      expect(borders, hasLength(1));
      expect(borders.single, isSameColorAs(border));
      expect(_dividers(tester, border), 2);
      expect(_gapAfter(tester, 0), 1);
      expect(_gapAfter(tester, 1), 1);
    });

    desktopTest('a group rounds its outer box like a section of its size', (
      tester,
    ) async {
      Future<BorderRadiusGeometry?> radius(WidgetSize size) async {
        await tester.pumpWidget(
          themedHost(
            _groupOf(
              _rowsOf(2),
              style: StratumAccordionStyle.outline,
              size: size,
            ),
          ),
        );
        return find
            .descendant(of: _group, matching: find.byType(DecoratedBox))
            .evaluate()
            .map((element) => (element.widget as DecoratedBox).decoration)
            .whereType<BoxDecoration>()
            .firstWhere((decoration) => decoration.border != null)
            .borderRadius;
      }

      final large = await radius(WidgetSize.large);
      final radii = StratumTheme.of(tester.element(_group)).radius;
      expect(large, BorderRadius.circular(radii.md));
      expect(await radius(WidgetSize.small), BorderRadius.circular(radii.sm));
    });

    for (final (size, gap) in [
      (WidgetSize.large, 8.0),
      (WidgetSize.medium, 6.0),
      (WidgetSize.small, 4.0),
    ]) {
      desktopTest('a shaded ${size.name} group separates rows by $gap px', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _groupOf(
              _rowsOf(3),
              style: StratumAccordionStyle.shaded,
              size: size,
            ),
          ),
        );
        expect(_gapAfter(tester, 0), gap);
        expect(_gapAfter(tester, 1), gap);
        expect(_borders(tester), hasLength(3));
      });
    }

    desktopTest('a simple group separates rows by 1 px and paints no line', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_groupOf(_rowsOf(3), style: StratumAccordionStyle.simple)),
      );
      expect(_gapAfter(tester, 0), 1);
      expect(_gapAfter(tester, 1), 1);
      expect(_borders(tester), isEmpty);
    });

    desktopTest('no size draws every row large under the bundled theme, whose '
        'default is medium', (tester) async {
      await tester.pumpWidget(
        themedHost(_groupOf(_rowsOf(2)), theme: defaultThemeSet.light),
      );
      expect(tester.getSize(_headers.at(0)).height, 66);
      expect(tester.getSize(_headers.at(1)).height, 66);
    });

    for (final (from, to) in [
      (StratumAccordionStyle.simple, StratumAccordionStyle.outline),
      (StratumAccordionStyle.outline, StratumAccordionStyle.shaded),
      (StratumAccordionStyle.shaded, StratumAccordionStyle.simple),
    ]) {
      desktopTest('a group that changes style from ${from.name} to '
          '${to.name} keeps the open state of every unkeyed row', (
        tester,
      ) async {
        Widget host(StratumAccordionStyle style) =>
            themedHost(_groupOf(_rowsOf(3), style: style));
        await tester.pumpWidget(host(from));
        await tester.tap(find.text('Question 2'));
        await tester.pumpAndSettle();
        expect(find.text('Answer 2'), findsOneWidget);
        await tester.pumpWidget(host(to));
        await tester.pumpAndSettle();
        expect(find.text('Answer 2'), findsOneWidget);
        expect(find.text('Answer 1'), findsNothing);
        expect(find.text('Answer 3'), findsNothing);
      });
    }

    desktopTest('a row own customWidth and customHeight are ignored under a '
        'group, as its style and size are', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 300,
            child: StratumAccordionGroup(
              style: StratumAccordionStyle.outline,
              size: WidgetSize.small,
              children: [
                StratumAccordion.text(
                  label: 'Question 1',
                  content: 'Answer 1',
                  helperText: 'Help 1',
                  customWidth: 120,
                  customHeight: 90,
                ),
                StratumAccordion.text(
                  label: 'Question 2',
                  content: 'Answer 2',
                  helperText: 'Help 2',
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(_rows.at(0)).width, 300);
      expect(tester.getSize(_headers.at(0)).height, 40);
      expect(tester.getSize(_headers.at(1)).height, 40);
    });

    desktopTest('a group of three small rows is 122 px tall', (tester) async {
      await tester.pumpWidget(
        themedHost(_groupOf(_rowsOf(3), size: WidgetSize.small)),
      );
      expect(tester.getSize(_group).height, 122);
    });

    desktopTest('a custom width sets the group width and a custom height '
        'picks the size of every row', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumAccordionGroup(
            customWidth: 240,
            customHeight: 52,
            children: _rowsOf(2),
          ),
        ),
      );
      expect(tester.getSize(_group).width, 240);
      expect(tester.getSize(_headers.at(0)).height, 52);
      expect(tester.getSize(_headers.at(1)).height, 52);
    });

    desktopTest('a size the design does not draw fails an assertion', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_groupOf(_rowsOf(1), size: WidgetSize.huge)),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });
  });

  group('StratumAccordionGroup accessibility gate', () {
    testWidgets('keyboard and focus: Tab moves header to header in row order, '
        'entering an open body before the next header', (tester) async {
      final inside = FocusNode();
      addTearDown(inside.dispose);
      await tester.pumpWidget(
        _appHost(
          SizedBox(
            width: 300,
            child: StratumAccordionGroup(
              children: [
                StratumAccordion(
                  label: 'Question 1',
                  body: Focus(
                    focusNode: inside,
                    child: const SizedBox(width: 40, height: 48),
                  ),
                  initiallyExpanded: true,
                ),
                _row(2),
                _row(3),
              ],
            ),
          ),
        ),
      );
      final order = <Object?>[];
      for (var press = 0; press < 4; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        order.add(inside.hasPrimaryFocus ? 'body' : _focusedHeader(tester));
      }
      expect(order, [0, 'body', 1, 2]);
    });

    desktopTest('keyboard and focus: Enter on a focused header opens its row '
        'only', (tester) async {
      await tester.pumpWidget(_appHost(_groupOf(_rowsOf(3))));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Answer 2'), findsOneWidget);
      expect(find.text('Answer 1'), findsNothing);
      expect(find.text('Answer 3'), findsNothing);
      expect(_focusedHeader(tester), 1);
    });

    desktopTest('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _groupOf(
              _rowsOf(3, open: true),
              style: StratumAccordionStyle.outline,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final (axis, width, height) in <(String, double?, double?)>[
      ('customWidth', 240, null),
      ('customHeight', null, 52),
    ]) {
      desktopTest('text scale: twice the text size at a $axis shows no '
          'overflow', (tester) async {
        tester.view
          ..physicalSize = const Size(800, 2400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              StratumAccordionGroup(
                style: StratumAccordionStyle.outline,
                customWidth: width,
                customHeight: height,
                children: _rowsOf(3, open: true),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    desktopTest('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_groupOf(_rowsOf(3, open: true))));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    desktopTest('screen reader: a row header reads as a button with its '
        'label and state, unchanged by the group', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_groupOf(_rowsOf(2))));
      for (var index = 0; index < 2; index++) {
        expect(
          tester.getSemantics(find.byType(StratumInkWell).at(index)),
          matchesSemantics(
            isButton: true,
            label: 'Question ${index + 1}',
            value: 'Collapsed',
            hasExpandedState: true,
            isExpanded: false,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      handle.dispose();
    });

    desktopTest('contrast in every theme: text contrast and labeled tap '
        'targets pass in every bundled theme and style', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        for (final style in StratumAccordionStyle.values) {
          await tester.pumpWidget(
            _pageHost(
              _groupOf(_rowsOf(3, open: true), style: style),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
      }
      handle.dispose();
    });

    desktopTest('a disabled group takes every row out of Tab and ignores '
        'taps', (tester) async {
      await tester.pumpWidget(
        _appHost(StratumAccordionGroup(disabled: true, children: _rowsOf(3))),
      );
      await tester.tap(find.text('Question 1'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Answer 1'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusedHeader(tester), isNull);
    });

    for (final (name, ancestor) in <(String, Widget Function(Widget))>[
      (
        'opacity: 1',
        (child) => StratumDisabled(disabled: true, opacity: 1, child: child),
      ),
      (
        'dims: false',
        (child) => StratumDisabled(disabled: true, dims: false, child: child),
      ),
    ]) {
      desktopTest('an enabled group under a StratumDisabled ancestor with '
          '$name draws its normal look and refuses a toggle', (tester) async {
        await tester.pumpWidget(
          themedHost(
            ancestor(
              StratumAccordionGroup(children: [_row(1), _row(2, open: true)]),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final finder in [
          find.text('Question 1'),
          find.text('Question 2'),
          find.text('Answer 2'),
          find.byType(StratumCaret).first,
        ]) {
          var product = 1.0;
          for (final element
              in find
                  .ancestor(of: finder, matching: find.byType(Opacity))
                  .evaluate()) {
            product *= (element.widget as Opacity).opacity;
          }
          for (final element
              in find
                  .ancestor(of: finder, matching: find.byType(AnimatedOpacity))
                  .evaluate()) {
            product *= (element.widget as AnimatedOpacity).opacity;
          }
          expect(product, closeTo(1, 0.001));
        }
        await tester.tap(find.text('Question 1'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Answer 1'), findsNothing);
      });
    }

    desktopTest('a disabled group fades once at the group, and each row shows '
        'the theme disabled opacity, not its square', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumAccordionGroup(
            disabled: true,
            children: [_row(1, open: true)],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final dim = StratumThemeApplication.of(tester.element(_group))
          .opacity
          .disabled;
      for (final finder in [
        find.text('Question 1'),
        find.text('Help 1'),
        find.byType(StratumCaret),
        find.text('Answer 1'),
      ]) {
        var product = 1.0;
        for (final element
            in find
                .ancestor(of: finder, matching: find.byType(Opacity))
                .evaluate()) {
          product *= (element.widget as Opacity).opacity;
        }
        for (final element
            in find
                .ancestor(of: finder, matching: find.byType(AnimatedOpacity))
                .evaluate()) {
          product *= (element.widget as AnimatedOpacity).opacity;
        }
        expect(product, closeTo(dim, 0.001));
      }
    });

    desktopTest('a disabled group under a StratumDisabled ancestor draws each '
        'row part at the ancestor fade alone', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: StratumAccordionGroup(
              disabled: true,
              children: [_row(1, open: true)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final dim = StratumThemeApplication.of(tester.element(_group))
          .opacity
          .disabled;
      for (final finder in [
        find.text('Question 1'),
        find.text('Help 1'),
        find.byType(StratumCaret),
        find.text('Answer 1'),
      ]) {
        var product = 1.0;
        for (final element
            in find
                .ancestor(of: finder, matching: find.byType(Opacity))
                .evaluate()) {
          product *= (element.widget as Opacity).opacity;
        }
        for (final element
            in find
                .ancestor(of: finder, matching: find.byType(AnimatedOpacity))
                .evaluate()) {
          product *= (element.widget as AnimatedOpacity).opacity;
        }
        expect(product, closeTo(dim, 0.001));
      }
    });

    desktopTest('a section in the body of a disabled group row shows the '
        'theme disabled opacity once', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumAccordionGroup(
            disabled: true,
            children: [
              StratumAccordion(
                label: 'Outer',
                initiallyExpanded: true,
                body: StratumAccordion(label: 'Inner', body: SizedBox()),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final dim = StratumThemeApplication.of(tester.element(_group))
          .opacity
          .disabled;
      var product = 1.0;
      for (final element
          in find
              .ancestor(of: find.text('Inner'), matching: find.byType(Opacity))
              .evaluate()) {
        product *= (element.widget as Opacity).opacity;
      }
      for (final element
          in find
              .ancestor(
                of: find.text('Inner'),
                matching: find.byType(AnimatedOpacity),
              )
              .evaluate()) {
        product *= (element.widget as AnimatedOpacity).opacity;
      }
      expect(product, closeTo(dim, 0.001));
    });

    desktopTest('a group row body holding an accordion leaves that accordion '
        'its own style and border', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumAccordionGroup(
            style: StratumAccordionStyle.outline,
            children: [
              StratumAccordion(
                label: 'Outer',
                initiallyExpanded: true,
                body: StratumAccordion(
                  label: 'Inner',
                  style: StratumAccordionStyle.shaded,
                  body: SizedBox(),
                ),
              ),
            ],
          ),
        ),
      );
      final inner = find.byWidgetPredicate(
        (widget) => widget is StratumAccordion && widget.label == 'Inner',
      );
      final fill = find
          .descendant(of: inner, matching: find.byType(DecoratedBox))
          .evaluate()
          .map((element) => (element.widget as DecoratedBox).decoration)
          .whereType<StyleDecoration>()
          .map((decoration) => decoration.color)
          .nonNulls;
      expect(
        fill.any(
          (color) =>
              color.toARGB32() == _tokens.button.shaded.normal.toARGB32(),
        ),
        isTrue,
      );
      final borders = find
          .descendant(of: inner, matching: find.byType(DecoratedBox))
          .evaluate()
          .map((element) => (element.widget as DecoratedBox).decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.border != null);
      expect(borders, isNotEmpty);
    });

    desktopTest('a dark group draws dark dividers', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: StratumAccordionGroup(
                style: StratumAccordionStyle.outline,
                themeMode: ThemeMode.dark,
                children: _rowsOf(2),
              ),
            ),
          ),
        ),
      );
      final dark = defaultThemeSet.dark!.color.border.defaults.normal;
      expect(_borders(tester).single, isSameColorAs(dark));
      expect(_dividers(tester, dark), 1);
    });

    desktopTest('theme look: the outline border differs between the light '
        'and dark themes', (tester) async {
      Future<Color> border(StratumThemeData theme) async {
        await tester.pumpWidget(
          _pageHost(
            _groupOf(_rowsOf(2), style: StratumAccordionStyle.outline),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        return _borders(tester).single;
      }

      final light = await border(defaultThemeSet.light);
      final dark = await border(defaultThemeSet.dark!);
      expect(light, isNot(isSameColorAs(dark)));
    });
  });
}
