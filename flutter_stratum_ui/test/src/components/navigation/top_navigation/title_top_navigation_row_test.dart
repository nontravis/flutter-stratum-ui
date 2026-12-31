import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'top_navigation_harness.dart';

/// The row of the bar's start, center, and end cells.
RenderTopNavigationSlots _titleRow(WidgetTester tester) =>
    tester.renderObject(inBar(find.byType(TopNavigationSlots)));

/// The width in px a center slot holds before the row gives it up.
const _centerHolds = 200.0;

/// A right slot that wraps at the space between its words, so it has a least
/// width below its own.
const _rightCaption = Text('Right slot caption words', key: Key('right'));

StratumBreadcrumb _sweepTrail() => StratumBreadcrumb(
  items: [
    for (var index = 0; index < sectionCount; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: noop),
  ],
);

/// The two looks the sweep covers: the desktop one with a trail, a center, and
/// a right slot, and the phone one with a right slot and three controls.
List<SweepRow> _sweepRows() => [
  SweepRow(
    name: 'desktop title',
    bar: StratumTitleTopNavigation(
      windowSize: WindowSize.desktop,
      fullWidth: true,
      title: longPageTitle,
      icon: const Icon(Icons.home, key: Key('icon')),
      badge: const StratumBadge(label: 'Beta'),
      infoButton: boxPart('info'),
      onBack: noop,
      breadcrumbs: _sweepTrail(),
      center: const SizedBox(key: Key('center'), width: 400, height: 40),
      actions: const StratumTopNavigationActions(right: _rightCaption),
    ),
    parts: {
      'back': inBar(find.byType(StratumBackForwardButton)),
      'icon': inBar(find.byKey(const Key('icon'))),
      'trail': inBar(find.byType(StratumBreadcrumb)),
      'title': inBar(find.text(longPageTitle)),
      'badge': inBar(find.byType(StratumBadge)),
      'info': inBar(find.byKey(const Key('info'))),
      'center': inBar(find.byKey(const Key('center'))),
      'right': inBar(find.byKey(const Key('right'))),
    },
  ),
  SweepRow(
    name: 'mobile title',
    bar: StratumTitleTopNavigation(
      windowSize: WindowSize.mobile,
      fullWidth: true,
      title: longPageTitle,
      icon: const Icon(Icons.home, key: Key('icon')),
      badge: const StratumBadge(label: 'Beta'),
      infoButton: boxPart('info'),
      onBack: noop,
      actions: StratumTopNavigationActions(
        right: _rightCaption,
        searchButton: boxPart('search'),
        moreButton: boxPart('more'),
        closeButton: const StratumCloseButton(
          semanticLabel: 'Close',
          onPressed: noop,
        ),
      ),
    ),
    parts: {
      'back': inBar(find.byType(StratumBackButton)),
      'icon': inBar(find.byKey(const Key('icon'))),
      'title': inBar(find.text(longPageTitle)),
      'badge': inBar(find.byType(StratumBadge)),
      'info': inBar(find.byKey(const Key('info'))),
      'right': inBar(find.byKey(const Key('right'))),
      'search': inBar(find.byKey(const Key('search'))),
      'more': inBar(find.byKey(const Key('more'))),
      'close': inBar(find.byType(StratumCloseButton)),
    },
  ),
];

/// Expects the title to paint inside the row whenever the row is as wide as its
/// start cell's least width; a narrower row clips at its own bounds instead.
void _expectTitleInRow(WidgetTester tester, Snapshot shot, String reason) {
  final slots = tester.renderObject<RenderBox>(
    inBar(find.byType(TopNavigationSlots)),
  );
  final start = tester.renderObject<RenderTopNavigationStart>(
    inBar(find.byType(TopNavigationStart)),
  );
  if (slots.size.width < start.widths.scrolled) return;
  final row = boxRect(slots).inflate(sweepTolerance);
  final title = shot.painted['title']!;
  expect(
    row.contains(title.topLeft) && row.contains(title.bottomRight),
    isTrue,
    reason: '$reason: the title paints outside the row',
  );
}

/// The floor of [title] in the row: its first four characters and an
/// ellipsis, measured in the style the bar paints it in.
double _floorOf(WidgetTester tester, String title, double scale) {
  final text = tester.widget<Text>(inBar(find.text(title)));
  final style = DefaultTextStyle.of(tester.element(inBar(find.text(title))))
      .style
      .merge(text.style);
  final painter = TextPainter(
    text: TextSpan(text: '${title.characters.take(4)}…', style: style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.linear(scale),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

/// The widths a sweep steps through, from a full row down to 0.
final List<double> _sweepWidths = [
  3200,
  2600,
  for (var width = 2000.0; width > 400; width -= 50) width,
  for (var width = 400.0; width > 40; width -= 20) width,
  for (var width = 40.0; width > 0; width -= 8) width,
  0,
];

/// Every combination the sweep tests run over.
Iterable<({SweepRow row, TextDirection direction, double scale})>
_sweepCases() sync* {
  for (final row in _sweepRows()) {
    for (final direction in TextDirection.values) {
      for (final scale in const [1.0, 2.0]) {
        yield (row: row, direction: direction, scale: scale);
      }
    }
  }
}

/// A bar with a focus stop in every start-side slot its look draws, and
/// where each of those parts is.
class _StartFocusLook {
  const new({required this.name, required this.bar, required this.parts});

  final String name;
  final StratumTitleTopNavigation bar;
  final Map<String, Finder> parts;
}

/// The looks whose start side clips below its floor, desktop title first.
List<_StartFocusLook> _startFocusLooks() => [
  _StartFocusLook(
    name: 'desktop title',
    bar: StratumTitleTopNavigation(
      windowSize: WindowSize.desktop,
      fullWidth: true,
      title: longPageTitle,
      onBack: noop,
      onForward: noop,
      minimizeButton: barMinimizeButton,
      icon: focusPart('icon'),
      breadcrumbs: _sweepTrail(),
      infoButton: focusPart('info'),
    ),
    parts: {
      'minimize': inBar(find.byWidget(barMinimizeButton)),
      'pair': inBar(find.byType(StratumBackForwardButton)),
      'icon': inBar(find.byKey(const Key('icon'))),
      'trail': inBar(find.byType(StratumBreadcrumb)),
      'info': inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'mobile title',
    bar: StratumTitleTopNavigation(
      windowSize: WindowSize.mobile,
      fullWidth: true,
      title: longPageTitle,
      onBack: noop,
      icon: focusPart('icon'),
      infoButton: focusPart('info'),
    ),
    parts: {
      'back': inBar(find.byType(StratumBackButton)),
      'icon': inBar(find.byKey(const Key('icon'))),
      'info': inBar(find.byKey(const Key('info'))),
    },
  ),
];

/// Pumps [bar] in a row [width] px wide under the app's keys, then the frame
/// in which the bar settles which parts take focus.
Future<void> _pumpStartFocus(
  WidgetTester tester,
  StratumTitleTopNavigation bar,
  double width,
  TextDirection direction,
) async {
  await pumpHost(
    tester,
    keyboardHost(inRow(bar, width), textDirection: direction),
    view: const Size(4000, 800),
  );
  await tester.pump();
}

const _desktopIconBox = 20.0;

const _desktopTitlePad = 6.0;

const _field = StratumTextInput(placeholder: 'Search', size: WidgetSize.medium);

/// The gap between the cells of a desktop row.
const double _desktopGap = 12;

/// The width in px a center slot keeps before the start cell takes room.
const double _centerFloor = 200;

/// The keys of three 40 px actions in the right slot.
const _actionKeys = ['action 1', 'action 2', 'action 3'];

/// A breadcrumb trail about 500 px wide at the default text scale.
final _longCrumbs = StratumBreadcrumb(
  items: [
    for (var index = 0; index < 5; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: noop),
  ],
);

/// Where a slot row and its start, center, and end cells sit on screen.
class _SlotRow {
  const new({
    required this.row,
    required this.start,
    required this.center,
    required this.end,
    required this.direction,
  });

  final Rect row;
  final Rect start;
  final Rect center;
  final Rect end;
  final TextDirection direction;

  /// How far [rect] begins from the row's start edge in reading order.
  double startOf(Rect rect) => direction == TextDirection.ltr
      ? rect.left - row.left
      : row.right - rect.right;

  /// How far [rect] ends from the row's end edge in reading order.
  double endOf(Rect rect) => direction == TextDirection.ltr
      ? row.right - rect.right
      : rect.left - row.left;
}

/// The innermost slot row of the bar, or the outermost when not
/// [innermost].
_SlotRow _slotRow(
  WidgetTester tester,
  TextDirection direction, {
  bool innermost = true,
}) {
  final rows = inBar(find.byType(TopNavigationSlots));
  final slots = tester.renderObject<RenderTopNavigationSlots>(
    innermost ? rows.last : rows.first,
  );
  Rect rectOf(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;
  final start = slots.firstChild!;
  return _SlotRow(
    row: rectOf(slots),
    start: rectOf(start),
    center: rectOf(slots.childAfter(start)!),
    end: rectOf(slots.lastChild!),
    direction: direction,
  );
}

/// Expects the start and end cells at the row's edges and the center
/// filling the room between them, [gap] from each.
void _expectCenterFills(_SlotRow slots, {required double gap, String? reason}) {
  expect(
    slots.startOf(slots.start),
    closeTo(0, layoutTolerance),
    reason: reason,
  );
  expect(slots.endOf(slots.end), closeTo(0, layoutTolerance), reason: reason);
  expect(
    slots.center.width,
    closeTo(
      slots.row.width - slots.start.width - slots.end.width - 2 * gap,
      layoutTolerance,
    ),
    reason: reason,
  );
  expect(
    slots.startOf(slots.center),
    closeTo(slots.start.width + gap, layoutTolerance),
    reason: reason,
  );
}

/// A breadcrumb trail of [count] sections, each about 110 px wide at the
/// default text scale.
StratumBreadcrumb _trail(int count) => StratumBreadcrumb(
  items: [
    for (var index = 0; index < count; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: noop),
  ],
);

/// Where each part of a bar with no title and a one-link trail starts, in
/// logical px from the left edge of the bar.
const _desktopStarts = {
  'back': 42.0,
  'icon': 126.0,
  'trail': 150.0,
  'badge': 229.64,
  'info': 301.9,
};
const _phoneStarts = {'back': 8.0, 'icon': 54.0, 'badge': 94.0, 'info': 162.24};

/// A trail stub that lays out 120 wide while its widest intrinsic width stays
/// 200.
class _NarrowTrail extends SingleChildRenderObjectWidget {
  const new({super.key}) : super(child: const SizedBox(width: 120, height: 24));

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNarrowTrail();
}

class _RenderNarrowTrail extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 120;

  @override
  double computeMaxIntrinsicWidth(double height) => 200;
}

/// The parts of the bar with no title that the sweep reads.
Map<String, Finder> _bareParts() => {
  'back': inBar(find.byType(StratumBackForwardButton)),
  'trail': inBar(find.byType(StratumBreadcrumb)),
  'icon': inBar(find.byKey(const Key('icon'))),
  'badge': inBar(find.byType(StratumBadge)),
  'info': inBar(find.byKey(const Key('info'))),
  'center': inBar(find.byKey(const Key('center'))),
  'right': inBar(find.byKey(const Key('right'))),
  'more': inBar(find.byKey(const Key('more'))),
};

void main() {
  group('StratumTitleTopNavigation give-way order of a title row', () {
    testWidgets(
      'width sweep: no two parts paint over each other, and the title keeps '
      'its floor and is never clipped, at every width down to 0',
      (tester) async {
        for (final test in _sweepCases()) {
          for (final width in _sweepWidths) {
            final reason =
                '${test.row.name} ${test.direction.name} x${test.scale} '
                'at $width';
            final shot = await takeSnapshot(
              tester,
              test.row,
              width: width,
              direction: test.direction,
              scale: test.scale,
            );
            final titleFloor = _floorOf(tester, longPageTitle, test.scale);

            final names = test.row.parts.keys.toList();
            for (var first = 0; first < names.length; first++) {
              for (var second = first + 1; second < names.length; second++) {
                final a = shot.painted[names[first]]!;
                final b = shot.painted[names[second]]!;
                if (a.width <= sweepTolerance || b.width <= sweepTolerance) {
                  continue;
                }
                expect(
                  a.deflate(0.01).overlaps(b.deflate(0.01)),
                  isFalse,
                  reason: '$reason: ${names[first]} over ${names[second]}',
                );
              }
            }
            expect(
              shot.laidOut['title']!.width,
              greaterThanOrEqualTo(titleFloor - sweepTolerance),
              reason: '$reason: title floor',
            );
            _expectTitleInRow(tester, shot, reason);
          }
        }
      },
    );

    testWidgets(
      'width sweep: the parts give up room in order, each at its floor '
      'before the next moves, and the end cell clips only after them all',
      (tester) async {
        for (final test in _sweepCases()) {
          final wide = await takeSnapshot(
            tester,
            test.row,
            width: _sweepWidths.first,
            direction: test.direction,
            scale: test.scale,
          );
          final titleFloor = _floorOf(tester, longPageTitle, test.scale);
          final trail = test.row.parts['trail'];
          final trailLeast = trail == null
              ? 0.0
              : tester
                    .renderObject<RenderBox>(trail)
                    .getMinIntrinsicWidth(double.infinity);
          final rightLeast = tester
              .renderObject<RenderBox>(test.row.parts['right']!)
              .getMinIntrinsicWidth(double.infinity);
          final rightFull = wide.paintedWidth('right');
          final titleFull = wide.paintedWidth('title');
          final endParts = [
            for (final name in const ['right', 'search', 'more', 'close'])
              if (test.row.parts.containsKey(name)) name,
          ];

          for (final width in _sweepWidths) {
            final reason =
                '${test.row.name} ${test.direction.name} x${test.scale} '
                'at $width';
            final shot = await takeSnapshot(
              tester,
              test.row,
              width: width,
              direction: test.direction,
              scale: test.scale,
            );

            final trailAtLeast =
                trail == null ||
                shot.paintedWidth('trail') <= trailLeast + sweepTolerance;
            final centerMoved =
                test.row.hasCenter &&
                shot.paintedWidth('center') < _centerHolds - sweepTolerance;
            final centerAtFloor =
                !test.row.hasCenter ||
                shot.paintedWidth('center') <= sweepTolerance;
            final rightMoved =
                shot.paintedWidth('right') < rightFull - sweepTolerance;
            final rightAtLeast =
                shot.paintedWidth('right') <= rightLeast + sweepTolerance;
            final titleMoved =
                shot.paintedWidth('title') < titleFull - sweepTolerance;
            final titleAtFloor =
                shot.paintedWidth('title') <= titleFloor + sweepTolerance;
            final endClipped = endParts.any(shot.isClipped);

            if (centerMoved) expect(trailAtLeast, isTrue, reason: reason);
            if (rightMoved) {
              expect(trailAtLeast && centerAtFloor, isTrue, reason: reason);
            }
            if (titleMoved) {
              expect(
                trailAtLeast && centerAtFloor && rightAtLeast,
                isTrue,
                reason: reason,
              );
            }
            if (endClipped) {
              expect(
                trailAtLeast && centerAtFloor && rightAtLeast && titleAtFloor,
                isTrue,
                reason: '$reason: the end cell clipped before the rest',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'the right slot clips before the end-cell controls, and the controls '
      'clip off the row end edge only when the right slot shows nothing',
      (tester) async {
        final row = _sweepRows()[1];
        var rightClippedFirst = false;
        var controlsClipped = false;
        for (final direction in TextDirection.values) {
          for (final width in _sweepWidths) {
            final shot = await takeSnapshot(
              tester,
              row,
              width: width,
              direction: direction,
              scale: 1,
            );
            final controls = ['search', 'more', 'close'];
            if (controls.any(shot.isClipped)) {
              controlsClipped = true;
              expect(
                shot.paintedWidth('right'),
                lessThanOrEqualTo(sweepTolerance),
              );
            }
            if (shot.isClipped('right') &&
                !controls.any(shot.isClipped) &&
                shot.paintedWidth('right') > sweepTolerance) {
              rightClippedFirst = true;
            }
          }
        }
        expect(rightClippedFirst, isTrue);
        expect(controlsClipped, isTrue);
      },
    );

    testWidgets(
      'text scale: at 200 percent a 320 px mobile row with back, an icon, '
      'a title, a badge, an info control, and three end-cell controls paints '
      'no part over another and holds the title floor',
      (tester) async {
        for (final direction in TextDirection.values) {
          for (final row in _sweepRows().skip(1)) {
            final shot = await takeSnapshot(
              tester,
              row,
              width: 320,
              direction: direction,
              scale: 2,
            );
            final reason = '${row.name} ${direction.name}';
            final names = row.parts.keys.toList();
            for (var first = 0; first < names.length; first++) {
              for (var second = first + 1; second < names.length; second++) {
                final a = shot.painted[names[first]]!;
                final b = shot.painted[names[second]]!;
                if (a.width <= sweepTolerance || b.width <= sweepTolerance) {
                  continue;
                }
                expect(
                  a.deflate(0.01).overlaps(b.deflate(0.01)),
                  isFalse,
                  reason: '$reason: ${names[first]} over ${names[second]}',
                );
              }
            }
            expect(
              shot.laidOut['title']!.width,
              greaterThanOrEqualTo(
                _floorOf(tester, longPageTitle, 2) - sweepTolerance,
              ),
              reason: reason,
            );
            _expectTitleInRow(tester, shot, reason);
          }
        }
      },
    );

    testWidgets(
      'a title row answers a dry layout the size it lays out at, wide and '
      'under the sum of its floors',
      (tester) async {
        for (final row in _sweepRows()) {
          for (final width in const [3200.0, 1200.0, 700.0, 300.0, 40.0]) {
            await takeSnapshot(
              tester,
              row,
              width: width,
              direction: TextDirection.ltr,
              scale: 1,
            );
            final slots = tester.renderObject<RenderBox>(
              inBar(find.byType(TopNavigationSlots)),
            );
            expect(
              slots.getDryLayout(slots.constraints),
              slots.size,
              reason: '${row.name} at $width',
            );
          }
        }
      },
    );

    testWidgets(
      'a control clipped to nothing leaves the focus order and the semantics '
      'tree, and one clipped in part keeps both',
      (tester) async {
        final handle = tester.ensureSemantics();
        final row = _sweepRows()[1];
        var sawPartial = false;
        for (final width in const [40.0, 0.0]) {
          await takeSnapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          expect(
            inBar(find.bySemanticsLabel('Close')).evaluate(),
            isEmpty,
            reason: 'semantics at $width',
          );
          expect(
            focusableIn(tester, inBar(find.byType(StratumCloseButton))),
            isEmpty,
            reason: 'focus at $width',
          );
        }
        // Steps finer than the narrowest control, so one lands inside it.
        for (final width in [for (var w = 2000.0; w > 400; w -= 10) w]) {
          final shot = await takeSnapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          if (shot.isClipped('close') &&
              shot.paintedWidth('close') > sweepTolerance) {
            sawPartial = true;
            expect(
              inBar(find.bySemanticsLabel('Close')).evaluate(),
              isNotEmpty,
              reason: 'partly shown at $width',
            );
          }
        }
        expect(sawPartial, isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'a start part clipped to nothing leaves the Tab order: every stop sits '
      'inside the bar below the start floor',
      (tester) async {
        const info = StratumIconButton(
          icon: Icons.info_outline,
          semanticLabel: 'Info',
          style: StratumButtonStyle.ghost,
          onPressed: noop,
        );
        final bars = [
          StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            title: longPageTitle,
            onBack: noop,
            onForward: noop,
            minimizeButton: barMinimizeButton,
            breadcrumbs: _sweepTrail(),
            infoButton: info,
          ),
          const StratumTitleTopNavigation(
            windowSize: WindowSize.mobile,
            fullWidth: true,
            title: longPageTitle,
            onBack: noop,
            infoButton: info,
          ),
        ];
        for (final bar in bars) {
          await tester.pumpWidget(const SizedBox());
          await _pumpStartFocus(tester, bar, 1400, TextDirection.ltr);
          for (final width in const [300.0, 200.0, 120.0, 90.0, 60.0, 0.0]) {
            await _pumpStartFocus(tester, bar, width, TextDirection.ltr);
            final row = _titleRow(tester);
            for (var press = 0; press <= 12; press++) {
              if (press > 0) {
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                await tester.pump();
              }
              final focus = FocusManager.instance.primaryFocus;
              if (focus == null || focus.context == null) continue;
              final isInBar =
                  focus.context!
                      .findAncestorWidgetOfExactType<
                        StratumTitleTopNavigation
                      >() !=
                  null;
              if (!isInBar) continue;
              expect(
                isInRow(focus, row),
                isTrue,
                reason:
                    'press $press at $width: ${focus.rect} vs '
                    '${boxRect(row)}',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: a start part the row clips or squeezes to nothing '
      'takes no focus, and one that shows any of itself takes it, in both '
      'directions',
      (tester) async {
        for (final look in _startFocusLooks()) {
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(const SizedBox());
            await _pumpStartFocus(tester, look.bar, 1400, direction);
            final nodes = {
              for (final MapEntry(:key, :value) in look.parts.entries)
                key: focusableIn(tester, value),
            };
            final hidden = <String>{};
            for (var width = 600.0; width >= 0; width -= 4) {
              await _pumpStartFocus(tester, look.bar, width, direction);
              final row = _titleRow(tester);
              for (final MapEntry(key: name, value: partNodes)
                  in nodes.entries) {
                expect(partNodes, isNotEmpty, reason: '${look.name} $name');
                final part = look.parts[name]!;
                final shows = paintedRect(tester.renderObject(part))
                    .intersect(roomOf(tester, part));
                final isShown = partNodes.any(
                  (node) => node.rect.intersect(shows).width > sweepTolerance,
                );
                if (!isShown) hidden.add(name);
                for (final node in partNodes) {
                  expect(
                    node.canRequestFocus,
                    isShown,
                    reason:
                        '${look.name} ${direction.name} $name at $width: '
                        '${node.rect} vs ${boxRect(row)}',
                  );
                }
              }
            }
            expect(
              hidden,
              look.parts.keys.toSet(),
              reason: '${look.name} ${direction.name}: every part clips away',
            );
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: arrow keys never reach a start part the row clips '
      'to nothing',
      (tester) async {
        final look = _startFocusLooks().first;
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(const SizedBox());
          await _pumpStartFocus(tester, look.bar, 200, direction);
          final row = _titleRow(tester);
          expect(row.clipsOverflow, isTrue);
          focusableIn(tester, look.parts['minimize']!).first.requestFocus();
          await tester.pump();
          for (final key in [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowLeft,
          ]) {
            for (var press = 0; press < 8; press++) {
              await tester.sendKeyEvent(key);
              await tester.pump();
              final focus = FocusManager.instance.primaryFocus!;
              expect(
                isInRow(focus, row),
                isTrue,
                reason:
                    '${direction.name} ${key.keyLabel} $press: '
                    '${focus.debugLabel} ${focus.rect} vs ${boxRect(row)}',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: a start part the row clips to nothing refuses a '
      'focus request, gives up the focus it holds, and takes focus again once '
      'the row shows it',
      (tester) async {
        final look = _startFocusLooks().first;
        const clippedAt = {'info': 200.0, 'minimize': 0.0};
        for (final direction in TextDirection.values) {
          for (final MapEntry(key: name, value: narrow) in clippedAt.entries) {
            final at = '${direction.name} $name';
            await tester.pumpWidget(const SizedBox());
            await _pumpStartFocus(tester, look.bar, 1400, direction);
            final stop = focusableIn(tester, look.parts[name]!).first;

            await _pumpStartFocus(tester, look.bar, narrow, direction);
            stop.requestFocus();
            await tester.pump();
            expect(stop.hasFocus, isFalse, reason: '$at: request while hidden');

            await _pumpStartFocus(tester, look.bar, 1400, direction);
            stop.requestFocus();
            await tester.pump();
            expect(stop.hasFocus, isTrue, reason: '$at: request while shown');

            await _pumpStartFocus(tester, look.bar, narrow, direction);
            expect(stop.hasFocus, isFalse, reason: '$at: held as row shrinks');

            await _pumpStartFocus(tester, look.bar, 1400, direction);
            stop.requestFocus();
            await tester.pump();
            expect(stop.hasFocus, isTrue, reason: '$at: after the row widens');
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: a focused start part the row clips only in part '
      'keeps focus',
      (tester) async {
        final look = _startFocusLooks().first;
        await _pumpStartFocus(tester, look.bar, 1400, TextDirection.ltr);
        final info = focusableIn(tester, look.parts['info']!).single
          ..requestFocus();
        await tester.pump();
        var sawPartial = false;
        for (var width = 600.0; width >= 0 && !sawPartial; width -= 2) {
          await _pumpStartFocus(tester, look.bar, width, TextDirection.ltr);
          final shown = info.rect.intersect(boxRect(_titleRow(tester))).width;
          if (shown <= sweepTolerance ||
              shown >= info.rect.width - sweepTolerance) {
            continue;
          }
          sawPartial = true;
          expect(info.hasFocus, isTrue, reason: '$shown px shown at $width');
        }
        expect(sawPartial, isTrue);
      },
    );

    testWidgets(
      'a layout builder in the right slot lays out in a row with room, with no '
      'intrinsic query',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('right'), width: 40, height: 40),
        );
        for (final window in [WindowSize.mobile, WindowSize.desktop]) {
          await pumpHost(
            tester,
            localizedHost(
              StratumTitleTopNavigation(
                windowSize: window,
                fullWidth: true,
                title: pageTitle,
                actions: StratumTopNavigationActions(right: builder),
              ),
            ),
            view: const Size(800, 800),
          );
          expect(tester.takeException(), isNull, reason: window.name);
          expect(find.byKey(const Key('right')), findsOneWidget);
        }
      },
    );

    testWidgets(
      'a row narrower than its start cell floor clips at the bar edge and '
      'nothing paints outside it',
      (tester) async {
        for (final row in _sweepRows()) {
          for (final width in const [60.0, 24.0, 0.0]) {
            final shot = await takeSnapshot(
              tester,
              row,
              width: width,
              direction: TextDirection.ltr,
              scale: 1,
            );
            final slots = tester.renderObject<RenderBox>(
              inBar(find.byType(TopNavigationSlots)),
            );
            expect(
              slots,
              paints..clipRect(rect: Offset.zero & slots.size),
              reason: '${row.name} at $width: the row clips at its bounds',
            );
            final bounds = boxRect(slots).inflate(sweepTolerance);
            for (final entry in shot.painted.entries) {
              final rect = entry.value;
              if (rect.width <= sweepTolerance) continue;
              expect(
                bounds.contains(rect.topLeft) &&
                    bounds.contains(rect.bottomRight),
                isTrue,
                reason: '${row.name} ${entry.key} at $width',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'focus: a focused end control that the row clips to nothing loses focus '
      'after the next frame, and one clipped only in part keeps it',
      (tester) async {
        final node = FocusNode(debugLabel: 'search');
        addTearDown(node.dispose);
        final row = SweepRow(
          name: 'mobile title',
          bar: StratumTitleTopNavigation(
            windowSize: WindowSize.mobile,
            fullWidth: true,
            title: longPageTitle,
            onBack: noop,
            actions: StratumTopNavigationActions(
              searchButton: Focus(
                key: const Key('search'),
                focusNode: node,
                child: const SizedBox(width: 40, height: 40),
              ),
              moreButton: boxPart('more'),
            ),
          ),
          parts: {'search': inBar(find.byKey(const Key('search')))},
        );
        Future<Snapshot> at(double width) async {
          final shot = await takeSnapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          return shot;
        }

        var partialWidth = -1.0;
        for (final width in _sweepWidths) {
          final shot = await at(width);
          if (shot.isClipped('search') &&
              shot.paintedWidth('search') > sweepTolerance) {
            partialWidth = width;
            break;
          }
        }
        expect(partialWidth, greaterThanOrEqualTo(0));

        node.requestFocus();
        await tester.pump();
        expect(node.hasFocus, isTrue);
        await at(partialWidth);
        expect(node.hasFocus, isTrue, reason: 'clipped in part');

        await at(0);
        expect(node.hasFocus, isFalse, reason: 'clipped to nothing');
      },
    );

    testWidgets(
      'end cell clips the right slot first, then the controls after it off '
      'the end edge, then the controls before it, and a control clipped to '
      'nothing leaves the focus order and the semantics tree',
      (tester) async {
        final handle = tester.ensureSemantics();
        final nodes = {
          for (final name in ['search', 'more', 'right'])
            name: FocusNode(debugLabel: name),
        };
        addTearDown(() {
          for (final node in nodes.values) {
            node.dispose();
          }
        });
        Widget stub(String name) => Semantics(
          label: name,
          button: true,
          child: Focus(
            key: Key(name),
            focusNode: nodes[name],
            child: const SizedBox(width: 40, height: 40),
          ),
        );
        final row = SweepRow(
          name: 'mobile title',
          bar: StratumTitleTopNavigation(
            windowSize: WindowSize.mobile,
            fullWidth: true,
            title: longPageTitle,
            onBack: noop,
            actions: StratumTopNavigationActions(
              searchButton: stub('search'),
              sortButton: const StratumSortButton(
                semanticLabel: 'sort',
                onPressed: noop,
              ),
              filterButton: const StratumFilterButton(
                semanticLabel: 'filter',
                onPressed: noop,
              ),
              right: stub('right'),
              moreButton: stub('more'),
              closeButton: const StratumCloseButton(
                semanticLabel: 'close',
                onPressed: noop,
              ),
            ),
          ),
          parts: {
            'search': inBar(find.byKey(const Key('search'))),
            'sort': inBar(find.byType(StratumSortButton)),
            'filter': inBar(find.byType(StratumFilterButton)),
            'right': inBar(find.byKey(const Key('right'))),
            'more': inBar(find.byKey(const Key('more'))),
            'close': inBar(find.byType(StratumCloseButton)),
          },
        );
        const before = ['search', 'sort', 'filter'];
        const after = ['more', 'close'];
        final clippedAt = <String, bool>{};
        for (final direction in TextDirection.values) {
          for (final focused in ['search', 'more', 'right']) {
            for (final width in _sweepWidths) {
              final shot = await takeSnapshot(
                tester,
                row,
                width: width,
                direction: direction,
                scale: 1,
              );
              await tester.pump();
              final reason = '${direction.name} $focused at $width';
              final labels = {
                for (final node in nodesUnder(tester.getSemantics(barFinder)))
                  node.label,
              };
              for (final name in row.parts.keys) {
                final isShown = shot.paintedWidth(name) > sweepTolerance;
                expect(labels.contains(name), isShown, reason: '$name $reason');
              }
              if (nodes.containsKey(focused)) {
                if (shot.paintedWidth(focused) > sweepTolerance) {
                  nodes[focused]!.requestFocus();
                  await tester.pump();
                  expect(nodes[focused]!.hasFocus, isTrue, reason: reason);
                } else {
                  expect(nodes[focused]!.hasFocus, isFalse, reason: reason);
                }
              }
              final isAfterClipped = after.any(shot.isClipped);
              final isBeforeClipped = before.any(shot.isClipped);
              if (isAfterClipped) {
                expect(shot.paintedWidth('right'), 0, reason: reason);
                clippedAt['after'] = true;
              }
              if (isBeforeClipped) {
                for (final name in after) {
                  expect(shot.paintedWidth(name), 0, reason: '$name $reason');
                }
                clippedAt['before'] = true;
              }
              if (shot.isClipped('right')) clippedAt['right'] = true;
              if (shot.isClipped('right') && !isAfterClipped) {
                for (final name in [...before, ...after]) {
                  expect(shot.isClipped(name), isFalse, reason: reason);
                }
              }
            }
          }
        }
        expect(clippedAt.keys, containsAll(['right', 'after', 'before']));
        handle.dispose();
      },
    );

    for (final width in const [320.0, 360.0]) {
      for (final direction in TextDirection.values) {
        testWidgets('keyboard and focus: on a ${width.toInt()} px phone with '
            '${direction.name} text each end button leaves the focus order and '
            'the semantics tree alone once none of it shows', (tester) async {
          final handle = tester.ensureSemantics();
          final nodes = {
            for (final name in ['search', 'right', 'more'])
              name: FocusNode(debugLabel: name),
          };
          addTearDown(() {
            for (final node in nodes.values) {
              node.dispose();
            }
          });
          final row = SweepRow(
            name: 'mobile title',
            bar: StratumTitleTopNavigation(
              windowSize: WindowSize.mobile,
              fullWidth: true,
              title: longPageTitle,
              onBack: noop,
              infoButton: boxPart('info'),
              actions: StratumTopNavigationActions(
                searchButton: namedStop('search', nodes['search']!),
                sortButton: const StratumSortButton(
                  semanticLabel: 'sort',
                  onPressed: noop,
                ),
                filterButton: const StratumFilterButton(
                  semanticLabel: 'filter',
                  onPressed: noop,
                ),
                right: namedStop('right', nodes['right']!),
                moreButton: namedStop('more', nodes['more']!),
                closeButton: const StratumCloseButton(
                  semanticLabel: 'close',
                  onPressed: noop,
                ),
              ),
            ),
            parts: {
              'search': inBar(find.byKey(const Key('search'))),
              'sort': inBar(find.byType(StratumSortButton)),
              'filter': inBar(find.byType(StratumFilterButton)),
              'right': inBar(find.byKey(const Key('right'))),
              'more': inBar(find.byKey(const Key('more'))),
              'close': inBar(find.byType(StratumCloseButton)),
            },
          );

          final shot = await takeSnapshot(
            tester,
            row,
            width: width,
            direction: direction,
            scale: 1,
          );
          await tester.pump();

          final labels = {
            for (final node in nodesUnder(tester.getSemantics(barFinder)))
              node.label,
          };
          for (final name in row.parts.keys) {
            final isShown = shot.paintedWidth(name) > sweepTolerance;
            expect(labels.contains(name), isShown, reason: name);
            expect(
              focusableIn(tester, row.parts[name]!),
              isShown ? isNotEmpty : isEmpty,
              reason: name,
            );
          }
          if (width == 320) {
            expect(
              row.parts.keys.where(
                (name) => shot.paintedWidth(name) <= sweepTolerance,
              ),
              isNotEmpty,
            );
            expect(
              row.parts.keys.where(
                (name) =>
                    shot.isClipped(name) &&
                    shot.paintedWidth(name) > sweepTolerance,
              ),
              isNotEmpty,
            );
          }
          handle.dispose();
        });
      }
    }

    testWidgets(
      'keyboard and focus: a button that comes or goes leaves the focus of the '
      'buttons beside it',
      (tester) async {
        final node = FocusNode(debugLabel: 'more');
        addTearDown(node.dispose);
        Future<void> pumpBar({
          required bool hasSort,
          required bool hasFilter,
        }) async {
          await pumpHost(
            tester,
            localizedHost(
              StratumTitleTopNavigation(
                windowSize: WindowSize.mobile,
                fullWidth: true,
                title: pageTitle,
                onBack: noop,
                actions: StratumTopNavigationActions(
                  sortButton: hasSort
                      ? const StratumSortButton(
                          semanticLabel: 'sort',
                          onPressed: noop,
                        )
                      : null,
                  filterButton: hasFilter
                      ? const StratumFilterButton(
                          semanticLabel: 'filter',
                          onPressed: noop,
                        )
                      : null,
                  moreButton: namedStop('more', node),
                ),
              ),
            ),
          );
          await tester.pump();
        }

        await pumpBar(hasSort: true, hasFilter: false);
        node.requestFocus();
        await tester.pump();
        expect(node.hasPrimaryFocus, isTrue);

        await pumpBar(hasSort: true, hasFilter: true);
        expect(node.hasPrimaryFocus, isTrue, reason: 'filter added');

        await pumpBar(hasSort: false, hasFilter: true);
        expect(node.hasPrimaryFocus, isTrue, reason: 'sort removed');
      },
    );

    testWidgets(
      'keyboard and focus: a button removed from a group leaves the focus of '
      'the button after it in that group',
      (tester) async {
        Future<void> pumpBar({required bool hasSort}) async {
          await pumpHost(
            tester,
            localizedHost(
              StratumTitleTopNavigation(
                windowSize: WindowSize.mobile,
                fullWidth: true,
                title: pageTitle,
                onBack: noop,
                actions: StratumTopNavigationActions(
                  sortButton: hasSort
                      ? const StratumSortButton(
                          semanticLabel: 'sort',
                          onPressed: noop,
                        )
                      : null,
                  filterButton: const StratumFilterButton(
                    semanticLabel: 'filter',
                    onPressed: noop,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
        }

        await pumpBar(hasSort: true);
        final node = focusableIn(
          tester,
          inBar(find.byType(StratumFilterButton)),
        ).single..requestFocus();
        await tester.pump();
        expect(node.hasPrimaryFocus, isTrue);

        await pumpBar(hasSort: false);
        expect(node.hasPrimaryFocus, isTrue, reason: 'sort removed');
      },
    );
  });

  group('StratumTitleTopNavigation slot row yields in order', () {
    testWidgets(
      'text scale: at 200 percent a desktop title with every start part, a '
      'center slot, and three actions keeps the actions whole and shows no '
      'overflow',
      (tester) async {
        for (final direction in TextDirection.values) {
          for (final fullWidth in [true, false]) {
            final reason = '${direction.name} fullWidth $fullWidth';
            await pumpWide(
              tester,
              partsBar(
                window: WindowSize.desktop,
                fullWidth: fullWidth,
                parts: const {
                  'back',
                  'title',
                  'minimize',
                  'icon',
                  'badge',
                  'info',
                  'breadcrumbs',
                },
                center: const SizedBox(width: 120, height: 40),
                right: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final name in _actionKeys)
                      SizedBox(key: Key(name), width: 40, height: 40),
                  ],
                ),
              ),
              view: const Size(1024, 800),
              textScale: 2,
              textDirection: direction,
            );
            expect(tester.takeException(), isNull, reason: reason);
            for (final name in _actionKeys) {
              expect(
                tester.getSize(byKeyInBar(name)),
                const Size(actionSide, actionSide),
                reason: '$reason $name',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'a desktop title with a long breadcrumb trail leaves a full-width center '
      'field all the room the start and end cells leave',
      (tester) async {
        for (final direction in TextDirection.values) {
          await pumpWide(
            tester,
            StratumTitleTopNavigation(
              windowSize: WindowSize.desktop,
              fullWidth: true,
              onBack: noop,
              title: pageTitle,
              icon: const Icon(Icons.home, key: Key('icon')),
              badge: betaBadge,
              infoButton: boxPart('info'),
              breadcrumbs: _longCrumbs,
              center: _field,
              actions: const StratumTopNavigationActions(
                right: SizedBox(key: Key('right'), width: 120, height: 40),
              ),
            ),
            view: const Size(1280, 800),
            textDirection: direction,
          );
          expect(tester.takeException(), isNull, reason: direction.name);
          final slots = _slotRow(tester, direction);
          expect(slots.center.width, greaterThan(0), reason: direction.name);
          _expectCenterFills(slots, gap: _desktopGap, reason: direction.name);
        }
      },
    );
  });

  group('StratumTitleTopNavigation row under pressure', () {
    testWidgets(
      'a wide center leaves the desktop title its fixed parts whole and clear '
      'of the center',
      (tester) async {
        Future<Map<String, Rect>> rectsWith(Widget? center) async {
          await pumpWide(
            tester,
            partsBar(
              window: WindowSize.desktop,
              parts: const {'back', 'title', 'icon', 'badge', 'info'},
              center: center,
            ),
            view: const Size(900, 800),
          );
          expect(tester.takeException(), isNull);
          return {
            'back': tester.getRect(
              inBar(find.byType(StratumBackForwardButton)),
            ),
            'icon': tester.getRect(byKeyInBar('icon')),
            'badge': tester.getRect(inBar(find.byType(StratumBadge))),
            'info': tester.getRect(byKeyInBar('info')),
          };
        }

        final alone = await rectsWith(null);
        final squeezed = await rectsWith(
          const SizedBox(key: Key('center'), width: 2000, height: 40),
        );
        final center = tester.getRect(byKeyInBar('center'));
        for (final MapEntry(key: name, value: rect) in squeezed.entries) {
          expect(rect.size, alone[name]!.size, reason: name);
          expect(rect.right, lessThanOrEqualTo(center.left), reason: name);
        }
      },
    );

    testWidgets(
      'keyboard: the minimize button keeps focus and a center field keeps its '
      'text while the window grows past the room beside the row',
      (tester) async {
        await pumpWide(
          tester,
          partsBar(
            window: WindowSize.desktop,
            parts: const {'back', 'title', 'minimize'},
            fullWidth: false,
            center: const StratumTextInput(placeholder: 'Find'),
          ),
          view: const Size(1000, 800),
        );
        await tester.enterText(inBar(find.byType(EditableText)), 'kept');
        bool minimizeHasFocus() =>
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<StratumIconButton>() ==
            barMinimizeButton;
        final minimize = inBar(find.byWidget(barMinimizeButton));
        final element = tester.element(minimize);
        Focus.of(
          tester.element(
            find.descendant(of: minimize, matching: find.byType(Icon)),
          ),
        ).requestFocus();
        await tester.pump();
        expect(minimizeHasFocus(), isTrue);
        final node = FocusManager.instance.primaryFocus;

        tester.view.physicalSize = const Size(1300, 800);
        await tester.pump();

        expect(tester.element(minimize), same(element));
        expect(FocusManager.instance.primaryFocus, same(node));
        expect(inBar(find.text('kept')), findsOneWidget);
      },
    );
  });

  group('the title keeps its room before the breadcrumbs', () {
    testWidgets(
      'a short title leaves the breadcrumbs all the room it does not use',
      (tester) async {
        await pumpWide(
          tester,
          titleBar(breadcrumbs: _trail(6)),
          view: const Size(740, 800),
        );

        final split = titleSplit(tester);
        final group = split.lastChild!;
        final trail = split.firstChild!;
        final room = split.constraints.maxWidth;
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          lessThan(trail.getMaxIntrinsicWidth(double.infinity)),
        );
        expect(
          group.size.width,
          closeTo(group.getMaxIntrinsicWidth(double.infinity), layoutTolerance),
        );
        final gap = boxRect(group).left - boxRect(trail).right;
        expect(gap, greaterThan(0));
        expect(
          group.size.width + gap + trail.size.width,
          closeTo(room, layoutTolerance),
        );
        expect(split.size.width, closeTo(room, layoutTolerance));
        expect(
          boxRect(group).right,
          closeTo(boxRect(split).right, layoutTolerance),
        );
      },
    );

    testWidgets(
      'the breadcrumbs shrink to their least width before the title cuts',
      (tester) async {
        await pumpWide(
          tester,
          titleBar(title: longPageTitle, breadcrumbs: _trail(6)),
          view: const Size(760, 800),
        );

        final split = titleSplit(tester);
        final trail = split.firstChild!;
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          closeTo(trail.getMinIntrinsicWidth(double.infinity), layoutTolerance),
        );
        expect(
          tester
              .renderObject<RenderParagraph>(inBar(find.text(longPageTitle)))
              .didExceedMaxLines,
          isTrue,
        );
        expect(breadcrumbFitRow(tester).scrolls, isFalse);
      },
    );

    testWidgets('a title and breadcrumbs that fit both keep their own widths', (
      tester,
    ) async {
      await pumpWide(tester, titleBar(breadcrumbs: shortTrail), view: wideView);

      final split = titleSplit(tester);
      final group = split.lastChild!;
      final trail = split.firstChild!;
      expect(
        group.size.width,
        closeTo(group.getMaxIntrinsicWidth(double.infinity), layoutTolerance),
      );
      expect(
        trail.size.width,
        closeTo(trail.getMaxIntrinsicWidth(double.infinity), layoutTolerance),
      );
      expect(split.size.width, lessThan(tester.getSize(barFinder).width));
      expect(split.size.width, closeTo(split.getMaxIntrinsicWidth(0), 1));
    });

    testWidgets(
      'a row narrower than the breadcrumbs least width scrolls the trail '
      'inside the row',
      (tester) async {
        final bar = titleBar(title: longPageTitle, breadcrumbs: _trail(6));
        await pumpWide(tester, bar, view: wideView);
        final least = titleSplit(tester).getMinIntrinsicWidth(double.infinity);

        await pumpWide(tester, bar, view: Size(least - 40, 800));

        final split = titleSplit(tester);
        expect(tester.takeException(), isNull);
        expect(split.size.width, lessThanOrEqualTo(split.constraints.maxWidth));
        expect(breadcrumbFitRow(tester).scrolls, isTrue);
        expect(
          split.lastChild!.size.width,
          closeTo(split.lastChild!.getMinIntrinsicWidth(double.infinity), 1),
        );
      },
    );

    testWidgets(
      'the title group keeps its icon, badge, and info control at its floor',
      (tester) async {
        await pumpWide(
          tester,
          titleBar(
            title: longPageTitle,
            icon: const Icon(Icons.home, key: Key('icon')),
            badge: betaBadge,
            infoButton: boxPart('info'),
            breadcrumbs: _trail(6),
          ),
          view: const Size(430, 800),
        );

        final group = titleSplit(tester).lastChild!;
        expect(tester.takeException(), isNull);
        expect(
          group.size.width,
          closeTo(group.getMinIntrinsicWidth(double.infinity), 1),
        );
        expect(
          tester.getSize(byKeyInBar('icon')),
          const Size(_desktopIconBox, _desktopIconBox),
        );
        expect(tester.getSize(byKeyInBar('info')), const Size(40, 40));
        expect(inBar(find.byType(StratumBadge)), findsOneWidget);
        final titleText = inBar(find.text(longPageTitle));
        final floor = TextPainter(
          text: TextSpan(
            text: '${longPageTitle.characters.take(4)}…',
            style: tester.widget<Text>(titleText).style,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        addTearDown(floor.dispose);
        expect(
          tester.getSize(titleText).width,
          closeTo(floor.width, 1),
          reason: 'the title shrinks to four characters and an ellipsis',
        );
        expect(
          tester
              .renderObject<RenderParagraph>(inBar(find.text(longPageTitle)))
              .didExceedMaxLines,
          isTrue,
        );
      },
    );

    testWidgets(
      'a caller part in the title group that answers no intrinsic size lays '
      'out beside the breadcrumbs and the title keeps its room first',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('part'), width: 40, height: 40),
        );
        final bars = {
          'info button': titleBar(
            title: longPageTitle,
            infoButton: builder,
            breadcrumbs: _trail(6),
          ),
          'badge icon': titleBar(
            title: longPageTitle,
            badge: StratumBadge(label: 'Beta', icon: builder),
            breadcrumbs: _trail(6),
          ),
          'icon': titleBar(
            title: longPageTitle,
            icon: builder,
            breadcrumbs: _trail(6),
          ),
        };

        for (final entry in bars.entries) {
          await pumpWide(tester, entry.value, view: const Size(820, 800));

          final split = titleSplit(tester);
          final trail = split.firstChild!;
          expect(tester.takeException(), isNull, reason: entry.key);
          expect(byKeyInBar('part'), findsOneWidget, reason: entry.key);
          expect(
            trail.size.width,
            closeTo(
              trail.getMinIntrinsicWidth(double.infinity),
              layoutTolerance,
            ),
            reason: entry.key,
          );
          expect(
            boxRect(trail).right,
            lessThanOrEqualTo(boxRect(split.lastChild!).left),
            reason: entry.key,
          );
          expect(
            tester
                .renderObject<RenderParagraph>(inBar(find.text(longPageTitle)))
                .didExceedMaxLines,
            isTrue,
            reason: entry.key,
          );
        }
      },
    );

    testWidgets(
      'a caller part that answers no intrinsic size lays out beside the '
      'breadcrumbs and a center field',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('part'), width: 40, height: 40),
        );
        for (final width in [900.0, 1200.0]) {
          await pumpWide(
            tester,
            StratumTitleTopNavigation(
              windowSize: WindowSize.desktop,
              fullWidth: true,
              title: longPageTitle,
              infoButton: builder,
              breadcrumbs: _trail(6),
              center: _field,
            ),
            view: Size(width, 800),
          );

          expect(tester.takeException(), isNull, reason: '$width');
          expect(byKeyInBar('part'), findsOneWidget, reason: '$width');
        }
      },
    );

    testWidgets(
      'the title group draws its icon, title, badge, and info control in '
      'that order from the start edge, a gap after the icon and a smaller one '
      'between the others',
      (tester) async {
        for (final direction in TextDirection.values) {
          await pumpWide(
            tester,
            titleBar(
              icon: const Icon(Icons.home, key: Key('icon')),
              badge: betaBadge,
              infoButton: boxPart('info'),
              breadcrumbs: _trail(2),
            ),
            view: wideView,
            textDirection: direction,
          );

          final space = StratumTheme.of(tester.element(barFinder)).space;
          final parts = [
            boxRect(tester.renderObject(byKeyInBar('icon'))),
            boxRect(tester.renderObject(inBar(find.text(pageTitle)))),
            boxRect(tester.renderObject(inBar(find.byType(StratumBadge)))),
            boxRect(tester.renderObject(byKeyInBar('info'))),
          ];
          double gapBetween(int before) => direction == TextDirection.ltr
              ? parts[before + 1].left - parts[before].right
              : parts[before].left - parts[before + 1].right;
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(
            gapBetween(0),
            closeTo(space.xs4 + _desktopTitlePad, layoutTolerance),
          );
          expect(gapBetween(1), closeTo(space.xs2, layoutTolerance));
          expect(gapBetween(2), closeTo(space.xs2, layoutTolerance));
        }
      },
    );

    testWidgets(
      'with a center field the trail keeps its own width while the row has '
      'room, then shrinks before the center gives up its room',
      (tester) async {
        final bar = StratumTitleTopNavigation(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          title: pageTitle,
          breadcrumbs: _trail(3),
          center: _field,
        );
        await pumpWide(tester, bar, view: const Size(1400, 800));
        var trail = titleSplit(tester).firstChild!;
        final natural = trail.getMaxIntrinsicWidth(double.infinity);
        final least = trail.getMinIntrinsicWidth(double.infinity);
        expect(tester.takeException(), isNull);
        expect(natural, greaterThan(least));
        expect(trail.size.width, closeTo(natural, layoutTolerance));
        expect(inBar(find.text('Section number 0')).evaluate().length, 1);
        expect(breadcrumbFitRow(tester).scrolls, isFalse);
        expect(
          _slotRow(tester, TextDirection.ltr).center.width,
          greaterThan(_centerFloor),
        );

        final start = _slotRow(tester, TextDirection.ltr).start.width;
        final end = _slotRow(tester, TextDirection.ltr).end.width;
        final holds = start + end + _centerFloor + 2 * _desktopGap;
        // Narrower by less than the trail can give: the trail shrinks and the
        // center keeps its floor.
        await pumpWide(
          tester,
          bar,
          view: Size(holds + 2 * 24 + 8 - (natural - least) / 2, 800),
        );
        trail = titleSplit(tester).firstChild!;
        expect(trail.size.width, lessThan(natural));
        expect(trail.size.width, greaterThan(least));
        expect(
          _slotRow(tester, TextDirection.ltr).center.width,
          closeTo(_centerFloor, 1),
        );
      },
    );

    testWidgets(
      'with a center field the trail stays at its least width and the center '
      'gives up its room before a long title is cut',
      (tester) async {
        for (final width in [900.0]) {
          await pumpWide(
            tester,
            StratumTitleTopNavigation(
              windowSize: WindowSize.desktop,
              fullWidth: true,
              title: longPageTitle,
              breadcrumbs: _trail(6),
              center: _field,
            ),
            view: Size(width, 800),
          );

          final split = titleSplit(tester);
          final slots = _slotRow(tester, TextDirection.ltr);
          expect(tester.takeException(), isNull, reason: '$width');
          expect(
            split.firstChild!.size.width,
            closeTo(
              split.firstChild!.getMinIntrinsicWidth(double.infinity),
              layoutTolerance,
            ),
            reason: '$width',
          );
          final isCut = tester
              .renderObject<RenderParagraph>(inBar(find.text(longPageTitle)))
              .didExceedMaxLines;
          expect(isCut, isTrue, reason: '$width: the title is cut');
          expect(
            slots.center.width,
            closeTo(0, layoutTolerance),
            reason: '$width',
          );
        }
      },
    );

    testWidgets(
      'with a center field a row the title floor and the breadcrumbs least '
      'width already fill leaves the center nothing',
      (tester) async {
        final bar = StratumTitleTopNavigation(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          title: longPageTitle,
          breadcrumbs: _trail(6),
          center: _field,
        );
        await pumpWide(tester, bar, view: wideView);
        final least = titleSplit(tester).getMinIntrinsicWidth(double.infinity);

        await pumpWide(tester, bar, view: Size(least - 40, 800));

        expect(tester.takeException(), isNull);
        expect(_slotRow(tester, TextDirection.ltr).center.width, 0);
      },
    );

    testWidgets('a Thai title with breadcrumbs lays out clear of the trail', (
      tester,
    ) async {
      await pumpWide(
        tester,
        titleBar(
          title: 'การตั้งค่าบัญชีผู้ใช้งานและความปลอดภัยของระบบทั้งหมด',
          breadcrumbs: _trail(6),
        ),
        view: const Size(560, 800),
      );

      final split = titleSplit(tester);
      expect(tester.takeException(), isNull);
      expect(split.size.width, lessThanOrEqualTo(split.constraints.maxWidth));
      expect(
        boxRect(split.firstChild!).right,
        lessThanOrEqualTo(boxRect(split.lastChild!).left),
      );
    });

    testWidgets('right to left with a center slot mirrors the split', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpWide(
          tester,
          StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            title: longPageTitle,
            breadcrumbs: _trail(6),
            center: _field,
          ),
          view: const Size(900, 800),
          textDirection: direction,
        );

        final split = titleSplit(tester);
        final slots = _slotRow(tester, direction);
        final group = boxRect(split.lastChild!);
        final trail = boxRect(split.firstChild!);
        expect(tester.takeException(), isNull, reason: direction.name);
        if (direction == TextDirection.ltr) {
          expect(trail.right, lessThan(group.left));
          expect(group.right, lessThanOrEqualTo(slots.center.left));
        } else {
          expect(group.right, lessThan(trail.left));
          expect(slots.center.right, lessThanOrEqualTo(group.left));
        }
      }
    });

    testWidgets('an empty trail lays out exactly like no trail', (
      tester,
    ) async {
      await pumpWide(tester, titleBar(), view: const Size(500, 800));
      final bareTitle = tester.getTopLeft(inBar(find.text(pageTitle)));

      await pumpWide(
        tester,
        titleBar(breadcrumbs: _trail(0)),
        view: const Size(500, 800),
      );

      expect(tester.takeException(), isNull);
      expect(inBar(find.byType(BreadcrumbSeparator)), findsNothing);
      expect(tester.getTopLeft(inBar(find.text(pageTitle))), bareTitle);
    });

    testWidgets('a trail of one or two sections lays out without error', (
      tester,
    ) async {
      for (final count in [1, 2]) {
        await pumpWide(
          tester,
          titleBar(breadcrumbs: _trail(count)),
          view: const Size(500, 800),
        );

        final split = titleSplit(tester);
        expect(tester.takeException(), isNull, reason: '$count');
        expect(split.size.width, lessThanOrEqualTo(split.constraints.maxWidth));
        expect(
          boxRect(split.firstChild!).right,
          lessThanOrEqualTo(boxRect(split.lastChild!).left),
          reason: '$count',
        );
      }
    });

    testWidgets('right to left mirrors the split', (tester) async {
      for (final direction in TextDirection.values) {
        await pumpWide(
          tester,
          titleBar(breadcrumbs: _trail(6)),
          view: const Size(700, 800),
          textDirection: direction,
        );

        final split = titleSplit(tester);
        final group = boxRect(split.lastChild!);
        final trail = boxRect(split.firstChild!);
        final whole = boxRect(split);
        expect(tester.takeException(), isNull, reason: direction.name);
        if (direction == TextDirection.ltr) {
          expect(trail.left, closeTo(whole.left, layoutTolerance));
          expect(group.right, closeTo(whole.right, layoutTolerance));
          expect(trail.right, lessThan(group.left));
        } else {
          expect(trail.right, closeTo(whole.right, layoutTolerance));
          expect(group.left, closeTo(whole.left, layoutTolerance));
          expect(group.right, lessThan(trail.left));
        }
      }
    });

    testWidgets(
      'the mobile title look is unchanged and a bar with only the title or '
      'only the breadcrumbs keeps a plain row',
      (tester) async {
        await pumpWide(
          tester,
          titleBar(
            window: WindowSize.mobile,
            icon: const Icon(Icons.home),
            badge: betaBadge,
          ),
          view: phoneView,
        );
        expect(inBar(find.byType(TopNavigationTitleSplit)), findsNothing);

        await pumpWide(tester, titleBar(), view: wideView);
        expect(inBar(find.byType(TopNavigationTitleSplit)), findsNothing);

        await pumpWide(
          tester,
          StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            breadcrumbs: _trail(3),
          ),
          view: wideView,
        );
        expect(inBar(find.byType(BreadcrumbTrailingSeparator)), findsNothing);
        expect(inBar(find.byType(StratumBreadcrumb)), findsOneWidget);
      },
    );
  });

  group('the desktop title look draws the trail before the title', () {
    StratumTitleTopNavigation trailBar(StratumBreadcrumb trail) =>
        StratumTitleTopNavigation(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          title: pageTitle,
          icon: const Icon(Icons.home, key: Key('icon')),
          onBack: noop,
          onForward: noop,
          breadcrumbs: trail,
        );

    testWidgets(
      'back and forward, the trail, one separator, the icon, and the title '
      'run start to end, and mirror right to left',
      (tester) async {
        for (final direction in TextDirection.values) {
          await pumpWide(
            tester,
            trailBar(shortTrail),
            textDirection: direction,
          );

          final trailing = find.descendant(
            of: inBar(find.byType(TopNavigationTitleSplit)),
            matching: find.byType(BreadcrumbSeparator),
          );
          final parts = {
            'back and forward': inBar(find.byType(StratumBackForwardButton)),
            'trail': inBar(find.byType(StratumBreadcrumb)),
            'separator': trailing.last,
            'icon': byKeyInBar('icon'),
            'title': inBar(find.text(pageTitle)),
          };
          final centers = {
            for (final entry in parts.entries)
              entry.key: tester.getCenter(entry.value.first).dx,
          };
          final drawn = centers.keys.toList()
            ..sort((a, b) => centers[a]!.compareTo(centers[b]!));
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(
            direction == TextDirection.ltr ? drawn : drawn.reversed.toList(),
            ['back and forward', 'trail', 'separator', 'icon', 'title'],
            reason: direction.name,
          );
        }
      },
    );

    testWidgets('a slash trail ends in a slash before the title', (
      tester,
    ) async {
      await pumpWide(
        tester,
        trailBar(
          const StratumBreadcrumb(
            separator: StratumBreadcrumbSeparator.slash(),
            items: [
              StratumBreadcrumbItem(label: 'Home', onPressed: noop),
              StratumBreadcrumbItem(label: 'Docs', onPressed: noop),
            ],
          ),
        ),
      );

      final slashes = inBar(find.text('/'));
      final mark = tester.getCenter(slashes.last).dx;
      expect(tester.takeException(), isNull);
      expect(slashes, findsNWidgets(2));
      expect(
        mark,
        greaterThan(
          tester.getRect(inBar(find.byType(StratumBreadcrumb))).right,
        ),
      );
      expect(mark, lessThan(tester.getCenter(byKeyInBar('icon')).dx));
    });

    testWidgets('the trail separators are 16 by 24 boxes with a 16 caret', (
      tester,
    ) async {
      await pumpWide(tester, trailBar(shortTrail));

      final separators = find.descendant(
        of: inBar(find.byType(StratumBreadcrumb)),
        matching: find.byType(BreadcrumbSeparator),
      );
      expect(separators, findsWidgets);
      for (final separator in separators.evaluate()) {
        expect(
          tester.getSize(find.byWidget(separator.widget)),
          const Size(16, 24),
        );
      }
      expect(
        tester.getSize(
          find.descendant(
            of: separators.first,
            matching: find.byIcon(PhosphorIconsRegular.caretRight),
          ),
        ),
        const Size.square(16),
      );
    });

    testWidgets('the trailing separator follows the trail metrics', (
      tester,
    ) async {
      final metrics = StratumBreadcrumbMetrics.of(WidgetSize.medium)
          .copyWith(separatorHeight: 40);
      await pumpWide(
        tester,
        trailBar(
          StratumBreadcrumb(
            metrics: metrics,
            items: const [
              StratumBreadcrumbItem(label: 'Home', onPressed: noop),
              StratumBreadcrumbItem(label: 'Docs', onPressed: noop),
            ],
          ),
        ),
      );

      final trailing = find.descendant(
        of: inBar(find.byType(TopNavigationTitleSplit)),
        matching: find.byType(BreadcrumbSeparator),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(trailing.last).height, 40);
      expect(tester.getSize(trailing.first).height, 40);
    });
  });

  testWidgets('the trailing separator starts where a narrower trail ends', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await pumpBar(
        tester,
        TopNavigationTitleSplit(
          gap: 12,
          breadcrumbs: const _NarrowTrail(key: Key('trail')),
          separator: const SizedBox(key: Key('mark'), width: 16, height: 24),
          title: TopNavigationTitleGroup(
            gaps: const [0],
            titleIndex: 0,
            children: const [Text('Title')],
          ),
        ),
        view: const Size(800, 600),
        textDirection: direction,
      );

      final trail = tester.getRect(find.byKey(const Key('trail')));
      final mark = tester.getRect(find.byKey(const Key('mark')));
      expect(trail.width, 120);
      expect(
        direction == TextDirection.ltr
            ? mark.left - trail.right
            : trail.left - mark.right,
        0,
        reason: direction.name,
      );
    }
  });

  testWidgets(
    'a short row holds the right slot of the actions at its least width and '
    'clips it',
    (tester) async {
      for (final direction in TextDirection.values) {
        final row = SweepRow(
          name: 'mobile title',
          bar: const StratumTitleTopNavigation(
            windowSize: WindowSize.mobile,
            fullWidth: true,
            title: longPageTitle,
            onBack: noop,
            actions: StratumTopNavigationActions(
              right: RowLayout(
                key: Key('slot'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 40, height: 40),
                  SizedBox(width: 40, height: 40),
                ],
              ),
            ),
          ),
          parts: {'slot': inBar(find.byKey(const Key('slot')))},
        );
        var sawPartial = false;
        var sawNone = false;
        // Below 20 px the row's own insets leave no room for any cell.
        for (var width = 500.0; width >= 20; width -= 4) {
          final shot = await takeSnapshot(
            tester,
            row,
            width: width,
            direction: direction,
            scale: 1,
          );
          final reason = '${direction.name} at $width';
          expect(shot.laidOut['slot']!.width, 80, reason: reason);
          final shown = shot.paintedWidth('slot');
          if (shown > 0 && shown < 80) sawPartial = true;
          if (shown == 0) sawNone = true;
        }
        expect(sawPartial, isTrue, reason: direction.name);
        expect(sawNone, isTrue, reason: direction.name);
      }
    },
  );

  testWidgets(
    'width sweep: a bar with no title gives up its trail, its center, and its '
    'right slot in turn, and keeps its icon, badge, and info button',
    (tester) async {
      final row = SweepRow(
        name: 'desktop title with no title',
        bar: StratumTitleTopNavigation(
          windowSize: WindowSize.desktop,
          fullWidth: true,
          icon: const Icon(Icons.home, key: Key('icon')),
          badge: const StratumBadge(label: 'Beta'),
          infoButton: boxPart('info'),
          onBack: noop,
          breadcrumbs: _sweepTrail(),
          center: const SizedBox(key: Key('center'), width: 400, height: 40),
          actions: StratumTopNavigationActions(
            right: _rightCaption,
            moreButton: boxPart('more'),
          ),
        ),
        parts: _bareParts(),
      );
      for (final direction in TextDirection.values) {
        final wide = await takeSnapshot(
          tester,
          row,
          width: _sweepWidths.first,
          direction: direction,
          scale: 1,
        );
        final trailLeast = tester
            .renderObject<RenderBox>(row.parts['trail']!)
            .getMinIntrinsicWidth(double.infinity);
        final rightLeast = tester
            .renderObject<RenderBox>(row.parts['right']!)
            .getMinIntrinsicWidth(double.infinity);
        for (final width in _sweepWidths) {
          final reason = '${direction.name} at $width';
          final shot = await takeSnapshot(
            tester,
            row,
            width: width,
            direction: direction,
            scale: 1,
          );
          final trailAtLeast =
              shot.paintedWidth('trail') <= trailLeast + sweepTolerance;
          final centerGone = shot.paintedWidth('center') <= sweepTolerance;
          final rightAtLeast =
              shot.paintedWidth('right') <= rightLeast + sweepTolerance;
          if (shot.paintedWidth('center') < _centerHolds - sweepTolerance) {
            expect(trailAtLeast, isTrue, reason: reason);
          }
          if (shot.paintedWidth('right') <
              wide.paintedWidth('right') - sweepTolerance) {
            expect(trailAtLeast && centerGone, isTrue, reason: reason);
          }
          if (shot.isClipped('more')) {
            expect(
              trailAtLeast && centerGone && rightAtLeast,
              isTrue,
              reason: reason,
            );
          }
          final start = tester.renderObject<RenderTopNavigationStart>(
            inBar(find.byType(TopNavigationStart)),
          );
          final slots = tester.renderObject<RenderBox>(
            inBar(find.byType(TopNavigationSlots)),
          );
          if (slots.size.width < start.widths.floor) continue;
          for (final name in ['icon', 'badge', 'info']) {
            expect(
              shot.laidOut[name]!.size,
              wide.laidOut[name]!.size,
              reason: '$reason: $name',
            );
          }
        }
      }
    },
  );

  testWidgets(
    'a bar with no title and a one-link trail keeps its parts in place',
    (tester) async {
      for (final (window, width, starts) in [
        (WindowSize.desktop, 1400.0, _desktopStarts),
        (WindowSize.mobile, 400.0, _phoneStarts),
      ]) {
        await pumpWide(
          tester,
          StratumTitleTopNavigation(
            windowSize: window,
            fullWidth: true,
            onBack: noop,
            icon: const Icon(Icons.home, key: Key('icon')),
            badge: const StratumBadge(label: 'Beta'),
            infoButton: boxPart('info'),
            breadcrumbs: const StratumBreadcrumb(
              items: [StratumBreadcrumbItem(label: 'Home', onPressed: noop)],
            ),
          ),
          view: Size(width, 800),
        );
        final parts = {
          ..._bareParts(),
          if (window == WindowSize.mobile)
            'back': inBar(find.byType(StratumBackButton)),
        };
        for (final MapEntry(key: name, value: start) in starts.entries) {
          expect(
            tester.getTopLeft(parts[name]!).dx,
            closeTo(start, 0.01),
            reason: '${window.name} $name',
          );
        }
      }
    },
  );
}
