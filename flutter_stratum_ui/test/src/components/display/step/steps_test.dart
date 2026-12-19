import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_steps_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps_scope.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _stepCount = 3;

/// The width every horizontal case gives the steps, so each column is
/// `_horizontalWidth / _stepCount` wide.
const _horizontalWidth = 600.0;

const double _columnWidth = _horizontalWidth / _stepCount;

const _verticalWidth = 240.0;

/// The space between a mark and its connector, and between the connector and
/// the next step, read from the theme the pumped tree runs under.
double _lineGapOf(WidgetTester tester) =>
    StratumTheme.of(tester.element(_marks.first)).space.xs5;

const Key _markKey = ValueKey('step-mark');
const Key _connectorKey = ValueKey('step-connector');

Finder get _marks => find.byKey(_markKey);
Finder get _connectors => find.byKey(_connectorKey);

/// The title of step [index], counting from 1.
Finder _title(int index) => find.text('Step $index');

/// The drawn pair the layout cases run at: the number look of the large size.
const (WidgetSize, StratumStepStyle) _largeNumber = (
  WidgetSize.large,
  StratumStepStyle.number,
);

Widget _steps({
  required Axis axis,
  int count = _stepCount,
  (WidgetSize, StratumStepStyle) pair = _largeNumber,
}) => themedHost(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: axis == Axis.horizontal ? _horizontalWidth : _verticalWidth,
      child: StratumSteps(
        axis: axis,
        size: pair.$1,
        style: pair.$2,
        steps: [for (var i = 1; i <= count; i++) StratumStep(title: 'Step $i')],
      ),
    ),
  ),
);

Rect _rect(WidgetTester tester, Finder finder, [int index = 0]) =>
    tester.getRect(finder.at(index));

/// What one mark and the connector after it draw, read from the pumped tree.
class _Drawn {
  const new({this.fill, this.ring, required this.ink, this.connector});

  final Color? fill;
  final Color? ring;
  final Color? ink;
  final Color? connector;
}

_Drawn _drawnBy(WidgetTester tester, [int index = 0]) {
  final marks = find.descendant(
    of: _marks.at(index),
    matching: find.byType(DecoratedBox),
  );
  final badged = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.descendant(
            of: _marks.at(index),
            matching: find.byKey(const ValueKey('step-badge')),
          ),
          matching: find.byType(DecoratedBox),
        ),
      )
      .toSet();
  final decorations = tester
      .widgetList<DecoratedBox>(marks)
      .map((box) => box.decoration);
  final markDecorations = tester
      .widgetList<DecoratedBox>(marks)
      .where((box) => !badged.contains(box))
      .map((box) => box.decoration);
  final icons = find.descendant(
    of: _marks.at(index),
    matching: find.byType(Icon),
  );
  final Color? ink;
  if (icons.evaluate().isNotEmpty) {
    ink =
        tester.widget<Icon>(icons.first).color ??
        IconTheme.of(tester.element(icons.first)).color;
  } else {
    final texts = find.descendant(
      of: _marks.at(index),
      matching: find.byType(Text),
    );
    ink = texts.evaluate().isEmpty
        ? null
        : tester.widget<Text>(texts.first).style?.color;
  }
  final connectors = index < _connectors.evaluate().length
      ? tester.widgetList<DecoratedBox>(
          find.descendant(
            of: _connectors.at(index),
            matching: find.byType(DecoratedBox),
          ),
        )
      : const <DecoratedBox>[];
  return _Drawn(
    fill: markDecorations
        .whereType<StyleDecoration>()
        .map((decoration) => decoration.color)
        .firstOrNull,
    ring: decorations
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.border)
        .nonNulls
        .map((border) => (border as Border).top.color)
        .firstOrNull,
    ink: ink,
    connector: connectors
        .map((box) => box.decoration)
        .whereType<StyleDecoration>()
        .map((decoration) => decoration.color)
        .firstOrNull,
  );
}

/// The theme level the change-motion cases run on, apart from the fake
/// theme's so a duration the code hard-codes cannot pass.
const _normalDuration = Duration(milliseconds: 400);

const _oneMillisecond = Duration(milliseconds: 1);

/// What the outgoing mark of a switcher needs after the incoming one is
/// opaque to leave the tree; a spinner mark keeps `pumpAndSettle` waiting.
const _outgoingSlack = Duration(milliseconds: 50);

/// One change a step can show: the step before it and the step after it.
class _StepChange {
  const new(this.name, this.before, this.after);

  final String name;
  final StratumStep before;
  final StratumStep after;
}

void _press() {}

const _pressChanges = <_StepChange>[
  _StepChange(
    'gains onPressed',
    StratumStep(title: 'Step 1'),
    StratumStep(
      title: 'Step 1',
      status: StratumStepStatus.completed,
      onPressed: _press,
    ),
  ),
  _StepChange(
    'loses onPressed',
    StratumStep(
      title: 'Step 1',
      status: StratumStepStatus.completed,
      onPressed: _press,
    ),
    StratumStep(title: 'Step 1'),
  ),
];

const _stepChanges = <_StepChange>[
  _StepChange(
    'status',
    StratumStep(title: 'Step 1'),
    StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
  ),
  _StepChange(
    'loading',
    StratumStep(title: 'Step 1'),
    StratumStep(title: 'Step 1', loading: true),
  ),
  _StepChange(
    'feedback',
    StratumStep(title: 'Step 1'),
    StratumStep(title: 'Step 1', feedbackState: FeedbackState.negative),
  ),
];

Widget _changing(
  List<StratumStep> steps, {
  bool reduceMotion = false,
  Axis axis = Axis.vertical,
  StratumThemeData? theme,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: themedHost(
    theme: motionTheme(normal: _normalDuration, theme: theme),
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: _verticalWidth,
        child: StratumSteps(
          axis: axis,
          size: WidgetSize.large,
          style: StratumStepStyle.number,
          steps: steps,
        ),
      ),
    ),
  ),
);

/// The marks of the first step: two while its mark crossfades.
Finder get _firstMarks =>
    find.descendant(of: find.byType(StratumStep).first, matching: _marks);

/// How opaque the fade around the [index]th mark of the first step is.
double _fadeOf(WidgetTester tester, int index) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: _firstMarks.at(index),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

/// Pumps [widget], then a second long enough for the marks and connectors
/// it changes to finish fading, which a spinner mark keeps `pumpAndSettle`
/// from waiting for.
Future<void> _show(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump(const Duration(seconds: 1));
}

const _everyDrawnPair = <(WidgetSize, StratumStepStyle)>[
  (WidgetSize.large, StratumStepStyle.number),
  (WidgetSize.large, StratumStepStyle.icon),
  (WidgetSize.medium, StratumStepStyle.icon),
  (WidgetSize.medium, StratumStepStyle.dot),
  (WidgetSize.small, StratumStepStyle.dot),
  (WidgetSize.small, StratumStepStyle.icon),
];

/// One size and style pair Figma draws, with the lengths it draws.
class _DrawnPair {
  const new({
    required this.size,
    required this.style,
    required this.side,
    required this.gap,
    required this.markGap,
    required this.rowGap,
    this.textInset = 0,
    required this.description,
  });

  final WidgetSize size;
  final StratumStepStyle style;

  /// The side of the mark.
  final double side;

  /// The gap between the text rows.
  final double gap;

  /// The distance from the mark column to the text column on the vertical
  /// axis.
  final double markGap;

  /// The distance from the mark row to the text under it on the horizontal
  /// axis.
  final double rowGap;

  /// The space above the first text row on the vertical axis.
  final double textInset;

  /// The font type and size of the description.
  final (FontType, FontSize) description;
}

/// The semantics node of the list a [StratumSteps] draws.
Finder get _listNode => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics && widget.properties.role == SemanticsRole.list,
);

/// The semantics node of the [index]th step's list item.
Finder _itemNode(int index) => find
    .byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.role == SemanticsRole.listItem,
    )
    .at(index);

/// The contrast ratio of [ink] over the opaque [under].
double _contrast(Color ink, Color under) {
  final a = Color.alphaBlend(ink, under).computeLuminance();
  final b = under.computeLuminance();
  return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}

const _textMinimum = 4.5;

const _markMinimum = 3.0;

/// The pairs each bundled theme keeps below their minimum, as they stand in
/// Figma's colors, keyed by the part and its token pair:
///
/// - `warning disc ink`: the on-color ink on the warning disc of the large
///   size, in the icon and number styles.
/// - `subtitle text`: `text.defaults.secondary` on the page.
/// - `incomplete ring` and `incomplete dot fill`: `border.defaults.normal`.
/// - `incomplete bare icon`: `icon.defaults.tertiary` at the medium and small
///   sizes, in the light and dark themes; both high-contrast themes raise it.
/// - `completed disc ink`: `icon.defaults.primaryOnColor` on
///   `icon.color.brand`.
///
/// A pair that now passes fails the test until it leaves this list.
const _acceptedGaps = <String, Set<String>>{
  'light': {
    'warning disc ink',
    'subtitle text',
    'incomplete ring',
    'incomplete dot fill',
    'incomplete bare icon',
  },
  'dark': {
    'warning disc ink',
    'incomplete ring',
    'incomplete dot fill',
    'incomplete bare icon',
    'completed disc ink',
  },
  'high contrast light': {
    'warning disc ink',
    'incomplete ring',
    'incomplete dot fill',
  },
  'high contrast dark': {
    'warning disc ink',
    'incomplete ring',
    'incomplete dot fill',
    'completed disc ink',
  },
};

/// Presses nothing; gives a step a tap surface.
void _pressed() {}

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

/// The painted pairs of the pumped steps that fall below their minimum, as
/// the part and its token pair mapped to the first ratio seen.
///
/// Text is read against [page] at the text minimum; a mark's ink against its
/// disc, else [page]; its ring and a dot's fill against [page], at the mark
/// minimum. A text with no color is a pair of its own. A disabled or loading
/// step is inactive and skipped.
Map<String, String> _lowContrast(
  WidgetTester tester,
  List<StratumStep> steps, {
  required WidgetSize size,
  required StratumStepStyle style,
  required Color page,
}) {
  final low = <String, String>{};
  void check(String part, Color? ink, Color under, double minimum) {
    if (ink == null) return;
    final ratio = _contrast(ink, Color.alphaBlend(under, page));
    if (ratio < minimum) low.putIfAbsent(part, () => '$ratio');
  }

  for (var i = 0; i < steps.length; i++) {
    final step = steps[i];
    if (step.status == StratumStepStatus.disabled || step.loading) continue;
    for (final text in [step.subtitle, step.title, step.description].nonNulls) {
      final color = tester.widget<Text>(find.text(text)).style?.color;
      final part = text == step.subtitle ? 'subtitle text' : 'title text';
      if (color == null) low.putIfAbsent('$part with no color', () => text);
      check(part, color, page, _textMinimum);
    }
    final drawn = _drawnBy(tester, i);
    final isIncomplete = step.status == StratumStepStatus.incomplete;
    final inkPart =
        step.feedbackState == FeedbackState.warning && size >= WidgetSize.large
        ? 'warning disc ink'
        : step.status == StratumStepStatus.completed && drawn.fill != null
        ? 'completed disc ink'
        : isIncomplete && drawn.fill == null
        ? 'incomplete bare icon'
        : 'mark ink';
    check(inkPart, drawn.ink, drawn.fill ?? page, _markMinimum);
    check(
      isIncomplete ? 'incomplete ring' : 'mark ring',
      drawn.ring,
      page,
      _markMinimum,
    );
    if (style == StratumStepStyle.dot) {
      check('incomplete dot fill', drawn.fill, page, _markMinimum);
    }
    final badge = find.descendant(
      of: find.byType(StratumStep).at(i),
      matching: find.byKey(const ValueKey('step-badge')),
    );
    if (style == StratumStepStyle.icon && badge.evaluate().isNotEmpty) {
      final ring = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: badge, matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration)
          .whereType<StyleDecoration>()
          .map((decoration) => decoration.color)
          .firstOrNull;
      final checkInk = tester
          .widget<Icon>(find.descendant(of: badge, matching: find.byType(Icon)))
          .color;
      expect(ring, isNotNull, reason: 'the badge ring paints a style color');
      check('badge check', checkInk, ring!, _markMinimum);
    }
  }
  return low;
}

void main() {
  group('StratumSteps', () {
    testWidgets('steps lay out along the axis: horizontal', (tester) async {
      await tester.pumpWidget(_steps(axis: Axis.horizontal));

      expect(_marks, findsNWidgets(_stepCount));
      for (var i = 0; i < _stepCount; i++) {
        // Equal-width columns: each title starts at its column's edge.
        expect(
          tester.getTopLeft(_title(i + 1)).dx,
          closeTo(_columnWidth * i, 0.01),
          reason: 'title ${i + 1}',
        );
        // The mark sits in its own column, on the same line as the others.
        final mark = _rect(tester, _marks, i);
        expect(mark.left, greaterThanOrEqualTo(_columnWidth * i));
        expect(mark.right, lessThanOrEqualTo(_columnWidth * (i + 1)));
        expect(mark.top, _rect(tester, _marks).top);
      }
    });

    testWidgets('steps lay out along the axis: horizontal connectors', (
      tester,
    ) async {
      await tester.pumpWidget(_steps(axis: Axis.horizontal));

      // One connector between each pair of marks, none after the last.
      expect(_connectors, findsNWidgets(_stepCount - 1));
      for (var i = 0; i < _stepCount - 1; i++) {
        final connector = _rect(tester, _connectors, i);
        final mark = _rect(tester, _marks, i);
        final nextMark = _rect(tester, _marks, i + 1);
        expect(connector.left, greaterThanOrEqualTo(mark.right));
        expect(connector.right, lessThanOrEqualTo(nextMark.left));
        expect(connector.width, greaterThan(0));
        expect(connector.center.dy, closeTo(mark.center.dy, 0.01));
        expect(connector.height, lessThan(mark.height));
      }
    });

    testWidgets('steps lay out along the axis: vertical', (tester) async {
      await tester.pumpWidget(_steps(axis: Axis.vertical));

      expect(_marks, findsNWidgets(_stepCount));
      final firstMark = _rect(tester, _marks);
      for (var i = 0; i < _stepCount; i++) {
        final mark = _rect(tester, _marks, i);
        // Marks share one column and stack top to bottom.
        expect(mark.left, firstMark.left);
        if (i > 0) {
          expect(mark.top, greaterThan(_rect(tester, _marks, i - 1).bottom));
        }
        // The title sits beside its mark, in the column after it.
        expect(
          tester.getTopLeft(_title(i + 1)).dx,
          greaterThanOrEqualTo(mark.right),
        );
        expect(tester.getTopLeft(_title(i + 1)).dy, closeTo(mark.top, 8));
      }
    });

    testWidgets('steps lay out along the axis: vertical connectors', (
      tester,
    ) async {
      await tester.pumpWidget(_steps(axis: Axis.vertical));

      // The connector runs down the mark column, between marks only.
      expect(_connectors, findsNWidgets(_stepCount - 1));
      for (var i = 0; i < _stepCount - 1; i++) {
        final connector = _rect(tester, _connectors, i);
        final mark = _rect(tester, _marks, i);
        final nextMark = _rect(tester, _marks, i + 1);
        expect(connector.top, closeTo(mark.bottom + _lineGapOf(tester), 0.01));
        expect(
          connector.bottom,
          closeTo(nextMark.top - _lineGapOf(tester), 0.01),
        );
        expect(connector.center.dx, closeTo(mark.center.dx, 0.01));
        expect(connector.width, lessThan(mark.width));
      }
    });

    testWidgets('a vertical connector grows with its step', (tester) async {
      Future<Rect> firstConnector({required double width}) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: const StratumSteps(
                  axis: Axis.vertical,
                  size: WidgetSize.large,
                  style: StratumStepStyle.number,
                  steps: [
                    StratumStep(
                      title:
                          'A long step title that wraps onto several lines '
                          'when the column is narrow',
                    ),
                    StratumStep(title: 'Next'),
                  ],
                ),
              ),
            ),
          ),
        );
        final connector = _rect(tester, _connectors);
        expect(
          connector.bottom,
          closeTo(_rect(tester, _marks, 1).top - _lineGapOf(tester), 0.01),
        );
        return connector;
      }

      final wide = await firstConnector(width: 600);
      final narrow = await firstConnector(width: 120);

      expect(narrow.height, greaterThan(wide.height));
    });

    group('content', () {
      const contentKey = ValueKey('step-content');

      Widget host(Axis axis, {double contentHeight = 40}) => themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: axis == Axis.horizontal ? _horizontalWidth : _verticalWidth,
            child: StratumSteps(
              axis: axis,
              size: WidgetSize.large,
              style: StratumStepStyle.number,
              steps: [
                StratumStep(
                  title: 'Step 1',
                  description: 'About step 1',
                  content: SizedBox(key: contentKey, height: contentHeight),
                ),
                const StratumStep(title: 'Step 2'),
              ],
            ),
          ),
        ),
      );

      for (final axis in Axis.values) {
        testWidgets('content shows under the step text: ${axis.name}', (
          tester,
        ) async {
          await tester.pumpWidget(host(axis));

          final content = tester.getRect(find.byKey(contentKey));
          final step = tester.getRect(find.byType(StratumStep).first);
          final description = tester.getRect(find.text('About step 1'));
          final space = StratumTheme.of(tester.element(_marks.first)).space;
          final gap = StratumStepsMetrics.of(
            WidgetSize.large,
            StratumStepStyle.number,
          ).textGap;
          expect(content.top, closeTo(description.bottom + gap, 0.01));
          expect(content.left, description.left);
          expect(
            content.right,
            closeTo(
              axis == Axis.horizontal ? step.right - space.lg : step.right,
              0.01,
            ),
          );
        });
      }

      testWidgets('a vertical connector keeps filling a tall content', (
        tester,
      ) async {
        await tester.pumpWidget(host(Axis.vertical, contentHeight: 200));

        final connector = _rect(tester, _connectors);
        expect(connector.height, greaterThan(200));
        expect(
          connector.bottom,
          closeTo(_rect(tester, _marks, 1).top - _lineGapOf(tester), 0.01),
        );
      });
    });

    for (final axis in Axis.values) {
      testWidgets('single step draws no connector: ${axis.name}', (
        tester,
      ) async {
        await tester.pumpWidget(_steps(axis: axis, count: 1));

        expect(_marks, findsOneWidget);
        expect(_connectors, findsNothing);
      });
    }

    for (final axis in Axis.values) {
      for (final (size, style) in _everyDrawnPair) {
        testWidgets('connectors stop before the last step: '
            '${axis.name} ${size.name} ${style.name}', (tester) async {
          const count = 4;
          await tester.pumpWidget(
            _steps(axis: axis, count: count, pair: (size, style)),
          );

          expect(_marks, findsNWidgets(count));
          expect(_connectors, findsNWidgets(count - 1));
          // Each connector sits between its own mark and the next one.
          for (var i = 0; i < count - 1; i++) {
            final connector = _rect(tester, _connectors, i);
            final before = _rect(tester, _marks, i);
            final after = _rect(tester, _marks, i + 1);
            if (axis == Axis.horizontal) {
              expect(connector.left, greaterThanOrEqualTo(before.right));
              expect(connector.right, lessThanOrEqualTo(after.left));
            } else {
              expect(connector.top, greaterThanOrEqualTo(before.bottom));
              expect(connector.bottom, lessThanOrEqualTo(after.top));
            }
          }
        });
      }
    }

    testWidgets('switching the axis keeps the same steps', (tester) async {
      await tester.pumpWidget(_steps(axis: Axis.horizontal));
      expect(_title(1), findsOneWidget);

      await tester.pumpWidget(_steps(axis: Axis.vertical));

      expect(_title(1), findsOneWidget);
      expect(_title(3), findsOneWidget);
    });

    testWidgets('wrapped text grows the row', (tester) async {
      Widget host(double scale) => themedHost(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: const Align(
            alignment: Alignment.topLeft,
            child: SingleChildScrollView(
              child: SizedBox(
                width: 240,
                child: StratumSteps(
                  size: WidgetSize.large,
                  style: StratumStepStyle.number,
                  steps: [
                    StratumStep(title: 'Shipping address and contact'),
                    StratumStep(title: 'Payment'),
                    StratumStep(title: 'Review'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(host(1));
      final normal = tester.getSize(find.byType(StratumSteps));
      await tester.pumpWidget(host(2));
      final scaled = tester.getSize(find.byType(StratumSteps));

      expect(tester.takeException(), isNull);
      expect(scaled.width, 240);
      expect(scaled.height, greaterThan(normal.height));
      // A bare height compare passes on one scaled line; the long title has to
      // take more than a line.
      expect(
        tester.getSize(find.text('Shipping address and contact')).height,
        greaterThan(tester.getSize(find.text('Payment')).height),
      );
      final marks = [for (var i = 0; i < 3; i++) _rect(tester, _marks, i)];
      expect(marks[1].left, greaterThan(marks[0].right));
      expect(marks[2].left, greaterThan(marks[1].right));
      expect(marks[0].top, marks[1].top);
      expect(marks[1].top, marks[2].top);
    });

    testWidgets('axis never switches by itself', (tester) async {
      for (final width in [120.0, 240.0, 900.0]) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: const StratumSteps(
                  size: WidgetSize.large,
                  style: StratumStepStyle.number,
                  steps: [
                    StratumStep(title: 'One'),
                    StratumStep(title: 'Two'),
                    StratumStep(title: 'Three'),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(
          _rect(tester, _marks, 0).top,
          _rect(tester, _marks, 2).top,
          reason: 'horizontal at $width',
        );
      }
    });

    testWidgets('steps run from the start side in right-to-left', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.number,
              steps: [
                StratumStep(title: 'Step 1'),
                StratumStep(title: 'Step 2'),
                StratumStep(title: 'Step 3'),
              ],
            ),
          ),
          textDirection: TextDirection.rtl,
        ),
      );

      final marks = [
        for (var i = 0; i < _stepCount; i++) _rect(tester, _marks, i),
      ];
      for (var i = 0; i < _stepCount - 1; i++) {
        expect(marks[i].left, greaterThan(marks[i + 1].right));
        final connector = _rect(tester, _connectors, i);
        expect(connector.right, lessThanOrEqualTo(marks[i].left));
        expect(connector.left, greaterThanOrEqualTo(marks[i + 1].right));
      }
      expect(marks[0].right, greaterThan(_horizontalWidth / 2));
    });

    testWidgets('a step shows its 1-based position in its mark', (
      tester,
    ) async {
      await tester.pumpWidget(_steps(axis: Axis.horizontal));

      for (var i = 1; i <= _stepCount; i++) {
        expect(
          find.descendant(of: _marks.at(i - 1), matching: find.text('$i')),
          findsOneWidget,
        );
      }
    });

    for (final axis in Axis.values) {
      testWidgets('step text rows show or hide: $axis', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 400,
                child: StratumSteps(
                  axis: axis,
                  size: WidgetSize.large,
                  style: StratumStepStyle.number,
                  steps: const [
                    StratumStep(title: 'Plain'),
                    StratumStep(
                      title: 'Full',
                      subtitle: 'Full subtitle',
                      description: 'Full description',
                    ),
                    StratumStep(title: 'Described', description: 'Only text'),
                  ],
                ),
              ),
            ),
          ),
        );

        // A null text draws no row: nothing empty stands in its place.
        expect(find.text('Full subtitle'), findsOneWidget);
        expect(find.text('Full description'), findsOneWidget);
        expect(find.text('Only text'), findsOneWidget);
        expect(find.text('Plain'), findsOneWidget);

        // Rows stack subtitle, title, description, one row gap apart.
        const gap = 6.0;
        final title = tester.getRect(find.text('Full'));
        final subtitle = tester.getRect(find.text('Full subtitle'));
        final description = tester.getRect(find.text('Full description'));
        expect(title.top - subtitle.bottom, closeTo(gap, 0.01));
        expect(description.top - title.bottom, closeTo(gap, 0.01));
        expect(subtitle.left, title.left);
        expect(description.left, title.left);

        // A step without a subtitle starts at its title and puts its
        // description one row gap under it, with no blank row between.
        final describedTitle = tester.getRect(find.text('Described'));
        final onlyText = tester.getRect(find.text('Only text'));
        expect(onlyText.top - describedTitle.bottom, closeTo(gap, 0.01));
      });
    }

    group('size and style pairs', () {
      const drawn = <_DrawnPair>[
        _DrawnPair(
          size: WidgetSize.large,
          style: StratumStepStyle.number,
          side: 24,
          gap: 6,
          rowGap: 12,
          markGap: 12,
          description: (FontType.paragraph, FontSize.s14),
        ),
        _DrawnPair(
          size: WidgetSize.large,
          style: StratumStepStyle.icon,
          side: 40,
          gap: 6,
          rowGap: 12,
          markGap: 20,
          textInset: 8,
          description: (FontType.paragraph, FontSize.s14),
        ),
        _DrawnPair(
          size: WidgetSize.medium,
          style: StratumStepStyle.icon,
          side: 24,
          gap: 0,
          rowGap: 12,
          markGap: 12,
          description: (FontType.paragraph, FontSize.s14),
        ),
        _DrawnPair(
          size: WidgetSize.medium,
          style: StratumStepStyle.dot,
          side: 8,
          gap: 0,
          rowGap: 12,
          markGap: 16,
          description: (FontType.paragraph, FontSize.s14),
        ),
        _DrawnPair(
          size: WidgetSize.small,
          style: StratumStepStyle.dot,
          side: 8,
          gap: 2,
          rowGap: 8,
          markGap: 12,
          description: (FontType.body, FontSize.s12),
        ),
        _DrawnPair(
          size: WidgetSize.small,
          style: StratumStepStyle.icon,
          side: 16,
          gap: 2,
          rowGap: 8,
          markGap: 12,
          description: (FontType.body, FontSize.s12),
        ),
      ];

      for (final pair in drawn) {
        final (size, style, side, gap) = (
          pair.size,
          pair.style,
          pair.side,
          pair.gap,
        );
        for (final axis in Axis.values) {
          testWidgets('drawn size and style pairs render: '
              '${size.name} ${style.name} ${axis.name}', (tester) async {
            await tester.pumpWidget(
              themedHost(
                Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 400,
                    child: StratumSteps(
                      axis: axis,
                      size: size,
                      style: style,
                      steps: const [
                        StratumStep(
                          title: 'First',
                          subtitle: 'Sub',
                          description: 'Desc',
                        ),
                        StratumStep(title: 'Second'),
                      ],
                    ),
                  ),
                ),
              ),
            );

            expect(tester.takeException(), isNull);
            // A round mark: a true square of the drawn side.
            final mark = _rect(tester, _marks);
            expect(mark.width, side);
            expect(mark.height, side);
            expect(StratumStepsMetrics.of(size, style).markSide, side);
            // The text rows sit one size-dependent gap apart.
            final title = tester.getRect(find.text('First'));
            expect(
              title.top - tester.getRect(find.text('Sub')).bottom,
              closeTo(gap, 0.01),
            );
            expect(
              tester.getRect(find.text('Desc')).top - title.bottom,
              closeTo(gap, 0.01),
            );
            // The description takes the size's text style.
            final context = tester.element(find.text('Desc'));
            final (type, fontSize) = pair.description;
            final expected = StratumTextStyle.type(type)
                .copyWith(fontSize: fontSize)
                .regular
                .colorPrimary
                .build(context);
            expect(
              tester.widget<Text>(find.text('Desc')).style,
              expected,
              reason: 'description type ${type.name} ${fontSize.name}',
            );
            if (axis == Axis.horizontal) {
              // The text sits one row gap under the mark row.
              final first = tester.getRect(find.text('Sub'));
              expect(first.top - mark.bottom, closeTo(pair.rowGap, 0.01));
            }
            if (axis == Axis.vertical) {
              // The text column starts one mark gap after the mark column,
              // and its first row sits the text inset under the mark's top.
              final first = tester.getRect(find.text('Sub'));
              expect(first.left - mark.right, closeTo(pair.markGap, 0.01));
              expect(first.top - mark.top, closeTo(pair.textInset, 0.01));
            }
          });
        }
      }

      const titleSizes = <(WidgetSize, FontType, FontSize)>[
        (WidgetSize.large, FontType.header, FontSize.s18),
        (WidgetSize.medium, FontType.body, FontSize.s14),
        (WidgetSize.small, FontType.body, FontSize.s12),
      ];
      for (final (size, type, fontSize) in titleSizes) {
        testWidgets("the title takes the size's text style: ${size.name}", (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(
              StratumSteps(
                size: size,
                steps: const [StratumStep(title: 'Title')],
              ),
            ),
          );

          final context = tester.element(find.text('Title'));
          final expected = StratumTextStyle.type(type)
              .copyWith(fontSize: fontSize)
              .semiBold
              .colorPrimary
              .build(context);
          final style = tester.widget<Text>(find.text('Title')).style!;
          expect(style.fontSize, expected.fontSize);
          expect(style.fontWeight, FontWeight.w600);
        });
      }

      testWidgets("a step without a style draws the size's first style", (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            const StratumSteps(
              size: WidgetSize.small,
              steps: [StratumStep(title: 'One')],
            ),
          ),
        );

        expect(_rect(tester, _marks).width, 8);
      });

      testWidgets('undrawn pair asserts in debug', (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.dot,
              steps: [StratumStep(title: 'One')],
            ),
          ),
        );

        expect(tester.takeException(), isA<AssertionError>());
      });

      group('status marks', () {
        Widget host(
          StratumStep step, {
          StratumStepStyle? style,
          WidgetSize? size,
        }) => themedHost(
          SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              size: size ?? WidgetSize.large,
              style: style ?? StratumStepStyle.number,
              steps: [step],
            ),
          ),
        );

        Iterable<Decoration> decorationsIn(WidgetTester tester) => tester
            .widgetList<DecoratedBox>(
              find.descendant(of: _marks, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration);

        Color? fillOf(WidgetTester tester) =>
            decorationsIn(tester)
                .whereType<StyleDecoration>()
                .map((decoration) => decoration.color)
                .firstOrNull;

        Color? ringOf(WidgetTester tester) =>
            decorationsIn(tester)
                .whereType<BoxDecoration>()
                .map((decoration) => decoration.border)
                .nonNulls
                .map((border) => (border as Border).top.color)
                .firstOrNull;

        bool hasCheck(WidgetTester tester) => find
            .descendant(
              of: _marks,
              matching: find.byIcon(PhosphorIconsFill.checkCircle),
            )
            .evaluate()
            .isNotEmpty;

        testWidgets('each status draws its mark', (tester) async {
          final fills = <StratumStepStatus, Color?>{};
          final rings = <StratumStepStatus, Color?>{};
          final checks = <StratumStepStatus, bool>{};
          for (final status in StratumStepStatus.values) {
            await _show(tester, host(StratumStep(title: 'S', status: status)));
            fills[status] = fillOf(tester);
            rings[status] = ringOf(tester);
            checks[status] = hasCheck(tester);
          }

          final color = StratumTheme.of(tester.element(_marks)).color;
          expect(checks, {
            StratumStepStatus.incomplete: false,
            StratumStepStatus.current: false,
            StratumStepStatus.completed: true,
            StratumStepStatus.disabled: false,
          });
          expect(fills[StratumStepStatus.completed], color.icon.color.brand);
          expect(rings[StratumStepStatus.current], color.text.color.brand);
          expect(
            rings[StratumStepStatus.incomplete],
            color.border.defaults.normal,
          );
          expect(rings[StratumStepStatus.completed], isNull);
          await _show(
            tester,
            host(
              const StratumStep(title: 'S', status: StratumStepStatus.disabled),
            ),
          );
          final faded = find.descendant(
            of: _marks,
            matching: find.byType(Opacity),
          );
          expect(tester.widget<Opacity>(faded.first).opacity, 0.5);
        });

        testWidgets('each status draws its mark: dot', (tester) async {
          for (final status in StratumStepStatus.values) {
            await _show(
              tester,
              host(
                StratumStep(title: 'S', status: status),
                size: WidgetSize.medium,
                style: StratumStepStyle.dot,
              ),
            );
            final color = StratumTheme.of(tester.element(_marks)).color;
            switch (status) {
              case StratumStepStatus.incomplete:
              case StratumStepStatus.disabled:
                expect(fillOf(tester), color.border.defaults.normal);
              case StratumStepStatus.current:
                expect(ringOf(tester), color.text.color.brand);
              case StratumStepStatus.completed:
                expect(hasCheck(tester), isTrue);
            }
          }
        });

        testWidgets('number mark shows the position', (tester) async {
          await tester.pumpWidget(_steps(axis: Axis.horizontal));

          for (var i = 0; i < _stepCount; i++) {
            expect(
              find.descendant(
                of: _marks.at(i),
                matching: find.text('${i + 1}'),
              ),
              findsOneWidget,
            );
          }
        });

        testWidgets('icon mark shows the icon', (tester) async {
          await tester.pumpWidget(
            host(
              const StratumStep(
                title: 'S',
                icon: Icon(PhosphorIconsRegular.bank),
              ),
              style: StratumStepStyle.icon,
            ),
          );

          expect(
            find.descendant(
              of: _marks,
              matching: find.byIcon(PhosphorIconsRegular.bank),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(of: _marks, matching: find.text('1')),
            findsNothing,
          );
        });

        testWidgets('icon mark shows the default glyph without an icon', (
          tester,
        ) async {
          await tester.pumpWidget(
            host(const StratumStep(title: 'S'), style: StratumStepStyle.icon),
          );

          expect(
            find.descendant(
              of: _marks,
              matching: find.byIcon(PhosphorIconsRegular.chatCircleText),
            ),
            findsOneWidget,
          );
        });

        testWidgets('icon mark is a disc at the large size, bare below', (
          tester,
        ) async {
          const sizes = {
            WidgetSize.large: true,
            WidgetSize.medium: false,
            WidgetSize.small: false,
          };
          for (final MapEntry(key: size, value: isDisc) in sizes.entries) {
            await _show(
              tester,
              host(
                const StratumStep(title: 'S'),
                style: StratumStepStyle.icon,
                size: size,
              ),
            );

            expect(fillOf(tester) != null, isDisc, reason: size.name);
          }
          await _show(
            tester,
            host(
              const StratumStep(title: 'S'),
              style: StratumStepStyle.icon,
              size: WidgetSize.large,
            ),
          );
          expect(_rect(tester, _marks).width, 40);
        });

        testWidgets('completed under the icon style keeps the icon', (
          tester,
        ) async {
          await tester.pumpWidget(
            host(
              const StratumStep(
                title: 'S',
                status: StratumStepStatus.completed,
                icon: Icon(PhosphorIconsRegular.bank),
              ),
              style: StratumStepStyle.icon,
            ),
          );

          expect(
            find.descendant(
              of: _marks,
              matching: find.byIcon(PhosphorIconsRegular.bank),
            ),
            findsOneWidget,
          );
          expect(hasCheck(tester), isFalse);
        });

        testWidgets('a ring is 2 px wide', (tester) async {
          final pairs = [
            (
              StratumStepStatus.current,
              WidgetSize.large,
              StratumStepStyle.number,
            ),
            (
              StratumStepStatus.incomplete,
              WidgetSize.large,
              StratumStepStyle.number,
            ),
            (StratumStepStatus.current, WidgetSize.small, StratumStepStyle.dot),
          ];
          for (final (status, size, style) in pairs) {
            await tester.pumpWidget(
              host(
                StratumStep(title: 'S', status: status),
                size: size,
                style: style,
              ),
            );

            final border =
                decorationsIn(tester)
                        .whereType<BoxDecoration>()
                        .map((decoration) => decoration.border)
                        .nonNulls
                        .first
                    as Border;
            expect(border.top.width, 2, reason: '$status $size');
          }
        });

        testWidgets('a disabled dot is faded', (tester) async {
          await tester.pumpWidget(
            host(
              const StratumStep(title: 'S', status: StratumStepStatus.disabled),
              size: WidgetSize.medium,
              style: StratumStepStyle.dot,
            ),
          );

          expect(
            tester
                .widget<Opacity>(
                  find.descendant(of: _marks, matching: find.byType(Opacity)),
                )
                .opacity,
            0.5,
          );
        });
      });

      group('loading and feedback marks', () {
        Widget host(
          StratumStep step, {
          WidgetSize size = WidgetSize.large,
          StratumStepStyle style = StratumStepStyle.number,
        }) => themedHost(
          SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              size: size,
              style: style,
              steps: [
                step,
                const StratumStep(title: 'Next'),
              ],
            ),
          ),
        );

        Finder inMark(Finder matching) =>
            find.descendant(of: _marks.first, matching: matching);

        Finder spinner() => inMark(find.byType(StratumSpinnerIndeterminate));

        Color? signInk(WidgetTester tester, IconData sign) =>
            tester.widget<Icon>(inMark(find.byIcon(sign))).color;

        Color? connectorColor(WidgetTester tester) => tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _connectors.first,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<StyleDecoration>()
            .map((decoration) => decoration.color)
            .firstOrNull;

        testWidgets('loading step shows the spinner mark', (tester) async {
          for (final (size, style) in _everyDrawnPair) {
            await tester.pumpWidget(
              host(
                const StratumStep(
                  title: 'One',
                  status: StratumStepStatus.completed,
                  loading: true,
                ),
                size: size,
                style: style,
              ),
            );

            expect(spinner(), findsOneWidget, reason: '$size $style');
            expect(
              inMark(find.byIcon(PhosphorIconsFill.checkCircle)),
              findsNothing,
              reason: '$size $style',
            );
            expect(
              inMark(find.text('1')),
              findsNothing,
              reason: '$size $style',
            );
          }
        });

        testWidgets('feedback step shows its mark and color', (tester) async {
          for (final (size, style) in _everyDrawnPair.where(
            (pair) => pair.$2 != StratumStepStyle.icon,
          )) {
            for (final (feedback, sign) in [
              (FeedbackState.warning, PhosphorIconsFill.warningCircle),
              (FeedbackState.negative, PhosphorIconsFill.xCircle),
            ]) {
              await _show(
                tester,
                host(
                  StratumStep(title: 'One', feedbackState: feedback),
                  size: size,
                  style: style,
                ),
              );
              final color = StratumTheme.of(tester.element(_marks.first)).color;
              final isLarge = size == WidgetSize.large;
              final disc = feedback.isWarning
                  ? color.background.color.warning
                  : color.background.color.negative;
              final ink = feedback.isWarning
                  ? color.text.color.warning
                  : color.text.color.negative;
              final reason = '$size $style $feedback';

              expect(inMark(find.byIcon(sign)), findsOneWidget, reason: reason);
              expect(inMark(find.byType(Text)), findsNothing, reason: reason);
              expect(
                tester.widget<Icon>(inMark(find.byIcon(sign))).size,
                style == StratumStepStyle.dot ? 14 : 16,
                reason: reason,
              );
              expect(
                signInk(tester, sign),
                isLarge ? color.text.defaults.primaryOnColor : ink,
                reason: reason,
              );
              expect(
                _drawnBy(tester).fill,
                isLarge ? disc : isNull,
                reason: reason,
              );
              expect(spinner(), findsNothing, reason: reason);
            }
          }
        });

        testWidgets('a dot loading spinner paints 16 px past the 8 px dot, '
            'leaving the row height', (tester) async {
          for (final size in [WidgetSize.medium, WidgetSize.small]) {
            await _show(
              tester,
              host(
                const StratumStep(title: 'One'),
                size: size,
                style: StratumStepStyle.dot,
              ),
            );
            final plainRow = tester.getSize(find.byType(StratumSteps)).height;

            await _show(
              tester,
              host(
                const StratumStep(title: 'One', loading: true),
                size: size,
                style: StratumStepStyle.dot,
              ),
            );

            expect(
              tester.getSize(spinner()),
              const Size.square(16),
              reason: '$size',
            );
            expect(_rect(tester, _marks).size, const Size(14, 8));
            expect(
              tester.getCenter(spinner()),
              _rect(tester, _marks).center,
              reason: '$size',
            );
            expect(
              tester.getSize(find.byType(StratumSteps)).height,
              plainRow,
              reason: '$size',
            );
          }
        });

        testWidgets('a horizontal dot step with a sign or a spinner takes a '
            '14 px slot, a plain dot 8 px', (tester) async {
          const states = <(String, StratumStep, double)>[
            ('incomplete', StratumStep(title: 'One'), 10),
            (
              'current',
              StratumStep(title: 'One', status: StratumStepStatus.current),
              10,
            ),
            (
              'disabled',
              StratumStep(title: 'One', status: StratumStepStatus.disabled),
              10,
            ),
            (
              'completed',
              StratumStep(title: 'One', status: StratumStepStatus.completed),
              16,
            ),
            (
              'warning',
              StratumStep(title: 'One', feedbackState: FeedbackState.warning),
              16,
            ),
            (
              'negative',
              StratumStep(title: 'One', feedbackState: FeedbackState.negative),
              16,
            ),
            ('loading', StratumStep(title: 'One', loading: true), 16),
          ];
          for (final size in [WidgetSize.medium, WidgetSize.small]) {
            for (final (name, step, start) in states) {
              await _show(
                tester,
                host(step, size: size, style: StratumStepStyle.dot),
              );
              final mark = _rect(tester, _marks);
              final connector = _rect(tester, _connectors);

              expect(
                connector.left - mark.left,
                closeTo(start, 0.01),
                reason: '$size $name',
              );
              expect(mark.height, 8, reason: '$size $name');
            }
          }
        });

        testWidgets('a completed sign draws an icon, never text, so a theme '
            'font cannot change it', (tester) async {
          for (final (size, style) in _everyDrawnPair.where(
            (pair) => pair.$2 != StratumStepStyle.icon,
          )) {
            await _show(
              tester,
              host(
                const StratumStep(
                  title: 'One',
                  status: StratumStepStatus.completed,
                ),
                size: size,
                style: style,
              ),
            );

            expect(
              inMark(find.byIcon(PhosphorIconsFill.checkCircle)),
              findsOneWidget,
              reason: '$size $style',
            );
            expect(
              tester
                  .widget<Icon>(
                    inMark(find.byIcon(PhosphorIconsFill.checkCircle)),
                  )
                  .size,
              style == StratumStepStyle.dot ? 14 : 16,
              reason: '$size $style',
            );
            expect(
              inMark(find.byType(Text)),
              findsNothing,
              reason: '$size $style',
            );
          }
        });

        testWidgets(
          'feedback step under the icon style shows its icon in the feedback '
          'color',
          (tester) async {
            for (final (size, style) in _everyDrawnPair.where(
              (pair) => pair.$2 == StratumStepStyle.icon,
            )) {
              for (final feedback in [
                FeedbackState.warning,
                FeedbackState.negative,
              ]) {
                await _show(
                  tester,
                  host(
                    StratumStep(
                      title: 'One',
                      description: 'Needs a fix',
                      icon: const Icon(PhosphorIconsRegular.mapPin),
                      feedbackState: feedback,
                    ),
                    size: size,
                    style: style,
                  ),
                );
                final color = StratumTheme.of(tester.element(_marks.first))
                    .color;
                final isLarge = size == WidgetSize.large;
                final disc = feedback.isWarning
                    ? color.background.color.warning
                    : color.background.color.negative;
                final ink = feedback.isWarning
                    ? color.icon.color.warning
                    : color.icon.color.negative;
                final reason = '$size $style $feedback';

                expect(
                  inMark(find.byIcon(PhosphorIconsRegular.mapPin)),
                  findsOneWidget,
                  reason: reason,
                );
                expect(
                  inMark(find.byIcon(PhosphorIconsFill.warningCircle)),
                  findsNothing,
                  reason: reason,
                );
                expect(
                  inMark(find.byIcon(PhosphorIconsFill.xCircle)),
                  findsNothing,
                  reason: reason,
                );
                expect(
                  _drawnBy(tester).ink,
                  isLarge ? color.icon.defaults.primaryOnColor : ink,
                  reason: reason,
                );
                expect(
                  _drawnBy(tester).fill,
                  isLarge ? disc : isNull,
                  reason: reason,
                );
              }
            }
          },
        );

        testWidgets(
          'an icon-style feedback step without a description asserts',
          (tester) async {
            for (final (size, style) in _everyDrawnPair.where(
              (pair) => pair.$2 == StratumStepStyle.icon,
            )) {
              for (final feedback in [
                FeedbackState.warning,
                FeedbackState.negative,
              ]) {
                for (final description in [null, '  ']) {
                  await tester.pumpWidget(
                    host(
                      StratumStep(
                        title: 'One',
                        description: description,
                        feedbackState: feedback,
                      ),
                      size: size,
                      style: style,
                    ),
                  );

                  final reason = '$size $feedback "$description"';
                  final error = tester.takeException();
                  expect(error, isA<AssertionError>(), reason: reason);
                  expect(
                    (error! as AssertionError).message.toString(),
                    contains('description'),
                    reason: reason,
                  );
                }
              }
            }
          },
        );

        testWidgets('a number or dot feedback step needs no description', (
          tester,
        ) async {
          for (final (size, style) in _everyDrawnPair.where(
            (pair) => pair.$2 != StratumStepStyle.icon,
          )) {
            for (final feedback in [
              FeedbackState.warning,
              FeedbackState.negative,
            ]) {
              await tester.pumpWidget(
                host(
                  StratumStep(title: 'One', feedbackState: feedback),
                  size: size,
                  style: style,
                ),
              );

              expect(
                tester.takeException(),
                isNull,
                reason: '$size $style $feedback',
              );
            }
          }
        });

        testWidgets('loading spinner stops under reduced motion', (
          tester,
        ) async {
          const loading = [StratumStep(title: 'One', loading: true)];

          await _show(tester, _changing(loading));
          expect(tester.hasRunningAnimations, isTrue);

          await _show(tester, _changing(loading, reduceMotion: true));
          expect(spinner(), findsOneWidget);
          expect(tester.hasRunningAnimations, isFalse);
        });

        testWidgets('loading wins over feedback, feedback over status', (
          tester,
        ) async {
          await _show(
            tester,
            host(
              const StratumStep(
                title: 'One',
                status: StratumStepStatus.completed,
                feedbackState: FeedbackState.negative,
                loading: true,
              ),
            ),
          );
          expect(spinner(), findsOneWidget);
          expect(inMark(find.byIcon(PhosphorIconsFill.xCircle)), findsNothing);
          expect(
            inMark(find.byIcon(PhosphorIconsFill.checkCircle)),
            findsNothing,
          );

          await _show(
            tester,
            host(
              const StratumStep(
                title: 'One',
                status: StratumStepStatus.completed,
                feedbackState: FeedbackState.negative,
              ),
            ),
          );
          expect(
            inMark(find.byIcon(PhosphorIconsFill.xCircle)),
            findsOneWidget,
          );
          expect(
            inMark(find.byIcon(PhosphorIconsFill.checkCircle)),
            findsNothing,
          );
        });

        testWidgets('connector ignores loading and feedback', (tester) async {
          for (final axis in Axis.values) {
            Widget stepsOf(StratumStep first) => themedHost(
              SizedBox(
                width: _horizontalWidth,
                height: _horizontalWidth,
                child: StratumSteps(
                  axis: axis,
                  size: WidgetSize.large,
                  style: StratumStepStyle.number,
                  steps: [
                    first,
                    const StratumStep(title: 'Next'),
                  ],
                ),
              ),
            );

            await _show(
              tester,
              stepsOf(
                const StratumStep(
                  title: 'One',
                  status: StratumStepStatus.completed,
                  loading: true,
                ),
              ),
            );
            final color = StratumTheme.of(tester.element(_marks.first)).color;
            expect(connectorColor(tester), color.icon.color.brand);

            await _show(
              tester,
              stepsOf(
                const StratumStep(
                  title: 'One',
                  status: StratumStepStatus.completed,
                  feedbackState: FeedbackState.negative,
                ),
              ),
            );
            expect(connectorColor(tester), color.icon.color.brand);

            await _show(
              tester,
              stepsOf(
                const StratumStep(
                  title: 'One',
                  feedbackState: FeedbackState.warning,
                ),
              ),
            );
            expect(connectorColor(tester), color.border.defaults.normal);
          }
        });

        test('info or positive feedback asserts', () {
          for (final feedback in [FeedbackState.info, FeedbackState.positive]) {
            expect(
              () => StratumStep(title: 'One', feedbackState: feedback),
              throwsAssertionError,
              reason: '$feedback',
            );
          }
        });
      });

      group('connector color', () {
        Color? connectorColor(WidgetTester tester) => tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _connectors,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<StyleDecoration>()
            .map((decoration) => decoration.color)
            .firstOrNull;

        Widget host(
          Axis axis,
          StratumStepStatus first,
          WidgetSize size,
          StratumStepStyle style,
        ) => themedHost(
          SizedBox(
            width: _horizontalWidth,
            height: _horizontalWidth,
            child: StratumSteps(
              axis: axis,
              size: size,
              style: style,
              steps: [
                StratumStep(title: 'One', status: first),
                const StratumStep(title: 'Two'),
              ],
            ),
          ),
        );

        testWidgets("connector color follows the step's status", (
          tester,
        ) async {
          for (final axis in Axis.values) {
            for (final (size, style) in _everyDrawnPair) {
              for (final status in StratumStepStatus.values) {
                await _show(tester, host(axis, status, size, style));
                final color = StratumTheme.of(tester.element(_marks.first))
                    .color;
                final expected = status == StratumStepStatus.completed
                    ? color.icon.color.brand
                    : color.border.defaults.normal;

                expect(
                  connectorColor(tester),
                  expected,
                  reason: '$axis $size $style $status',
                );
              }
            }
          }
        });
      });

      group('resolveStepStyle', () {
        const undrawn = <(WidgetSize, StratumStepStyle, StratumStepStyle)>[
          (WidgetSize.large, StratumStepStyle.dot, StratumStepStyle.number),
          (WidgetSize.medium, StratumStepStyle.number, StratumStepStyle.icon),
          (WidgetSize.small, StratumStepStyle.number, StratumStepStyle.dot),
        ];
        for (final (size, style, first) in undrawn) {
          test("an undrawn pair takes the size's first style: "
              '${size.name} ${style.name}', () {
            expect(resolveStepStyle(size, style), first);
          });
        }

        test('a drawn or unset style stays', () {
          expect(
            resolveStepStyle(WidgetSize.medium, StratumStepStyle.dot),
            StratumStepStyle.dot,
          );
          expect(
            resolveStepStyle(WidgetSize.large, null),
            StratumStepStyle.number,
          );
        });
      });

      group('neutral look', () {
        Widget host({
          Axis axis = Axis.horizontal,
          bool? colored,
          required StratumStepStatus status,
          required WidgetSize size,
          required StratumStepStyle style,
        }) => themedHost(
          SizedBox(
            width: _horizontalWidth,
            child: colored == null
                ? StratumSteps(
                    axis: axis,
                    size: size,
                    style: style,
                    steps: [
                      StratumStep(title: 'One', status: status),
                      const StratumStep(title: 'Two'),
                    ],
                  )
                : StratumSteps(
                    axis: axis,
                    size: size,
                    style: style,
                    colored: colored,
                    steps: [
                      StratumStep(title: 'One', status: status),
                      const StratumStep(title: 'Two'),
                    ],
                  ),
          ),
        );

        Future<_Drawn> draw(
          WidgetTester tester, {
          Axis axis = Axis.horizontal,
          bool? colored,
          required StratumStepStatus status,
          required WidgetSize size,
          required StratumStepStyle style,
        }) async {
          await _show(
            tester,
            host(
              axis: axis,
              colored: colored,
              status: status,
              size: size,
              style: style,
            ),
          );
          return _drawnBy(tester);
        }

        testWidgets('neutral look replaces the brand look', (tester) async {
          Future<_Drawn> neutral(
            StratumStepStatus status,
            WidgetSize size,
            StratumStepStyle style,
          ) => draw(
            tester,
            colored: false,
            status: status,
            size: size,
            style: style,
          );

          final number = await neutral(
            StratumStepStatus.current,
            WidgetSize.large,
            StratumStepStyle.number,
          );
          final color = StratumTheme.of(tester.element(_marks.first)).color;
          expect(number.ring, color.text.defaults.primary);
          expect(number.ink, color.text.defaults.primary);

          final numberDone = await neutral(
            StratumStepStatus.completed,
            WidgetSize.large,
            StratumStepStyle.number,
          );
          expect(numberDone.fill, color.background.defaults.normalInverse);
          expect(numberDone.ink, color.text.defaults.primaryInverse);
          expect(numberDone.connector, color.background.defaults.normalInverse);

          final framed = await neutral(
            StratumStepStatus.current,
            WidgetSize.large,
            StratumStepStyle.icon,
          );
          expect(framed.fill, color.background.defaults.surface);
          expect(framed.ink, color.icon.defaults.primary);

          final framedDone = await neutral(
            StratumStepStatus.completed,
            WidgetSize.large,
            StratumStepStyle.icon,
          );
          expect(framedDone.fill, color.background.defaults.normalInverse);
          expect(framedDone.ink, color.icon.defaults.primaryInverse);

          final bareDone = await neutral(
            StratumStepStatus.completed,
            WidgetSize.medium,
            StratumStepStyle.icon,
          );
          expect(bareDone.ink, color.icon.defaults.primary);
          expect(bareDone.connector, color.background.defaults.normalInverse);

          final dot = await neutral(
            StratumStepStatus.current,
            WidgetSize.small,
            StratumStepStyle.dot,
          );
          expect(dot.ring, color.text.defaults.primary);

          final dotDone = await neutral(
            StratumStepStatus.completed,
            WidgetSize.small,
            StratumStepStyle.dot,
          );
          expect(dotDone.ink, color.text.defaults.primary);
        });

        testWidgets('colored is true unless set', (tester) async {
          for (final (size, style) in _everyDrawnPair) {
            for (final status in StratumStepStatus.values) {
              final byDefault = await draw(
                tester,
                status: status,
                size: size,
                style: style,
              );
              final colored = await draw(
                tester,
                colored: true,
                status: status,
                size: size,
                style: style,
              );

              expect(byDefault.fill, colored.fill, reason: '$size $style');
              expect(byDefault.ring, colored.ring, reason: '$size $style');
              expect(byDefault.ink, colored.ink, reason: '$size $style');
              expect(
                byDefault.connector,
                colored.connector,
                reason: '$size $style',
              );
            }
          }
        });

        testWidgets('neutral look keeps the status glyphs', (tester) async {
          for (final (size, style) in _everyDrawnPair) {
            final glyphs = <bool>[];
            for (final colored in [true, false]) {
              await tester.pumpWidget(
                host(
                  colored: colored,
                  status: StratumStepStatus.completed,
                  size: size,
                  style: style,
                ),
              );
              glyphs.add(
                find
                    .descendant(of: _marks.first, matching: find.byType(Icon))
                    .evaluate()
                    .isNotEmpty,
              );
            }

            expect(glyphs.first, glyphs.last, reason: '$size $style');
          }
        });

        testWidgets('neutral look leaves incomplete and disabled marks', (
          tester,
        ) async {
          for (final (size, style) in _everyDrawnPair) {
            for (final status in [
              StratumStepStatus.incomplete,
              StratumStepStatus.disabled,
            ]) {
              final colored = await draw(
                tester,
                colored: true,
                status: status,
                size: size,
                style: style,
              );
              final neutral = await draw(
                tester,
                colored: false,
                status: status,
                size: size,
                style: style,
              );

              expect(neutral.fill, colored.fill, reason: '$size $style');
              expect(neutral.ring, colored.ring, reason: '$size $style');
              expect(neutral.ink, colored.ink, reason: '$size $style');
            }
          }
        });

        testWidgets('neutral look draws the same on the vertical axis', (
          tester,
        ) async {
          Future<_Drawn> neutral(StratumStepStatus status) => draw(
            tester,
            axis: Axis.vertical,
            colored: false,
            status: status,
            size: WidgetSize.large,
            style: StratumStepStyle.number,
          );

          final done = await neutral(StratumStepStatus.completed);
          final color = StratumTheme.of(tester.element(_marks.first)).color;
          expect(done.fill, color.background.defaults.normalInverse);
          expect(done.connector, color.background.defaults.normalInverse);

          final current = await neutral(StratumStepStatus.current);
          expect(current.ring, color.text.defaults.primary);
        });

        testWidgets('a step that is not completed keeps the border color '
            'when neutral', (tester) async {
          for (final axis in Axis.values) {
            for (final status in [
              StratumStepStatus.incomplete,
              StratumStepStatus.current,
              StratumStepStatus.disabled,
            ]) {
              final drawn = await draw(
                tester,
                axis: axis,
                colored: false,
                status: status,
                size: WidgetSize.large,
                style: StratumStepStyle.number,
              );
              final color = StratumTheme.of(tester.element(_marks.first)).color;

              expect(
                drawn.connector,
                color.border.defaults.normal,
                reason: '$axis $status',
              );
            }
          }
        });
      });
    });

    group('custom size', () {
      Widget sized(
        double side, {
        StratumStepStyle style = StratumStepStyle.icon,
      }) => themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              size: WidgetSize.medium,
              style: style,
              customSize: side,
              steps: const [
                StratumStep(title: 'Step 1'),
                StratumStep(title: 'Step 2'),
              ],
            ),
          ),
        ),
      );

      double titleSize(WidgetTester tester) =>
          tester.widget<Text>(_title(1)).style!.fontSize!;

      /// The title font size the step [size] draws, without a custom size.
      Future<double> stepTitle(WidgetTester tester, WidgetSize size) async {
        await tester.pumpWidget(
          themedHost(
            StratumSteps(
              size: size,
              style: StratumStepStyle.icon,
              steps: const [StratumStep(title: 'Step 1')],
            ),
          ),
        );
        return titleSize(tester);
      }

      const picks = <(double, WidgetSize)>[
        // (customSize, the size step it picks)
        (40, WidgetSize.large),
        (30, WidgetSize.medium),
        (20, WidgetSize.small),
        (4, WidgetSize.small),
        (100, WidgetSize.large),
      ];
      for (final (side, step) in picks) {
        testWidgets('custom size sets the step mark and text step: $side', (
          tester,
        ) async {
          final font = await stepTitle(tester, step);
          await tester.pumpWidget(sized(side));
          expect(tester.takeException(), isNull);
          expect(_rect(tester, _marks).size, Size.square(side));
          expect(titleSize(tester), font);
        });
      }

      testWidgets('custom size reads the connector and gaps of its step', (
        tester,
      ) async {
        await tester.pumpWidget(sized(100));
        final large = StratumStepsMetrics.of(
          WidgetSize.large,
          StratumStepStyle.icon,
        );
        expect(_rect(tester, _connectors).height, large.connectorThickness);
        final mark = _rect(tester, _marks);
        final title = tester.getTopLeft(_title(1));
        expect(title.dy - mark.bottom, closeTo(large.rowGap, 0.01));
      });

      testWidgets('custom size draws the style the picked step draws', (
        tester,
      ) async {
        await tester.pumpWidget(sized(40, style: StratumStepStyle.number));
        expect(tester.takeException(), isNull);
        expect(find.text('1'), findsOneWidget);
        expect(_rect(tester, _marks).size, const Size.square(40));
      });

      testWidgets('custom size draws the largest step whose mark fits', (
        tester,
      ) async {
        await tester.pumpWidget(sized(40, style: StratumStepStyle.dot));
        expect(tester.takeException(), isNull);
        expect(_rect(tester, _marks).size, const Size.square(40));
        expect(titleSize(tester), await stepTitle(tester, WidgetSize.medium));
      });

      for (final style in [StratumStepStyle.icon, null]) {
        testWidgets('a row width bound leaves the mark at the custom size: '
            '$style', (tester) async {
          for (final bound in const [
            WidgetStyle(minWidth: 300),
            WidgetStyle(maxWidth: 12),
          ]) {
            await tester.pumpWidget(
              themedHost(
                Align(
                  alignment: Alignment.topLeft,
                  child: StratumSteps(
                    size: WidgetSize.medium,
                    style: style,
                    customSize: 20,
                    customStyle: bound,
                    steps: const [StratumStep(title: 'Step 1')],
                  ),
                ),
              ),
            );
            expect(_rect(tester, _marks).size, const Size.square(20));
            // A row narrower than its mark overflows: the bound at work.
            tester.takeException();
          }
        });
      }

      for (final bad in [double.nan, 0.0, -4.0]) {
        test('a customSize of $bad stops a debug build', () {
          expect(
            () => StratumSteps(
              customSize: bad,
              steps: const [StratumStep(title: 'Step 1')],
            ),
            throwsAssertionError,
          );
        });
      }

      testWidgets('an app-wide width still applies with customSize set', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            const Align(
              alignment: Alignment.topLeft,
              child: StratumComponentDefaults(
                styles: {StratumSteps: WidgetStyle(width: 300)},
                child: StratumSteps(
                  customSize: 20,
                  steps: [StratumStep(title: 'Step 1')],
                ),
              ),
            ),
          ),
        );
        expect(tester.getSize(find.byType(StratumSteps)).width, 300);
      });
    });

    group('completed badge', () {
      const badgeKey = ValueKey('step-badge');
      final badge = find.byKey(badgeKey);

      Widget host({
        WidgetSize size = WidgetSize.medium,
        StratumStepStyle style = StratumStepStyle.icon,
        Axis axis = Axis.horizontal,
        bool colored = true,
        StratumStepStatus status = StratumStepStatus.completed,
        bool loading = false,
        FeedbackState? feedbackState,
        Widget? icon,
        double? customSize,
        TextDirection textDirection = TextDirection.ltr,
      }) => themedHost(
        textDirection: textDirection,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              axis: axis,
              size: size,
              style: style,
              colored: colored,
              customSize: customSize,
              steps: [
                StratumStep(
                  title: 'Step 1',
                  status: status,
                  loading: loading,
                  feedbackState: feedbackState,
                  description: feedbackState == null ? null : 'Needs a fix',
                  icon: icon,
                ),
              ],
            ),
          ),
        ),
      );

      Icon checkOf(WidgetTester tester) => tester.widget<Icon>(
        find.descendant(of: badge, matching: find.byType(Icon)),
      );

      const mediumAndSmall = <(WidgetSize, double, double)>[
        // (size, badge side, check size)
        (WidgetSize.medium, 12, 8),
        (WidgetSize.small, 8, 6),
      ];

      for (final (size, side, check) in mediumAndSmall) {
        for (final axis in Axis.values) {
          for (final colored in [true, false]) {
            testWidgets(
              'a completed icon step draws the badge at medium and small on '
              'each axis: ${size.name} ${axis.name} colored $colored',
              (tester) async {
                await tester.pumpWidget(
                  host(size: size, axis: axis, colored: colored),
                );
                expect(badge, findsOneWidget);
                expect(tester.getSize(badge), Size.square(side));
                expect(checkOf(tester).icon, PhosphorIconsFill.checkCircle);
                expect(checkOf(tester).size, check);
              },
            );
          }
        }
      }

      for (final colored in [true, false]) {
        testWidgets(
          'the badge check takes the positive icon color when colored and the '
          'primary text color when not: colored $colored',
          (tester) async {
            await tester.pumpWidget(host(colored: colored));
            final color = StratumTheme.of(tester.element(badge)).color;
            expect(
              checkOf(tester).color,
              colored ? color.icon.color.positive : color.text.defaults.primary,
            );
            final ring = tester
                .widgetList<DecoratedBox>(
                  find.descendant(
                    of: badge,
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .map((box) => box.decoration)
                .whereType<StyleDecoration>()
                .map((decoration) => decoration.color)
                .first;
            expect(ring, color.background.defaults.normal);
          },
        );
      }

      const notCompleted = [
        StratumStepStatus.incomplete,
        StratumStepStatus.current,
        StratumStepStatus.disabled,
      ];
      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        for (final status in notCompleted) {
          testWidgets(
            'only a completed icon step draws the badge: ${size.name} '
            '${status.name}',
            (tester) async {
              await tester.pumpWidget(host(size: size, status: status));
              expect(badge, findsNothing);
            },
          );
        }
      }

      testWidgets('only a completed icon step draws the badge: large icon', (
        tester,
      ) async {
        await tester.pumpWidget(host(size: WidgetSize.large));
        expect(badge, findsNothing);
      });

      testWidgets('only a completed icon step draws the badge: number', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(size: WidgetSize.large, style: StratumStepStyle.number),
        );
        expect(badge, findsNothing);
      });

      testWidgets('only a completed icon step draws the badge: dot', (
        tester,
      ) async {
        await tester.pumpWidget(host(style: StratumStepStyle.dot));
        expect(badge, findsNothing);
      });

      testWidgets('no badge on a loading or feedback step', (tester) async {
        await tester.pumpWidget(host(loading: true));
        expect(badge, findsNothing);
        for (final feedback in [
          FeedbackState.warning,
          FeedbackState.negative,
        ]) {
          await tester.pumpWidget(host(feedbackState: feedback));
          await tester.pumpAndSettle();
          expect(badge, findsNothing, reason: feedback.name);
        }
      });

      const callerIcon = Icon(PhosphorIconsRegular.shoppingCart);
      for (final icon in <Widget?>[null, callerIcon]) {
        for (final direction in TextDirection.values) {
          testWidgets("the badge sits on the icon's bottom-end corner: "
              '${direction.name} ${icon == null ? 'default' : 'caller'} icon', (
            tester,
          ) async {
            await tester.pumpWidget(host(icon: icon, textDirection: direction));
            final glyph = find.descendant(
              of: _marks,
              matching: find.byIcon(
                icon == null
                    ? PhosphorIconsRegular.chatCircleText
                    : PhosphorIconsRegular.shoppingCart,
              ),
            );
            final box = tester.getRect(glyph);
            final corner = tester.getRect(badge);
            if (direction == TextDirection.ltr) {
              expect(corner.bottomRight, box.bottomRight);
            } else {
              expect(corner.bottomLeft, box.bottomLeft);
            }
          });
        }
      }

      testWidgets(
        'a custom-size icon step draws the badge of the step it picks',
        (tester) async {
          // A custom size of 20 picks the small step, as the custom size
          // cases above show.
          await tester.pumpWidget(host(customSize: 20));
          expect(tester.getSize(badge), const Size.square(8));
          expect(checkOf(tester).size, 6);
        },
      );
    });

    group('inert steps', () {
      const inertSteps = [
        StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
        StratumStep(
          title: 'Step 2',
          status: StratumStepStatus.current,
          content: Text('Extra'),
        ),
        StratumStep(title: 'Step 3', loading: true),
      ];

      Widget stepsOf(Axis axis) => StratumSteps(
        axis: axis,
        size: WidgetSize.large,
        style: StratumStepStyle.number,
        steps: inertSteps,
      );

      Widget inert(Axis axis, {VoidCallback? onTap}) => themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _horizontalWidth,
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.translucent,
              child: FocusTraversalGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Focus(
                      key: ValueKey('before'),
                      child: SizedBox(width: 10, height: 10),
                    ),
                    stepsOf(axis),
                    const Focus(
                      key: ValueKey('after'),
                      child: SizedBox(width: 10, height: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      FocusNode nodeOf(WidgetTester tester, String key) => Focus.of(
        tester.element(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(SizedBox),
          ),
        ),
      );

      for (final axis in Axis.values) {
        testWidgets('tab skips every step: ${axis.name}', (tester) async {
          await tester.pumpWidget(inert(axis));
          nodeOf(tester, 'before').requestFocus();
          await tester.pump();
          expect(nodeOf(tester, 'before').hasPrimaryFocus, isTrue);

          nodeOf(tester, 'before').nextFocus();
          await tester.pump();
          expect(nodeOf(tester, 'after').hasPrimaryFocus, isTrue);

          nodeOf(tester, 'after').previousFocus();
          await tester.pump();
          expect(nodeOf(tester, 'before').hasPrimaryFocus, isTrue);
        });

        testWidgets('a tap on a step fires nothing: ${axis.name}', (
          tester,
        ) async {
          var outerTaps = 0;
          await tester.pumpWidget(inert(axis, onTap: () => outerTaps++));

          await tester.tap(_title(2));
          await tester.pump();

          expect(outerTaps, 1);
          expect(find.byType(InkWell), findsNothing);
          expect(
            find.descendant(
              of: find.byType(StratumSteps),
              matching: find.byType(GestureDetector),
            ),
            findsNothing,
          );
        });

        testWidgets('no step exposes a tap or focus action: ${axis.name}', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(SizedBox(width: _horizontalWidth, child: stepsOf(axis))),
          );

          final exposed = <String>[];
          void walk(SemanticsNode node) {
            final data = node.getSemanticsData();
            if (data.hasAction(SemanticsAction.tap) ||
                data.hasAction(SemanticsAction.focus) ||
                data.flagsCollection.isFocused != Tristate.none) {
              exposed.add(node.label);
            }
            node.visitChildren((child) {
              walk(child);
              return true;
            });
          }

          walk(tester.getSemantics(find.byType(StratumSteps)));

          expect(exposed, isEmpty);
          handle.dispose();
        });
      }
    });

    group('pressable steps', () {
      final presses = <String>[];
      const contentKey = ValueKey('step-content');
      final content = SizedBox(
        key: contentKey,
        height: 40,
        child: TextButton(
          onPressed: () => presses.add('content'),
          child: const Text('Extra'),
        ),
      );

      setUp(presses.clear);

      StratumStep step(
        String title,
        StratumStepStatus status, {
        bool pressable = true,
        bool loading = false,
        Widget? content,
      }) => StratumStep(
        title: title,
        status: status,
        loading: loading,
        content: content,
        onPressed: pressable ? () => presses.add(title) : null,
      );

      Widget listOf(
        Axis axis, {
        Widget? cartContent,
        bool cartPressable = true,
        bool paymentLoads = false,
        WidgetSize size = WidgetSize.large,
        StratumStepStyle style = StratumStepStyle.number,
      }) => StratumSteps(
        axis: axis,
        size: size,
        style: style,
        steps: [
          step(
            'Cart',
            StratumStepStatus.completed,
            pressable: cartPressable,
            content: cartContent,
          ),
          step('Address', StratumStepStatus.current, pressable: false),
          step('Payment', StratumStepStatus.incomplete, loading: paymentLoads),
          step('Review', StratumStepStatus.disabled),
          step('Upload', StratumStepStatus.incomplete, loading: true),
        ],
      );

      Widget host(
        Axis axis,
        Widget list, {
        double? width,
        TextDirection textDirection = TextDirection.ltr,
      }) => themedHost(
        textDirection: textDirection,
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width:
                      width ??
                      (axis == Axis.horizontal
                          ? _horizontalWidth
                          : _verticalWidth),
                  child: FocusTraversalGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Focus(
                          key: ValueKey('before'),
                          child: SizedBox(width: 10, height: 10),
                        ),
                        list,
                        const Focus(
                          key: ValueKey('after'),
                          child: SizedBox(width: 10, height: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      Finder stepOf(String title) => find.byWidgetPredicate(
        (widget) => widget is StratumStep && widget.title == title,
      );

      Finder inStep(String title, Finder matching) =>
          find.descendant(of: stepOf(title), matching: matching);

      FocusNode nodeOf(WidgetTester tester, String key) => Focus.of(
        tester.element(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(SizedBox),
          ),
        ),
      );

      bool focusIn(String title) {
        final context = FocusManager.instance.primaryFocus?.context;
        var found = false;
        context?.visitAncestorElements((element) {
          final widget = element.widget;
          found = widget is StratumStep && widget.title == title;
          return !found;
        });
        return found;
      }

      Future<void> tabFrom(WidgetTester tester, String key) async {
        nodeOf(tester, key).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      double ringAlpha(WidgetTester tester, String title) {
        var strongest = 0.0;
        expect(
          tester.renderObject(
            find
                .descendant(
                  of: inStep(title, find.byType(StratumFocusBorder)).first,
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is DecoratedBox &&
                        widget.position == DecorationPosition.foreground,
                  ),
                )
                .first,
          ),
          paints..everything((method, arguments) {
            if (method == #drawDRRect) {
              final alpha = arguments.whereType<Paint>().single.color.a;
              if (alpha > strongest) strongest = alpha;
            }
            return true;
          }),
        );
        return strongest;
      }

      for (final axis in Axis.values) {
        testWidgets('a press on a pressable step calls onPressed: '
            '${axis.name}', (tester) async {
          await tester.pumpWidget(host(axis, listOf(axis)));

          await tester.tap(inStep('Cart', find.text('Cart')));
          expect(presses, ['Cart']);

          await tester.tap(inStep('Cart', find.byKey(_markKey)));
          expect(presses, ['Cart', 'Cart']);

          await tester.tap(find.text('Address'));
          expect(presses, ['Cart', 'Cart']);
        });

        testWidgets("a tap on a pressable step's content calls nothing: "
            '${axis.name}', (tester) async {
          await tester.pumpWidget(
            host(axis, listOf(axis, cartContent: content)),
          );

          await tester.tap(find.text('Extra'));

          expect(presses, ['content']);
        });

        testWidgets("a pressable step's surface covers its mark and text "
            'and stops above its content: ${axis.name}', (tester) async {
          await tester.pumpWidget(
            host(axis, listOf(axis, cartContent: content)),
          );

          final step = tester.getRect(stepOf('Cart'));
          final surface = tester.getRect(
            inStep('Cart', find.byType(StratumInkWell)),
          );
          final contentRect = tester.getRect(find.byKey(contentKey));
          expect(surface.top, step.top);
          expect(surface.left, step.left);
          expect(surface.width, step.width);
          expect(surface.bottom, lessThanOrEqualTo(contentRect.top + 0.01));

          final connector = tester.getRect(_connectors.first);
          final besideTitle = axis == Axis.horizontal
              ? connector.center
              : Offset(
                  connector.center.dx,
                  tester.getCenter(find.text('Cart')).dy,
                );
          await tester.tapAt(besideTitle);
          expect(presses, ['Cart']);

          if (axis == Axis.vertical) {
            presses.clear();
            await tester.tapAt(
              Offset(connector.center.dx, contentRect.center.dy),
            );
            expect(presses, isEmpty);
          }
        });

        testWidgets('a disabled or loading step takes no press even with '
            'onPressed: ${axis.name}', (tester) async {
          await tester.pumpWidget(host(axis, listOf(axis)));

          await tester.tap(find.text('Review'));
          await tester.tap(find.text('Upload'));

          expect(presses, isEmpty);
        });

        testWidgets('mouse cursor: a mouse on a pressable step shows the basic '
            'cursor on a native desktop, a disabled or loading step the '
            'forbidden cursor, and a step with no onPressed none of its own: '
            '${axis.name}', (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          await tester.pumpWidget(host(axis, withCursorSentinel(listOf(axis))));

          final expected = {
            'Cart': SystemMouseCursors.basic,
            'Address': sentinelCursor,
            'Review': SystemMouseCursors.forbidden,
            'Upload': SystemMouseCursors.forbidden,
          };
          for (final MapEntry(key: title, value: cursor) in expected.entries) {
            expect(
              await cursorAt(tester, tester.getCenter(find.text(title))),
              cursor,
              reason: title,
            );
          }
        });

        testWidgets('keyboard and focus: Tab stops on pressable steps only '
            'and the keyboard activates them: ${axis.name}', (tester) async {
          await tester.pumpWidget(host(axis, listOf(axis)));
          final idle = ringAlpha(tester, 'Cart');

          await tabFrom(tester, 'before');
          expect(focusIn('Cart'), isTrue);
          expect(ringAlpha(tester, 'Cart'), greaterThan(idle));
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          expect(presses, ['Cart']);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(focusIn('Payment'), isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
          expect(presses, ['Cart', 'Payment']);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(nodeOf(tester, 'after').hasPrimaryFocus, isTrue);
        });
      }

      for (final axis in Axis.values) {
        testWidgets('a pressable step that starts loading drops focus and '
            'presses: ${axis.name}', (tester) async {
          await tester.pumpWidget(host(axis, listOf(axis)));
          await tabFrom(tester, 'before');
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(focusIn('Payment'), isTrue);

          await tester.pumpWidget(host(axis, listOf(axis, paymentLoads: true)));
          await tester.pump();

          expect(focusIn('Payment'), isFalse);
          await tester.tap(find.text('Payment'));
          expect(presses, isEmpty);
        });

        testWidgets('a pressable step whose onPressed turns null drops focus '
            'and Tab skips it: ${axis.name}', (tester) async {
          await tester.pumpWidget(host(axis, listOf(axis)));
          await tabFrom(tester, 'before');
          expect(focusIn('Cart'), isTrue);

          await tester.pumpWidget(
            host(axis, listOf(axis, cartPressable: false)),
          );
          await tester.pump();

          expect(focusIn('Cart'), isFalse);
          await tabFrom(tester, 'before');
          expect(focusIn('Cart'), isFalse);
          expect(focusIn('Payment'), isTrue);
        });

        testWidgets('a pressable step in right-to-left text keeps its surface '
            'over its mark and presses on a tap on the mark: ${axis.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            host(axis, listOf(axis), textDirection: TextDirection.rtl),
          );

          final surface = tester.getRect(
            inStep('Cart', find.byType(StratumInkWell)),
          );
          final mark = tester.getRect(inStep('Cart', find.byKey(_markKey)));
          expect(surface.left, lessThanOrEqualTo(mark.left));
          expect(surface.right, greaterThanOrEqualTo(mark.right));
          expect(surface.top, lessThanOrEqualTo(mark.top));
          expect(surface.bottom, greaterThanOrEqualTo(mark.bottom));

          await tester.tap(inStep('Cart', find.byKey(_markKey)));
          expect(presses, ['Cart']);
        });
      }

      for (final axis in Axis.values) {
        testWidgets(
          'keyboard and focus: Tab reaches a pressable step, then the '
          'button in its content, then the next pressable step: ${axis.name}',
          (tester) async {
            await tester.pumpWidget(
              host(axis, listOf(axis, cartContent: content)),
            );
            bool focusInContent() {
              var found = false;
              FocusManager.instance.primaryFocus?.context
                  ?.visitAncestorElements((element) {
                    found = element.widget.key == contentKey;
                    return !found;
                  });
              return found;
            }

            await tabFrom(tester, 'before');
            expect(focusIn('Cart'), isTrue);
            expect(focusInContent(), isFalse);

            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            expect(focusInContent(), isTrue);

            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            expect(focusIn('Payment'), isTrue);
            expect(focusInContent(), isFalse);
          },
        );
      }

      testWidgets('target size: a pressable step meets the tap target '
          'guideline', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            Axis.horizontal,
            listOf(
              Axis.horizontal,
              size: WidgetSize.small,
              style: StratumStepStyle.dot,
            ),
          ),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        handle.dispose();
      });

      testWidgets('target size: a narrow list of pressable steps keeps every '
          'step at the 24 px floor', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            Axis.horizontal,
            StratumSteps(
              axis: Axis.horizontal,
              size: WidgetSize.small,
              style: StratumStepStyle.dot,
              steps: [
                for (var i = 1; i <= 8; i++)
                  StratumStep(title: '$i', onPressed: () {}),
              ],
            ),
            width: 240,
          ),
        );

        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        handle.dispose();
      });

      testWidgets('a pressable step keeps its mark in line with display-only '
          'steps: horizontal', (tester) async {
        await tester.pumpWidget(
          host(
            Axis.horizontal,
            listOf(
              Axis.horizontal,
              size: WidgetSize.small,
              style: StratumStepStyle.dot,
            ),
          ),
        );

        final tops = {
          for (final title in ['Cart', 'Address', 'Payment', 'Review'])
            tester.getTopLeft(inStep(title, find.byKey(_markKey))).dy,
        };
        expect(tops, hasLength(1));
      });

      testWidgets('a pressable step keeps its text in line with its mark like '
          'a display-only step: vertical', (tester) async {
        await tester.pumpWidget(host(Axis.vertical, listOf(Axis.vertical)));

        double offsetOf(String title) =>
            tester.getTopLeft(find.text(title)).dy -
            tester.getTopLeft(inStep(title, find.byKey(_markKey))).dy;
        expect(offsetOf('Cart'), offsetOf('Address'));
        expect(offsetOf('Payment'), offsetOf('Address'));
      });

      testWidgets('a display-only step keeps its content right under its '
          'text: vertical', (tester) async {
        await tester.pumpWidget(
          host(
            Axis.vertical,
            StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.icon,
              axis: Axis.vertical,
              steps: [StratumStep(title: 'Cart', content: content)],
            ),
          ),
        );

        final gap =
            tester.getRect(find.byKey(contentKey)).top -
            tester.getRect(find.text('Cart')).bottom;
        expect(
          gap,
          StratumStepsMetrics.of(
            WidgetSize.large,
            StratumStepStyle.icon,
          ).textGap,
        );
      });

      testWidgets("a pressable step's content keeps its own semantics node: "
          'vertical', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(Axis.vertical, listOf(Axis.vertical, cartContent: content)),
        );

        final button = tester.getSemantics(
          find.bySemanticsLabel('Step 1 of 5, Cart, completed'),
        );
        final own = tester.getSemantics(find.bySemanticsLabel('Extra'));
        expect(own.id, isNot(button.id));
        expect(own.flagsCollection.isButton, isTrue);
        handle.dispose();
      });

      testWidgets('pointer and drag: a single tap presses a step', (
        tester,
      ) async {
        await tester.pumpWidget(host(Axis.vertical, listOf(Axis.vertical)));

        await tester.tap(find.text('Payment'));

        expect(presses, ['Payment']);
      });

      testWidgets('screen reader: a pressable step is one labeled button '
          'node', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(host(Axis.vertical, listOf(Axis.vertical)));

        const cart = 'Step 1 of 5, Cart, completed';
        expect(
          tester.getSemantics(find.bySemanticsLabel(cart)),
          matchesSemantics(
            label: cart,
            isButton: true,
            hasTapAction: true,
            hasFocusAction: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
          ),
        );
        expect(find.bySemanticsLabel(cart), findsOneWidget);

        final review = tester.getSemantics(
          find.bySemanticsLabel('Step 4 of 5, Review, unavailable'),
        );
        final data = review.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isEnabled, Tristate.isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
        expect(data.hasAction(SemanticsAction.focus), isFalse);

        final list = tester.getSemantics(_listNode);
        expect(list.getSemanticsData().role, SemanticsRole.list);
        var items = 0;
        list.visitChildren((child) {
          if (child.getSemanticsData().role == SemanticsRole.listItem) items++;
          return true;
        });
        expect(items, 5);
        handle.dispose();
      });

      testWidgets('a pressable vertical step grows to the platform tap target '
          'while a display-only neighbour keeps its drawn height', (
        tester,
      ) async {
        Widget list({required bool pressable}) => host(
          Axis.vertical,
          StratumSteps(
            axis: Axis.vertical,
            size: WidgetSize.large,
            style: StratumStepStyle.number,
            steps: [
              StratumStep(title: 'Cart', onPressed: pressable ? () {} : null),
              const StratumStep(title: 'Address'),
              const StratumStep(title: 'Payment'),
            ],
          ),
        );

        await tester.pumpWidget(list(pressable: false));
        final drawn = tester.getSize(stepOf('Address')).height;
        await tester.pumpWidget(list(pressable: true));

        expect(defaultTargetPlatform, TargetPlatform.android);
        expect(
          tester.getSize(inStep('Cart', find.byType(StratumInkWell))).height,
          TapTargetSize.minimumFor(TargetPlatform.android).height,
        );
        expect(tester.getSize(stepOf('Address')).height, drawn);
      });

      for (final axis in Axis.values) {
        testWidgets('text scale: twice the text size keeps the press surface '
            'over the whole wrapped text and above the content: '
            '${axis.name}', (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: host(
                axis,
                StratumSteps(
                  axis: axis,
                  size: WidgetSize.large,
                  style: StratumStepStyle.number,
                  steps: [
                    StratumStep(
                      title: 'A long title that wraps over lines',
                      description: 'A long description that wraps as well',
                      content: content,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          );

          final surface = tester.getRect(find.byType(StratumInkWell));
          final contentTop = tester.getRect(find.byKey(contentKey)).top;
          for (final text in [
            find.text('A long title that wraps over lines'),
            find.text('A long description that wraps as well'),
          ]) {
            final rect = tester.getRect(text);
            expect(rect.height, greaterThan(40));
            expect(surface.top, lessThanOrEqualTo(rect.top));
            expect(surface.bottom, greaterThanOrEqualTo(rect.bottom - 0.01));
            expect(surface.left, lessThanOrEqualTo(rect.left));
            expect(surface.right, greaterThanOrEqualTo(rect.right - 0.01));
          }
          expect(surface.bottom, lessThanOrEqualTo(contentTop + 0.01));
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('a pressable disabled step keeps its look', (tester) async {
        Widget disabled({required bool pressable}) => themedHost(
          SizedBox(
            width: _verticalWidth,
            child: StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.number,
              steps: [
                StratumStep(
                  title: 'Review',
                  status: StratumStepStatus.disabled,
                  onPressed: pressable ? () {} : null,
                ),
              ],
            ),
          ),
        );

        List<double> titleFadeOf() => [
          for (final fade in tester.widgetList<Opacity>(
            find.ancestor(
              of: find.text('Review'),
              matching: find.byType(Opacity),
            ),
          ))
            fade.opacity,
        ];

        (double, Color?) lookOf() => (
          tester
              .widget<Opacity>(
                find.descendant(of: _marks, matching: find.byType(Opacity)),
              )
              .opacity,
          tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: _marks,
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration)
              .whereType<StyleDecoration>()
              .map((decoration) => decoration.color)
              .firstOrNull,
        );

        await tester.pumpWidget(disabled(pressable: false));
        final display = lookOf();
        final displayTitleFade = titleFadeOf();
        await tester.pumpWidget(disabled(pressable: true));
        await tester.pump(const Duration(seconds: 1));

        expect(lookOf(), display);
        expect(titleFadeOf(), displayTitleFade);
      });
    });

    group('change motion', () {
      for (final change in _stepChanges) {
        testWidgets('status change crossfades the mark: ${change.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            _changing([change.before, const StratumStep(title: 'Step 2')]),
          );
          final rest = _rect(tester, _firstMarks);
          await tester.pumpWidget(
            _changing([change.after, const StratumStep(title: 'Step 2')]),
          );
          await tester.pump(_normalDuration - _oneMillisecond);

          expect(_firstMarks, findsNWidgets(2));
          expect(_fadeOf(tester, 1), inExclusiveRange(0, 1));
          expect(_fadeOf(tester, 0), inExclusiveRange(0, 1));
          expect(_rect(tester, _firstMarks, 0), rest);
          expect(_rect(tester, _firstMarks, 1), rest);

          await tester.pump(_oneMillisecond);
          expect(_fadeOf(tester, 1), 1);
          await tester.pump(_outgoingSlack);
          expect(_firstMarks, findsOneWidget);
          expect(_rect(tester, _firstMarks), rest);
        });

        testWidgets('status change shows at once with reduced motion: '
            '${change.name}', (tester) async {
          await tester.pumpWidget(
            _changing([
              change.before,
              const StratumStep(title: 'Step 2'),
            ], reduceMotion: true),
          );
          await tester.pumpWidget(
            _changing([
              change.after,
              const StratumStep(title: 'Step 2'),
            ], reduceMotion: true),
          );
          await tester.pump();

          expect(_firstMarks, findsOneWidget);
        });
      }

      testWidgets('status change fades the mark on the sine curve', (
        tester,
      ) async {
        await tester.pumpWidget(
          _changing(const [StratumStep(title: 'Step 1')]),
        );
        await tester.pumpWidget(
          _changing(const [
            StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
          ]),
        );
        await tester.pump(_normalDuration ~/ 4);

        expect(
          _fadeOf(tester, 1),
          closeTo(Curves.easeInOutSine.transform(0.25), 0.001),
        );
      });

      testWidgets('status change recolors the connector over the normal '
          'duration', (tester) async {
        const steps = [
          StratumStep(title: 'Step 1'),
          StratumStep(title: 'Step 2'),
        ];
        const done = [
          StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
          StratumStep(title: 'Step 2'),
        ];
        await tester.pumpWidget(_changing(steps));
        final color = StratumTheme.of(tester.element(_marks.first)).color;
        final before = color.border.defaults.normal;
        final after = color.icon.color.brand;
        expect(_drawnBy(tester).connector, before);

        await tester.pumpWidget(_changing(done));
        await tester.pump(_normalDuration - _oneMillisecond);
        final midway = _drawnBy(tester).connector;
        expect(midway, isNot(before));
        expect(midway, isNot(after));

        await tester.pump(_oneMillisecond);
        expect(_drawnBy(tester).connector, after);
      });

      testWidgets('status change crossfades the connector through no frame '
          'darker or lighter than both ends on the light theme', (
        tester,
      ) async {
        final light = defaultThemeSet.light;
        final page = light.color.background.defaults.normal;
        double lumaOf(Color? fill) =>
            Color.alphaBlend(fill!, page).computeLuminance();
        const steps = [
          StratumStep(title: 'Step 1'),
          StratumStep(title: 'Step 2'),
        ];
        const done = [
          StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
          StratumStep(title: 'Step 2'),
        ];
        await tester.pumpWidget(_changing(steps, theme: light));
        final begin = lumaOf(_drawnBy(tester).connector);
        final end = lumaOf(light.color.icon.color.brand);

        await tester.pumpWidget(_changing(done, theme: light));
        final frames = <double>[];
        for (var elapsed = 0; elapsed <= 400; elapsed += 16) {
          frames.add(lumaOf(_drawnBy(tester).connector));
          await tester.pump(const Duration(milliseconds: 16));
        }

        final low = begin < end ? begin : end;
        final high = begin < end ? end : begin;
        for (final frame in frames) {
          expect(frame, inInclusiveRange(low - 0.002, high + 0.002));
        }
      });

      testWidgets('status change recolors the connector at once with '
          'reduced motion', (tester) async {
        await tester.pumpWidget(
          _changing(const [
            StratumStep(title: 'Step 1'),
            StratumStep(title: 'Step 2'),
          ], reduceMotion: true),
        );
        await tester.pumpWidget(
          _changing(const [
            StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
            StratumStep(title: 'Step 2'),
          ], reduceMotion: true),
        );
        await tester.pump();

        final color = StratumTheme.of(tester.element(_marks.first)).color;
        expect(_drawnBy(tester).connector, color.icon.color.brand);
      });

      for (final change in _pressChanges) {
        testWidgets('status change crossfades the mark and recolors the '
            'connector when a step ${change.name}: horizontal', (tester) async {
          const next = StratumStep(title: 'Step 2');
          await tester.pumpWidget(
            _changing([change.before, next], axis: Axis.horizontal),
          );
          final rest = _rect(tester, _firstMarks);
          final color = StratumTheme.of(tester.element(_marks.first)).color;
          await tester.pumpWidget(
            _changing([change.after, next], axis: Axis.horizontal),
          );
          await tester.pump(_normalDuration - _oneMillisecond);

          expect(_firstMarks, findsNWidgets(2));
          expect(_fadeOf(tester, 1), inExclusiveRange(0, 1));
          expect(_rect(tester, _firstMarks, 0), rest);
          expect(_rect(tester, _firstMarks, 1), rest);
          final midway = _drawnBy(tester).connector;
          expect(midway, isNot(color.border.defaults.normal));
          expect(midway, isNot(color.icon.color.brand));

          await tester.pump(_oneMillisecond + _outgoingSlack);
          expect(_firstMarks, findsOneWidget);
        });
      }

      for (final pressable in [false, true]) {
        testWidgets('a runtime size change moves the text with the mark at '
            'once: ${pressable ? 'pressable' : 'display-only'}', (
          tester,
        ) async {
          Widget list(WidgetSize size, StratumStepStyle style) => themedHost(
            theme: motionTheme(),
            SizedBox(
              width: _verticalWidth,
              child: StratumSteps(
                axis: Axis.vertical,
                size: size,
                style: style,
                steps: [
                  StratumStep(
                    title: 'Step 1',
                    onPressed: pressable ? () {} : null,
                  ),
                  const StratumStep(title: 'Step 2'),
                ],
              ),
            ),
          );
          Offset textFromMark() =>
              tester.getTopLeft(_title(1)) - tester.getTopLeft(_marks.first);

          await tester.pumpWidget(
            list(WidgetSize.large, StratumStepStyle.number),
          );
          final before = textFromMark();
          await tester.pumpWidget(list(WidgetSize.small, StratumStepStyle.dot));
          final jumped = textFromMark();
          await tester.pump(const Duration(seconds: 1));

          expect(textFromMark(), isNot(before));
          expect(jumped, textFromMark());
        });
      }

      testWidgets('step list can shrink mid-crossfade', (tester) async {
        await tester.pumpWidget(
          _changing(const [
            StratumStep(title: 'Step 1'),
            StratumStep(title: 'Step 2'),
            StratumStep(title: 'Step 3'),
          ]),
        );
        await tester.pumpWidget(
          _changing(const [
            StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
            StratumStep(title: 'Step 2'),
            StratumStep(title: 'Step 3', loading: true),
          ]),
        );
        await tester.pump(_normalDuration ~/ 2);
        expect(find.byKey(_markKey), findsNWidgets(5));

        await tester.pumpWidget(
          _changing(const [
            StratumStep(title: 'Step 1', status: StratumStepStatus.completed),
            StratumStep(title: 'Step 2'),
          ]),
        );
        await tester.pump(_normalDuration ~/ 4);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(_markKey), findsNWidgets(2));
        expect(_title(3), findsNothing);
        expect(find.byKey(_connectorKey), findsOneWidget);
      });
    });
  });

  group('StratumSteps semantics', () {
    test('the state word maps warning and negative and no other feedback', () {
      final labels = lookupStratumLabels(const Locale('en'));
      expect(stepStateWord(labels, loading: false), isNull);
      expect(
        stepStateWord(labels, loading: false, feedback: FeedbackState.warning),
        'warning',
      );
      expect(
        stepStateWord(labels, loading: false, feedback: FeedbackState.negative),
        'error',
      );
      for (final feedback in [FeedbackState.info, FeedbackState.positive]) {
        expect(
          stepStateWord(labels, loading: false, feedback: feedback),
          isNull,
        );
      }
      expect(
        stepStateWord(labels, loading: true, feedback: FeedbackState.negative),
        'Loading',
      );
    });

    Widget localized(Widget child, Locale locale) => themedHost(
      Localizations(
        locale: locale,
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: child,
      ),
    );

    testWidgets('steps read as a list in English and Thai', (tester) async {
      final handle = tester.ensureSemantics();
      const steps = [
        StratumStep(title: 'Cart', status: StratumStepStatus.completed),
        StratumStep(title: 'Shipping', status: StratumStepStatus.current),
        StratumStep(title: 'Payment'),
        StratumStep(title: 'Review', status: StratumStepStatus.disabled),
      ];
      for (final (locale, labels) in [
        (
          const Locale('en'),
          [
            'Step 1 of 4, Cart, completed',
            'Step 2 of 4, Shipping, current',
            'Step 3 of 4, Payment, not started',
            'Step 4 of 4, Review, unavailable',
          ],
        ),
        (
          const Locale('th'),
          [
            'ขั้นที่ 1 จาก 4, Cart, เสร็จแล้ว',
            'ขั้นที่ 2 จาก 4, Shipping, ปัจจุบัน',
            'ขั้นที่ 3 จาก 4, Payment, ยังไม่เริ่ม',
            'ขั้นที่ 4 จาก 4, Review, ไม่พร้อมใช้งาน',
          ],
        ),
      ]) {
        for (final axis in Axis.values) {
          await tester.pumpWidget(
            localized(StratumSteps(axis: axis, steps: steps), locale),
          );
          expect(
            tester.getSemantics(_listNode),
            matchesSemantics(role: SemanticsRole.list),
            reason: '$locale ${axis.name}',
          );
          for (var i = 0; i < steps.length; i++) {
            expect(
              tester.getSemantics(_itemNode(i)),
              matchesSemantics(
                role: SemanticsRole.listItem,
                label: labels[i],
                textDirection: TextDirection.ltr,
              ),
              reason: '$locale ${axis.name} $i',
            );
          }
          expect(find.bySemanticsLabel('Cart'), findsNothing);
          expect(find.bySemanticsLabel('1'), findsNothing);
        }
      }
      handle.dispose();
    });

    testWidgets('a step reads its description after its status words', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        localized(
          const StratumSteps(
            steps: [
              StratumStep(
                title: 'Pack',
                description: 'Boxed',
                status: StratumStepStatus.current,
                feedbackState: FeedbackState.warning,
              ),
            ],
          ),
          const Locale('en'),
        ),
      );
      expect(
        find.bySemanticsLabel('Step 1 of 1, Pack, current, warning, Boxed'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('feedback or loading word follows the status word', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const steps = [
        StratumStep(title: 'Pack', loading: true),
        StratumStep(
          title: 'Ship',
          description: 'No address',
          status: StratumStepStatus.current,
          feedbackState: FeedbackState.negative,
        ),
        StratumStep(
          title: 'Bill',
          description: 'Old card',
          status: StratumStepStatus.completed,
          feedbackState: FeedbackState.warning,
        ),
        StratumStep(
          title: 'Done',
          description: 'Saving',
          loading: true,
          feedbackState: FeedbackState.negative,
        ),
      ];
      for (final (locale, labels) in [
        (
          const Locale('en'),
          [
            'Step 1 of 4, Pack, not started, Loading',
            'Step 2 of 4, Ship, current, error, No address',
            'Step 3 of 4, Bill, completed, warning, Old card',
            'Step 4 of 4, Done, not started, Loading, Saving',
          ],
        ),
        (
          const Locale('th'),
          [
            'ขั้นที่ 1 จาก 4, Pack, ยังไม่เริ่ม, กำลังโหลด',
            'ขั้นที่ 2 จาก 4, Ship, ปัจจุบัน, ผิดพลาด, No address',
            'ขั้นที่ 3 จาก 4, Bill, เสร็จแล้ว, คำเตือน, Old card',
            'ขั้นที่ 4 จาก 4, Done, ยังไม่เริ่ม, กำลังโหลด, Saving',
          ],
        ),
      ]) {
        await tester.pumpWidget(
          localized(const StratumSteps(steps: steps), locale),
        );
        await tester.pump(const Duration(seconds: 1));
        for (final label in labels) {
          expect(
            find.bySemanticsLabel(label),
            findsOneWidget,
            reason: '$locale $label',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('feedback word reads under the icon style', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        localized(
          const StratumSteps(
            size: WidgetSize.medium,
            style: StratumStepStyle.icon,
            steps: [
              StratumStep(
                title: 'Address',
                description: 'Street is missing',
                feedbackState: FeedbackState.warning,
              ),
              StratumStep(
                title: 'Payment',
                description: 'Card was declined',
                feedbackState: FeedbackState.negative,
              ),
            ],
          ),
          const Locale('en'),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      for (final label in [
        'Step 1 of 2, Address, not started, warning, Street is missing',
        'Step 2 of 2, Payment, not started, error, Card was declined',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      handle.dispose();
    });

    testWidgets('loading step adds no second announcement', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumSteps(
            steps: [
              StratumStep(title: 'Pack', loading: true),
              StratumStep(title: 'Ship'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final spinner = find.descendant(
        of: find.byType(StratumStep).first,
        matching: find.byType(StratumSpinnerIndeterminate),
      );
      expect(
        tester.getSemantics(_itemNode(0)),
        matchesSemantics(
          role: SemanticsRole.listItem,
          label: 'Step 1 of 2, Pack, not started, Loading',
          textDirection: TextDirection.ltr,
        ),
      );
      expect(spinner, findsOneWidget);
      expect(
        find.bySemanticsLabel('Loading'),
        findsNothing,
        reason: 'the spinner stays out of the semantics tree',
      );
      handle.dispose();
    });

    testWidgets('each step label prop replaces its entry', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumSteps(
            steps: [
              StratumStep(title: 'A', statusLabel: 'Now'),
              StratumStep(
                title: 'B',
                description: 'Cut off',
                feedbackState: FeedbackState.negative,
                stateLabel: 'Broken',
              ),
              StratumStep(title: 'C', positionLabel: 'Third'),
              StratumStep(title: 'D', loading: true, stateLabel: 'Busy'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      for (final label in [
        'Step 1 of 4, A, Now',
        'Step 2 of 4, B, not started, Broken, Cut off',
        'Third, C, not started',
        'Step 4 of 4, D, not started, Busy',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      handle.dispose();
    });

    testWidgets('step label prop replaces the built label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumSteps(
            steps: [
              StratumStep(
                title: 'Cart',
                description: 'Items',
                semanticsLabel: 'First stop',
              ),
              StratumStep(title: 'Pay'),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('First stop'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Cart')), findsNothing);
      expect(
        find.bySemanticsLabel('Step 2 of 2, Pay, not started'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a step content widget keeps its own semantics node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          StratumSteps(
            axis: Axis.vertical,
            steps: [
              StratumStep(
                title: 'Cart',
                content: Semantics(
                  button: true,
                  label: 'Edit cart',
                  child: const SizedBox(width: 40, height: 40),
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Edit cart'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Step 1 of 1, Cart, not started'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('StratumSteps accessibility gate', () {
    const longSteps = [
      StratumStep(
        title: 'Cart',
        subtitle: 'First',
        description: 'Check what you picked',
        status: StratumStepStatus.completed,
      ),
      StratumStep(
        title: 'Shipping',
        description: 'Where it goes',
        status: StratumStepStatus.current,
      ),
      StratumStep(
        title: 'Payment',
        description: 'How you pay',
        feedbackState: FeedbackState.negative,
      ),
      StratumStep(title: 'Review', status: StratumStepStatus.disabled),
    ];

    const pressableSteps = [
      StratumStep(
        title: 'Cart',
        subtitle: 'First',
        description: 'Check what you picked',
        status: StratumStepStatus.completed,
        onPressed: _pressed,
      ),
      StratumStep(
        title: 'Shipping',
        description: 'Where it goes',
        status: StratumStepStatus.current,
        onPressed: _pressed,
      ),
      StratumStep(
        title: 'Payment',
        description: 'How you pay',
        feedbackState: FeedbackState.negative,
      ),
      StratumStep(
        title: 'Review',
        status: StratumStepStatus.disabled,
        onPressed: _pressed,
      ),
    ];

    Widget pageHost(Widget child, {StratumThemeData? theme}) {
      final data = theme ?? fakeTheme;
      return themedHost(
        ColoredBox(color: data.color.background.defaults.normal, child: child),
        theme: data,
      );
    }

    testWidgets('screen reader: each step is one list item node in order', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(const StratumSteps(steps: longSteps)));
      final labels = [
        for (var i = 0; i < longSteps.length; i++)
          tester.getSemantics(_itemNode(i)).label,
      ];
      expect(labels, [
        'Step 1 of 4, Cart, completed, Check what you picked, First',
        'Step 2 of 4, Shipping, current, Where it goes',
        'Step 3 of 4, Payment, not started, error, How you pay',
        'Step 4 of 4, Review, unavailable',
      ]);
      handle.dispose();
    });

    testWidgets('contrast and labels: the pressable steps pass the labeled '
        'tap target check and paint every text and mark above its minimum', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final axis in Axis.values) {
        await tester.pumpWidget(
          pageHost(
            StratumSteps(
              axis: axis,
              size: WidgetSize.large,
              style: StratumStepStyle.number,
              steps: pressableSteps,
            ),
          ),
        );
        expect(
          find.semantics.byAction(SemanticsAction.tap),
          findsNWidgets(2),
          reason: '$axis',
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(
          _lowContrast(
            tester,
            pressableSteps,
            size: WidgetSize.large,
            style: StratumStepStyle.number,
            page: fakeTheme.color.background.defaults.normal,
          ),
          isEmpty,
          reason: '$axis',
        );
      }
      handle.dispose();
    });

    final themes = <String, StratumThemeData>{
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark!,
      'high contrast light': defaultThemeSet.highContrastLight!,
      'high contrast dark': defaultThemeSet.highContrastDark!,
    };
    final shown = [
      for (final status in [
        StratumStepStatus.completed,
        StratumStepStatus.current,
        StratumStepStatus.incomplete,
      ])
        StratumStep(
          title: status.name,
          subtitle: '${status.name} subtitle',
          description: '${status.name} description',
          status: status,
        ),
      for (final feedback in [FeedbackState.warning, FeedbackState.negative])
        StratumStep(
          title: feedback.name,
          description: '${feedback.name} description',
          feedbackState: feedback,
        ),
    ];
    for (final MapEntry(:key, :value) in themes.entries) {
      testWidgets(
        'contrast in every theme: every text and mark of each size, style, and '
        'colored look paints above its minimum in the $key theme, except the '
        'accepted gaps',
        (tester) async {
          final page = value.color.background.defaults.normal;
          final low = <String, String>{};
          for (final (size, style) in _everyDrawnPair) {
            for (final colored in [true, false]) {
              await tester.pumpWidget(
                pageHost(
                  StratumSteps(
                    size: size,
                    style: style,
                    colored: colored,
                    steps: shown,
                  ),
                  theme: value,
                ),
              );
              await tester.pump(const Duration(seconds: 1));
              for (final MapEntry(key: part, value: ratio) in _lowContrast(
                tester,
                shown,
                size: size,
                style: style,
                page: page,
              ).entries) {
                low.putIfAbsent(part, () => '$ratio at $size $style');
              }
            }
          }
          final accepted = _acceptedGaps[key]!;
          expect(
            {
              for (final MapEntry(:key, :value) in low.entries)
                if (!accepted.contains(key)) key: value,
            },
            isEmpty,
            reason: 'a pair is under its minimum',
          );
          expect(
            accepted.difference(low.keys.toSet()),
            isEmpty,
            reason: 'an accepted gap now passes; drop it from _acceptedGaps',
          );
        },
      );
    }

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a status '
          'change shows in one frame', (tester) async {
        Widget host(StratumStepStatus status) => MediaQuery(
          data: MediaQueryData(disableAnimations: app, reduceMotion: platform),
          child: themedHost(
            theme: motionTheme(normal: _normalDuration),
            StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.number,
              steps: [StratumStep(title: 'A', status: status)],
            ),
          ),
        );
        await tester.pumpWidget(host(StratumStepStatus.incomplete));
        await tester.pumpWidget(host(StratumStepStatus.completed));
        await tester.pump();

        expect(_marks, findsOneWidget);
        expect(find.byIcon(PhosphorIconsFill.checkCircle), findsOneWidget);
      });
    }

    Widget badgeHost(
      StratumStepStatus status, {
      bool app = false,
      bool platform = false,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: app, reduceMotion: platform),
      child: themedHost(
        theme: motionTheme(normal: _normalDuration),
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              style: StratumStepStyle.icon,
              steps: [StratumStep(title: 'A', status: status)],
            ),
          ),
        ),
      ),
    );

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a completed '
          'icon step shows its badge in one frame', (tester) async {
        final badge = find.byKey(const ValueKey('step-badge'));
        await tester.pumpWidget(
          badgeHost(StratumStepStatus.current, app: app, platform: platform),
        );
        await tester.pumpWidget(
          badgeHost(StratumStepStatus.completed, app: app, platform: platform),
        );
        await tester.pump();

        expect(_marks, findsOneWidget);
        expect(badge, findsOneWidget);
        final rect = tester.getRect(badge);
        await tester.pumpAndSettle();
        expect(tester.getRect(badge), rect);
      });
    }

    testWidgets('reduced motion: without it the old mark still fades out '
        'after one frame', (tester) async {
      await tester.pumpWidget(badgeHost(StratumStepStatus.current));
      await tester.pumpWidget(badgeHost(StratumStepStatus.completed));
      await tester.pump();

      expect(_marks, findsNWidgets(2));
    });

    testWidgets('text scale: twice the text size keeps the badge size', (
      tester,
    ) async {
      for (final (size, side, check) in [
        (WidgetSize.medium, 12.0, 8.0),
        (WidgetSize.small, 8.0, 6.0),
      ]) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: _horizontalWidth,
                  child: StratumSteps(
                    size: size,
                    style: StratumStepStyle.icon,
                    steps: const [
                      StratumStep(
                        title: 'A',
                        status: StratumStepStatus.completed,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        final badge = find.byKey(const ValueKey('step-badge'));
        expect(tester.takeException(), isNull, reason: '$size');
        expect(tester.getSize(badge), Size.square(side), reason: '$size');
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: badge, matching: find.byType(Icon)),
              )
              .size,
          check,
          reason: '$size',
        );
      }
    });

    testWidgets('screen reader: a completed icon step with its badge adds no '
        'semantics node', (tester) async {
      final handle = tester.ensureSemantics();
      Future<int> nodesOf(StratumStepStatus status, WidgetSize size) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: _horizontalWidth,
                child: StratumSteps(
                  size: size,
                  style: StratumStepStyle.icon,
                  steps: [StratumStep(title: 'A', status: status)],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        var count = 0;
        tester.getSemantics(_itemNode(0)).visitChildren((_) {
          count++;
          return true;
        });
        return count;
      }

      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        final withBadge = await nodesOf(StratumStepStatus.completed, size);
        expect(
          find.byKey(const ValueKey('step-badge')),
          findsOneWidget,
          reason: '$size',
        );
        final without = await nodesOf(StratumStepStatus.current, size);
        expect(withBadge, without, reason: '$size');
      }
      handle.dispose();
    });

    testWidgets('text scale: twice the text size grows the titles and '
        'descriptions without overflow', (tester) async {
      Future<double> textHeightAt(double scale, Axis axis) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: axis == Axis.horizontal ? 600 : 240,
                  child: StratumSteps(axis: axis, steps: longSteps),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$scale ${axis.name}');
        return tester.getSize(find.text('Check what you picked')).height +
            tester.getSize(find.text('Cart')).height;
      }

      for (final axis in Axis.values) {
        final normal = await textHeightAt(1, axis);
        final doubled = await textHeightAt(2, axis);
        expect(doubled, greaterThan(normal), reason: axis.name);
      }
    });

    for (final axis in Axis.values) {
      for (final customSize in [12.0, 30.0, 56.0]) {
        testWidgets('text scale: twice the text size at custom size '
            '$customSize on the ${axis.name} axis lays out without overflow', (
          tester,
        ) async {
          // Four steps at twice the text need more than the default view.
          tester.view.physicalSize = const Size(800, 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: themedHost(
                Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: axis == Axis.horizontal ? 600 : 240,
                    child: StratumSteps(
                      axis: axis,
                      customSize: customSize,
                      steps: longSteps,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));

          expect(tester.takeException(), isNull);
          final list = tester.getRect(find.byType(StratumSteps));
          for (final title in ['Cart', 'Shipping', 'Payment', 'Review']) {
            final rect = tester.getRect(find.text(title));
            expect(rect.left, greaterThanOrEqualTo(list.left - 0.5));
            expect(rect.right, lessThanOrEqualTo(list.right + 0.5));
          }
        });
      }
    }

    testWidgets('color-only meaning: under high contrast the warning, error, '
        'completed, and loading steps show a glyph or a word besides color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _highContrastHost(
          const StratumSteps(
            size: WidgetSize.large,
            style: StratumStepStyle.number,
            steps: [
              StratumStep(title: 'A', status: StratumStepStatus.completed),
              StratumStep(title: 'B', feedbackState: FeedbackState.warning),
              StratumStep(title: 'C', feedbackState: FeedbackState.negative),
              StratumStep(title: 'D', loading: true),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byIcon(PhosphorIconsFill.checkCircle), findsOneWidget);
      expect(find.byIcon(PhosphorIconsFill.warningCircle), findsOneWidget);
      expect(find.byIcon(PhosphorIconsFill.xCircle), findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

      for (final size in [WidgetSize.medium, WidgetSize.large]) {
        await tester.pumpWidget(
          _highContrastHost(
            SizedBox(
              width: _horizontalWidth,
              child: StratumSteps(
                size: size,
                style: StratumStepStyle.icon,
                steps: const [
                  StratumStep(
                    title: 'B',
                    description: 'Street is missing',
                    feedbackState: FeedbackState.warning,
                  ),
                  StratumStep(
                    title: 'C',
                    description: 'Card was declined',
                    feedbackState: FeedbackState.negative,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Street is missing'), findsOneWidget, reason: '$size');
        expect(find.text('Card was declined'), findsOneWidget, reason: '$size');
      }
    });

    for (final size in [WidgetSize.medium, WidgetSize.small]) {
      for (final colored in [true, false]) {
        testWidgets('color-only meaning: under high contrast a completed icon '
            'step shows the badge and a current one does not: ${size.name} '
            'colored $colored', (tester) async {
          await tester.pumpWidget(
            _highContrastHost(
              SizedBox(
                width: _horizontalWidth,
                child: StratumSteps(
                  size: size,
                  style: StratumStepStyle.icon,
                  colored: colored,
                  steps: const [
                    StratumStep(
                      title: 'A',
                      status: StratumStepStatus.completed,
                    ),
                    StratumStep(title: 'B', status: StratumStepStatus.current),
                  ],
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));

          final badge = find.byKey(const ValueKey('step-badge'));
          expect(
            find.descendant(
              of: find.byType(StratumStep).at(0),
              matching: badge,
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(StratumStep).at(1),
              matching: badge,
            ),
            findsNothing,
          );
        });
      }
    }

    testWidgets('theme look: the mark and connector colors follow the theme', (
      tester,
    ) async {
      Future<_Drawn> drawnUnder(StratumThemeData theme) async {
        await tester.pumpWidget(
          themedHost(
            theme: theme,
            const SizedBox(
              width: _horizontalWidth,
              child: StratumSteps(
                size: WidgetSize.large,
                style: StratumStepStyle.number,
                colored: false,
                steps: [
                  StratumStep(title: 'A', status: StratumStepStatus.completed),
                  StratumStep(title: 'B'),
                ],
              ),
            ),
          ),
        );
        return _drawnBy(tester);
      }

      final light = await drawnUnder(defaultThemeSet.light);
      final dark = await drawnUnder(defaultThemeSet.dark!);

      final lightInverse =
          defaultThemeSet.light.color.background.defaults.normalInverse;
      final darkInverse =
          defaultThemeSet.dark!.color.background.defaults.normalInverse;
      expect(light.fill, lightInverse);
      expect(dark.fill, darkInverse);
      expect(light.connector, lightInverse);
      expect(light.fill, isNot(dark.fill));
    });

    testWidgets('custom style: a passed field shows and the rest keep the '
        'theme', (tester) async {
      const custom = Color(0xFFFF0000);
      await tester.pumpWidget(
        themedHost(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: _horizontalWidth,
              child: StratumSteps(
                customStyle: WidgetStyle(backgroundColor: custom),
                steps: longSteps,
              ),
            ),
          ),
        ),
      );

      final fills = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(StratumSteps),
            matching: find.byType(DecoratedBox),
          ),
        ))
          if (box.decoration case StyleDecoration(:final color)) color,
      ];
      expect(fills, contains(custom));
      expect(tester.getSize(find.byType(StratumSteps)).width, _horizontalWidth);
    });
  });

  group('StratumSteps final edges', () {
    Widget scaled(double scale, Widget child) => MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: themedHost(Align(alignment: Alignment.topLeft, child: child)),
    );

    testWidgets('the warning sign is centered on the small dot mark and fills '
        'its 14 px slot', (tester) async {
      await tester.pumpWidget(
        scaled(
          1,
          const SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              size: WidgetSize.small,
              style: StratumStepStyle.dot,
              steps: [
                StratumStep(title: 'A', feedbackState: FeedbackState.warning),
                StratumStep(title: 'B'),
              ],
            ),
          ),
        ),
      );

      final mark = _rect(tester, _marks);
      final glyph = tester.getRect(
        find.byIcon(PhosphorIconsFill.warningCircle),
      );
      expect(glyph.center.dx, closeTo(mark.center.dx, 0.5));
      expect(glyph.center.dy, closeTo(mark.center.dy, 0.5));
      expect(glyph.size, const Size.square(14));
      expect(mark.size, const Size(14, 8));
    });

    testWidgets('the number mark holds one centered line at twice the text '
        'size, for a step 10', (tester) async {
      await tester.pumpWidget(
        scaled(
          2,
          SizedBox(
            width: 1200,
            child: StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.number,
              steps: [for (var i = 1; i <= 10; i++) StratumStep(title: 'S$i')],
            ),
          ),
        ),
      );

      final mark = _rect(tester, _marks, 9);
      final digits = tester.getRect(find.text('10'));
      expect(digits.center.dx, closeTo(mark.center.dx, 0.5));
      expect(digits.center.dy, closeTo(mark.center.dy, 0.5));
      expect(
        digits.height,
        closeTo(14, 0.5),
        reason: 'one line, text scale held',
      );
    });

    testWidgets('a loading step sends no announcement of its own', (
      tester,
    ) async {
      final announced = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            if ((message! as Map)['type'] == 'announce') {
              announced.add(message);
            }
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );

      await tester.pumpWidget(
        themedHost(
          const StratumSteps(
            steps: [
              StratumStep(title: 'A', loading: true),
              StratumStep(title: 'B', loading: true),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(announced, isEmpty);
    });

    testWidgets('a large icon step that loads draws a surface disc holding a '
        'spinner of at most 24', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: _horizontalWidth,
            child: StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.icon,
              steps: [
                StratumStep(title: 'A', loading: true),
                StratumStep(title: 'B'),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final theme = StratumTheme.of(tester.element(_marks.first));
      final fills = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: _marks.first,
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<StyleDecoration>()
          .map((decoration) => decoration.color);
      expect(fills, contains(theme.color.background.defaults.surface));
      final spinner = find.descendant(
        of: _marks.first,
        matching: find.byType(StratumSpinnerIndeterminate),
      );
      expect(tester.getSize(spinner).width, lessThanOrEqualTo(24));
    });

    testWidgets('a vertical step holds content that cannot answer an '
        'intrinsic query', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: _verticalWidth,
              child: StratumSteps(
                axis: Axis.vertical,
                steps: [
                  StratumStep(
                    title: 'A',
                    content: LayoutBuilder(
                      builder: (context, constraints) =>
                          const SizedBox(height: 30),
                    ),
                  ),
                  const StratumStep(title: 'B'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_connectors, findsOneWidget);
    });

    testWidgets('eight large icon steps fit in 320 px', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 320,
            child: StratumSteps(
              size: WidgetSize.large,
              style: StratumStepStyle.icon,
              steps: [for (var i = 1; i <= 8; i++) StratumStep(title: '$i')],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    test('shownStepFeedback keeps only warning and negative', () {
      expect(shownStepFeedback(FeedbackState.warning), FeedbackState.warning);
      expect(shownStepFeedback(FeedbackState.negative), FeedbackState.negative);
      expect(shownStepFeedback(FeedbackState.info), isNull);
      expect(shownStepFeedback(FeedbackState.positive), isNull);
      expect(shownStepFeedback(null), isNull);
    });

    test('an empty semantics label asserts', () {
      expect(
        () => StratumStep(title: 'A', semanticsLabel: ''),
        throwsAssertionError,
      );
    });
  });
}
