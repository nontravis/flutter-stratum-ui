import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps_scope.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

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

_Drawn _drawnBy(WidgetTester tester) {
  final marks = find.descendant(
    of: _marks.first,
    matching: find.byType(DecoratedBox),
  );
  final decorations = tester
      .widgetList<DecoratedBox>(marks)
      .map((box) => box.decoration);
  final icons = find.descendant(of: _marks.first, matching: find.byType(Icon));
  final Color? ink;
  if (icons.evaluate().isNotEmpty) {
    ink =
        tester.widget<Icon>(icons.first).color ??
        IconTheme.of(tester.element(icons.first)).color;
  } else {
    final texts = find.descendant(
      of: _marks.first,
      matching: find.byType(Text),
    );
    ink = texts.evaluate().isEmpty
        ? null
        : tester.widget<Text>(texts.first).style?.color;
  }
  final connectors = find.descendant(
    of: _connectors.first,
    matching: find.byType(DecoratedBox),
  );
  return _Drawn(
    fill: decorations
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
    connector: tester
        .widgetList<DecoratedBox>(connectors)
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
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: themedHost(
    theme: motionTheme(normal: _normalDuration),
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
            .descendant(of: _marks, matching: find.byIcon(StratumIcons.check))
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
              const StratumStep(title: 'S', icon: Icon(StratumIcons.bank)),
              style: StratumStepStyle.icon,
            ),
          );

          expect(
            find.descendant(
              of: _marks,
              matching: find.byIcon(StratumIcons.bank),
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
              matching: find.byIcon(StratumIcons.chatCircleText),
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
                icon: Icon(StratumIcons.bank),
              ),
              style: StratumStepStyle.icon,
            ),
          );

          expect(
            find.descendant(
              of: _marks,
              matching: find.byIcon(StratumIcons.bank),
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

        Color? glyphInk(WidgetTester tester, String glyph) =>
            tester.widget<Text>(inMark(find.text(glyph))).style?.color;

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
              inMark(find.byIcon(StratumIcons.check)),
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
          for (final (size, style) in _everyDrawnPair) {
            for (final (feedback, glyph) in [
              (FeedbackState.warning, '!'),
              (FeedbackState.negative, '\u2717'),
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

              expect(inMark(find.text(glyph)), findsOneWidget, reason: reason);
              expect(
                glyphInk(tester, glyph),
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
          expect(inMark(find.text('\u2717')), findsNothing);
          expect(inMark(find.byIcon(StratumIcons.check)), findsNothing);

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
          expect(inMark(find.text('\u2717')), findsOneWidget);
          expect(inMark(find.byIcon(StratumIcons.check)), findsNothing);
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
          status: StratumStepStatus.current,
          feedbackState: FeedbackState.negative,
        ),
        StratumStep(
          title: 'Bill',
          status: StratumStepStatus.completed,
          feedbackState: FeedbackState.warning,
        ),
        StratumStep(
          title: 'Done',
          loading: true,
          feedbackState: FeedbackState.negative,
        ),
      ];
      for (final (locale, labels) in [
        (
          const Locale('en'),
          [
            'Step 1 of 4, Pack, not started, Loading',
            'Step 2 of 4, Ship, current, error',
            'Step 3 of 4, Bill, completed, warning',
            'Step 4 of 4, Done, not started, Loading',
          ],
        ),
        (
          const Locale('th'),
          [
            'ขั้นที่ 1 จาก 4, Pack, ยังไม่เริ่ม, กำลังโหลด',
            'ขั้นที่ 2 จาก 4, Ship, ปัจจุบัน, ผิดพลาด',
            'ขั้นที่ 3 จาก 4, Bill, เสร็จแล้ว, คำเตือน',
            'ขั้นที่ 4 จาก 4, Done, ยังไม่เริ่ม, กำลังโหลด',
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
        'Step 2 of 4, B, not started, Broken',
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

    testWidgets('contrast and labels: the steps pass the text contrast and '
        'labeled tap target checks', (tester) async {
      final handle = tester.ensureSemantics();
      for (final axis in Axis.values) {
        await tester.pumpWidget(
          pageHost(StratumSteps(axis: axis, steps: longSteps)),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    final themes = <String, StratumThemeData>{
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark!,
      'high contrast light': defaultThemeSet.highContrastLight!,
      'high contrast dark': defaultThemeSet.highContrastDark!,
    };
    for (final MapEntry(:key, :value) in themes.entries) {
      testWidgets(
        'contrast in every theme: the titles, descriptions, and mark text '
        'pass in the $key theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            pageHost(
              const StratumSteps(
                size: WidgetSize.large,
                style: StratumStepStyle.number,
                steps: longSteps,
              ),
              theme: value,
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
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
        expect(find.byIcon(StratumIcons.check), findsOneWidget);
      });
    }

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

    testWidgets('color-only meaning: warning, error, completed, and loading '
        'steps show a glyph or a word besides color', (tester) async {
      await tester.pumpWidget(
        themedHost(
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

      expect(find.byIcon(StratumIcons.check), findsOneWidget);
      expect(find.text('!'), findsOneWidget);
      expect(find.text('\u2717'), findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    });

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

    testWidgets('the warning glyph sits unclipped inside the small dot mark', (
      tester,
    ) async {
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
      final glyph = tester.getRect(find.text('!'));
      expect(glyph.center.dx, closeTo(mark.center.dx, 0.5));
      expect(glyph.center.dy, closeTo(mark.center.dy, 0.5));
      final roomy = mark.inflate(0.01);
      expect(roomy.contains(glyph.topLeft), isTrue);
      expect(roomy.contains(glyph.bottomRight), isTrue);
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
