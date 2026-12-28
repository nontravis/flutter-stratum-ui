import 'dart:async' show scheduleMicrotask;
import 'dart:io' show File, Platform;
import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_row_tap_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart'
    show tooltipHoverDelay, tooltipTouchHold;
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_level_space.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_row_slide.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_refocus.dart'
    show debugTreeViewRefocusOverride;
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart' show YamlMap, loadYaml;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';
import '../../common/fakes/semantics_probes.dart';

const _nodes = [
  StratumTreeNode(
    id: 'docs',
    label: 'Documents',
    children: [
      StratumTreeNode(
        id: 'invoices',
        label: 'Invoices',
        trailingCaption: '12',
        bottomCaption: '2.4 MB',
      ),
      StratumTreeNode(id: 'receipts', label: 'Receipts'),
    ],
  ),
  StratumTreeNode(id: 'pics', label: 'Pictures'),
];

/// The row heights and indent the design gives one step.
class _Step {
  const new(
    this.size,
    this.height,
    this.captionedHeight,
    this.base,
    this.stride,
  );

  final WidgetSize size;
  final double height;
  final double captionedHeight;

  /// The level space width at depth 0, and what each depth adds.
  final double base;
  final double stride;

  double indentAt(int depth) => base + depth * stride;
}

const List<_Step> _steps = [
  _Step(WidgetSize.small, 32, 48, 4, 22),
  _Step(WidgetSize.medium, 40, 56, 6, 32),
  _Step(WidgetSize.large, 48, 64, 8, 32),
];

/// A chain of [length] nodes, each the only child of the one before.
StratumTreeNode _chain(int length) => StratumTreeNode(
  id: 'n$length',
  label: 'Level $length',
  children: length == 0 ? const [] : [_chain(length - 1)],
);

/// A parent chain [depth] levels deep, ending in three expandable siblings
/// whose labels, icon, and spinner differ.
StratumTreeNode _deepSiblings(
  int depth, {
  String? trailing,
  String? otherTrailing,
  String? hiddenTrailing,
}) {
  var node = StratumTreeNode(
    id: 'p${depth - 1}',
    label: 'Parent ${depth - 1}',
    children: [
      StratumTreeNode(
        id: 'a',
        label: 'Alpha',
        expandable: true,
        trailingCaption: trailing,
        children: [
          if (hiddenTrailing != null)
            StratumTreeNode(
              id: 'hidden',
              label: 'Hidden',
              trailingCaption: hiddenTrailing,
            ),
        ],
      ),
      StratumTreeNode(
        id: 'b',
        label: 'Quill Beta',
        expandable: true,
        icon: const Icon(PhosphorIconsRegular.x),
        trailingCaption: otherTrailing,
      ),
      const StratumTreeNode(
        id: 'c',
        label: 'Gamma',
        expandable: true,
        loading: true,
      ),
    ],
  );
  for (var level = depth - 2; level >= 0; level--) {
    node = StratumTreeNode(
      id: 'p$level',
      label: 'Parent $level',
      children: [node],
    );
  }
  return node;
}

/// A font family whose glyphs differ in width, unlike the test font's.
const _realFamily = 'TreeViewUnevenGlyphs';

/// Loads [_realFamily] from the Roboto file every Flutter SDK caches.
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) fail('FLUTTER_ROOT is unset; run under flutter test.');
  final file = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  final loader = FontLoader(_realFamily)
    ..addFont(file.readAsBytes().then(ByteData.sublistView));
  await loader.load();
}

/// The fake theme with every type drawn in [_realFamily] at weight 400.
StratumThemeData _realFontTheme() {
  const type = '{ weight: 400, sizes: { s12: { spaceHeight: 4 } } }';
  final document = loadYaml('''
typography:
  fonts:
    uneven: { family: $_realFamily }
  families:
    default:
      header: uneven
      paragraph: uneven
      body: uneven
      table: uneven
      number: uneven
      code: uneven
      mono: uneven
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

double _indentOf(WidgetTester tester, String label) => tester
    .getSize(
      find.descendant(of: _rowOf(label), matching: find.byType(TreeLevelSpace)),
    )
    .width;

Finder _chevronOf(String label) => find
    .descendant(of: _rowOf(label), matching: find.byType(TreeExpandButton))
    .first;

/// Expects the label of the row to show at least three characters: its text
/// box is as wide as three of the widest letter in the label's own style.
void _expectThreeCharactersShow(WidgetTester tester, String label) {
  final style = tester.widget<Text>(find.text(label)).style;
  final three = TextPainter(
    text: TextSpan(text: 'mmm', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  expect(
    tester.getSize(find.text(label)).width,
    greaterThanOrEqualTo(three.width * 0.9),
    reason: 'about three characters of "$label" stay visible',
  );
  three.dispose();
}

Widget _tree({
  List<StratumTreeNode> nodes = _nodes,
  Set<String> expandedIds = const {'docs'},
  String? selectedId,
  ValueChanged<String>? onSelected,
  void Function(String id, bool expanded)? onExpandChanged,
  WidgetSize? size,
  double? customHeight,
  StratumTreeViewMetrics? metrics,
  bool showGuideLines = false,
  StratumThemeData? theme,
  String? loadingLabel,
  String Function(int level)? levelLabel,
  String Function(int position, int count)? positionLabel,
  String? expandedLabel,
  String? collapsedLabel,
  StratumTreeRowTapAction rowTapAction = StratumTreeRowTapAction.select,
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
  double width = 300,
  double height = 640,
}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: textDirection,
        child: ColoredBox(
          color: data.color.background.defaults.normal,
          child: SizedBox(
            width: width,
            height: height,
            child: StratumTreeView(
              nodes: nodes,
              expandedIds: expandedIds,
              selectedId: selectedId,
              onSelected: onSelected,
              onExpandChanged: onExpandChanged,
              size: size,
              customHeight: customHeight,
              metrics: metrics,
              showGuideLines: showGuideLines,
              loadingLabel: loadingLabel,
              levelLabel: levelLabel,
              positionLabel: positionLabel,
              expandedLabel: expandedLabel,
              collapsedLabel: collapsedLabel,
              rowTapAction: rowTapAction,
            ),
          ),
        ),
      ),
    ),
    theme: data,
  );
}

/// A row drawn alone, with every optional part switched on.
Widget _row({
  required WidgetSize step,
  int depth = 1,
  bool expandable = true,
  bool expanded = false,
  bool selected = false,
  bool showGuideLines = false,
  String? trailingCaption = '12',
  String? bottomCaption = '2.4 MB',
  FullWidgetState state = FullWidgetState.normal,
}) {
  final metrics = StratumTreeViewMetrics.of(step);
  return themedHost(
    SizedBox(
      width: 300,
      child: TreeViewRow(
        showExpandButton: StratumTreeExpandButtonMode.always,
        treeHasIcon: false,
        label: 'Name',
        depth: depth,
        step: step,
        metrics: metrics,
        height: bottomCaption == null
            ? metrics.rowHeight
            : _steps.firstWhere((entry) => entry.size == step).captionedHeight,
        expandable: expandable,
        expanded: expanded,
        selected: selected,
        showGuideLines: showGuideLines,
        state: state,
        icon: const SizedBox(key: Key('icon'), width: 10, height: 10),
        trailingCaption: trailingCaption,
        bottomCaption: bottomCaption,
      ),
    ),
  );
}

StratumTheme _tokens(WidgetTester tester, Finder at) =>
    StratumTheme.of(tester.element(at));

Finder get _rows => find.byType(TreeViewRow);

/// The top edge of the row below the open node: it moves as the children
/// slide.
double _picturesTop(WidgetTester tester) =>
    tester.getTopLeft(_rowOf('Pictures')).dy;

/// The farthest a row moves in one [frame] of one eased [slide] of [distance].
double _curveStep(
  double distance, {
  required Duration slide,
  required Duration frame,
}) {
  final span = frame.inMilliseconds / slide.inMilliseconds;
  var steepest = 0.0;
  for (var t = 0.0; t + span <= 1; t += 0.001) {
    steepest = math.max(
      steepest,
      Curves.easeInOutSine.transform(t + span) -
          Curves.easeInOutSine.transform(t),
    );
  }
  return distance.abs() * steepest;
}

/// The turn the chevron of [row] paints at.
double _chevronAngle(WidgetTester tester, Finder row) =>
    _caretPainter(tester, row).angle;

CaretPainter _caretPainter(WidgetTester tester, Finder row) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: row,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is CustomPaint &&
                      widget.foregroundPainter is CaretPainter,
                ),
              ),
            )
            .foregroundPainter!
        as CaretPainter;

Finder _rowOf(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TreeViewRow));

/// The box the expand button of [row] fills on hover and press.
Finder _buttonBoxOf(Finder row) => find
    .descendant(
      of: find.descendant(of: row, matching: find.byType(TreeExpandButton)),
      matching: find.byType(ContainerLayout),
    )
    .at(1);

Finder _slots(Finder row) =>
    find.descendant(of: row, matching: find.byType(TreeRowSlot));

/// The face a row paints, the second box under it: the first is the tap
/// surface's, which the tap size's padding leaves smaller than the row's
/// footprint.
Finder _faceOf(Finder row) =>
    find.descendant(of: row, matching: find.byType(ContainerLayout)).at(1);

WidgetStyle _rowStyle(WidgetTester tester, Finder row) =>
    tester.widget<ContainerLayout>(_faceOf(row)).style!;

/// The size of the face a row paints.
Size _paintedSize(WidgetTester tester, Finder row) =>
    tester.getSize(_faceOf(row));

/// The rect of the face a row paints.
Rect _paintedRect(WidgetTester tester, Finder row) =>
    tester.getRect(_faceOf(row));

double _fontSize(WidgetTester tester, Finder text) =>
    tester.widget<Text>(text).style!.fontSize!;

/// The type the design gives the label, the bottom caption, and the
/// trailing caption of each step.
({StratumTextStyle label, StratumTextStyle caption, StratumTextStyle trailing})
_type(WidgetSize step) => switch (step) {
  WidgetSize.large => (
    label: StratumTextStyle.body.s16,
    caption: StratumTextStyle.body.s12,
    trailing: StratumTextStyle.table.s14,
  ),
  WidgetSize.medium => (
    label: StratumTextStyle.body.s14,
    caption: StratumTextStyle.body.s12,
    trailing: StratumTextStyle.table.s14,
  ),
  _ => (
    label: StratumTextStyle.body.s12,
    caption: StratumTextStyle.body.s12,
    trailing: StratumTextStyle.table.s12,
  ),
};

/// The content padding, gap, and chevron slot the design gives each step.
({double padding, double gap, Size slot}) _content(
  StratumTheme theme,
  WidgetSize step,
) => switch (step) {
  WidgetSize.large => (
    padding: theme.space.sm,
    gap: theme.space.xs2,
    slot: const Size(24, 24),
  ),
  WidgetSize.medium => (
    padding: theme.space.xs2,
    gap: theme.space.xs2,
    slot: const Size(20, 24),
  ),
  _ => (padding: theme.space.xs2, gap: 6, slot: const Size(20, 16)),
};

void main() {
  labelMergesIntoParentTest(
    subject: 'a tree row',
    label: 'Name',
    part: SizedBox(
      width: 300,
      child: TreeViewRow(
        showExpandButton: StratumTreeExpandButtonMode.always,
        treeHasIcon: false,
        label: 'Name',
        depth: 0,
        step: WidgetSize.medium,
        metrics: StratumTreeViewMetrics.of(WidgetSize.medium),
        height: StratumTreeViewMetrics.of(WidgetSize.medium).rowHeight,
      ),
    ),
  );

  fillMotionTests(
    subject: 'a tree row',
    build: (theme) => _tree(theme: theme, onSelected: (_) {}),
    part: _rows.first,
    hoverFill: (tester) => _tokens(tester, _rows.first).color.state.hoverLight,
  );

  testWidgets('an empty item list takes no space and adds no semantics '
      'node', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      Widget bounded(Widget child) =>
          SizedBox(height: 100, child: Align(child: child));
      final baseline = await semanticsNodeCountBeside(
        tester,
        bounded(const SizedBox.shrink()),
      );

      final withEmpty = await semanticsNodeCountBeside(
        tester,
        bounded(const StratumTreeView(nodes: [])),
      );

      expect(tester.getSize(find.byType(StratumTreeView)), Size.zero);
      expect(withEmpty, baseline);
    } finally {
      handle.dispose();
    }
  });

  group('rows at each size', () {
    for (final entry in _steps) {
      final step = entry.size;
      testWidgets('a ${step.name} row keeps its height, its indent per '
          'depth, and its text and caption styles', (tester) async {
        await tester.pumpWidget(_row(step: step, depth: 2));

        final row = find.byType(TreeViewRow);
        final type = _type(step);
        final context = tester.element(row);
        expect(_paintedSize(tester, row).height, entry.captionedHeight);
        expect(
          tester.getSize(find.byType(TreeLevelSpace)).width,
          entry.indentAt(2),
        );
        expect(
          _fontSize(tester, find.text('Name')),
          type.label.build(context).fontSize,
        );
        expect(
          _fontSize(tester, find.text('2.4 MB')),
          type.caption.build(context).fontSize,
        );
        expect(
          _fontSize(tester, find.text('12')),
          type.trailing.build(context).fontSize,
        );
        expect(
          tester.widget<Text>(find.text('12')).style!.fontFeatures,
          type.trailing.build(context).fontFeatures,
        );
        final theme = _tokens(tester, row);
        expect(
          tester.widget<Text>(find.text('Name')).style!.color,
          theme.color.text.defaults.primary,
        );
        expect(
          tester.widget<Text>(find.text('2.4 MB')).style!.color,
          theme.color.text.defaults.secondary,
        );
      });

      testWidgets('a ${step.name} row places the trailing caption at the end '
          'and the bottom caption under the label', (tester) async {
        await tester.pumpWidget(_row(step: step));

        final row = tester.getRect(find.byType(TreeViewRow));
        final label = tester.getRect(find.text('Name'));
        final bottom = tester.getRect(find.text('2.4 MB'));
        final trailing = tester.getRect(find.text('12'));
        expect(bottom.left, label.left);
        expect(bottom.top, greaterThanOrEqualTo(label.bottom));
        expect(trailing.left, greaterThan(label.right));
        expect(trailing.right, lessThanOrEqualTo(row.right));
        expect(trailing.top, lessThan(bottom.top));
      });

      testWidgets('a ${step.name} row with a bottom caption starts its '
          'chevron slot and icon slot at the top of the label and centers '
          'each child', (tester) async {
        await tester.pumpWidget(_row(step: step));

        final slots = _slots(find.byType(TreeViewRow));
        final labelTop = tester.getRect(find.text('Name')).top;
        final chevron = tester.getRect(slots.at(0));
        final icon = tester.getRect(slots.at(1));
        expect(chevron.top, moreOrLessEquals(labelTop, epsilon: 0.5));
        expect(icon.top, moreOrLessEquals(labelTop, epsilon: 0.5));
        expect(
          tester.getCenter(find.byType(TreeExpandButton)),
          offsetMoreOrLessEquals(chevron.center, epsilon: 0.5),
        );
        expect(
          tester.getCenter(find.byKey(const Key('icon'))),
          offsetMoreOrLessEquals(icon.center, epsilon: 0.5),
        );
        expect(
          tester.getCenter(find.text('12')),
          offsetMoreOrLessEquals(
            tester.getRect(slots.at(2)).center,
            epsilon: 0.5,
          ),
        );
      });

      testWidgets('a ${step.name} row draws its expand button at 24 px and '
          'the caret at 16, both centered on the slot', (tester) async {
        for (final caption in [null, '2.4 MB']) {
          await tester.pumpWidget(_row(step: step, bottomCaption: caption));

          final slot = tester.getCenter(_slots(find.byType(TreeViewRow)).first);
          final button = tester.getRect(_buttonBoxOf(_rows));
          final caret = tester.getRect(find.byType(StratumCaret));
          expect(button.size, const Size.square(24));
          expect(caret.size, const Size.square(16));
          expect(button.center, offsetMoreOrLessEquals(slot, epsilon: 0.01));
          expect(caret.center, offsetMoreOrLessEquals(slot, epsilon: 0.01));
          final icon = tester.getRect(_slots(find.byType(TreeViewRow)).at(1));
          expect(button.overlaps(icon), isFalse);
        }
      });

      testWidgets('a ${step.name} row sizes its chevron slot, top padding, '
          'and slot gap by the step', (tester) async {
        await tester.pumpWidget(_row(step: step));

        final expected = _content(_tokens(tester, _rows), step);
        final slots = _slots(find.byType(TreeViewRow));
        final chevron = tester.getRect(slots.at(0));
        final icon = tester.getRect(slots.at(1));
        expect(chevron.size, expected.slot);
        expect(
          chevron.top - _paintedRect(tester, find.byType(TreeViewRow)).top,
          expected.padding,
        );
        expect(icon.left - chevron.right, expected.gap);
      });

      testWidgets('a ${step.name} row starts its chevron slot right after '
          'the level space', (tester) async {
        await tester.pumpWidget(_row(step: step, depth: 3));

        expect(
          tester.getRect(_slots(find.byType(TreeViewRow)).first).left,
          tester.getRect(find.byType(TreeLevelSpace)).right,
        );
      });

      testWidgets('a ${step.name} row with a bottom caption grows to hold it '
          'and an uncaptioned one keeps the step height', (tester) async {
        await tester.pumpWidget(_tree(size: step));

        final captioned = _rowOf('Invoices');
        final row = _paintedRect(tester, captioned);
        expect(row.height, entry.captionedHeight);
        expect(
          tester.getRect(find.text('2.4 MB')).bottom,
          lessThanOrEqualTo(row.bottom),
        );
        expect(_paintedSize(tester, _rowOf('Receipts')).height, entry.height);
        expect(
          tester.getTopLeft(_rowOf('Receipts')).dy -
              tester.getTopLeft(captioned).dy,
          math.max(entry.captionedHeight, TapTargetSize.currentMinimum.height),
        );
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('in a small ${direction.name} row the expand button stands '
          '2 px from the start edge and 4 px from the icon', (tester) async {
        await tester.pumpWidget(
          _tree(
            nodes: const [
              StratumTreeNode(
                id: 'docs',
                label: 'Documents',
                icon: Icon(PhosphorIconsRegular.x),
                expandable: true,
              ),
            ],
            size: WidgetSize.small,
            textDirection: direction,
          ),
        );

        final row = tester.getRect(_rows);
        final button = tester.getRect(_buttonBoxOf(_rows));
        final icon = tester.getRect(_slots(_rows).at(1));
        final (toEdge, toIcon) = switch (direction) {
          TextDirection.ltr => (
            button.left - row.left,
            icon.left - button.right,
          ),
          TextDirection.rtl => (
            row.right - button.right,
            button.left - icon.right,
          ),
        };
        expect(toEdge, 2);
        expect(toIcon, 4);
      });
    }

    testWidgets('a row with no bottom caption keeps its painted height', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(size: WidgetSize.large));

      expect(_paintedSize(tester, _rowOf('Receipts')).height, 48);
      expect(_paintedSize(tester, _rowOf('Pictures')).height, 48);
    });

    testWidgets('a row taller than its content centers the content block and '
        'keeps its children top-aligned inside it', (tester) async {
      await tester.pumpWidget(_tree(size: WidgetSize.large, customHeight: 60));

      final row = tester.getRect(_rowOf('Pictures'));
      final slot = tester.getRect(_slots(_rowOf('Documents')).first);
      expect(slot.top - tester.getRect(_rowOf('Documents')).top, 18);
      expect(
        tester.getRect(find.text('Pictures')).center.dy,
        moreOrLessEquals(row.center.dy, epsilon: 0.5),
      );
    });

    testWidgets('a trailing caption wider than its row ellipsizes while the '
        'label shrinks first', (tester) async {
      await tester.pumpWidget(
        _tree(
          nodes: [
            StratumTreeNode(
              id: 'long',
              label: 'Long label',
              trailingCaption: 'x' * 60,
            ),
          ],
          size: WidgetSize.medium,
        ),
      );

      expect(tester.takeException(), isNull);
      final row = tester.getRect(_rowOf('Long label'));
      final caption = tester.getRect(find.text('x' * 60));
      expect(caption.right, lessThanOrEqualTo(row.right));
      expect(caption.left, greaterThanOrEqualTo(row.left));
    });

    test('an empty caption throws naming the prop', () {
      for (final prop in ['trailingCaption', 'bottomCaption']) {
        expect(
          () => StratumTreeNode(
            id: 'a',
            label: 'A',
            trailingCaption: prop == 'trailingCaption' ? '' : null,
            bottomCaption: prop == 'bottomCaption' ? '' : null,
          ),
          throwsA(
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'StratumTreeNode.$prop must not be empty',
            ),
          ),
        );
      }
    });
  });

  group('row fills', () {
    testWidgets('a hovered row fills with the hover color and a pressed one '
        'with the press color', (tester) async {
      await tester.pumpWidget(_tree());
      final theme = _tokens(tester, _rows.first);
      final metrics = StratumTreeViewMetrics.of(WidgetSize.large);
      WidgetStyle styleOf(FullWidgetState state, {bool selected = false}) =>
          TreeViewRow.styleOf(
            theme,
            step: WidgetSize.large,
            height: metrics.rowHeight,
            selected: selected,
            state: state,
          );

      expect(styleOf(FullWidgetState.normal).backgroundColor, isNull);
      expect(styleOf(FullWidgetState.disabled).backgroundColor, isNull);
      expect(
        styleOf(FullWidgetState.hovered).backgroundColor,
        theme.color.state.hoverLight,
      );
      expect(
        styleOf(FullWidgetState.pressed).backgroundColor,
        theme.color.state.pressLight,
      );
      expect(
        styleOf(FullWidgetState.normal, selected: true).backgroundColor,
        theme.color.state.pressLight,
      );
      expect(
        styleOf(FullWidgetState.disabled, selected: true).backgroundColor,
        theme.color.state.pressLight,
      );
      expect(
        styleOf(FullWidgetState.hovered, selected: true).backgroundColor,
        Color.alphaBlend(
          theme.color.state.hoverLight,
          theme.color.state.pressLight,
        ),
      );
      expect(
        styleOf(FullWidgetState.pressed, selected: true).backgroundColor,
        Color.alphaBlend(
          theme.color.state.pressLight,
          theme.color.state.pressLight,
        ),
      );
    });

    testWidgets('the selected row takes the selected fill and no other row '
        'does', (tester) async {
      await tester.pumpWidget(_tree(selectedId: 'pics'));
      final theme = _tokens(tester, _rows.first);

      expect(
        _rowStyle(tester, _rowOf('Pictures')).backgroundColor,
        theme.color.state.pressLight,
      );
      expect(_rowStyle(tester, _rowOf('Documents')).backgroundColor, isNull);
    });

    testWidgets('a row radius follows the step', (tester) async {
      for (final entry in _steps) {
        final step = entry.size;
        await tester.pumpWidget(_row(step: step));
        final theme = _tokens(tester, _rows);
        expect(
          _rowStyle(tester, _rows).borderRadius,
          BorderRadius.circular(
            step == WidgetSize.small ? theme.radius.sm : theme.radius.md,
          ),
        );
      }
    });
  });

  group('expansion and chevron', () {
    testWidgets('a row opens by its id in expandedIds, not by a node flag', (
      tester,
    ) async {
      await tester.pumpWidget(_tree());

      expect(find.text('Invoices'), findsOneWidget);
      StratumCaretDirection directionOf(String label) => tester
          .widget<StratumCaret>(
            find.descendant(
              of: _rowOf(label),
              matching: find.byType(StratumCaret),
            ),
          )
          .direction;
      expect(directionOf('Documents'), StratumCaretDirection.down);
      expect(
        find.descendant(
          of: _rowOf('Pictures'),
          matching: find.byType(StratumCaret),
        ),
        findsNothing,
      );
    });

    testWidgets('a closed row hides its children and points its chevron to '
        'the end', (tester) async {
      await tester.pumpWidget(_tree(expandedIds: const {}));

      expect(find.text('Invoices'), findsNothing);
      expect(
        tester
            .widget<StratumCaret>(
              find.descendant(
                of: _rowOf('Documents'),
                matching: find.byType(StratumCaret),
              ),
            )
            .direction,
        StratumCaretDirection.end,
      );
    });

    testWidgets('a new expandedIds set opens and closes rows on the same '
        'tree', (tester) async {
      await tester.pumpWidget(_tree(expandedIds: const {}));
      expect(find.text('Invoices'), findsNothing);

      await tester.pumpWidget(_tree());
      await tester.pumpAndSettle();
      expect(find.text('Invoices'), findsOneWidget);

      await tester.pumpWidget(_tree(expandedIds: const {}));
      await tester.pumpAndSettle();
      expect(find.text('Invoices'), findsNothing);
    });

    for (final entry in _steps) {
      final step = entry.size;
      testWidgets('a childless ${step.name} row lines up its icon and label '
          'with its sibling folder', (tester) async {
        const labels = ['Folder', 'Leaf', 'Busy'];
        Widget iconOf(String label) =>
            Icon(PhosphorIconsRegular.x, key: Key(label));
        await tester.pumpWidget(
          _tree(
            size: step,
            expandedIds: const {},
            nodes: [
              StratumTreeNode(
                id: 'folder',
                label: 'Folder',
                icon: iconOf('Folder'),
                children: const [StratumTreeNode(id: 'file', label: 'File')],
              ),
              StratumTreeNode(id: 'leaf', label: 'Leaf', icon: iconOf('Leaf')),
              StratumTreeNode(
                id: 'busy',
                label: 'Busy',
                icon: iconOf('Busy'),
                loading: true,
              ),
            ],
          ),
        );

        double iconLeft(String label) =>
            tester.getTopLeft(find.byKey(Key(label))).dx;
        double labelLeft(String label) =>
            tester.getTopLeft(find.text(label)).dx;
        expect(labels.map(iconLeft), everyElement(iconLeft('Folder')));
        expect(labels.map(labelLeft), everyElement(labelLeft('Folder')));
        expect(find.byType(StratumCaret), findsOneWidget);
        expect(
          find.descendant(
            of: _rowOf('Folder'),
            matching: find.byType(StratumCaret),
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('a nested row indents by its depth', (tester) async {
      await tester.pumpWidget(_tree(size: WidgetSize.large));

      double indentOf(String label) => tester
          .getSize(
            find.descendant(
              of: _rowOf(label),
              matching: find.byType(TreeLevelSpace),
            ),
          )
          .width;
      expect(indentOf('Documents'), 8);
      expect(indentOf('Invoices'), 40);
    });

    testWidgets('a node seven levels deep indents by the base plus seven '
        'strides', (tester) async {
      final ids = {for (var level = 1; level <= 7; level++) 'n$level'};
      await tester.pumpWidget(
        _tree(
          nodes: [_chain(7)],
          expandedIds: ids,
          size: WidgetSize.large,
          width: 400,
        ),
      );

      expect(
        tester
            .getSize(
              find.descendant(
                of: _rowOf('Level 0'),
                matching: find.byType(TreeLevelSpace),
              ),
            )
            .width,
        8 + 7 * 32,
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('a ${direction.name} row nine levels deep in a 320 px tree '
          'caps its indent and keeps its chevron and label', (tester) async {
        final ids = {for (var level = 1; level <= 9; level++) 'n$level'};
        await tester.pumpWidget(
          _tree(
            nodes: [_chain(9)],
            expandedIds: ids,
            size: WidgetSize.large,
            width: 320,
            textDirection: direction,
          ),
        );

        final row = tester.getRect(_rowOf('Level 1'));
        final text = tester.getRect(find.text('Level 1'));
        final chevron = tester.getRect(_chevronOf('Level 1'));

        expect(tester.takeException(), isNull);
        expect(_indentOf(tester, 'Level 7'), 8 + 2 * 32);
        expect(_indentOf(tester, 'Level 1'), lessThan(8 + 8 * 32));
        expect(_indentOf(tester, 'Level 0'), _indentOf(tester, 'Level 1'));
        _expectThreeCharactersShow(tester, 'Level 1');
        expect(
          [chevron, text].every((part) => part.left >= row.left - 0.5),
          isTrue,
        );
        expect(
          [chevron, text].every((part) => part.right <= row.right + 0.5),
          isTrue,
        );
      });

      testWidgets('${direction.name} siblings at a capped depth share one '
          'indent and one chevron place whatever their label, icon, or '
          'spinner', (tester) async {
        await tester.pumpWidget(
          _tree(
            nodes: [_deepSiblings(8)],
            expandedIds: {for (var level = 0; level < 8; level++) 'p$level'},
            size: WidgetSize.large,
            width: 320,
            textDirection: direction,
          ),
        );

        const labels = ['Alpha', 'Quill Beta', 'Gamma'];
        double chevronEdge(String label) {
          final rect = tester.getRect(_chevronOf(label));
          return direction == TextDirection.ltr ? rect.left : rect.right;
        }

        expect(tester.takeException(), isNull);
        for (final label in labels.skip(1)) {
          expect(
            _indentOf(tester, label),
            _indentOf(tester, labels.first),
            reason: '$label indents like ${labels.first}',
          );
          expect(chevronEdge(label), chevronEdge(labels.first));
          _expectThreeCharactersShow(tester, label);
        }
        _expectThreeCharactersShow(tester, labels.first);
      });

      testWidgets('a ${direction.name} capped row paints guide lines only in '
          'the levels of its level space', (tester) async {
        final ids = {for (var level = 1; level <= 9; level++) 'n$level'};
        await tester.pumpWidget(
          _tree(
            nodes: [_chain(9)],
            expandedIds: ids,
            size: WidgetSize.large,
            width: 320,
            showGuideLines: true,
            textDirection: direction,
          ),
        );

        final space = find.descendant(
          of: _rowOf('Level 0'),
          matching: find.byType(TreeLevelSpace),
        );
        final width = tester.getSize(space).width;
        final levels = (width - 8) ~/ 32;
        final canvas = tester.renderObject(
          find.descendant(of: space, matching: find.byType(CustomPaint)).first,
        );
        double x(double fromStart) =>
            direction == TextDirection.ltr ? fromStart : width - fromStart;

        expect(levels, lessThan(9));
        var lines = paints;
        for (var level = 0; level < levels; level++) {
          lines = lines..line(p1: Offset(x(8 + level * 32 + 12), 0));
        }
        expect(canvas, lines, reason: 'a line in each level of the space');
        expect(
          canvas,
          paintsExactlyCountTimes(#drawLine, levels),
          reason: 'no line through the chevron of the capped row',
        );
      });
    }

    for (final caption in ['12345', '1234567890']) {
      testWidgets('a capped row with the trailing caption "$caption" still '
          'shows about three characters of its label', (tester) async {
        await tester.pumpWidget(
          _tree(
            nodes: [_deepSiblings(8, trailing: caption)],
            expandedIds: {for (var level = 0; level < 8; level++) 'p$level'},
            size: WidgetSize.large,
            width: 320,
          ),
        );

        expect(tester.takeException(), isNull);
        _expectThreeCharactersShow(tester, 'Alpha');
        expect(
          tester.getRect(find.text(caption)).right,
          lessThanOrEqualTo(tester.getRect(_rowOf('Alpha')).right),
        );
      });
    }

    group('in a font of uneven glyphs', () {
      setUpAll(_loadRealFont);

      testWidgets('the cap reserves the widest trailing caption by its '
          'measured width, not by its length', (tester) async {
        final theme = _realFontTheme();
        Future<double> indentWith({String? first, String? second}) async {
          await tester.pumpWidget(
            _tree(
              nodes: [_deepSiblings(8, trailing: first, otherTrailing: second)],
              expandedIds: {for (var level = 0; level < 8; level++) 'p$level'},
              size: WidgetSize.large,
              width: 320,
              theme: theme,
            ),
          );
          return _indentOf(tester, 'Alpha');
        }

        final wide = 'W' * 9;
        final long = 'i' * 10;
        final both = await indentWith(first: wide, second: long);
        final wideOnly = await indentWith(first: wide);
        final longOnly = await indentWith(first: long);

        expect(
          wideOnly,
          lessThan(longOnly),
          reason: 'the shorter caption draws wider and leaves less indent',
        );
        expect(both, wideOnly);
      });
    });

    testWidgets('one very long caption in a collapsed branch still leaves '
        'three characters of the label and no overflow', (tester) async {
      await tester.pumpWidget(
        _tree(
          nodes: [_deepSiblings(8, hiddenTrailing: 'x' * 60)],
          expandedIds: {for (var level = 0; level < 8; level++) 'p$level'},
          size: WidgetSize.large,
          width: 320,
        ),
      );

      expect(tester.takeException(), isNull);
      _expectThreeCharactersShow(tester, 'Alpha');
    });

    testWidgets('metrics overriding the level space stride move the painted '
        'indent', (tester) async {
      await tester.pumpWidget(
        _tree(
          metrics: StratumTreeViewMetrics.of(WidgetSize.large)
              .copyWith(levelSpaceStep: 30),
        ),
      );

      expect(
        tester
            .getSize(
              find.descendant(
                of: _rowOf('Invoices'),
                matching: find.byType(TreeLevelSpace),
              ),
            )
            .width,
        8 + 30,
      );
    });

    testWidgets('an id in expandedIds on a childless row opens nothing and '
        'draws no chevron, while a flagged childless row reads open', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(expandedIds: const {'docs', 'pics'}));

      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: _rowOf('Pictures'),
          matching: find.byType(StratumCaret),
        ),
        findsNothing,
      );

      final metrics = StratumTreeViewMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(
          TreeViewRow(
            showExpandButton: StratumTreeExpandButtonMode.always,
            treeHasIcon: false,
            label: 'Lazy',
            depth: 0,
            step: WidgetSize.medium,
            metrics: metrics,
            height: metrics.rowHeight,
            expandable: true,
            expanded: true,
          ),
        ),
      );
      expect(
        tester.widget<StratumCaret>(find.byType(StratumCaret)).direction,
        StratumCaretDirection.down,
      );
    });

    testWidgets('a child id expanded under a closed parent draws nothing and '
        'shows its open state once the parent opens', (tester) async {
      await tester.pumpWidget(
        _tree(nodes: [_chain(3)], expandedIds: const {'n2'}),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Level 2'), findsNothing);

      await tester.pumpWidget(
        _tree(nodes: [_chain(3)], expandedIds: const {'n3', 'n2'}),
      );
      await tester.pumpAndSettle();
      expect(find.text('Level 2'), findsOneWidget);
      expect(
        tester
            .widget<StratumCaret>(
              find.descendant(
                of: _rowOf('Level 2'),
                matching: find.byType(StratumCaret),
              ),
            )
            .direction,
        StratumCaretDirection.down,
      );
    });

    testWidgets('a parent and its child joining expandedIds together open '
        'both', (tester) async {
      await tester.pumpWidget(_tree(nodes: [_chain(3)], expandedIds: const {}));
      expect(find.text('Level 2'), findsNothing);

      await tester.pumpWidget(
        _tree(nodes: [_chain(3)], expandedIds: const {'n3', 'n2'}),
      );
      await tester.pumpAndSettle();
      expect(find.text('Level 2'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Level 0'), findsNothing);
    });
  });

  group('row press fill', () {
    for (final fast in const [
      Duration(milliseconds: 77),
      Duration(milliseconds: 200),
    ]) {
      testWidgets('a tree row fill eases to its press color over the theme '
          'fast duration of ${fast.inMilliseconds} ms', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(),
            child: _tree(
              theme: motionTheme(fast: fast),
              onSelected: (_) {},
            ),
          ),
        );
        final press = _tokens(tester, _rows.first).color.state.pressLight;
        final gesture = await pressPart(tester, _rows.first);

        expect(paintedFill(tester, _rows.first), isNot(press));

        await tester.pump(fast ~/ 2);
        final middle = paintedFill(tester, _rows.first);

        expect(middle, isNotNull);
        expect(middle, isNot(press));

        await tester.pump(fast ~/ 2);

        expect(paintedFill(tester, _rows.first), press);
        await gesture.up();
      });
    }

    testWidgets('reduced motion: a tree row fill still eases to its press '
        'color over the theme fast duration under disableAnimations', (
      tester,
    ) async {
      const fast = Duration(milliseconds: 200);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _tree(
            theme: motionTheme(fast: fast),
            onSelected: (_) {},
          ),
        ),
      );
      final press = _tokens(tester, _rows.first).color.state.pressLight;
      final gesture = await pressPart(tester, _rows.first);

      expect(paintedFill(tester, _rows.first), isNot(press));

      await tester.pump(fast ~/ 2);
      final middle = paintedFill(tester, _rows.first);

      expect(middle, isNotNull);
      expect(middle, isNot(press));

      await tester.pump(fast ~/ 2);

      expect(paintedFill(tester, _rows.first), press);
      await gesture.up();
    });
  });

  group('selection and expansion keyed by id', () {
    /// A fresh node list each call, with a non-const icon and a new label.
    List<StratumTreeNode> fresh({String docsLabel = 'Documents'}) => [
      StratumTreeNode(
        id: 'docs',
        label: docsLabel,
        icon: SizedBox(key: UniqueKey(), width: 10, height: 10),
        children: const [
          StratumTreeNode(id: 'invoices', label: 'Invoices'),
          StratumTreeNode(id: 'receipts', label: 'Receipts'),
        ],
      ),
      const StratumTreeNode(id: 'pics', label: 'Pictures'),
    ];

    List<TreeSliverNode<String>> treeOf(WidgetTester tester) =>
        tester.widget<TreeSliver<String>>(find.byType(TreeSliver<String>)).tree;

    testWidgets('a row tap calls onSelected with its id', (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(_tree(onSelected: tapped.add));

      await tester.tap(find.text('Pictures'));
      await tester.tap(find.text('Invoices'));

      expect(tapped, ['pics', 'invoices']);
    });

    for (final action in StratumTreeRowTapAction.values) {
      testWidgets('under a ${action.name} row tap, a chevron tap calls '
          'onExpandChanged with the id and the '
          'opposite of its open state, and not onSelected', (tester) async {
        final selected = <String>[];
        final changes = <(String, bool)>[];
        await tester.pumpWidget(
          _tree(
            rowTapAction: action,
            expandedIds: const {'docs'},
            onSelected: selected.add,
            onExpandChanged: (id, expanded) => changes.add((id, expanded)),
          ),
        );

        await tester.tap(find.byType(TreeExpandButton).first);
        await tester.pump();

        expect(changes, [('docs', false)]);
        expect(selected, isEmpty);

        await tester.pumpWidget(
          _tree(
            rowTapAction: action,
            expandedIds: const {},
            onSelected: selected.add,
            onExpandChanged: (id, expanded) => changes.add((id, expanded)),
          ),
        );
        await tester.tap(find.byType(TreeExpandButton).first);
        await tester.pump();

        expect(changes.last, ('docs', true));
        expect(selected, isEmpty);
      });
    }

    testWidgets('a label tap on an expandable row calls onSelected and '
        'leaves it open or closed', (tester) async {
      final selected = <String>[];
      final changes = <(String, bool)>[];
      await tester.pumpWidget(
        _tree(
          onSelected: selected.add,
          onExpandChanged: (id, expanded) => changes.add((id, expanded)),
        ),
      );

      await tester.tap(find.text('Documents'));
      await tester.pump();

      expect(selected, ['docs']);
      expect(changes, isEmpty);
    });

    testWidgets('with a toggling row tap, a label tap on an expandable row '
        'opens or closes it and does not call onSelected', (tester) async {
      final selected = <String>[];
      final changes = <(String, bool)>[];
      Widget tree(Set<String> expandedIds) => _tree(
        expandedIds: expandedIds,
        rowTapAction: StratumTreeRowTapAction.toggle,
        onSelected: selected.add,
        onExpandChanged: (id, expanded) => changes.add((id, expanded)),
      );
      await tester.pumpWidget(tree(const {'docs'}));

      await tester.tap(find.text('Documents'));
      await tester.pump();
      expect(changes, [('docs', false)]);

      await tester.pumpWidget(tree(const {}));
      await tester.tap(find.text('Documents'));
      await tester.pump();

      expect(changes.last, ('docs', true));
      expect(selected, isEmpty);
    });

    testWidgets('with a toggling row tap and no onExpandChanged, a tap on a '
        'row with children calls nothing', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(
        _tree(
          rowTapAction: StratumTreeRowTapAction.toggle,
          onSelected: selected.add,
        ),
      );

      await tester.tap(find.text('Documents'), warnIfMissed: false);

      expect(selected, isEmpty);
    });

    for (final action in StratumTreeRowTapAction.values) {
      testWidgets('under a ${action.name} row tap, a label tap on a leaf row '
          'calls onSelected and not onExpandChanged', (tester) async {
        final selected = <String>[];
        final changes = <(String, bool)>[];
        await tester.pumpWidget(
          _tree(
            rowTapAction: action,
            onSelected: selected.add,
            onExpandChanged: (id, expanded) => changes.add((id, expanded)),
          ),
        );

        await tester.tap(find.text('Pictures'));
        await tester.pump();

        expect(selected, ['pics']);
        expect(changes, isEmpty);
      });

      testWidgets('under a ${action.name} row tap, a label tap on an '
          'expandable row with no onSelected still opens or closes it', (
        tester,
      ) async {
        final changes = <(String, bool)>[];
        await tester.pumpWidget(
          _tree(
            rowTapAction: action,
            onExpandChanged: (id, expanded) => changes.add((id, expanded)),
          ),
        );

        await tester.tap(find.text('Documents'));
        await tester.pump();

        expect(changes, [('docs', false)]);
      });
    }

    testWidgets('the empty chevron slot of a leaf row taps as the row', (
      tester,
    ) async {
      final selected = <String>[];
      final changes = <(String, bool)>[];
      await tester.pumpWidget(
        _tree(
          onSelected: selected.add,
          onExpandChanged: (id, expanded) => changes.add((id, expanded)),
        ),
      );

      await tester.tapAt(tester.getCenter(_slots(_rowOf('Pictures')).first));
      await tester.pump();

      expect(selected, ['pics']);
      expect(changes, isEmpty);
    });

    for (final step in _steps) {
      testWidgets('a row with a bottom caption keeps its ${step.size.name} '
          'chevron in the flow at the top, level with the label, and a tap '
          'there calls onExpandChanged', (tester) async {
        final changes = <(String, bool)>[];
        await tester.pumpWidget(
          _tree(
            size: step.size,
            expandedIds: const {'folder'},
            onSelected: (_) {},
            onExpandChanged: (id, expanded) => changes.add((id, expanded)),
            nodes: const [
              StratumTreeNode(
                id: 'folder',
                label: 'Folder',
                bottomCaption: '2 items',
                children: [StratumTreeNode(id: 'leaf', label: 'Leaf')],
              ),
            ],
          ),
        );
        final button = tester.getRect(find.byType(TreeExpandButton).first);
        final slot = tester.getRect(
          find
              .ancestor(
                of: find.byType(TreeExpandButton).first,
                matching: find.byType(TreeRowSlot),
              )
              .first,
        );
        final label = tester.getRect(find.text('Folder'));
        final caption = tester.getRect(find.text('2 items'));

        expect(slot.top, label.top);
        expect(button.center.dy, slot.center.dy);
        expect(button.center.dy, lessThan(caption.top));

        await tester.tapAt(button.center);
        await tester.pump();

        expect(changes, [('folder', false)]);
      });
    }

    testWidgets('a disabled row tap calls nothing', (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        _tree(
          nodes: const [
            StratumTreeNode(id: 'off', label: 'Off', disabled: true),
          ],
          onSelected: tapped.add,
        ),
      );

      await tester.tap(find.text('Off'), warnIfMissed: false);

      expect(tapped, isEmpty);
    });

    testWidgets('fresh node objects with the same ids keep the open rows, '
        'the selected row, and the tree nodes, and draw the new label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tree(nodes: fresh(), selectedId: 'pics', expandedIds: {'docs'}),
      );
      final before = treeOf(tester);

      await tester.pumpWidget(
        _tree(
          nodes: fresh(docsLabel: 'Files'),
          selectedId: 'pics',
          expandedIds: {'docs'},
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Files'), findsOneWidget);
      expect(find.text('Documents'), findsNothing);
      expect(find.text('Invoices'), findsOneWidget);
      expect(tester.widget<TreeViewRow>(_rowOf('Pictures')).selected, isTrue);
      expect(tester.widget<TreeViewRow>(_rowOf('Files')).selected, isFalse);
      final after = treeOf(tester);
      expect(identical(after[0], before[0]), isTrue);
      expect(identical(after[1], before[1]), isTrue);
    });

    testWidgets('an id that joins expandedIds opens its row through the '
        'controller: the children slide in on the same node', (tester) async {
      await tester.pumpWidget(_tree(nodes: fresh(), expandedIds: {}));
      final before = treeOf(tester);

      final closedTop = _picturesTop(tester);

      await tester.pumpWidget(_tree(nodes: fresh(), expandedIds: {'docs'}));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Invoices'), findsOneWidget);
      final midTop = _picturesTop(tester);
      expect(midTop, greaterThan(closedTop));
      await tester.pumpAndSettle();
      expect(
        midTop,
        lessThan(_picturesTop(tester)),
        reason: 'the children are only part way out while the slide runs',
      );
      expect(identical(treeOf(tester)[0], before[0]), isTrue);
      expect(before[0].isExpanded, isTrue);
    });

    testWidgets('an id that leaves expandedIds closes its row through the '
        'controller: the children stay while the slide runs, then leave', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(nodes: fresh(), expandedIds: {'docs'}));

      await tester.pumpWidget(_tree(nodes: fresh(), expandedIds: {}));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      expect(find.text('Invoices'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Invoices'), findsNothing);
    });

    testWidgets('a parent and its open child leaving expandedIds together '
        'close both and the child stays closed when the parent reopens', (
      tester,
    ) async {
      final nodes = [_chain(3)];
      await tester.pumpWidget(_tree(nodes: nodes, expandedIds: {'n3', 'n2'}));
      expect(find.text('Level 1'), findsOneWidget);

      await tester.pumpWidget(_tree(nodes: nodes, expandedIds: {}));
      await tester.pumpAndSettle();
      expect(find.text('Level 2'), findsNothing);

      await tester.pumpWidget(_tree(nodes: nodes, expandedIds: {'n3'}));
      await tester.pumpAndSettle();
      expect(find.text('Level 2'), findsOneWidget);
      expect(find.text('Level 1'), findsNothing);
    });

    for (final fast in const [
      Duration(milliseconds: 100),
      Duration(milliseconds: 400),
    ]) {
      testWidgets('an open and a close last the theme fast duration of '
          '${fast.inMilliseconds} ms', (tester) async {
        Widget host(Set<String> expandedIds) => _tree(
          nodes: fresh(),
          expandedIds: expandedIds,
          theme: motionTheme(fast: fast, normal: fast * 3),
        );
        const tick = Duration(milliseconds: 10);
        await tester.pumpWidget(host({'docs'}));
        final openTop = _picturesTop(tester);
        await tester.pumpWidget(host({}));
        await tester.pumpAndSettle();
        final closedTop = _picturesTop(tester);

        await tester.pumpWidget(host({'docs'}));
        await tester.pump();
        await tester.pump(fast - tick);
        expect(_picturesTop(tester), lessThan(openTop));
        await tester.pump(tick);
        expect(_picturesTop(tester), closeTo(openTop, 0.01));
        await tester.pumpAndSettle();

        await tester.pumpWidget(host({}));
        await tester.pump();
        await tester.pump(fast - tick);
        expect(_picturesTop(tester), greaterThan(closedTop));
        await tester.pump(tick);
        expect(_picturesTop(tester), closeTo(closedTop, 0.01));
        await tester.pumpAndSettle();
      });
    }

    group('under reduced motion', () {
      Widget reduced(Widget tree) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: tree,
      );

      testWidgets('an open and a close jump in one frame', (tester) async {
        await tester.pumpWidget(
          reduced(_tree(nodes: fresh(), expandedIds: {'docs'})),
        );

        await tester.pumpWidget(
          reduced(_tree(nodes: fresh(), expandedIds: {})),
        );
        await tester.pump();
        await tester.pump();
        expect(find.text('Invoices'), findsNothing);

        await tester.pumpWidget(
          reduced(_tree(nodes: fresh(), expandedIds: {'docs'})),
        );
        await tester.pump();
        await tester.pump();
        expect(find.text('Invoices'), findsOneWidget);
      });

      testWidgets('a parent and its open child leaving together keep the '
          'child closed when the parent reopens', (tester) async {
        final nodes = [_chain(3)];
        await tester.pumpWidget(
          reduced(_tree(nodes: nodes, expandedIds: {'n3', 'n2'})),
        );

        await tester.pumpWidget(reduced(_tree(nodes: nodes, expandedIds: {})));
        await tester.pumpAndSettle();
        expect(find.text('Level 2'), findsNothing);

        await tester.pumpWidget(
          reduced(_tree(nodes: nodes, expandedIds: {'n3'})),
        );
        await tester.pumpAndSettle();
        expect(find.text('Level 2'), findsOneWidget);
        expect(find.text('Level 1'), findsNothing);
      });
    });

    testWidgets('a hidden child id that joins alone opens once its parent '
        'opens', (tester) async {
      final nodes = [_chain(3)];
      await tester.pumpWidget(_tree(nodes: nodes, expandedIds: {}));

      await tester.pumpWidget(_tree(nodes: nodes, expandedIds: {'n2'}));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Level 2'), findsNothing);

      await tester.pumpWidget(_tree(nodes: nodes, expandedIds: {'n3', 'n2'}));
      await tester.pumpAndSettle();
      expect(find.text('Level 1'), findsOneWidget);
    });

    testWidgets('a changed id shape builds new tree nodes from expandedIds '
        'and runs no slide', (tester) async {
      await tester.pumpWidget(_tree(nodes: fresh(), expandedIds: {'docs'}));
      final before = treeOf(tester);

      await tester.pumpWidget(
        _tree(
          nodes: [
            ...fresh(),
            const StratumTreeNode(id: 'music', label: 'Music'),
          ],
          expandedIds: {'docs'},
        ),
      );

      expect(identical(treeOf(tester)[0], before[0]), isFalse);
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
    });

    testWidgets('an expandedIds entry and a selectedId that name no node '
        'open nothing, select no row, and throw nothing', (tester) async {
      await tester.pumpWidget(
        _tree(nodes: fresh(), expandedIds: {'ghost'}, selectedId: 'ghost'),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Invoices'), findsNothing);
      for (final row in tester.widgetList<TreeViewRow>(_rows)) {
        expect(row.selected, isFalse);
      }
    });

    testWidgets('two nodes sharing an id stop a debug build and name the '
        'id', (tester) async {
      final errors = <Object>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      try {
        await tester.pumpWidget(
          _tree(
            nodes: const [
              StratumTreeNode(id: 'same', label: 'One'),
              StratumTreeNode(
                id: 'parent',
                label: 'Two',
                children: [StratumTreeNode(id: 'same', label: 'Three')],
              ),
            ],
          ),
        );
      } finally {
        FlutterError.onError = previous;
      }

      expect(
        errors.first,
        isA<AssertionError>().having(
          (error) => error.toString(),
          'message',
          contains('same'),
        ),
      );
    });

    test('a node with an empty id stops a debug build', () {
      expect(
        () => StratumTreeNode(id: '', label: 'Label'),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('tree open and close motion', () {
    const fast = Duration(milliseconds: 400);
    final theme = motionTheme(normal: fast * 2, fast: fast);

    // The caret paints an end-pointing glyph at three quarters of a turn and
    // a down-pointing one a quarter turn later.
    const closedAngle = 3 * math.pi / 2;
    const openAngle = 2 * math.pi;

    List<StratumTreeNode> fresh() => [
      StratumTreeNode(
        id: 'docs',
        label: 'Documents',
        icon: SizedBox(key: UniqueKey(), width: 10, height: 10),
        children: const [
          StratumTreeNode(id: 'invoices', label: 'Invoices'),
          StratumTreeNode(id: 'receipts', label: 'Receipts'),
        ],
      ),
      const StratumTreeNode(id: 'pics', label: 'Pictures'),
    ];

    Widget host(Set<String> expandedIds) =>
        _tree(nodes: fresh(), expandedIds: expandedIds, theme: theme);

    testWidgets('the children slide in over the fast duration, on the '
        'easeInOutSine curve: a sine fraction of the way out at a quarter '
        'of it, half way at half of it, and settled at its end', (
      tester,
    ) async {
      await tester.pumpWidget(host({}));
      final closedTop = _picturesTop(tester);
      await tester.pumpWidget(host({'docs'}));
      await tester.pumpAndSettle();
      final openTop = _picturesTop(tester);
      final distance = openTop - closedTop;
      await tester.pumpWidget(host({}));
      await tester.pumpAndSettle();

      await tester.pumpWidget(host({'docs'}));
      await tester.pump();
      await tester.pump(fast ~/ 4);
      expect(
        _picturesTop(tester),
        closeTo(
          closedTop + Curves.easeInOutSine.transform(0.25) * distance,
          0.5,
        ),
        reason: 'a linear slide would be a quarter of the way out',
      );
      await tester.pump(fast ~/ 4);
      expect(_picturesTop(tester), closeTo(closedTop + distance / 2, 0.5));
      await tester.pump(fast ~/ 2);
      await tester.pump();
      expect(_picturesTop(tester), closeTo(openTop, 0.01));
      await tester.pumpAndSettle();
      expect(_picturesTop(tester), openTop);
    });

    testWidgets('the children slide out over the fast duration, on the '
        'easeInOutSine curve: a sine fraction of the way in at a quarter of '
        'it, half way at half of it, and gone at its end', (tester) async {
      await tester.pumpWidget(host({}));
      final closedTop = _picturesTop(tester);
      await tester.pumpWidget(host({'docs'}));
      await tester.pumpAndSettle();
      final openTop = _picturesTop(tester);
      final distance = openTop - closedTop;

      await tester.pumpWidget(host({}));
      await tester.pump();
      await tester.pump(fast ~/ 4);
      expect(
        _picturesTop(tester),
        closeTo(openTop - Curves.easeInOutSine.transform(0.25) * distance, 0.5),
        reason: 'a linear slide would be a quarter of the way in',
      );
      expect(find.text('Invoices'), findsOneWidget);
      await tester.pump(fast ~/ 4);
      expect(_picturesTop(tester), closeTo(openTop - distance / 2, 0.5));
      await tester.pump(fast ~/ 2);
      // The rows leave on the first frame past the duration.
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Invoices'), findsNothing);
      expect(_picturesTop(tester), closeTo(closedTop, 0.01));
    });

    testWidgets(
      'the chevron turns over the fast duration, on the easeInOutSine '
      'curve',
      (tester) async {
        await tester.pumpWidget(host({}));
        final row = _rowOf('Documents');
        expect(_chevronAngle(tester, row), closeTo(closedAngle, 1e-6));

        await tester.pumpWidget(host({'docs'}));
        await tester.pump();
        await tester.pump(fast ~/ 4);

        // A quarter of the way in time is 14.6% of the turn on a sine ease,
        // where a linear turn would be at 25%.
        const sineQuarter = (1 - 0.7071067811865476) / 2;
        expect(
          _chevronAngle(tester, row),
          closeTo(closedAngle + sineQuarter * math.pi / 2, 0.02),
        );
        await tester.pump(fast ~/ 4);
        expect(
          _chevronAngle(tester, row),
          closeTo(closedAngle + math.pi / 4, 0.02),
          reason: 'half way through the fast duration is half of the turn',
        );
        await tester.pump(fast ~/ 2);
        expect(_chevronAngle(tester, row), closeTo(openAngle, 1e-6));

        await tester.pumpWidget(host({}));
        await tester.pump();
        await tester.pump(fast ~/ 4);
        expect(
          _chevronAngle(tester, row),
          closeTo(openAngle - sineQuarter * math.pi / 2, 0.02),
          reason: 'the close turn runs the same sine curve back',
        );
        await tester.pump(fast);
        expect(_chevronAngle(tester, row), closeTo(closedAngle, 1e-6));
      },
    );

    Future<void> expectOneFrame(
      WidgetTester tester,
      Widget Function(Set<String>) reduced,
    ) async {
      await tester.pumpWidget(reduced({}));
      final closedTop = _picturesTop(tester);
      await tester.pumpWidget(reduced({'docs'}));
      await tester.pumpAndSettle();
      final settledTop = _picturesTop(tester);
      await tester.pumpWidget(reduced({}));
      await tester.pumpAndSettle();

      await tester.pumpWidget(reduced({'docs'}));
      await tester.pump();

      expect(find.text('Invoices'), findsOneWidget);
      expect(_picturesTop(tester), settledTop);
      expect(settledTop, greaterThan(closedTop));
      expect(
        _chevronAngle(tester, _rowOf('Documents')),
        closeTo(openAngle, 1e-6),
      );

      await tester.pumpWidget(reduced({}));
      await tester.pump();

      expect(find.text('Invoices'), findsNothing);
      expect(_picturesTop(tester), closedTop);
      expect(
        _chevronAngle(tester, _rowOf('Documents')),
        closeTo(closedAngle, 1e-6),
      );
    }

    testWidgets('reduced motion: under disableAnimations an open and a close '
        'land the children and the chevron in one frame', (tester) async {
      await expectOneFrame(
        tester,
        (ids) => MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: host(ids),
        ),
      );
    });

    testWidgets('reduced motion: under the platform reduce motion feature an '
        'open and a close land the children and the chevron in one frame', (
      tester,
    ) async {
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await expectOneFrame(tester, host);
    });

    // The children slide under their folder, where the paint clips them.
    const frame = Duration(milliseconds: 16);
    final frames = fast.inMilliseconds ~/ frame.inMilliseconds + 2;

    for (final (motion, from, to) in [
      ('open', <String>{}, {'docs'}),
      ('close', {'docs'}, <String>{}),
    ]) {
      testWidgets('through the $motion slide, a mouse at rest on the folder '
          'never hovers another row', (tester) async {
        await tester.pumpWidget(host(from));
        await hoverOver(tester, _rowOf('Documents'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(host(to));
        final hovered = <String>{};
        for (var i = 0; i < frames; i++) {
          await tester.pump(frame);
          for (final label in ['Invoices', 'Receipts', 'Pictures']) {
            if (_rowOf(label).evaluate().isEmpty) continue;
            final fill = paintedFill(tester, _rowOf(label));
            if (fill != null && fill.a > 0) hovered.add(label);
          }
        }

        expect(hovered, isEmpty);
      });

      testWidgets('a click on the folder through the $motion slide selects '
          'the folder, never a child hidden under it', (tester) async {
        final selected = <String>[];
        Widget selecting(Set<String> expandedIds) => _tree(
          nodes: fresh(),
          expandedIds: expandedIds,
          theme: theme,
          onSelected: selected.add,
        );
        await tester.pumpWidget(selecting(from));
        final folder = tester.getCenter(_rowOf('Documents'));

        await tester.pumpWidget(selecting(to));
        for (var i = 0; i < frames; i++) {
          await tester.pump(frame);
          await tester.tapAt(folder);
        }

        expect(selected, List.filled(frames, 'docs'));
      });
    }

    testWidgets('a child that has slid clear of its folder takes the hover '
        'and the tap', (tester) async {
      final selected = <String>[];
      Widget selecting(Set<String> expandedIds) => _tree(
        nodes: fresh(),
        expandedIds: expandedIds,
        theme: theme,
        onSelected: selected.add,
      );
      await tester.pumpWidget(selecting({}));
      await tester.pumpWidget(selecting({'docs'}));
      await tester.pump();
      await tester.pump(fast ~/ 2);
      expect(
        tester.getRect(_rowOf('Receipts')).top,
        greaterThanOrEqualTo(tester.getRect(_rowOf('Documents')).bottom),
      );

      await hoverOver(tester, _rowOf('Receipts'));
      await tester.pump(frame);
      final fill = paintedFill(tester, _rowOf('Receipts'));
      await tester.tapAt(tester.getCenter(_rowOf('Receipts')));

      expect(fill?.a, greaterThan(0));
      expect(selected, ['receipts']);
    });

    // The slide, then the fill of a row easing after it.
    final framesPastSlide =
        (fast * 2).inMilliseconds ~/ frame.inMilliseconds + 2;

    testWidgets('a close by the chevron keeps the selected fill on the '
        'selected row, and no row below it takes a fill', (tester) async {
      var open = {'docs'};
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _tree(
            nodes: const [
              StratumTreeNode(
                id: 'docs',
                label: 'Documents',
                children: [
                  StratumTreeNode(id: 'invoices', label: 'Invoices'),
                  StratumTreeNode(id: 'receipts', label: 'Receipts'),
                ],
              ),
              StratumTreeNode(id: 'pics', label: 'Pictures'),
              StratumTreeNode(id: 'music', label: 'Music'),
              StratumTreeNode(id: 'video', label: 'Video'),
            ],
            expandedIds: open,
            selectedId: 'pics',
            onExpandChanged: (id, expanded) =>
                setState(() => open = expanded ? {id} : {}),
            theme: theme,
          ),
        ),
      );
      final selectedFill = paintedFill(tester, _rowOf('Pictures'));
      expect(selectedFill?.a, greaterThan(0));

      await tester.tap(_chevronOf('Documents'));
      final picturesFills = <Color?>{};
      final filled = <String>{};
      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        picturesFills.add(paintedFill(tester, _rowOf('Pictures')));
        for (final label in ['Music', 'Video']) {
          final fill = paintedFill(tester, _rowOf(label));
          if (fill != null && fill.a > 0) filled.add(label);
        }
      }

      expect(find.text('Invoices'), findsNothing);
      expect(picturesFills, {selectedFill});
      expect(filled, isEmpty);
    });

    testWidgets('a close leaves the chevron of an open folder below still', (
      tester,
    ) async {
      Widget folders(Set<String> expandedIds) => _tree(
        nodes: const [
          StratumTreeNode(
            id: 'docs',
            label: 'Documents',
            children: [
              StratumTreeNode(
                id: 'sub',
                label: 'Sub',
                children: [StratumTreeNode(id: 'deep', label: 'Deep')],
              ),
            ],
          ),
          StratumTreeNode(
            id: 'pics',
            label: 'Pictures',
            children: [StratumTreeNode(id: 'photo', label: 'Photo')],
          ),
        ],
        expandedIds: expandedIds,
        theme: theme,
      );
      await tester.pumpWidget(folders({'docs', 'pics'}));
      final atRest = _chevronAngle(tester, _rowOf('Pictures'));

      await tester.pumpWidget(folders({'pics'}));
      final angles = <double>{};
      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        angles.add(_chevronAngle(tester, _rowOf('Pictures')));
      }

      expect(find.text('Sub'), findsNothing);
      expect(angles, {atRest});
    });
  });

  group('a folder that holds open folders', () {
    const slide = Duration(milliseconds: 400);
    const frame = Duration(milliseconds: 16);
    final framesPastSlide = slide.inMilliseconds ~/ frame.inMilliseconds + 4;
    final theme = motionTheme(normal: slide * 2, fast: slide);

    List<StratumTreeNode> library({bool captions = false, int tracks = 7}) => [
      StratumTreeNode(
        id: 'music',
        label: 'Music',
        children: [
          const StratumTreeNode(
            id: 'band',
            label: 'GarageBand',
            expandable: true,
          ),
          StratumTreeNode(
            id: 'itunes',
            label: 'iTunes',
            children: [
              for (var i = 0; i < tracks; i++)
                StratumTreeNode(
                  id: 'track$i',
                  label: 'Track $i',
                  bottomCaption: captions && i.isEven ? '2.4 MB' : null,
                ),
            ],
          ),
        ],
      ),
      const StratumTreeNode(id: 'after', label: 'After'),
    ];

    Widget host(Set<String> expandedIds, {bool captions = false}) => _tree(
      nodes: library(captions: captions),
      expandedIds: expandedIds,
      theme: theme,
    );

    double afterTop(WidgetTester tester) =>
        tester.getTopLeft(_rowOf('After')).dy;

    Future<double> restingTop(WidgetTester tester, Widget tree) async {
      await tester.pumpWidget(tree);
      await tester.pumpAndSettle();
      return afterTop(tester);
    }

    Future<List<double>> tops(WidgetTester tester, int frames) async {
      final seen = <double>[];
      for (var i = 0; i < frames; i++) {
        await tester.pump(frame);
        seen.add(afterTop(tester));
      }
      return seen;
    }

    double curveStep(double distance) =>
        _curveStep(distance, slide: slide, frame: frame);

    /// Asserts that [seen] runs from [start] to [end] one way, in steps no
    /// longer than [maxStep], and lands on [end].
    void expectSlide(
      List<double> seen, {
      required double start,
      required double end,
      required double maxStep,
    }) {
      final way = (end - start).sign;
      var last = start;
      for (final top in seen) {
        expect(
          (top - last) * way,
          greaterThanOrEqualTo(-0.01),
          reason: '$seen',
        );
        expect((top - last).abs(), lessThan(maxStep + 0.5), reason: '$seen');
        last = top;
      }
      expect(seen.last, closeTo(end, 0.01));
    }

    for (final captions in [false, true]) {
      for (final (motion, from, to) in [
        ('closes', {'music', 'itunes'}, {'itunes'}),
        ('opens', {'itunes'}, {'music', 'itunes'}),
      ]) {
        final rows = captions ? 'captioned' : 'plain';
        testWidgets('$motion all the way, with $rows rows: the row after it '
            'moves no farther in a frame than the curve allows and lands where '
            'it rests', (tester) async {
          final end = await restingTop(tester, host(to, captions: captions));
          final start = await restingTop(
            tester,
            host(from, captions: captions),
          );

          await tester.pumpWidget(host(to, captions: captions));
          final seen = await tops(tester, framesPastSlide);

          expectSlide(
            seen,
            start: start,
            end: end,
            maxStep: curveStep(end - start),
          );
        });
      }
    }

    // Two slides at once add up, so a frame can move twice one slide's step.
    for (final (motion, from, first, to) in [
      ('opens', <String>{}, {'music'}, {'music', 'itunes'}),
      ('closes', {'music', 'itunes'}, {'music'}, <String>{}),
    ]) {
      for (final delay in [0, 8]) {
        testWidgets('$motion with the folder inside it, $delay frames apart: '
            'the row after them moves one way, with no jump, and lands where '
            'it rests', (tester) async {
          final end = await restingTop(tester, host(to));
          final start = await restingTop(tester, host(from));

          await tester.pumpWidget(host(delay == 0 ? to : first));
          final seen = await tops(tester, delay);
          await tester.pumpWidget(host(to));
          seen.addAll(await tops(tester, framesPastSlide));

          expectSlide(
            seen,
            start: start,
            end: end,
            maxStep: 2 * curveStep(end - start),
          );
        });
      }
    }

    testWidgets('closes before the folder closing inside it ends, with no '
        'error, and the row after them lands where it rests', (tester) async {
      final end = await restingTop(tester, host({}));
      await restingTop(tester, host({'music', 'itunes'}));

      await tester.pumpWidget(host({'itunes'}));
      await tops(tester, 8);
      await tester.pumpWidget(host({}));
      final seen = await tops(tester, framesPastSlide);

      expect(tester.takeException(), isNull);
      expect(seen.last, closeTo(end, 0.01));
    });

    testWidgets('a scroll in the middle of two slides moves the row after '
        'them by the scroll and no more', (tester) async {
      Widget short(Set<String> expandedIds) => _tree(
        nodes: library(),
        expandedIds: expandedIds,
        theme: theme,
        height: 400,
      );
      await tester.pumpWidget(short({}));
      await tester.pumpWidget(short({'music', 'itunes'}));
      await tops(tester, 12);
      final before = afterTop(tester);

      // Lays out again with no tick of either slide.
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(10);
      tester.binding.rootPipelineOwner.flushLayout();

      expect(afterTop(tester), closeTo(before - 10, 0.01));
      await tester.pumpAndSettle();
    });

    for (final (motion, from, to) in [
      ('closes', {'music', 'itunes'}, {'itunes'}),
      ('opens', {'itunes'}, {'music', 'itunes'}),
    ]) {
      testWidgets('$motion all the way when it is taller than the view and its '
          'cache: the row after it moves no farther in a frame than the curve '
          'allows', (tester) async {
        Widget tall(Set<String> expandedIds) => _tree(
          nodes: library(tracks: 60),
          expandedIds: expandedIds,
          theme: theme,
          height: 320,
        );
        // GarageBand, iTunes, and 60 tracks, each 48 px.
        const distance = 62 * 48.0;
        await tester.pumpWidget(tall({'itunes'}));
        final closed = afterTop(tester);
        await tester.pumpWidget(tall(from));
        await tester.pumpAndSettle();

        await tester.pumpWidget(tall(to));
        final seen = <double>[];
        for (var i = 0; i < framesPastSlide; i++) {
          await tester.pump(frame);
          if (_rowOf('After').evaluate().isNotEmpty) seen.add(afterTop(tester));
        }

        final way = motion == 'opens' ? 1 : -1;
        var last = motion == 'opens' ? closed : seen.first;
        for (final top in seen) {
          expect((top - last) * way, greaterThanOrEqualTo(-0.01));
          expect(
            (top - last).abs(),
            lessThan(curveStep(distance) + 0.5),
            reason: '$seen',
          );
          last = top;
        }
        expect(seen.length, greaterThan(3), reason: '$seen');
        if (motion == 'closes') expect(seen.last, closeTo(closed, 0.01));
      });
    }

    testWidgets('closes and opens by the arrow keys and ends in view', (
      tester,
    ) async {
      var open = {'itunes', 'music'};
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: StatefulBuilder(
              builder: (context, setState) => _tree(
                nodes: [
                  for (var i = 0; i < 4; i++)
                    StratumTreeNode(id: 'before$i', label: 'Before $i'),
                  ...library(),
                ],
                expandedIds: open,
                height: 200,
                theme: theme,
                onExpandChanged: (id, expanded) => setState(
                  () => open = expanded ? {...open, id} : open.difference({id}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();
      Rect view() => tester.getRect(find.byType(StratumTreeView));

      for (final key in [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        final music = tester.getRect(_rowOf('Music'));
        expect(music.top, greaterThanOrEqualTo(view().top - 0.01));
        expect(
          music.bottom,
          lessThanOrEqualTo(view().bottom + 0.01),
          reason: '$key $music ${view()}',
        );
      }
    });
  });

  group('a folder far outside the view', () {
    const slide = Duration(milliseconds: 400);
    const frame = Duration(milliseconds: 16);
    final framesPastSlide = slide.inMilliseconds ~/ frame.inMilliseconds + 4;
    final theme = motionTheme(normal: slide * 2, fast: slide);
    // Rows of 48 px that a 300 px view holds whole or in part.
    const rowsThatFill = 6;

    StratumTreeNode folder(String id) => StratumTreeNode(
      id: id,
      label: id,
      children: [
        for (var i = 0; i < 7; i++)
          StratumTreeNode(id: '$id$i', label: '$id $i'),
      ],
    );

    List<StratumTreeNode> leaves(String name, int count) => [
      for (var i = 0; i < count; i++)
        StratumTreeNode(id: '$name$i', label: '$name $i'),
    ];

    Widget host(List<StratumTreeNode> nodes, Set<String> expandedIds) => _tree(
      nodes: nodes,
      expandedIds: expandedIds,
      theme: theme,
      height: 300,
    );

    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position;

    /// Where each row in view starts, by its label.
    Map<String, double> topsInView(WidgetTester tester) {
      final view = tester.getRect(find.byType(StratumTreeView));
      return {
        for (final row in _rows.evaluate())
          if (tester.getRect(find.byWidget(row.widget)) case final rect
              when rect.overlaps(view))
            (row.widget as TreeViewRow).label: rect.top,
      };
    }

    Future<void> expectRowsEveryFrame(WidgetTester tester) async {
      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        expect(tester.takeException(), isNull);
        expect(topsInView(tester).length, greaterThanOrEqualTo(rowsThatFill));
      }
    }

    for (final (motion, from, to) in [
      ('closes', {'top'}, <String>{}),
      ('opens', <String>{}, {'top'}),
    ]) {
      testWidgets('scrolled away above, it $motion by expandedIds and moves '
          'the rows in view along its slide', (tester) async {
        final nodes = [folder('top'), ...leaves('leaf', 60)];
        await tester.pumpWidget(host(nodes, from));
        position(tester).jumpTo(1000);
        await tester.pumpAndSettle();
        // 7 rows of 48 px.
        final maxStep = _curveStep(7 * 48, slide: slide, frame: frame);

        await tester.pumpWidget(host(nodes, to));
        var last = topsInView(tester);
        for (var i = 0; i < framesPastSlide; i++) {
          await tester.pump(frame);
          final now = topsInView(tester);
          expect(tester.takeException(), isNull);
          expect(now.length, greaterThanOrEqualTo(rowsThatFill));
          for (final MapEntry(key: row, value: top) in now.entries) {
            expect(
              (top - (last[row] ?? top)).abs(),
              lessThan(maxStep + 0.5),
              reason: 'frame $i, $row',
            );
          }
          last = now;
        }
      });
    }

    for (final (motion, from, to) in [
      ('closes', {'top'}, <String>{}),
      ('opens', <String>{}, {'top'}),
    ]) {
      testWidgets('as it $motion, the scroll extent is the sum of the heights '
          'its rows show, up to the end of the slide and after it', (
        tester,
      ) async {
        final nodes = [
          StratumTreeNode(id: 'top', label: 'top', children: leaves('in ', 3)),
          ...leaves('leaf', 60),
        ];
        await tester.pumpWidget(host(nodes, from));

        await tester.pumpWidget(host(nodes, to));

        for (var i = 0; i < framesPastSlide; i++) {
          await tester.pump(frame);
          final aboveLeaves =
              tester.getTopLeft(_rowOf('leaf 0')).dy -
              tester.getTopLeft(find.byType(StratumTreeView)).dy;
          expect(
            position(tester).maxScrollExtent,
            closeTo(aboveLeaves + 60 * 48 - 300, 0.01),
            reason: 'frame $i',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }

    // Rows with a bottom caption, which are taller, above 40 plain ones.
    Widget mixed(
      Set<String> expandedIds, {
      StratumThemeData? look,
      WidgetSize size = WidgetSize.large,
    }) => _tree(
      nodes: [
        StratumTreeNode(
          id: 'top',
          label: 'top',
          bottomCaption: 'caption',
          children: leaves('in ', 2),
        ),
        for (final leaf in leaves('tall', 5))
          leaf.copyWith(bottomCaption: 'caption'),
        ...leaves('leaf', 40),
      ],
      expandedIds: expandedIds,
      theme: look ?? theme,
      size: size,
      height: 600,
    );

    void expectExactExtent(WidgetTester tester, String when) {
      final aboveLeaves =
          tester.getTopLeft(_rowOf('leaf 0')).dy -
          tester.getTopLeft(find.byType(StratumTreeView)).dy;
      expect(
        position(tester).maxScrollExtent,
        closeTo(aboveLeaves + 40 * 48 - 600, 0.01),
        reason: when,
      );
    }

    testWidgets('with rows of two heights, the scroll extent is their sum at '
        'rest, on each frame of a slide, and after it', (tester) async {
      await tester.pumpWidget(mixed({}));
      expectExactExtent(tester, 'at rest');

      for (final to in [
        {'top'},
        <String>{},
      ]) {
        await tester.pumpWidget(mixed(to));
        for (var i = 0; i < framesPastSlide; i++) {
          await tester.pump(frame);
          expectExactExtent(tester, 'to $to, frame $i');
        }
      }
    });

    testWidgets('with rows of two heights, the scroll extent is their sum '
        'after a folder opens and closes at once', (tester) async {
      final still = motionTheme(fast: Duration.zero);
      await tester.pumpWidget(mixed({}, look: still));

      for (final to in [
        {'top'},
        <String>{},
      ]) {
        await tester.pumpWidget(mixed(to, look: still));
        await tester.pump();
        expect(_rowOf('in  0').evaluate(), hasLength(to.length));
        expectExactExtent(tester, 'to $to');
      }
    });

    testWidgets('with rows of two heights, the scroll extent follows a new row '
        'height', (tester) async {
      await tester.pumpWidget(mixed({}));
      final large = position(tester).maxScrollExtent;

      await tester.pumpWidget(mixed({}, size: WidgetSize.medium));

      expect(position(tester).maxScrollExtent, lessThan(large));
      expectExactExtent(tester, 'at medium');
    });

    testWidgets('scrolled to its end, the tree closes every folder with its '
        'last row at the end of the view', (tester) async {
      final nodes = [
        for (final name in ['a', 'b', 'c']) folder(name),
        ...leaves('leaf', 6),
      ];
      await tester.pumpWidget(host(nodes, {'a', 'b', 'c'}));
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await tester.pumpAndSettle();
      final end = tester.getRect(find.byType(StratumTreeView)).bottom;
      expect(tester.getRect(_rowOf('leaf 5')).bottom, closeTo(end, 0.01));

      await tester.pumpWidget(host(nodes, {}));

      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        expect(
          tester.getRect(_rowOf('leaf 5')).bottom,
          closeTo(end, 0.01),
          reason: 'frame $i',
        );
      }
    });

    testWidgets('two folders below, opened at once, draw with no error and no '
        'blank frame', (tester) async {
      final nodes = [
        ...leaves('leaf', 30),
        folder('first'),
        folder('second'),
        ...leaves('tail', 10),
      ];
      await tester.pumpWidget(host(nodes, {}));

      await tester.pumpWidget(host(nodes, {'first', 'second'}));

      await expectRowsEveryFrame(tester);
    });

    testWidgets('closing above, it leaves a folder closing in view to move by '
        'a scroll and no more', (tester) async {
      final nodes = [
        folder('top'),
        ...leaves('leaf', 20),
        folder('low'),
        ...leaves('tail', 10),
      ];
      await tester.pumpWidget(host(nodes, {'top', 'low'}));
      position(tester).jumpTo(1450);
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(nodes, {}));
      for (var i = 0; i < 8; i++) {
        await tester.pump(frame);
      }
      final before = tester.getTopLeft(_rowOf('tail 0')).dy;

      // Lays out again with no tick of the slide.
      position(tester).jumpTo(1460);
      tester.binding.rootPipelineOwner.flushLayout();

      expect(
        tester.getTopLeft(_rowOf('tail 0')).dy,
        closeTo(before - 10, 0.01),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('opened below the window while a folder above it opens and '
        'turns back, it draws with no error and no blank frame', (
      tester,
    ) async {
      final nodes = [
        for (var i = 0; i < 40; i++)
          StratumTreeNode(
            id: 'f$i',
            label: 'f$i',
            children: leaves('f$i child ', i == 0 ? 5 : 2),
          ),
      ];
      await tester.pumpWidget(host(nodes, {}));
      await tester.pumpWidget(host(nodes, {'f30'}));
      for (var i = 0; i < 3; i++) {
        await tester.pump(frame);
      }
      await tester.pumpWidget(host(nodes, {'f0', 'f30'}));
      for (var i = 0; i < 6; i++) {
        await tester.pump(frame);
      }

      await tester.pumpWidget(host(nodes, {'f30'}));

      await expectRowsEveryFrame(tester);
    });

    testWidgets('scrolled away above and back while it closes, it is as far in '
        'as its slide', (tester) async {
      final nodes = [
        StratumTreeNode(id: 'top', label: 'top', children: leaves('in ', 3)),
        ...leaves('leaf', 40),
      ];
      await tester.pumpWidget(host(nodes, {'top'}));
      double firstLeaf() =>
          tester.getTopLeft(_rowOf('leaf 0')).dy -
          tester.getTopLeft(find.byType(StratumTreeView)).dy;
      final open = firstLeaf();
      await tester.pumpWidget(host(nodes, {}));
      for (var i = 0; i < 8; i++) {
        await tester.pump(frame);
      }

      position(tester).jumpTo(900);
      await tester.pump(frame);
      position(tester).jumpTo(0);
      await tester.pump(frame);

      // The first of the 10 frames starts the slide.
      final out = Curves.easeInOutSine.transform(
        1 - 9 * frame.inMilliseconds / slide.inMilliseconds,
      );
      expect(firstLeaf(), closeTo(open - 3 * 48 * (1 - out), 0.01));
      await tester.pumpAndSettle();
      expect(firstLeaf(), closeTo(open - 3 * 48, 0.01));
    });

    // Under 10 rows and then 13, the nested folder is past the window's end
    // while they are open and before it while they are closed.
    final library = [
      StratumTreeNode(id: 'u', label: 'u', children: leaves('u child ', 10)),
      StratumTreeNode(
        id: 'o',
        label: 'o',
        children: [
          ...leaves('o child ', 13),
          StratumTreeNode(id: 'i', label: 'i', children: leaves('deep ', 10)),
        ],
      ),
      const StratumTreeNode(id: 'after', label: 'After'),
    ];
    const all = {'u', 'o', 'i'};

    double topOf(WidgetTester tester, String label) =>
        tester.getTopLeft(_rowOf(label)).dy -
        tester.getTopLeft(find.byType(StratumTreeView)).dy;

    for (final (motion, from, to, turnedAt) in [
      ('closing', all, <String>{}, null),
      ('opening', <String>{}, all, null),
      ('closing and opening again', all, <String>{}, 19),
      ('opening and closing again', <String>{}, all, 10),
    ]) {
      testWidgets('$motion every folder, a nested one crossing the window end '
          'moves the row after it by its slide and no more', (tester) async {
        Widget tall(Set<String> expandedIds) => _tree(
          nodes: library,
          expandedIds: expandedIds,
          theme: theme,
          height: 600,
        );
        await tester.pumpWidget(tall(from));

        await tester.pumpWidget(tall(to));
        var checked = 0;
        for (var i = 0; i < framesPastSlide + (turnedAt ?? 0); i++) {
          if (i == turnedAt) await tester.pumpWidget(tall(from));
          await tester.pump(frame);
          if (_rowOf('After').evaluate().isEmpty) continue;
          // How far out the first folder is, read from the row under it.
          final out = (topOf(tester, 'o') - 48) / 480;
          if (out <= 0 || out >= 1) continue;
          checked++;
          expect(
            topOf(tester, 'After'),
            closeTo(96 + 1152 * out + 480 * out * out, 0.5),
            reason: 'out $out',
          );
        }

        expect(checked, greaterThan(3));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('closing every folder, one that starts below the window comes '
        'into view as far in as the folder above it', (tester) async {
      Widget tall(Set<String> expandedIds) => _tree(
        nodes: [
          StratumTreeNode(id: 'u', label: 'u', children: leaves('u row ', 20)),
          StratumTreeNode(id: 'g', label: 'g', children: leaves('g row ', 10)),
          const StratumTreeNode(id: 'after', label: 'After'),
        ],
        expandedIds: expandedIds,
        theme: theme,
        height: 600,
      );
      await tester.pumpWidget(tall({'u', 'g'}));

      await tester.pumpWidget(tall({}));
      var checked = 0;
      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        if (_rowOf('After').evaluate().isEmpty) continue;
        checked++;
        final out = (topOf(tester, 'g') - 48) / (20 * 48);
        expect(
          topOf(tester, 'After'),
          closeTo(96 + 30 * 48 * out, 0.5),
          reason: 'out $out',
        );
      }

      expect(checked, greaterThan(3));
      expect(topOf(tester, 'After'), closeTo(96, 0.01));
    });

    // The part of a slide one frame covers.
    final share = frame.inMilliseconds / slide.inMilliseconds;
    double easedAt(double clock) =>
        Curves.easeInOutSine.transform(clock.clamp(0, 1));

    testWidgets('turned back while its tickers rest, it slides itself and no '
        'other folder', (tester) async {
      final nodes = [
        StratumTreeNode(id: 'a', label: 'a', children: leaves('a row ', 3)),
        StratumTreeNode(id: 'c', label: 'c', children: leaves('c row ', 2)),
        StratumTreeNode(id: 'd', label: 'd', children: leaves('d row ', 2)),
      ];
      Widget covered(Set<String> expandedIds, {bool ticks = true}) =>
          TickerMode(enabled: ticks, child: host(nodes, expandedIds));
      await tester.pumpWidget(covered({'a', 'c', 'd'}));
      await tester.pumpWidget(covered({'a', 'd'}));
      await tester.pump(frame);
      await tester.pump(frame);
      await tester.pumpWidget(covered({'d'}));
      for (var i = 0; i < 6; i++) {
        await tester.pump(frame);
      }
      await tester.pumpWidget(covered({'d'}, ticks: false));
      await tester.pumpWidget(covered({'c', 'd'}, ticks: false));
      await tester.pump(slide);

      await tester.pumpWidget(covered({'c', 'd'}));

      // `c` was 7 frames in when it was turned back, and `a` is shut by now.
      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        final out = easedAt(1 - (7 - i) * share);
        expect(topOf(tester, 'd'), closeTo(48 * 2 + 48 * 2 * out, 0.01));
        expect(topOf(tester, 'd row  0') - topOf(tester, 'd'), 48);
      }
      expect(tester.takeException(), isNull);
      expect(topOf(tester, 'd'), 48 * 4);
    });

    final siblings = [
      StratumTreeNode(id: 'a', label: 'a', children: leaves('a row ', 3)),
      StratumTreeNode(id: 'b', label: 'b', children: leaves('b row ', 2)),
      const StratumTreeNode(id: 'after', label: 'After'),
    ];

    for (final (turn, start, turned, ticks) in [
      ('closed and opened again in the next frame', {'a', 'b'}, {'b'}, true),
      (
        'closed and opened again while its tickers rest',
        {'a', 'b'},
        {'b'},
        false,
      ),
      (
        'opened and closed again while its tickers rest',
        {'b'},
        {'a', 'b'},
        false,
      ),
    ]) {
      testWidgets('$turn, it stays as it is while the next folder closes along '
          'its own slide', (tester) async {
        Widget tree(Set<String> expandedIds, {bool ticks = true}) => TickerMode(
          enabled: ticks,
          child: _tree(
            nodes: siblings,
            expandedIds: expandedIds,
            theme: theme,
            height: 400,
          ),
        );
        await tester.pumpWidget(tree(start));
        await tester.pumpWidget(tree(turned, ticks: ticks));
        if (!ticks) await tester.pump(slide);
        await tester.pumpWidget(tree(start, ticks: ticks));
        if (!ticks) await tester.pump(slide);
        final next = 48.0 * (start.contains('a') ? 4 : 1);

        await tester.pumpWidget(tree(start.difference({'b'})));

        for (var i = 0; i < framesPastSlide; i++) {
          await tester.pump(frame);
          final out = easedAt(1 - i * share);
          expect(topOf(tester, 'b'), closeTo(next, 0.01), reason: 'frame $i');
          expect(
            topOf(tester, 'After'),
            closeTo(next + 48 + 48 * 2 * out, 0.01),
            reason: 'frame $i',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('turned back in the middle of its slide as another turns back '
        'at rest, it and a third folder each keep their own slide', (
      tester,
    ) async {
      final nodes = [
        StratumTreeNode(id: 'x', label: 'x', children: leaves('x row ', 1)),
        StratumTreeNode(id: 'y', label: 'y', children: leaves('y row ', 2)),
        StratumTreeNode(id: 'z', label: 'z', children: leaves('z row ', 3)),
        const StratumTreeNode(id: 'after', label: 'After'),
      ];
      Widget tree(Set<String> expandedIds, {bool ticks = true}) => TickerMode(
        enabled: ticks,
        child: _tree(
          nodes: nodes,
          expandedIds: expandedIds,
          theme: theme,
          height: 600,
        ),
      );
      await tester.pumpWidget(tree({'x', 'y', 'z'}));
      await tester.pumpWidget(tree({'x', 'y'}));
      // The first frame starts the slide, so `z` is 4 frames in.
      for (var i = 0; i < 5; i++) {
        await tester.pump(frame);
      }
      await tester.pumpWidget(tree({}, ticks: false));
      await tester.pump(frame);
      await tester.pumpWidget(tree({'x', 'z'}, ticks: false));
      await tester.pump(frame);

      await tester.pumpWidget(tree({'x', 'z'}));

      for (var i = 0; i < framesPastSlide; i++) {
        await tester.pump(frame);
        final z = 48 * 3 + 48 * 2 * easedAt(1 - i * share);
        final after = z + 48 + 48 * 3 * easedAt(1 - (4 - i) * share);
        expect(topOf(tester, 'y'), closeTo(48 * 2, 0.01));
        expect(topOf(tester, 'z'), closeTo(z, 0.01), reason: 'frame $i');
        expect(
          topOf(tester, 'After'),
          closeTo(after, 0.01),
          reason: 'frame $i',
        );
      }
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a scroll measures no row out of view again', (tester) async {
    final tree = [for (var i = 0; i < 100; i++) TreeSliverNode<String>('$i')];
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var lastRowMeasured = 0;
    await tester.pumpWidget(
      themedHost(
        CustomScrollView(
          controller: scroll,
          slivers: [
            TreeRowSlide(
              tree: tree,
              controller: TreeSliverController(),
              animationStyle: AnimationStyle.noAnimation,
              extentOf: (node) {
                if (node == tree.last) lastRowMeasured++;
                return 48;
              },
              rowBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
    expect(lastRowMeasured, 1);

    scroll.jumpTo(100);
    await tester.pump();

    expect(lastRowMeasured, 1);
  });

  testWidgets('a sliding folder of rows with no height draws with no error', (
    tester,
  ) async {
    final controller = TreeSliverController();
    final tree = [
      TreeSliverNode<String>('a', children: [TreeSliverNode<String>('b')]),
    ];
    await tester.pumpWidget(
      themedHost(
        CustomScrollView(
          slivers: [
            TreeRowSlide(
              tree: tree,
              controller: controller,
              animationStyle: const AnimationStyle(
                duration: Duration(milliseconds: 400),
              ),
              extentOf: (_) => 0,
              rowBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );

    controller.toggleNode(tree.first);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
  });

  for (final (look, theme) in [
    ('light', defaultThemeSet.light),
    ('dark', defaultThemeSet.dark!),
  ]) {
    testWidgets('in the $look theme the chevron takes the secondary icon color '
        'and a disabled one the primary, beside an icon and a label in their '
        'primary color', (tester) async {
      const mark = Key('mark');
      const child = [StratumTreeNode(id: 'child', label: 'Child')];
      await tester.pumpWidget(
        _tree(
          nodes: [
            const StratumTreeNode(id: 'shut', label: 'Shut', children: child),
            StratumTreeNode(
              id: 'open',
              label: 'Open',
              icon: const Icon(PhosphorIconsRegular.x, key: mark),
              children: [for (final node in child) node.copyWith(id: 'inner')],
            ),
            const StratumTreeNode(
              id: 'off',
              label: 'Off',
              expandable: true,
              disabled: true,
            ),
          ],
          expandedIds: {'open'},
          selectedId: 'open',
          onExpandChanged: (_, _) {},
          theme: theme,
        ),
      );
      final colors = _tokens(tester, _rows.first).color;
      final secondary = isSameColorAs(colors.icon.defaults.secondary);
      Color caret(String label) => _caretPainter(tester, _rowOf(label)).color;

      expect(caret('Shut'), secondary);
      expect(caret('Open'), secondary, reason: 'open and selected');
      expect(caret('Off'), isSameColorAs(colors.icon.defaults.primary));
      expect(
        IconTheme.of(tester.element(find.byKey(mark))).color,
        colors.icon.defaults.primary,
      );
      expect(
        tester.widget<Text>(find.text('Open')).style!.color,
        colors.text.defaults.primary,
      );

      await hoverOver(tester, _chevronOf('Shut'));
      await tester.pumpAndSettle();
      expect(caret('Shut'), secondary, reason: 'hovered');
      final press = await tester.press(_chevronOf('Shut'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(caret('Shut'), secondary, reason: 'pressed');
      await press.up();
      await tester.pumpAndSettle();
    });
  }

  group('chevron taps', () {
    testWidgets('a chevron tap with no onExpandChanged selects the row', (
      tester,
    ) async {
      final selected = <String>[];
      await tester.pumpWidget(_tree(onSelected: selected.add));

      await tester.tap(find.byType(TreeExpandButton).first);
      await tester.pump();

      expect(selected, ['docs']);
    });
  });

  group('a disabled row', () {
    const nodes = [
      StratumTreeNode(
        id: 'off',
        label: 'Off',
        disabled: true,
        children: [StratumTreeNode(id: 'kid', label: 'Kid')],
      ),
      StratumTreeNode(
        id: 'on',
        label: 'On',
        children: [StratumTreeNode(id: 'kin', label: 'Kin')],
      ),
    ];

    Widget treeOf({
      ValueChanged<String>? onSelected,
      void Function(String id, bool expanded)? onExpandChanged,
    }) => _tree(
      nodes: nodes,
      expandedIds: const {},
      onSelected: onSelected,
      onExpandChanged: onExpandChanged,
    );

    testWidgets('a tap on its label or its chevron selects and opens '
        'nothing, while the enabled row beside it still does', (tester) async {
      final selected = <String>[];
      final changes = <(String, bool)>[];
      await tester.pumpWidget(
        treeOf(
          onSelected: selected.add,
          onExpandChanged: (id, expanded) => changes.add((id, expanded)),
        ),
      );

      final offChevron = find.descendant(
        of: _rowOf('Off'),
        matching: find.byType(TreeExpandButton),
      );
      expect(offChevron.hitTestable(), findsOneWidget);
      await tester.tap(find.text('Off'));
      await tester.tap(offChevron);
      await tester.pump();
      expect(selected, isEmpty);
      expect(changes, isEmpty);

      await tester.tap(find.text('On'));
      await tester.tap(
        find.descendant(
          of: _rowOf('On'),
          matching: find.byType(TreeExpandButton),
        ),
      );
      await tester.pump();
      expect(selected, ['on']);
      expect(changes, [('on', true)]);
    });

    testWidgets('a disabled row draws dim and an enabled row draws at full '
        'opacity', (tester) async {
      await tester.pumpWidget(treeOf(onSelected: (_) {}));

      expect(paintedOpacity(tester, find.text('Off')), 0.4);
      expect(paintedOpacity(tester, find.text('On')), 1);
    });

    testWidgets('screen reader: a disabled row reads as a disabled list item '
        'with no tap action, and an enabled row reads as enabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        treeOf(onSelected: (_) {}, onExpandChanged: (_, _) {}),
      );

      SemanticsData dataOf(String label) =>
          tester.getSemantics(find.text(label)).getSemanticsData();
      final off = dataOf('Off');
      expect(off.flagsCollection.isEnabled, Tristate.isFalse);
      expect(off.role, SemanticsRole.listItem);
      expect(off.hasAction(SemanticsAction.tap), isFalse);
      final on = dataOf('On');
      expect(on.flagsCollection.isEnabled, Tristate.isTrue);
      expect(on.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });
  });

  group('width, scroll, and lazy rows', () {
    List<StratumTreeNode> thousand(Widget Function(int index)? icon) => [
      for (var index = 0; index < 1000; index++)
        StratumTreeNode(
          id: 'n$index',
          label: 'Node $index',
          icon: icon?.call(index),
        ),
    ];

    testWidgets('the tree takes the full width its parent gives', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                  maxHeight: 300,
                ),
                child: const StratumTreeView(
                  nodes: _nodes,
                  expandedIds: {'docs'},
                ),
              ),
            ),
          ),
          theme: fakeTheme,
        ),
      );

      expect(tester.getSize(find.byType(StratumTreeView)).width, 600);
      expect(tester.getSize(_rowOf('Documents')).width, 600);
    });

    testWidgets('the rows pad by the media padding above and below, so the '
        "last row ends clear of a page's floating bottom", (tester) async {
      final nodes = thousand(null).take(40).toList();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.only(top: 10, bottom: 30),
          ),
          child: _tree(nodes: nodes, expandedIds: const {}, height: 320),
        ),
      );
      final box = tester.getRect(find.byType(StratumTreeView));
      expect(tester.getRect(_rowOf('Node 0')).top, box.top + 10);

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getRect(_rowOf('Node 39')).bottom, box.bottom - 30);
    });

    testWidgets('with 1,000 nodes only the rows on screen build', (
      tester,
    ) async {
      var builds = 0;
      await tester.pumpWidget(
        _tree(
          nodes: thousand(
            (_) => Builder(
              builder: (context) {
                builds++;
                return const SizedBox.shrink();
              },
            ),
          ),
          expandedIds: const {},
          height: 320,
        ),
      );

      expect(builds, greaterThan(0));
      expect(builds, lessThan(40));
      expect(_rows.evaluate().length, lessThan(40));
    });

    testWidgets('a long label shows an ellipsis and its semantics label is '
        'whole', (tester) async {
      final handle = tester.ensureSemantics();
      final label = 'A very long folder name ' * 8;
      await tester.pumpWidget(
        _tree(
          nodes: [StratumTreeNode(id: 'long', label: label)],
        ),
      );

      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(tester.widget<Text>(find.text(label)).maxLines, 1);
      expect(
        tester.widget<Text>(find.text(label)).overflow,
        TextOverflow.ellipsis,
      );
      expect(tester.getSemantics(find.text(label)).label, contains(label));
      handle.dispose();
    });

    testWidgets('the tree scrolls inside a bounded parent', (tester) async {
      await tester.pumpWidget(
        _tree(nodes: thousand(null), expandedIds: const {}, height: 320),
      );
      expect(find.text('Node 0'), findsOneWidget);

      await tester.drag(find.byType(StratumTreeView), const Offset(0, -2000));
      await tester.pump();

      expect(find.text('Node 0'), findsNothing);
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        greaterThan(1000),
      );
    });

    testWidgets('under a parent with no height limit a debug build stops and '
        'names the tree', (tester) async {
      final errors = <Object>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      try {
        await tester.pumpWidget(
          themedHost(
            const Directionality(
              textDirection: TextDirection.ltr,
              child: Column(children: [StratumTreeView(nodes: _nodes)]),
            ),
            theme: fakeTheme,
          ),
        );
      } finally {
        FlutterError.onError = previous;
      }

      expect(
        errors.first,
        isA<AssertionError>().having(
          (error) => error.toString(),
          'message',
          contains('StratumTreeView needs a bounded height'),
        ),
      );
    });

    testWidgets('an empty tree under an unbounded parent asserts in debug', (
      tester,
    ) async {
      final errors = <Object>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      try {
        await tester.pumpWidget(
          themedHost(
            const Directionality(
              textDirection: TextDirection.ltr,
              child: Column(children: [StratumTreeView(nodes: [])]),
            ),
            theme: fakeTheme,
          ),
        );
      } finally {
        FlutterError.onError = previous;
      }

      expect(
        errors.first,
        isA<AssertionError>().having(
          (error) => error.toString(),
          'message',
          contains('StratumTreeView needs a bounded height'),
        ),
      );
    });
  });

  group('right-to-left text', () {
    Widget rtlTree({bool showGuideLines = false, Set<String>? expandedIds}) =>
        _tree(
          textDirection: TextDirection.rtl,
          size: WidgetSize.medium,
          showGuideLines: showGuideLines,
          expandedIds: expandedIds ?? const {'docs'},
        );

    testWidgets('a child row text starts left of its parent text', (
      tester,
    ) async {
      await tester.pumpWidget(rtlTree());

      final parent = tester.getTopRight(find.text('Documents')).dx;
      final child = tester.getTopRight(find.text('Invoices')).dx;
      expect(child, lessThan(parent));
      expect(
        parent - child,
        StratumTreeViewMetrics.of(WidgetSize.medium).levelSpaceStep,
        reason: 'the indent grows from the start edge, one step per level',
      );
    });

    testWidgets('the guide line sits on the right of the indent, under the '
        'chevron center of the row above', (tester) async {
      await tester.pumpWidget(rtlTree(showGuideLines: true));

      final row = tester.getRect(_rowOf('Invoices'));
      final space = tester.getRect(
        find.descendant(
          of: _rowOf('Invoices'),
          matching: find.byType(TreeLevelSpace),
        ),
      );
      expect(space.right, row.right);
      final canvas = tester.renderObject(
        find
            .descendant(
              of: find.descendant(
                of: _rowOf('Invoices'),
                matching: find.byType(TreeLevelSpace),
              ),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      final metrics = StratumTreeViewMetrics.of(WidgetSize.medium);
      final base = metrics.levelSpaceBase;
      final guideOffset = metrics.chevronSlotSize.width / 2;
      expect(
        canvas,
        paints..line(
          p1: Offset(space.width - (base + guideOffset), 0),
          p2: Offset(space.width - (base + guideOffset), space.height),
        ),
      );
    });

    testWidgets('a closed row points its chevron left, and an open one '
        'down', (tester) async {
      await tester.pumpWidget(rtlTree(expandedIds: const {}));
      expect(
        _chevronAngle(tester, _rowOf('Documents')),
        closeTo(math.pi / 2, 1e-6),
      );

      await tester.pumpWidget(rtlTree());
      await tester.pumpAndSettle();
      expect(_chevronAngle(tester, _rowOf('Documents')), closeTo(0, 1e-6));
    });
  });

  group('guide lines', () {
    testWidgets('with showGuideLines a guide line paints in each level of a '
        'level space', (tester) async {
      await tester.pumpWidget(_row(step: WidgetSize.large, depth: 3));
      expect(
        tester.renderObject(
          find
              .descendant(
                of: find.byType(TreeLevelSpace),
                matching: find.byType(CustomPaint),
              )
              .first,
        ),
        isNot(paints..line()),
      );

      await tester.pumpWidget(
        _row(step: WidgetSize.large, depth: 3, showGuideLines: true),
      );
      final color = _tokens(tester, _rows).color.border.defaults.normal;
      expect(
        tester.renderObject(
          find
              .descendant(
                of: find.byType(TreeLevelSpace),
                matching: find.byType(CustomPaint),
              )
              .first,
        ),
        paints
          ..line(color: color)
          ..line(color: color)
          ..line(color: color),
      );
    });

    testWidgets('a level space paints each guide line at the middle of its '
        'level, ahead of the chevron slot of the row above', (tester) async {
      await tester.pumpWidget(
        _row(step: WidgetSize.medium, depth: 2, showGuideLines: true),
      );

      final space = tester.getRect(find.byType(TreeLevelSpace));
      final canvas = tester.renderObject(
        find
            .descendant(
              of: find.byType(TreeLevelSpace),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      expect(
        canvas,
        paints
          ..line(p1: const Offset(16, 0), p2: Offset(16, space.height))
          ..line(p1: const Offset(48, 0), p2: Offset(48, space.height)),
      );
    });
  });

  group('custom height', () {
    testWidgets('a custom height between two steps draws every uncaptioned '
        'row at that height and a captioned row at the larger of it and its '
        'content, with the text and level space of the step below', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(customHeight: 44));

      expect(
        _paintedSize(tester, _rowOf('Documents')).height,
        moreOrLessEquals(44),
      );
      expect(
        _paintedSize(tester, _rowOf('Receipts')).height,
        moreOrLessEquals(44),
      );
      expect(
        _paintedSize(tester, _rowOf('Pictures')).height,
        moreOrLessEquals(44),
      );
      expect(
        _paintedSize(tester, _rowOf('Invoices')).height,
        moreOrLessEquals(56),
      );
      expect(
        _fontSize(tester, find.text('Documents')),
        _type(WidgetSize.medium).label
            .build(tester.element(_rows.first))
            .fontSize,
      );
      expect(
        tester
            .getSize(
              find.descendant(
                of: _rowOf('Invoices'),
                matching: find.byType(TreeLevelSpace),
              ),
            )
            .width,
        6 + 32,
      );
    });

    testWidgets('a custom height above the captioned content draws the '
        'captioned row at the custom height', (tester) async {
      await tester.pumpWidget(_tree(customHeight: 70));

      expect(
        _paintedSize(tester, _rowOf('Invoices')).height,
        moreOrLessEquals(70),
      );
      expect(
        _paintedSize(tester, _rowOf('Receipts')).height,
        moreOrLessEquals(70),
      );
    });

    testWidgets('each row starts its own height below the one before it on a '
        'desktop platform', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_tree(customHeight: 44));

      for (var index = 1; index < _rows.evaluate().length; index++) {
        expect(
          tester.getTopLeft(_rows.at(index)).dy -
              tester.getTopLeft(_rows.at(index - 1)).dy,
          moreOrLessEquals(tester.getSize(_rows.at(index - 1)).height),
        );
      }
      expect(_paintedSize(tester, _rows.at(1)).height, moreOrLessEquals(56));
    });

    testWidgets('metrics sit below a custom height', (tester) async {
      await tester.pumpWidget(
        _tree(
          customHeight: 44,
          metrics: StratumTreeViewMetrics.of(WidgetSize.small)
              .copyWith(rowHeight: 60),
        ),
      );

      expect(
        _paintedSize(tester, _rows.first).height,
        moreOrLessEquals(44, epsilon: 0.5),
      );
    });

    testWidgets('metrics replace the row height of the step for this tree', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tree(
          size: WidgetSize.medium,
          metrics: StratumTreeViewMetrics.of(WidgetSize.medium)
              .copyWith(rowHeight: 56),
        ),
      );

      for (var index = 0; index < _rows.evaluate().length; index++) {
        expect(_paintedSize(tester, _rows.at(index)).height, 56);
      }
    });
  });

  group('StratumTreeView accessibility gate', () {
    for (final step in _steps) {
      testWidgets('text scale: at twice the text size the ${step.size.name} '
          'rows grow past their step height, a captioned row grows taller '
          'still, and the icon box and the indent keep their size', (
        tester,
      ) async {
        Widget tree(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _tree(
            size: step.size,
            nodes: const [
              StratumTreeNode(
                id: 'plain',
                label: 'Plain',
                icon: Icon(PhosphorIconsRegular.x, key: Key('icon')),
              ),
              StratumTreeNode(
                id: 'caption',
                label: 'Caption',
                bottomCaption: '2.4 MB',
              ),
            ],
          ),
        );
        double height(String label) => _paintedSize(
          tester,
          find.ancestor(of: find.text(label), matching: _rows).first,
        ).height;

        await tester.pumpWidget(tree(1));
        final plain = height('Plain');
        final captioned = height('Caption');
        final indent = tester.getSize(find.byType(TreeLevelSpace).first).width;
        await tester.pumpWidget(tree(2));

        expect(tester.takeException(), isNull);
        expect(height('Plain'), greaterThan(plain));
        expect(height('Caption'), greaterThan(height('Plain')));
        expect(height('Caption'), greaterThan(captioned));
        expect(
          tester.getSize(find.byKey(const Key('icon'))),
          Size.square(StratumTreeViewMetrics.of(step.size).icon),
        );
        expect(tester.getSize(find.byType(TreeLevelSpace).first).width, indent);
      });
    }

    for (final step in _steps) {
      testWidgets('text scale: at twice the text size a ${step.size.name} row '
          'with a trailing caption keeps the caption inside the row and '
          'the row as tall as without it', (tester) async {
        Widget tree({String? trailing}) => MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _tree(
            size: step.size,
            nodes: [
              StratumTreeNode(
                id: 'a',
                label: 'Name',
                trailingCaption: trailing,
              ),
            ],
          ),
        );

        await tester.pumpWidget(tree());
        final without = _paintedSize(tester, _rows.first).height;
        await tester.pumpWidget(tree(trailing: '12'));

        expect(tester.takeException(), isNull);
        expect(_paintedSize(tester, _rows.first).height, without);
        expect(
          tester.getRect(find.text('12')).bottom,
          lessThanOrEqualTo(tester.getRect(_rows.first).bottom),
        );
      });

      testWidgets('text scale: at twice the text size a custom height taller '
          'than the content holds and one shorter than it grows, at the '
          '${step.size.name} step', (tester) async {
        Widget tree(double customHeight) => MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _tree(
            size: step.size,
            customHeight: customHeight,
            nodes: const [
              StratumTreeNode(id: 'a', label: 'Name'),
              StratumTreeNode(id: 'b', label: 'Name', bottomCaption: '2 MB'),
            ],
          ),
        );
        double height(int index) =>
            _paintedSize(tester, _rows.at(index)).height;

        await tester.pumpWidget(tree(120));
        expect(tester.takeException(), isNull);
        expect(height(0), 120);
        expect(height(1), 120);

        await tester.pumpWidget(tree(step.height));
        expect(tester.takeException(), isNull);
        expect(height(0), greaterThan(step.height));
        expect(height(1), greaterThan(height(0)));
      });
    }

    testWidgets('pointer and drag: a tap on a row selects it and a drag that '
        'ends off the row does not', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(_tree(onSelected: selected.add));

      await tester.tap(find.text('Pictures'));
      await tester.pump();
      expect(selected, ['pics']);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Pictures')),
      );
      await gesture.moveBy(const Offset(0, -300));
      await gesture.up();
      await tester.pump();

      expect(selected, ['pics']);
    });

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tree(
          selectedId: 'pics',
          onSelected: (_) {},
          onExpandChanged: (_, _) {},
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_tree(theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: the chevron stands at least 3 to 1 '
        'on a plain row and on the selected one', (tester) async {
      double contrast(Color ink, Color page) {
        final shown = Color.alphaBlend(ink, page).computeLuminance();
        final back = page.computeLuminance();
        return (math.max(shown, back) + 0.05) / (math.min(shown, back) + 0.05);
      }

      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final (index, theme) in themes.indexed) {
        await tester.pumpWidget(_tree(theme: theme));
        await tester.pumpAndSettle();
        final page = theme.color.background.defaults.normal;
        final selected = Color.alphaBlend(theme.color.state.pressLight, page);
        final caret = _caretPainter(tester, _rowOf('Documents')).color;

        for (final back in [page, selected]) {
          expect(
            contrast(caret, back),
            greaterThanOrEqualTo(3),
            reason: 'theme $index on $back',
          );
        }
      }
    });

    testWidgets('theme look: the label color follows the theme', (
      tester,
    ) async {
      Color labelColor() =>
          tester.widget<Text>(find.text('Documents')).style!.color!;

      await tester.pumpWidget(_tree(theme: defaultThemeSet.light));
      final light = labelColor();
      await tester.pumpWidget(_tree(theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();

      expect(labelColor(), isNot(isSameColorAs(light)));
    });
  });

  group('expandable and loading rows', () {
    const lazy = [
      StratumTreeNode(id: 'lazy', label: 'Lazy', expandable: true),
      StratumTreeNode(id: 'plain', label: 'Plain'),
    ];
    const loadingNode = [
      StratumTreeNode(
        id: 'lazy',
        label: 'Lazy',
        expandable: true,
        loading: true,
        bottomCaption: '2.4 MB',
      ),
    ];

    Finder caretOf(String label) =>
        find.descendant(of: _rowOf(label), matching: find.byType(StratumCaret));

    Finder spinnerOf(String label) => find.descendant(
      of: _rowOf(label),
      matching: find.byType(StratumSpinnerIndeterminate),
    );

    String rowLabel(WidgetTester tester, String label) =>
        tester.getSemantics(find.text(label)).label;

    testWidgets('an expandable node with no children shows its chevron', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(nodes: lazy, expandedIds: const {}));

      expect(caretOf('Lazy'), findsOneWidget);
      expect(caretOf('Plain'), findsNothing);
    });

    testWidgets('an expandable childless row in expandedIds reads open '
        'through the tree and a tap asks to close it', (tester) async {
      final calls = <(String, bool)>[];
      await tester.pumpWidget(
        _tree(
          nodes: lazy,
          expandedIds: const {'lazy'},
          onExpandChanged: (id, expanded) => calls.add((id, expanded)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.widget<StratumCaret>(caretOf('Lazy')).direction,
        StratumCaretDirection.down,
      );
      await tester.tap(find.byType(TreeExpandButton).first);
      expect(calls, [('lazy', false)]);
    });

    testWidgets('a loading row shows a spinner at the row end and a plain '
        'row shows none', (tester) async {
      await tester.pumpWidget(
        _tree(
          nodes: const [
            StratumTreeNode(
              id: 'lazy',
              label: 'Lazy',
              expandable: true,
              loading: true,
              trailingCaption: '12',
            ),
            StratumTreeNode(id: 'plain', label: 'Plain'),
          ],
          expandedIds: const {},
        ),
      );

      expect(spinnerOf('Lazy'), findsOneWidget);
      expect(spinnerOf('Plain'), findsNothing);
      expect(
        tester.getTopLeft(spinnerOf('Lazy')).dx,
        greaterThan(tester.getTopLeft(find.text('12')).dx),
      );
    });

    testWidgets('a loading row keeps its step height at text scale 1', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tree(
          nodes: const [StratumTreeNode(id: 'a', label: 'A', loading: true)],
        ),
      );

      expect(_paintedSize(tester, _rows.first).height, 40);
    });

    for (final (locale, expected) in const [
      (Locale('en'), 'Loading'),
      (Locale('th'), 'กำลังโหลด'),
    ]) {
      testWidgets('a loading row reads the built-in loading label under '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _tree(nodes: loadingNode, expandedIds: const {}, locale: locale),
        );

        final label = rowLabel(tester, 'Lazy');
        expect(label, contains('Lazy'));
        expect(label, contains(expected));
        handle.dispose();
      });

      testWidgets('a loading row reads the set loadingLabel under '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _tree(
            nodes: loadingNode,
            expandedIds: const {},
            locale: locale,
            loadingLabel: 'Fetching',
          ),
        );

        final label = rowLabel(tester, 'Lazy');
        expect(label, contains('Fetching'));
        expect(label, isNot(contains(expected)));
        handle.dispose();
      });
    }

    testWidgets('the spinner adds no semantics node of its own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_tree(nodes: loadingNode, expandedIds: const {}));

      expect(
        find.semantics.byPredicate(
          (node) =>
              node.getSemanticsData().role == SemanticsRole.loadingSpinner,
        ),
        findsNothing,
      );
      handle.dispose();
    });

    test('an empty loadingLabel asserts and names the prop', () {
      expect(
        () => StratumTreeView(nodes: lazy, loadingLabel: ''),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            'StratumTreeView.loadingLabel must not be empty; pass null for '
                'the built-in label.',
          ),
        ),
      );
    });

    testWidgets('the spinner slot top meets the label first line on a loading '
        'row with a bottom caption', (tester) async {
      await tester.pumpWidget(_tree(nodes: loadingNode, expandedIds: const {}));

      final slot = find.ancestor(
        of: spinnerOf('Lazy'),
        matching: find.byType(TreeRowSlot),
      );
      expect(
        tester.getTopLeft(slot.first).dy,
        closeTo(tester.getTopLeft(find.text('Lazy')).dy, 0.5),
      );
    });

    testWidgets('swapping in children with loading off removes the spinner', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(nodes: loadingNode, expandedIds: const {}));
      expect(spinnerOf('Lazy'), findsOneWidget);

      await tester.pumpWidget(
        _tree(
          nodes: const [
            StratumTreeNode(
              id: 'lazy',
              label: 'Lazy',
              expandable: true,
              children: [StratumTreeNode(id: 'kid', label: 'Kid')],
            ),
          ],
          expandedIds: const {'lazy'},
        ),
      );
      await tester.pumpAndSettle();

      expect(spinnerOf('Lazy'), findsNothing);
      expect(find.text('Kid'), findsOneWidget);
    });
  });

  group('keyboard', () {
    const nodes = [
      StratumTreeNode(
        id: 'docs',
        label: 'Documents',
        children: [
          StratumTreeNode(id: 'invoices', label: 'Invoices'),
          StratumTreeNode(id: 'locked', label: 'Locked', disabled: true),
          StratumTreeNode(id: 'receipts', label: 'Receipts'),
        ],
      ),
      StratumTreeNode(id: 'pics', label: 'Pictures'),
    ];

    late FocusNode after;
    setUp(() => after = FocusNode(debugLabel: 'after the tree'));
    tearDown(() => after.dispose());

    Widget keyed({
      List<StratumTreeNode> nodeList = nodes,
      Set<String> expandedIds = const {'docs'},
      String? selectedId,
      ValueChanged<String>? onSelected,
      void Function(String id, bool expanded)? onExpandChanged,
      TextDirection textDirection = TextDirection.ltr,
      StratumTreeRowTapAction rowTapAction = StratumTreeRowTapAction.select,
    }) => Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: Stack(
            alignment: Alignment.topLeft,
            children: [
              _tree(
                nodes: nodeList,
                expandedIds: expandedIds,
                selectedId: selectedId,
                onSelected: onSelected,
                onExpandChanged: onExpandChanged,
                textDirection: textDirection,
                rowTapAction: rowTapAction,
              ),
              Positioned(
                left: 0,
                top: 700,
                width: 10,
                height: 10,
                child: Focus(focusNode: after, child: const SizedBox.shrink()),
              ),
            ],
          ),
        ),
      ),
    );

    FullWidgetState ringOf(WidgetTester tester, String label) {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(TreeViewRow),
      );
      return tester
          .widget<StratumFocusBorder>(
            find
                .ancestor(
                  of: _faceOf(row),
                  matching: find.byType(StratumFocusBorder),
                )
                .first,
          )
          .state;
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }

    testWidgets('screen reader: the tracked row reads focused and no other '
        'row does', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(keyed(selectedId: 'receipts'));
      bool focused(String label) =>
          tester
              .getSemantics(find.text(label))
              .getSemanticsData()
              .flagsCollection
              .isFocused ==
          Tristate.isTrue;
      expect(focused('Receipts'), isFalse);

      await press(tester, LogicalKeyboardKey.tab);
      expect(focused('Receipts'), isTrue);
      expect(focused('Documents'), isFalse);

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(focused('Invoices'), isTrue);
      expect(focused('Receipts'), isFalse);
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab enters at the selected row and its '
        'focus look changes from idle', (tester) async {
      await tester.pumpWidget(keyed(selectedId: 'receipts'));
      expect(ringOf(tester, 'Receipts'), isNot(FullWidgetState.focused));

      await press(tester, LogicalKeyboardKey.tab);

      expect(ringOf(tester, 'Receipts'), FullWidgetState.focused);
      expect(ringOf(tester, 'Documents'), isNot(FullWidgetState.focused));
    });

    testWidgets('keyboard and focus: Tab enters on the first enabled row '
        'when the selection names no visible row', (tester) async {
      for (final selectedId in <String?>['invoices', 'missing', null]) {
        await tester.pumpWidget(
          keyed(expandedIds: const {}, selectedId: selectedId),
        );

        await press(tester, LogicalKeyboardKey.tab);

        expect(ringOf(tester, 'Documents'), FullWidgetState.focused);
        await press(tester, LogicalKeyboardKey.tab);
      }
    });

    group('after a row opens on the web', () {
      // The web engine re-inserts the focused row's element on expand and the
      // browser blurs it; a test cannot run a browser, so it drops the tree's
      // focus the way that blur does: in a microtask after a frame's post-frame
      // callbacks, parking focus on the scope around the tree.
      setUp(() => debugTreeViewRefocusOverride = true);
      tearDown(() => debugTreeViewRefocusOverride = null);

      String? focusedLabel() => FocusManager.instance.primaryFocus?.debugLabel;

      Future<void> openDocs(
        WidgetTester tester, {
        required bool focusFirst,
      }) async {
        await tester.pumpWidget(keyed(expandedIds: const {}));
        if (focusFirst) await press(tester, LogicalKeyboardKey.tab);
        await tester.pumpWidget(keyed());
      }

      Future<void> blurAfterNextFrame(WidgetTester tester) async {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          scheduleMicrotask(
            () => FocusManager.instance.rootScope.requestScopeFocus(),
          );
        });
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
      }

      testWidgets('keyboard and focus: focus parked on the scope by a blur '
          'after the frame comes back, and the next arrow reaches the row '
          'below', (tester) async {
        await openDocs(tester, focusFirst: true);
        await blurAfterNextFrame(tester);

        expect(focusedLabel(), 'StratumTreeView');
        await tester.pumpAndSettle();
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(ringOf(tester, 'Invoices'), FullWidgetState.focused);
      });

      testWidgets('keyboard and focus: focus parked on the scope by a blur '
          'after a tap on the row body that opened it comes back', (
        tester,
      ) async {
        var open = <String>{};
        late StateSetter rebuild;
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return keyed(
                rowTapAction: StratumTreeRowTapAction.toggle,
                expandedIds: open,
                onSelected: (_) {},
                onExpandChanged: (id, expanded) => rebuild(
                  () => open = expanded
                      ? {...open, id}
                      : (open.toSet()..remove(id)),
                ),
              );
            },
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);

        await tester.tap(find.text('Documents'));
        await tester.pump();
        await blurAfterNextFrame(tester);

        expect(open, {'docs'});
        expect(focusedLabel(), 'StratumTreeView');
      });

      testWidgets('keyboard and focus: focus another widget took is not '
          'taken back', (tester) async {
        await openDocs(tester, focusFirst: true);
        after.requestFocus();
        await tester.pump();
        await tester.pump();

        expect(after.hasFocus, isTrue);
      });

      testWidgets('keyboard and focus: a loss after the toggle window closes '
          'is not recovered', (tester) async {
        await openDocs(tester, focusFirst: true);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 50));
        FocusManager.instance.rootScope.requestScopeFocus();
        await tester.pump();
        await tester.pump();

        expect(focusedLabel(), isNot('StratumTreeView'));
      });

      testWidgets('keyboard and focus: a scope that takes focus, such as a '
          'pushed route, is not taken back', (tester) async {
        final modal = FocusScopeNode(debugLabel: 'a pushed route');
        addTearDown(modal.dispose);
        await tester.pumpWidget(
          Stack(
            textDirection: TextDirection.ltr,
            children: [
              keyed(expandedIds: const {}),
              FocusScope(node: modal, child: const SizedBox.shrink()),
            ],
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        await tester.pumpWidget(
          Stack(
            textDirection: TextDirection.ltr,
            children: [
              keyed(),
              FocusScope(node: modal, child: const SizedBox.shrink()),
            ],
          ),
        );
        modal.requestFocus();
        await tester.pump();
        await tester.pump();

        expect(modal.hasPrimaryFocus, isTrue);
      });

      testWidgets('keyboard and focus: a second toggle in the frame that '
          'closes the first window keeps its own window open', (tester) async {
        final ids = ValueNotifier<Set<String>>(const {});
        addTearDown(ids.dispose);
        await tester.pumpWidget(
          ValueListenableBuilder<Set<String>>(
            valueListenable: ids,
            builder: (context, value, child) => keyed(expandedIds: value),
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        ids.value = const {'docs'};
        await tester.pump();
        ids.value = const {};
        await tester.pump(const Duration(milliseconds: 500));
        await blurAfterNextFrame(tester);

        expect(focusedLabel(), 'StratumTreeView');
      });

      testWidgets('keyboard and focus: a tree that never held focus does not '
          'take it', (tester) async {
        await openDocs(tester, focusFirst: false);
        await blurAfterNextFrame(tester);

        expect(focusedLabel(), isNot('StratumTreeView'));
      });

      testWidgets('keyboard and focus: off the web the tree leaves the '
          'blur alone', (tester) async {
        debugTreeViewRefocusOverride = false;
        await openDocs(tester, focusFirst: true);
        await blurAfterNextFrame(tester);

        expect(focusedLabel(), isNot('StratumTreeView'));
      });
    });

    testWidgets('keyboard and focus: Tab enters past a disabled first row', (
      tester,
    ) async {
      await tester.pumpWidget(
        keyed(
          nodeList: const [
            StratumTreeNode(id: 'off', label: 'Off', disabled: true),
            StratumTreeNode(id: 'on', label: 'On'),
          ],
        ),
      );

      await press(tester, LogicalKeyboardKey.tab);

      expect(ringOf(tester, 'On'), FullWidgetState.focused);
      expect(ringOf(tester, 'Off'), isNot(FullWidgetState.focused));
    });

    testWidgets(
      'keyboard and focus: a second Tab leaves the tree on every platform',
      (tester) async {
        await tester.pumpWidget(keyed());

        await press(tester, LogicalKeyboardKey.tab);
        expect(ringOf(tester, 'Documents'), FullWidgetState.focused);
        await press(tester, LogicalKeyboardKey.tab);

        expect(after.hasFocus, isTrue);
        for (final label in ['Documents', 'Invoices', 'Receipts', 'Pictures']) {
          expect(ringOf(tester, label), isNot(FullWidgetState.focused));
        }
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('keyboard and focus: arrow down and up move the ring past a '
        'disabled row', (tester) async {
      await tester.pumpWidget(keyed());
      await press(tester, LogicalKeyboardKey.tab);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(ringOf(tester, 'Invoices'), FullWidgetState.focused);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(ringOf(tester, 'Receipts'), FullWidgetState.focused);
      expect(ringOf(tester, 'Invoices'), isNot(FullWidgetState.focused));
      await press(tester, LogicalKeyboardKey.arrowUp);

      expect(ringOf(tester, 'Invoices'), FullWidgetState.focused);
    });

    testWidgets('keyboard and focus: the right arrow on a closed row asks it '
        'to open and the left arrow on an open row to close', (tester) async {
      final calls = <(String, bool)>[];
      await tester.pumpWidget(
        keyed(
          expandedIds: const {},
          onExpandChanged: (id, expanded) => calls.add((id, expanded)),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(calls, [('docs', true)]);

      await tester.pumpWidget(
        keyed(onExpandChanged: (id, expanded) => calls.add((id, expanded))),
      );
      await press(tester, LogicalKeyboardKey.arrowLeft);

      expect(calls, [('docs', true), ('docs', false)]);
    });

    testWidgets('keyboard and focus: the right arrow on an open row moves to '
        'its first child and the left arrow back to the parent', (
      tester,
    ) async {
      await tester.pumpWidget(keyed());
      await press(tester, LogicalKeyboardKey.tab);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(ringOf(tester, 'Invoices'), FullWidgetState.focused);
      await press(tester, LogicalKeyboardKey.arrowLeft);

      expect(ringOf(tester, 'Documents'), FullWidgetState.focused);
    });

    testWidgets('keyboard and focus: under right-to-left the left arrow opens '
        'a closed row', (tester) async {
      final calls = <(String, bool)>[];
      await tester.pumpWidget(
        keyed(
          expandedIds: const {},
          textDirection: TextDirection.rtl,
          onExpandChanged: (id, expanded) => calls.add((id, expanded)),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(calls, isEmpty);
      await press(tester, LogicalKeyboardKey.arrowLeft);

      expect(calls, [('docs', true)]);
    });

    testWidgets('keyboard and focus: Enter selects the tracked row and a '
        'disabled row is never reached', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(keyed(onSelected: selected.add));
      await press(tester, LogicalKeyboardKey.tab);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);

      expect(selected, ['receipts']);
    });

    for (final action in StratumTreeRowTapAction.values) {
      testWidgets('keyboard and focus: under a ${action.name} row tap, Enter '
          'on an expandable row does what a tap does, and on a leaf row '
          'selects', (tester) async {
        final selected = <String>[];
        final calls = <(String, bool)>[];
        await tester.pumpWidget(
          keyed(
            rowTapAction: action,
            onSelected: selected.add,
            onExpandChanged: (id, expanded) => calls.add((id, expanded)),
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        final selects = action == StratumTreeRowTapAction.select;
        final onDocs = [if (selects) 'docs'];
        final asked = [if (!selects) ('docs', false)];

        await press(tester, LogicalKeyboardKey.enter);
        expect(selected, onDocs);
        expect(calls, asked);

        await press(tester, LogicalKeyboardKey.arrowDown);
        await press(tester, LogicalKeyboardKey.enter);
        expect(selected, [...onDocs, 'invoices']);
        expect(calls, asked);
      });
    }

    testWidgets('keyboard and focus: Tab enters on a selected row far below '
        'the viewport and scrolls it into view', (tester) async {
      final many = [
        for (var i = 0; i < 40; i++)
          StratumTreeNode(id: 'n$i', label: 'Row $i'),
      ];
      await tester.pumpWidget(
        keyed(nodeList: many, expandedIds: const {}, selectedId: 'n39'),
      );

      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(find.text('Row 39'), findsOneWidget);
      expect(ringOf(tester, 'Row 39'), FullWidgetState.focused);
    });

    testWidgets(
      'keyboard and focus: an arrow with no move keeps focus on the tracked '
      'row',
      (tester) async {
        await tester.pumpWidget(keyed(selectedId: 'pics'));
        await press(tester, LogicalKeyboardKey.tab);

        for (final key in [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.arrowRight,
        ]) {
          await press(tester, key);

          expect(after.hasFocus, isFalse);
          expect(ringOf(tester, 'Pictures'), FullWidgetState.focused);
        }
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('keyboard and focus: a tree of disabled rows is no Tab stop', (
      tester,
    ) async {
      await tester.pumpWidget(
        keyed(
          nodeList: const [
            StratumTreeNode(id: 'off', label: 'Off', disabled: true),
          ],
        ),
      );

      await press(tester, LogicalKeyboardKey.tab);

      expect(ringOf(tester, 'Off'), isNot(FullWidgetState.focused));
      expect(after.hasFocus, isTrue);
    });

    testWidgets('keyboard and focus: the tracked row scrolls into view when '
        'it leaves the viewport', (tester) async {
      final many = [
        for (var i = 0; i < 40; i++)
          StratumTreeNode(id: 'n$i', label: 'Row $i'),
      ];
      await tester.pumpWidget(keyed(nodeList: many, expandedIds: const {}));
      await press(tester, LogicalKeyboardKey.tab);

      for (var i = 0; i < 39; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();

      expect(find.text('Row 39'), findsOneWidget);
      expect(ringOf(tester, 'Row 39'), FullWidgetState.focused);
    });

    testWidgets('keyboard and focus: under a top and a bottom inset each '
        'arrow down keeps the tracked row whole between the insets', (
      tester,
    ) async {
      final many = [
        for (var i = 0; i < 40; i++)
          StratumTreeNode(id: 'n$i', label: 'Row $i'),
      ];
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.only(top: 47, bottom: 34),
          ),
          child: keyed(nodeList: many, expandedIds: const {}),
        ),
      );
      final tree = tester.getRect(find.byType(StratumTreeView));
      await press(tester, LogicalKeyboardKey.tab);

      for (var i = 1; i < 40; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        final row = tester.getRect(_rowOf('Row $i'));
        expect(row.top, greaterThanOrEqualTo(tree.top + 47), reason: 'Row $i');
        expect(
          row.bottom,
          lessThanOrEqualTo(tree.bottom - 34),
          reason: 'Row $i',
        );
      }
    });

    testWidgets('keyboard and focus: a key held with Alt, Ctrl, or Meta is '
        'left to the app', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(keyed(onSelected: selected.add));
      await press(tester, LogicalKeyboardKey.tab);

      for (final modifier in [
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.metaLeft,
      ]) {
        await tester.sendKeyDownEvent(modifier);
        await press(tester, LogicalKeyboardKey.arrowDown);
        await press(tester, LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(modifier);
      }

      expect(ringOf(tester, 'Documents'), FullWidgetState.focused);
      expect(selected, isEmpty);
    });

    testWidgets('keyboard and focus: a held down arrow keeps moving while '
        'Enter and the right arrow act once per press', (tester) async {
      final selected = <String>[];
      final calls = <(String, bool)>[];
      await tester.pumpWidget(
        keyed(
          expandedIds: const {},
          onSelected: selected.add,
          onExpandChanged: (id, expanded) => calls.add((id, expanded)),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

      // One ask from the arrow and one select from Enter, however long each
      // is held.
      expect(calls, [('docs', true)]);
      expect(selected, ['docs']);

      await tester.pumpWidget(keyed());
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(ringOf(tester, 'Receipts'), FullWidgetState.focused);
    });

    group('a tracked row that stops being usable', () {
      const first = StratumTreeNode(id: 'first', label: 'First');
      const nested = [
        first,
        StratumTreeNode(
          id: 'docs',
          label: 'Documents',
          children: [
            StratumTreeNode(id: 'invoices', label: 'Invoices'),
            StratumTreeNode(id: 'receipts', label: 'Receipts'),
          ],
        ),
      ];

      Future<void> trackInvoices(WidgetTester tester) async {
        await tester.pumpWidget(
          keyed(nodeList: nested, selectedId: 'invoices'),
        );
        await press(tester, LogicalKeyboardKey.tab);
        expect(ringOf(tester, 'Invoices'), FullWidgetState.focused);
      }

      testWidgets('keyboard and focus: a row hidden by its parent closing '
          'hands the ring to that parent', (tester) async {
        await trackInvoices(tester);

        await tester.pumpWidget(keyed(nodeList: nested, expandedIds: const {}));
        await tester.pumpAndSettle();

        expect(ringOf(tester, 'Documents'), FullWidgetState.focused);
        expect(ringOf(tester, 'First'), isNot(FullWidgetState.focused));
      });

      testWidgets('keyboard and focus: a removed row hands the ring to its '
          'nearest ancestor that is still there', (tester) async {
        await trackInvoices(tester);

        await tester.pumpWidget(
          keyed(
            nodeList: const [
              first,
              StratumTreeNode(
                id: 'docs',
                label: 'Documents',
                children: [StratumTreeNode(id: 'receipts', label: 'Receipts')],
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(ringOf(tester, 'Documents'), FullWidgetState.focused);
        expect(ringOf(tester, 'First'), isNot(FullWidgetState.focused));
      });

      testWidgets('keyboard and focus: a disabled ancestor is skipped for the '
          'next one up', (tester) async {
        const open = {'top', 'mid'};
        await tester.pumpWidget(
          keyed(
            nodeList: const [
              first,
              StratumTreeNode(
                id: 'top',
                label: 'Top',
                children: [
                  StratumTreeNode(
                    id: 'mid',
                    label: 'Middle',
                    disabled: true,
                    children: [StratumTreeNode(id: 'leaf', label: 'Leaf')],
                  ),
                ],
              ),
            ],
            expandedIds: open,
            selectedId: 'leaf',
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        expect(ringOf(tester, 'Leaf'), FullWidgetState.focused);

        await tester.pumpWidget(
          keyed(
            nodeList: const [
              first,
              StratumTreeNode(
                id: 'top',
                label: 'Top',
                children: [
                  StratumTreeNode(
                    id: 'mid',
                    label: 'Middle',
                    disabled: true,
                    children: [StratumTreeNode(id: 'leaf', label: 'Leaf')],
                  ),
                ],
              ),
            ],
            expandedIds: const {'top'},
          ),
        );
        await tester.pumpAndSettle();

        expect(ringOf(tester, 'Top'), FullWidgetState.focused);
      });

      testWidgets('keyboard and focus: a removed top-level row hands the ring '
          'to where focus enters', (tester) async {
        await tester.pumpWidget(
          keyed(
            nodeList: const [
              first,
              StratumTreeNode(id: 'second', label: 'Second'),
            ],
            selectedId: 'second',
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        expect(ringOf(tester, 'Second'), FullWidgetState.focused);

        await tester.pumpWidget(keyed(nodeList: const [first]));
        await tester.pumpAndSettle();

        expect(ringOf(tester, 'First'), FullWidgetState.focused);
      });

      testWidgets('keyboard and focus: the ring scrolls into view when its '
          'row falls back to a parent far above', (tester) async {
        final tall = [
          StratumTreeNode(
            id: 'parent',
            label: 'Parent',
            children: [
              for (var i = 0; i < 40; i++)
                StratumTreeNode(id: 'c$i', label: 'Child $i'),
            ],
          ),
          for (var i = 0; i < 40; i++)
            StratumTreeNode(id: 's$i', label: 'Sibling $i'),
        ];
        await tester.pumpWidget(
          keyed(
            nodeList: tall,
            expandedIds: const {'parent'},
            selectedId: 'c39',
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(find.text('Parent'), findsNothing);

        await tester.pumpWidget(keyed(nodeList: tall, expandedIds: const {}));
        await tester.pumpAndSettle();

        expect(find.text('Parent'), findsOneWidget);
        expect(ringOf(tester, 'Parent'), FullWidgetState.focused);
      });
    });

    testWidgets('keyboard and focus: a tapped row becomes the tracked row', (
      tester,
    ) async {
      await tester.pumpWidget(keyed(onSelected: (_) {}));
      await press(tester, LogicalKeyboardKey.tab);

      await tester.tap(find.text('Receipts'));
      await tester.pump();
      await press(tester, LogicalKeyboardKey.arrowUp);

      expect(ringOf(tester, 'Invoices'), FullWidgetState.focused);
    });

    testWidgets('keyboard and focus: Tab enters on the row the user tapped '
        'before the tree had focus', (tester) async {
      await tester.pumpWidget(keyed(onSelected: (_) {}));

      await tester.tap(find.text('Receipts'));
      await tester.pump();
      await press(tester, LogicalKeyboardKey.tab);

      expect(ringOf(tester, 'Receipts'), FullWidgetState.focused);
    });

    testWidgets('keyboard and focus: scrolling up keeps a row that moved above '
        'the viewport in view', (tester) async {
      final many = [
        for (var i = 0; i < 40; i++)
          StratumTreeNode(id: 'n$i', label: 'Row $i'),
      ];
      await tester.pumpWidget(keyed(nodeList: many, expandedIds: const {}));
      await press(tester, LogicalKeyboardKey.tab);
      for (var i = 0; i < 39; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();
      expect(find.text('Row 0'), findsNothing);

      for (var i = 0; i < 39; i++) {
        await press(tester, LogicalKeyboardKey.arrowUp);
      }
      await tester.pumpAndSettle();

      expect(find.text('Row 0'), findsOneWidget);
      expect(ringOf(tester, 'Row 0'), FullWidgetState.focused);
    });

    testWidgets('keyboard and focus: rows with a bottom caption scroll the '
        'tracked row fully into view', (tester) async {
      final many = [
        for (var i = 0; i < 40; i++)
          StratumTreeNode(id: 'n$i', label: 'Row $i', bottomCaption: 'Note $i'),
      ];
      await tester.pumpWidget(keyed(nodeList: many, expandedIds: const {}));
      await press(tester, LogicalKeyboardKey.tab);

      for (var i = 0; i < 39; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      await tester.pumpAndSettle();

      expect(ringOf(tester, 'Row 39'), FullWidgetState.focused);
      final tree = tester.getRect(find.byType(StratumTreeView));
      expect(
        tester.getRect(find.text('Note 39')).bottom,
        lessThanOrEqualTo(tree.bottom),
      );
    });
  });

  group('a tree taller than the page around it', _pageReveal);

  group('a tree that scrolls itself inside a page', _slideReveal);

  group('row announcements', () {
    SemanticsNode nodeOf(WidgetTester tester, String label) =>
        tester.getSemantics(find.text(label));

    String labelOf(WidgetTester tester, String label) =>
        nodeOf(tester, label).label;

    for (final (locale, level, position, open, closed) in const [
      (Locale('en'), 'level 2', '1 of 2', 'Expanded', 'Collapsed'),
      (Locale('th'), 'ระดับ 2', '1 จาก 2', 'ขยายแล้ว', 'ยุบแล้ว'),
    ]) {
      final firstOfTwo = position;
      final secondOfTwo = position.replaceFirst('1', '2');
      testWidgets('screen reader: a nested row reads its text, captions, '
          'level, and position in that order under ${locale.languageCode}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_tree(locale: locale, selectedId: 'pics'));

        final label = labelOf(tester, 'Invoices');
        final order = [
          'Invoices',
          '12',
          '2.4 MB',
          level,
          position,
        ].map(label.indexOf).toList();
        expect(order, everyElement(isNonNegative));
        expect(order, orderedEquals([...order]..sort()));
        expect(label, isNot(contains(open)));
        expect(label, isNot(contains(closed)));
        handle.dispose();
      });

      testWidgets('screen reader: an expandable row reads its open state '
          'after its position under ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _tree(
            locale: locale,
            nodes: const [
              StratumTreeNode(id: 'a', label: 'A', expandable: true),
              StratumTreeNode(id: 'b', label: 'B', expandable: true),
            ],
            expandedIds: const {'a'},
          ),
        );

        final opened = labelOf(tester, 'A');
        final closedRow = labelOf(tester, 'B');
        expect(opened, contains(firstOfTwo));
        expect(opened.indexOf(open), greaterThan(opened.indexOf(firstOfTwo)));
        expect(opened, isNot(contains(closed)));
        expect(closedRow, contains(secondOfTwo));
        expect(
          closedRow.indexOf(closed),
          greaterThan(closedRow.indexOf(secondOfTwo)),
        );
        expect(closedRow, isNot(contains(open)));
        handle.dispose();
      });
    }

    testWidgets('screen reader: a loading, expandable row reads its loading '
        'label after its collapsed label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tree(
          nodes: const [
            StratumTreeNode(
              id: 'a',
              label: 'A',
              expandable: true,
              loading: true,
            ),
          ],
          expandedIds: const {},
        ),
      );

      final label = labelOf(tester, 'A');
      expect(label.indexOf('Loading'), greaterThan(label.indexOf('Collapsed')));
      expect(label.indexOf('Collapsed'), isNonNegative);
      handle.dispose();
    });

    testWidgets('screen reader: the selected row reads selected, the others '
        'do not, and the rows are list items inside a list', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_tree(selectedId: 'receipts'));

      Tristate selected(String label) =>
          nodeOf(tester, label).getSemanticsData().flagsCollection.isSelected;
      expect(selected('Receipts'), Tristate.isTrue);
      expect(selected('Invoices'), isNot(Tristate.isTrue));
      expect(selected('Pictures'), isNot(Tristate.isTrue));
      expect(
        selected('Invoices'),
        Tristate.none,
        reason: 'an unselected row sets no selected flag at all',
      );
      for (final label in ['Documents', 'Invoices', 'Pictures']) {
        expect(
          nodeOf(tester, label).getSemanticsData().role,
          SemanticsRole.listItem,
        );
      }
      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().role == SemanticsRole.list,
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast the selected row '
        'differs by fill and announced state, and an open row by caret '
        'direction and announced state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tree(
          theme: defaultThemeSet.highContrastLight,
          selectedId: 'pics',
          nodes: const [
            StratumTreeNode(id: 'open', label: 'Open', expandable: true),
            StratumTreeNode(id: 'shut', label: 'Shut', expandable: true),
            StratumTreeNode(id: 'pics', label: 'Pictures'),
          ],
          expandedIds: const {'open'},
        ),
      );

      Color? fill(String label) =>
          _rowStyle(tester, _rowOf(label)).backgroundColor;
      expect(fill('Pictures'), isNotNull);
      expect(fill('Shut'), isNull);
      expect(
        nodeOf(
          tester,
          'Pictures',
        ).getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        nodeOf(tester, 'Shut').getSemanticsData().flagsCollection.isSelected,
        isNot(Tristate.isTrue),
      );
      expect(
        _chevronAngle(tester, _rowOf('Open')),
        isNot(_chevronAngle(tester, _rowOf('Shut'))),
      );
      expect(labelOf(tester, 'Open'), contains('Expanded'));
      expect(labelOf(tester, 'Shut'), contains('Collapsed'));
      handle.dispose();
    });

    for (final locale in const [Locale('en'), Locale('th')]) {
      testWidgets('screen reader: the four overrides replace the built-in '
          'texts under ${locale.languageCode}, and the builders receive the '
          'row level, position, and sibling count', (tester) async {
        final handle = tester.ensureSemantics();
        final levels = <int>[];
        final places = <(int, int)>[];
        await tester.pumpWidget(
          _tree(
            locale: locale,
            levelLabel: (level) {
              levels.add(level);
              return 'depth $level';
            },
            positionLabel: (position, count) {
              places.add((position, count));
              return 'item $position/$count';
            },
            expandedLabel: 'Open now',
            collapsedLabel: 'Shut now',
            nodes: const [
              StratumTreeNode(
                id: 'docs',
                label: 'Documents',
                children: [
                  StratumTreeNode(id: 'a', label: 'Alpha'),
                  StratumTreeNode(id: 'b', label: 'Beta', expandable: true),
                ],
              ),
            ],
          ),
        );

        expect(
          labelOf(tester, 'Documents'),
          allOf(
            contains('depth 1'),
            contains('item 1/1'),
            contains('Open now'),
          ),
        );
        expect(
          labelOf(tester, 'Beta'),
          allOf(
            contains('depth 2'),
            contains('item 2/2'),
            contains('Shut now'),
          ),
        );
        expect(levels, containsAll([1, 2]));
        expect(places, containsAll([(1, 1), (1, 2), (2, 2)]));
        handle.dispose();
      });
    }

    test('an empty expandedLabel or collapsedLabel asserts and names the '
        'prop', () {
      for (final prop in ['expandedLabel', 'collapsedLabel']) {
        expect(
          () => StratumTreeView(
            nodes: _nodes,
            expandedLabel: prop == 'expandedLabel' ? '' : null,
            collapsedLabel: prop == 'collapsedLabel' ? '' : null,
          ),
          throwsA(
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              contains('StratumTreeView.$prop'),
            ),
          ),
        );
      }
    });

    testWidgets('a levelLabel that returns empty text asserts and names the '
        'prop', (tester) async {
      await tester.pumpWidget(
        _tree(
          nodes: const [StratumTreeNode(id: 'a', label: 'A')],
          levelLabel: (_) => '',
        ),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          'StratumTreeView.levelLabel must not return an empty text.',
        ),
      );
    });

    testWidgets('a positionLabel that returns empty text asserts and names '
        'the prop', (tester) async {
      await tester.pumpWidget(
        _tree(
          nodes: const [StratumTreeNode(id: 'a', label: 'A')],
          positionLabel: (_, _) => '',
        ),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          'StratumTreeView.positionLabel must not return an empty text.',
        ),
      );
    });

    group('open and close by screen reader', () {
      const nodes = [
        StratumTreeNode(
          id: 'docs',
          label: 'Documents',
          children: [StratumTreeNode(id: 'a', label: 'Alpha')],
        ),
        StratumTreeNode(id: 'shut', label: 'Shut', expandable: true),
        StratumTreeNode(id: 'leaf', label: 'Leaf'),
        StratumTreeNode(
          id: 'locked',
          label: 'Locked',
          expandable: true,
          disabled: true,
        ),
      ];

      testWidgets('an open row offers collapse and a closed one offers '
          'expand, and each action asks onExpandChanged for the opposite '
          'state', (tester) async {
        final handle = tester.ensureSemantics();
        final calls = <(String, bool)>[];
        await tester.pumpWidget(
          _tree(
            nodes: nodes,
            expandedIds: const {'docs'},
            onExpandChanged: (id, expanded) => calls.add((id, expanded)),
          ),
        );

        final open = nodeOf(tester, 'Documents').getSemanticsData();
        final shut = nodeOf(tester, 'Shut').getSemanticsData();
        expect(open.hasAction(SemanticsAction.collapse), isTrue);
        expect(shut.hasAction(SemanticsAction.expand), isTrue);

        tester.semantics.performAction(
          find.semantics.byLabel(RegExp('^Documents')),
          SemanticsAction.collapse,
        );
        tester.semantics.performAction(
          find.semantics.byLabel(RegExp('^Shut')),
          SemanticsAction.expand,
        );

        expect(calls, [('docs', false), ('shut', true)]);
        handle.dispose();
      });

      testWidgets('a leaf, a disabled row, and a tree with no '
          'onExpandChanged offer no expand or collapse action', (tester) async {
        final handle = tester.ensureSemantics();
        bool offers(String label) {
          final data = nodeOf(tester, label).getSemanticsData();
          return data.hasAction(SemanticsAction.expand) ||
              data.hasAction(SemanticsAction.collapse);
        }

        await tester.pumpWidget(
          _tree(
            nodes: nodes,
            expandedIds: const {'docs'},
            onExpandChanged: (_, _) {},
          ),
        );
        expect(offers('Leaf'), isFalse);
        expect(offers('Locked'), isFalse);
        expect(offers('Documents'), isTrue);

        await tester.pumpWidget(_tree(nodes: nodes));
        expect(offers('Documents'), isFalse);
        expect(offers('Shut'), isFalse);
        handle.dispose();
      });
    });
  });

  group('item icons and the disabled flag', () {
    const icon = Icon(PhosphorIconsRegular.x, key: Key('icon'));
    final iconFinder = find.byKey(const Key('icon'));

    Widget treeOf(List<StratumTreeNode> nodes, {WidgetSize? size}) =>
        _tree(nodes: nodes, expandedIds: const {}, size: size);

    for (final entry in _steps) {
      testWidgets('a node icon draws at the ${entry.size.name} box', (
        tester,
      ) async {
        await tester.pumpWidget(
          treeOf(const [
            StratumTreeNode(id: 'a', label: 'A', icon: icon),
          ], size: entry.size),
        );

        expect(
          tester.getSize(iconFinder),
          Size.square(StratumTreeViewMetrics.of(entry.size).icon),
        );
      });
    }

    testWidgets('an enabled node icon takes the idle icon color at full '
        'opacity', (tester) async {
      await tester.pumpWidget(
        treeOf(const [StratumTreeNode(id: 'a', label: 'A', icon: icon)]),
      );

      expect(
        glyphColor(tester, iconFinder),
        _tokens(tester, iconFinder).color.icon.defaults.primary,
      );
      expect(paintedOpacity(tester, iconFinder), 1);
    });

    testWidgets('a disabled node icon keeps the idle icon color '
        'at the dimmed opacity', (tester) async {
      await tester.pumpWidget(
        treeOf(const [
          StratumTreeNode(id: 'a', label: 'A', icon: icon, disabled: true),
        ]),
      );

      expect(
        glyphColor(tester, iconFinder),
        _tokens(tester, iconFinder).color.icon.defaults.primary,
      );
      expect(paintedOpacity(tester, iconFinder), 0.4);
    });
  });
  testWidgets('a custom width sets the width of the tree', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const SizedBox(
          width: 600,
          height: 300,
          child: Align(child: StratumTreeView(nodes: _nodes, customWidth: 200)),
        ),
      ),
    );

    expect(tester.getSize(find.byType(StratumTreeView)).width, 200);
  });

  group('StratumTreeView tap target', () {
    Widget tree({
      WidgetSize size = WidgetSize.small,
      ValueChanged<String>? onSelected,
      void Function(String id, bool expanded)? onExpandChanged,
      bool showGuideLines = false,
      List<StratumTreeNode> nodes = _nodes,
      double height = 640,
      StratumTreeRowTapAction rowTapAction = StratumTreeRowTapAction.select,
    }) => _tree(
      rowTapAction: rowTapAction,
      size: size,
      nodes: nodes,
      onSelected: onSelected ?? (_) {},
      onExpandChanged: onExpandChanged ?? (_, _) {},
      showGuideLines: showGuideLines,
      height: height,
    );

    testWidgets('target size: every row meets the platform tap sizes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(tree());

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

    testWidgets(
      'target size: a row and its chevron take the tap size of the platform '
      'and paint at their own size',
      (tester) async {
        final handle = tester.ensureSemantics();
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        for (final entry in _steps) {
          await tester.pumpWidget(tree(size: entry.size));
          await tester.pumpAndSettle();

          await expectLater(
            tester,
            meetsGuideline(MinimumTapTargetGuideline(size: minimum, link: '')),
          );
          for (var index = 0; index < 4; index++) {
            final row = _rows.at(index);
            // The second row holds a caption, which takes a taller step.
            final painted = index == 1 ? entry.captionedHeight : entry.height;
            final node = tester.getSemantics(row).rect.size;
            expect(node.height, greaterThanOrEqualTo(minimum.height));
            expect(
              tester.getSize(row).height,
              math.max(painted, minimum.height),
            );
            expect(_paintedSize(tester, row).height, painted);
            expect(tester.getCenter(_faceOf(row)).dy, tester.getCenter(row).dy);
          }
          expect(
            tester.getSize(_buttonBoxOf(_rows.first)),
            const Size.square(24),
          );
          final target = tester.renderObject<RenderCloseTarget>(
            find.descendant(
              of: _rows.first,
              matching: find.byType(CloseTargetBox),
            ),
          );
          expect(target.hitRect.width, greaterThanOrEqualTo(minimum.width));
          expect(target.hitRect.height, greaterThanOrEqualTo(minimum.height));
        }
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets(
      'a tap in the hit area of a chevron, outside its glyph, opens the row '
      'and does not select it',
      (tester) async {
        final selected = <String>[];
        final toggled = <String>[];
        await tester.pumpWidget(
          tree(
            onSelected: selected.add,
            onExpandChanged: (id, expanded) => toggled.add('$id $expanded'),
          ),
        );
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        final glyph = tester.getRect(find.byType(TreeExpandButton).first);

        await tester.tapAt(glyph.center + Offset(0, minimum.height / 2 - 2));

        expect(toggled, ['docs false']);
        expect(selected, isEmpty);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('a tap beside the hit area of a chevron selects the row and '
        'does not open or close it', (tester) async {
      final selected = <String>[];
      final toggled = <String>[];
      await tester.pumpWidget(
        tree(
          onSelected: selected.add,
          onExpandChanged: (id, expanded) => toggled.add(id),
        ),
      );
      final minimum = TapTargetSize.currentMinimum;
      final glyph = tester.getRect(find.byType(TreeExpandButton).first);

      await tester.tapAt(glyph.center + Offset(minimum.width / 2 + 6, 0));

      expect(selected, ['docs']);
      expect(toggled, isEmpty);
    });

    testWidgets('a tap in the padding of a row, away from the chevron, '
        'selects the row', (tester) async {
      final selected = <String>[];
      await tester.pumpWidget(tree(onSelected: selected.add));
      final row = tester.getRect(_rows.at(3));
      final face = tester.getRect(_faceOf(_rows.at(3)));
      expect(row.top, lessThan(face.top));

      await tester.tapAt(Offset(row.center.dx, row.top + 1));

      expect(selected, ['pics']);
    });

    testWidgets('the hit area of a top-aligned chevron stays inside its row, '
        'so a tap in its whole height reaches the chevron', (tester) async {
      final selected = <String>[];
      final toggled = <String>[];
      await tester.pumpWidget(
        tree(
          nodes: const [
            StratumTreeNode(id: 'a', label: 'A'),
            StratumTreeNode(
              id: 'b',
              label: 'B',
              bottomCaption: '2 MB',
              children: [StratumTreeNode(id: 'c', label: 'C')],
            ),
          ],
          onSelected: selected.add,
          onExpandChanged: (id, expanded) => toggled.add(id),
        ),
      );
      final row = tester.getRect(_rowOf('B'));
      final glyph = tester.getRect(find.byType(TreeExpandButton).first);
      final reach = TapTargetSize.currentMinimum.height;

      await tester.tapAt(Offset(glyph.center.dx, row.top + reach - 1));

      expect(toggled, ['b']);
      expect(selected, isEmpty);
    });

    testWidgets('the guide lines of two consecutive rows join', (tester) async {
      await tester.pumpWidget(tree(showGuideLines: true));

      final spaces = find.byType(TreeLevelSpace);
      for (final index in [1, 2]) {
        expect(
          tester.getSize(spaces.at(index)).height,
          tester.getSize(_rows.at(index)).height,
        );
      }
      expect(
        tester.getRect(spaces.at(1)).bottom,
        tester.getRect(spaces.at(2)).top,
      );
    });

    testWidgets('the lazy row extent matches the padded row, so a long tree '
        'scrolls exactly to its last row', (tester) async {
      final nodes = [
        for (var i = 0; i < 12; i++) StratumTreeNode(id: 'n$i', label: 'N$i'),
      ];
      await tester.pumpWidget(tree(nodes: nodes, height: 200));
      final minimum = TapTargetSize.currentMinimum;
      final pitch = math.max(
        StratumTreeViewMetrics.of(WidgetSize.small).rowHeight,
        minimum.height,
      );

      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position
            .maxScrollExtent,
        12 * pitch - 200,
      );
      expect(tester.getSize(_rows.first).height, pitch);
    });
  });
  group('a tree that changes under it', () {
    Widget host({
      List<StratumTreeNode> nodes = _nodes,
      Set<String> expandedIds = const {},
      double? customWidth,
      StratumThemeData? theme,
    }) => themedHost(
      SizedBox(
        width: 300,
        height: 640,
        child: Align(
          alignment: Alignment.topLeft,
          child: StratumTreeView(
            nodes: nodes,
            expandedIds: expandedIds,
            customWidth: customWidth,
          ),
        ),
      ),
      theme: theme,
    );

    testWidgets('rows still open and close after customWidth is set and '
        'cleared', (tester) async {
      await tester.pumpWidget(host());
      await tester.pumpWidget(host(customWidth: 200));
      await tester.pumpWidget(host());
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(host(expandedIds: const {'docs'}));
      await tester.pumpAndSettle();
      expect(find.text('Invoices'), findsOneWidget);

      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      expect(find.text('Invoices'), findsNothing);
    });

    group('with a focused tree that empties and refills', () {
      Widget focusHost(List<StratumTreeNode> nodes) => Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(autofocus: true, child: host(nodes: nodes)),
        ),
      );

      bool anyRing(WidgetTester tester) => tester
          .widgetList<StratumFocusBorder>(find.byType(StratumFocusBorder))
          .any((border) => border.state == FullWidgetState.focused);

      testWidgets('the ring does not come back with the rows', (tester) async {
        await tester.pumpWidget(focusHost(_nodes));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(anyRing(tester), isTrue);

        await tester.pumpWidget(focusHost(const []));
        await tester.pumpWidget(focusHost(_nodes));

        expect(anyRing(tester), isFalse);
      });
    });

    testWidgets('a shape change in the middle of a slide lays the rows out '
        'as a fresh tree does', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 400));
      final grown = [
        ..._nodes,
        const StratumTreeNode(id: 'extra', label: 'Extra'),
      ];
      await tester.pumpWidget(
        host(nodes: _nodes, expandedIds: const {}, theme: theme),
      );
      await tester.pumpWidget(
        host(nodes: _nodes, expandedIds: const {'docs'}, theme: theme),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(
        host(nodes: grown, expandedIds: const {'docs'}, theme: theme),
      );
      await tester.pump();
      final tops = {
        for (final label in ['Documents', 'Invoices', 'Pictures', 'Extra'])
          label: tester.getTopLeft(find.text(label)).dy,
      };

      await tester.pumpWidget(Container());
      await tester.pumpWidget(
        host(nodes: grown, expandedIds: const {'docs'}, theme: theme),
      );
      await tester.pumpAndSettle();
      for (final entry in tops.entries) {
        expect(
          tester.getTopLeft(find.text(entry.key)).dy,
          entry.value,
          reason: '${entry.key} sits where a fresh tree puts it',
        );
      }
    });

    testWidgets('a loading row scrolled out and back announces nothing '
        'new', (tester) async {
      final announced = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            final map = message! as Map;
            if (map['type'] == 'announce') {
              announced.add((map['data'] as Map)['message'] as String);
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
      final nodes = [
        const StratumTreeNode(id: 'busy', label: 'Busy', loading: true),
        for (var i = 0; i < 30; i++) StratumTreeNode(id: 'n$i', label: 'N$i'),
      ];
      await tester.pumpWidget(host(nodes: nodes));
      await tester.pump();
      announced.clear();

      // The spinner loops, so the test never waits for a settle.
      final scrollable = find.byType(Scrollable);
      await tester.drag(scrollable, const Offset(0, -2000));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Busy'), findsNothing);
      await tester.drag(scrollable, const Offset(0, 2000));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Busy'), findsOneWidget);

      expect(announced, isEmpty);
    });
  });

  group('a cut row label', () {
    final long = 'A very long folder name ' * 5;
    final longCaption = 'A very long caption ' * 5;

    Finder bubbleOf(String text) => find.descendant(
      of: find.byType(StratumSimpleTooltip),
      matching: find.text(text),
    );

    Future<TestGesture> rest(WidgetTester tester, Finder at) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(at));
      await tester.pump(tooltipHoverDelay);
      return mouse;
    }

    Future<void> pumpTree(
      WidgetTester tester,
      List<StratumTreeNode> nodes, {
      ValueChanged<String>? onSelected,
    }) async {
      await tester.pumpWidget(
        _tree(nodes: nodes, expandedIds: const {}, onSelected: onSelected),
      );
      await tester.pump();
    }

    testWidgets('a cut row label shows its full text after a pointer rest', (
      tester,
    ) async {
      await pumpTree(tester, [StratumTreeNode(id: 'a', label: long)]);
      expect(find.byType(StratumSimpleTooltip), findsNothing);

      await rest(tester, find.text(long));

      expect(bubbleOf(long), findsOneWidget);
    });

    testWidgets('a cut bottom caption shows its full text', (tester) async {
      await pumpTree(tester, [
        StratumTreeNode(id: 'a', label: 'Short', bottomCaption: longCaption),
      ]);

      await rest(tester, find.text(longCaption));

      expect(bubbleOf(longCaption), findsOneWidget);
    });

    testWidgets('a cut right caption opens nothing', (tester) async {
      await pumpTree(tester, [
        StratumTreeNode(id: 'a', label: 'Short', trailingCaption: longCaption),
      ]);

      await rest(tester, find.text(longCaption));
      await tester.longPress(find.text(longCaption));
      await tester.pump(tooltipHoverDelay);

      expect(find.byType(StratumSimpleTooltip), findsNothing);
    });

    testWidgets('keyboard and focus: arrowing onto a row with a cut label '
        'opens its tooltip at once', (tester) async {
      await tester.pumpWidget(
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: _tree(
                nodes: [
                  const StratumTreeNode(id: 'a', label: 'Short'),
                  StratumTreeNode(id: 'b', label: long),
                ],
                expandedIds: const {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byType(StratumSimpleTooltip), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.pump();

      expect(bubbleOf(long), findsOneWidget);
    });

    Widget keyedTree(List<StratumTreeNode> nodes, {double width = 300}) =>
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: _tree(nodes: nodes, expandedIds: const {}, width: width),
            ),
          ),
        );

    /// Tabs onto the tree and arrows onto its second row.
    Future<void> focusSecondRow(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }

    testWidgets('keyboard and focus: a row whose label fits opens its cut '
        'bottom caption', (tester) async {
      await tester.pumpWidget(
        keyedTree([
          const StratumTreeNode(id: 'a', label: 'Short'),
          StratumTreeNode(id: 'b', label: 'Fits', bottomCaption: longCaption),
        ]),
      );
      await tester.pump();

      await focusSecondRow(tester);

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(bubbleOf(longCaption), findsOneWidget);
    });

    testWidgets('keyboard and focus: a width change that lets the label fit '
        'moves the open tooltip to the cut bottom caption', (tester) async {
      const label = 'Quarterly budget folder';
      final nodes = [
        const StratumTreeNode(id: 'a', label: 'Short'),
        StratumTreeNode(id: 'b', label: label, bottomCaption: longCaption),
      ];
      await tester.pumpWidget(keyedTree(nodes, width: 200));
      await tester.pump();
      await focusSecondRow(tester);
      expect(bubbleOf(label), findsOneWidget);

      await tester.pumpWidget(keyedTree(nodes, width: 800));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(bubbleOf(longCaption), findsOneWidget);
    });

    testWidgets('keyboard and focus: a width change that cuts the label moves '
        'the open tooltip from the bottom caption to the label', (
      tester,
    ) async {
      const label = 'Quarterly budget folder';
      final nodes = [
        const StratumTreeNode(id: 'a', label: 'Short'),
        StratumTreeNode(id: 'b', label: label, bottomCaption: longCaption),
      ];
      await tester.pumpWidget(keyedTree(nodes, width: 800));
      await tester.pump();
      await focusSecondRow(tester);
      expect(bubbleOf(longCaption), findsOneWidget);

      await tester.pumpWidget(keyedTree(nodes, width: 200));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(bubbleOf(label), findsOneWidget);
    });

    testWidgets('keyboard and focus: a row with a cut label and a cut bottom '
        'caption opens only the label tooltip', (tester) async {
      await tester.pumpWidget(
        keyedTree([
          const StratumTreeNode(id: 'a', label: 'Short'),
          StratumTreeNode(id: 'b', label: long, bottomCaption: longCaption),
        ]),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(bubbleOf(long), findsOneWidget);
      expect(bubbleOf(longCaption), findsNothing);
    });

    testWidgets('a cut bottom caption beside a cut label still opens on a '
        'pointer rest', (tester) async {
      await pumpTree(tester, [
        StratumTreeNode(id: 'a', label: long, bottomCaption: longCaption),
      ]);

      await rest(tester, find.text(longCaption));
      await tester.pumpAndSettle();

      expect(bubbleOf(longCaption), findsOneWidget);
    });

    testWidgets('keyboard and focus: a pointer press on a row with a cut '
        'label opens no tooltip', (tester) async {
      await tester.pumpWidget(
        keyedTree([StratumTreeNode(id: 'a', label: long)]),
      );
      await tester.pump();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final at = tester.getCenter(find.text(long));
      await mouse.moveTo(at);
      await tester.pump();

      await mouse.down(at);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumSimpleTooltip), findsNothing);

      await mouse.up();
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumSimpleTooltip), findsNothing);
    });

    testWidgets('a tap on a cut label still selects the row', (tester) async {
      final selected = <String>[];
      await pumpTree(tester, [
        StratumTreeNode(id: 'a', label: long),
      ], onSelected: selected.add);

      await tester.tap(find.text(long));
      await tester.pump(tooltipHoverDelay);

      expect(selected, ['a']);
    });

    testWidgets('pointer and drag: a long press on a cut label opens its '
        'tooltip and never selects the row', (tester) async {
      final selected = <String>[];
      await pumpTree(tester, [
        StratumTreeNode(id: 'a', label: long),
      ], onSelected: selected.add);

      await tester.longPress(find.text(long));
      await tester.pump();

      expect(bubbleOf(long), findsOneWidget);
      expect(selected, isEmpty);
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();
    });

    testWidgets('screen reader: a row with a cut label reads as before', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tree(
          nodes: [
            StratumTreeNode(
              id: 'a',
              label: long,
              trailingCaption: '12',
              bottomCaption: 'Note',
            ),
          ],
          expandedIds: const {},
          levelLabel: (level) => 'Level $level',
          positionLabel: (position, count) => '$position of $count',
        ),
      );
      await tester.pump();

      expect(
        tester.getSemantics(find.text(long)).label,
        '$long, 12, Note, Level 1, 1 of 1',
      );
      handle.dispose();
    });

    for (final (name, node) in [
      ('a disabled', StratumTreeNode(id: 'a', label: long, disabled: true)),
      ('a loading', StratumTreeNode(id: 'a', label: long, loading: true)),
    ]) {
      testWidgets(
        "$name row's cut label follows the trigger's ${name.split(' ').last} "
        'rule',
        (tester) async {
          await pumpTree(tester, [node]);

          final mouse = await rest(tester, find.text(long));
          expect(bubbleOf(long), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
          await mouse.moveTo(Offset.zero);
          await pumpTree(tester, [node]);
          expect(find.byType(StratumSimpleTooltip), findsNothing);

          await tester.longPress(find.text(long));
          await tester.pump(const Duration(seconds: 1));

          expect(bubbleOf(long), findsOneWidget);
        },
      );
    }
  });
}

const _pageRows = 24;

/// A tree that shows all its rows in its own view, inside a shorter page that
/// scrolls, with a control far below the tree.
Widget _pagedTree({
  required ScrollController page,
  FocusNode? panel,
  String? selectedId,
  Set<String> expandedIds = const {},
  ValueChanged<String>? onSelected,
}) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: SizedBox(
          width: 300,
          height: 300,
          child: SingleChildScrollView(
            controller: page,
            child: Column(
              children: [
                SizedBox(
                  height: 1200,
                  child: StratumTreeView(
                    nodes: [
                      for (var i = 0; i < _pageRows; i++)
                        StratumTreeNode(
                          id: 'n$i',
                          label: 'Row $i',
                          children: [
                            if (i == 0)
                              const StratumTreeNode(
                                id: 'child',
                                label: 'Child',
                              ),
                          ],
                        ),
                    ],
                    selectedId: selectedId,
                    expandedIds: expandedIds,
                    onSelected: onSelected,
                  ),
                ),
                if (panel != null) ...[
                  const SizedBox(height: 2000),
                  Focus(
                    focusNode: panel,
                    child: const SizedBox.square(dimension: 8),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

void _pageReveal() {
  late ScrollController page;
  setUp(() => page = ScrollController());
  tearDown(() => page.dispose());

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  void expectShownInPage(WidgetTester tester, String label) {
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    final row = tester.getRect(_rowOf(label));
    expect(viewport.expandToInclude(row), viewport, reason: label);
  }

  testWidgets('keyboard and focus: each arrow shows the whole focused row in '
      'the page, and so does a key that moves nothing', (tester) async {
    await tester.pumpWidget(_pagedTree(page: page));
    await press(tester, LogicalKeyboardKey.tab);

    for (var i = 1; i <= 11; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
      expectShownInPage(tester, 'Row $i');
    }

    page.jumpTo(0);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expectShownInPage(tester, 'Row 11');

    for (var i = 10; i >= 0; i--) {
      await press(tester, LogicalKeyboardKey.arrowUp);
      expectShownInPage(tester, 'Row $i');
    }
  });

  testWidgets('keyboard and focus: Tab into a tree shows a selected row that '
      'lies under the page viewport', (tester) async {
    await tester.pumpWidget(_pagedTree(page: page, selectedId: 'n12'));

    await press(tester, LogicalKeyboardKey.tab);

    expectShownInPage(tester, 'Row 12');
  });

  testWidgets('a pointer tap on a row cut off by the page leaves the page '
      'where it was', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(_pagedTree(page: page, onSelected: (_) {}));
    await press(tester, LogicalKeyboardKey.tab);
    page.jumpTo(150);
    await tester.pump();
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    final cut = tester.getRect(_rowOf('Row 3'));
    expect(cut.top, lessThan(viewport.top));
    expect(cut.bottom, greaterThan(viewport.top));

    await tester.tapAt(Offset(cut.center.dx, (viewport.top + cut.bottom) / 2));
    await tester.pumpAndSettle();

    expect(page.offset, 150);
  });

  testWidgets('keyboard and focus: with no ring an arrow leaves the page '
      'where it was', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(_pagedTree(page: page));
    await press(tester, LogicalKeyboardKey.tab);
    final offset = page.offset;

    for (var i = 0; i < 11; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }

    expect(page.offset, offset);
  });

  testWidgets('keyboard and focus: a selection that focuses a control far '
      'below leaves the page at that control', (tester) async {
    final panel = FocusNode();
    addTearDown(panel.dispose);
    await tester.pumpWidget(
      _pagedTree(
        page: page,
        panel: panel,
        onSelected: (_) {
          panel.requestFocus();
          Scrollable.ensureVisible(panel.context!);
        },
      ),
    );
    await press(tester, LogicalKeyboardKey.tab);

    await press(tester, LogicalKeyboardKey.enter);

    expect(panel.hasFocus, isTrue);
    expect(page.offset, greaterThan(1200));
  });

  testWidgets('keyboard and focus: focus taken back after a row opens by '
      'pointer on the web leaves the page where it was', (tester) async {
    debugTreeViewRefocusOverride = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      debugTreeViewRefocusOverride = null;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
    });
    await tester.pumpWidget(_pagedTree(page: page));
    await press(tester, LogicalKeyboardKey.tab);
    page.jumpTo(600);
    await tester.pump();

    await tester.pumpWidget(_pagedTree(page: page, expandedIds: {'n0'}));
    SchedulerBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(
        () => FocusManager.instance.rootScope.requestScopeFocus(),
      );
    });
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(FocusManager.instance.primaryFocus?.debugLabel, 'StratumTreeView');
    expect(page.offset, 600);
  });
}

/// When a [_FolderTree] does what the tree asks.
enum _Answer { atOnce, aFrameLater, never }

/// A tree of [leaves] rows and then a folder of [children] rows, which opens
/// and closes as the tree asks, in a view of its own taller than the page.
class _FolderTree extends StatefulWidget {
  const new({
    required this.page,
    required this.leaves,
    required this.children,
    required this.open,
    this.panel,
    this.selectedId,
    this.answer = _Answer.atOnce,
  });

  final ScrollController page;
  final String? selectedId;
  final _Answer answer;
  final int leaves;
  final int children;
  final bool open;

  /// The focus node of a control far below the tree.
  final FocusNode? panel;

  @override
  State<_FolderTree> createState() => _FolderTreeState();
}

class _FolderTreeState extends State<_FolderTree> {
  late Set<String> expandedIds = {if (widget.open) 'folder'};

  void setOpen({required bool open}) =>
      setState(() => expandedIds = {if (open) 'folder'});

  void _onExpandChanged(String id, bool expanded) {
    switch (widget.answer) {
      case _Answer.atOnce:
        setOpen(open: expanded);
      case _Answer.aFrameLater:
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => setOpen(open: expanded),
        );
      case _Answer.never:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: SizedBox(
          width: 300,
          height: 300,
          child: SingleChildScrollView(
            controller: widget.page,
            child: Column(
              children: [
                SizedBox(
                  height: 600,
                  child: StratumTreeView(
                    nodes: [
                      for (var i = 0; i < widget.leaves; i++)
                        StratumTreeNode(id: 'n$i', label: 'Row $i'),
                      StratumTreeNode(
                        id: 'folder',
                        label: 'Folder',
                        children: [
                          for (var i = 0; i < widget.children; i++)
                            StratumTreeNode(id: 'c$i', label: 'Child $i'),
                        ],
                      ),
                    ],
                    expandedIds: expandedIds,
                    selectedId: widget.selectedId,
                    onExpandChanged: _onExpandChanged,
                  ),
                ),
                if (widget.panel case final panel?) ...[
                  const SizedBox(height: 2000),
                  Focus(
                    focusNode: panel,
                    child: const SizedBox.square(dimension: 8),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void _slideReveal() {
  late ScrollController page;
  setUp(() => page = ScrollController());
  tearDown(() => page.dispose());

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// Sends [key] and stops early in the slide it starts.
  Future<void> pressMidSlide(
    WidgetTester tester,
    LogicalKeyboardKey key,
  ) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
  }

  void expectShown(WidgetTester tester, String label) {
    final row = tester.getRect(_rowOf(label));
    for (final view in [SingleChildScrollView, StratumTreeView]) {
      final box = tester.getRect(find.byType(view));
      expect(box.expandToInclude(row), box, reason: '$label in $view');
    }
  }

  /// Tabs into the tree and presses arrow down [times].
  Future<void> moveDown(WidgetTester tester, int times) async {
    await press(tester, LogicalKeyboardKey.tab);
    for (var i = 0; i < times; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
  }

  for (final (name, reducesMotion) in const [
    ('with a slide', false),
    ('under reduced motion', true),
  ]) {
    testWidgets('keyboard and focus: closing a long folder by key $name keeps '
        'its row in the page', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reducesMotion),
          child: themedHost(
            _FolderTree(page: page, leaves: 10, children: 12, open: true),
          ),
        ),
      );
      await moveDown(tester, 22);

      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.arrowLeft);

      expectShown(tester, 'Folder');
    });
  }

  testWidgets('keyboard and focus: a folder the app closes a frame after the '
      'key keeps its row in the page', (tester) async {
    await tester.pumpWidget(
      themedHost(
        _FolderTree(
          page: page,
          leaves: 10,
          children: 12,
          open: true,
          answer: _Answer.aFrameLater,
        ),
      ),
    );
    await moveDown(tester, 22);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);

    expectShown(tester, 'Folder');
  });

  testWidgets('keyboard and focus: a folder the app closes by itself after it '
      'ignored the key leaves the page where it was', (tester) async {
    await tester.pumpWidget(
      themedHost(
        _FolderTree(
          page: page,
          leaves: 10,
          children: 12,
          open: true,
          answer: _Answer.never,
        ),
      ),
    );
    await moveDown(tester, 10);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowUp);
    page.jumpTo(0);
    await tester.pump();

    tester
        .state<_FolderTreeState>(find.byType(_FolderTree))
        .setOpen(open: false);
    await tester.pumpAndSettle();

    expect(page.offset, 0);
  });

  testWidgets('keyboard and focus: closing a long folder by key with a theme '
      'that names no slide duration keeps its row in the page', (tester) async {
    await tester.pumpWidget(
      themedHost(
        _FolderTree(page: page, leaves: 10, children: 12, open: true),
        theme: fakeTheme.copyWith(
          animation: fakeTheme.animation.copyWith(
            fast: const AnimationStyle(curve: Curves.easeInOutSine),
          ),
        ),
      ),
    );
    await moveDown(tester, 22);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);

    expectShown(tester, 'Folder');
  });

  testWidgets('keyboard and focus: an arrow down while a folder opens by key '
      'shows the next row whole', (tester) async {
    await tester.pumpWidget(
      themedHost(_FolderTree(page: page, leaves: 20, children: 5, open: false)),
    );
    await moveDown(tester, 20);

    await pressMidSlide(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowDown);

    expectShown(tester, 'Child 0');
  });

  testWidgets('a slide replaced by new nodes leaves the page where it was', (
    tester,
  ) async {
    Widget host(int children) => themedHost(
      _FolderTree(page: page, leaves: 10, children: children, open: true),
    );
    await tester.pumpWidget(host(12));
    await moveDown(tester, 10);

    await pressMidSlide(tester, LogicalKeyboardKey.arrowLeft);
    await tester.pumpWidget(host(11));
    page.jumpTo(0);
    await tester.pumpAndSettle();

    expect(page.offset, 0);
  });

  testWidgets('a folder closed by pointer leaves the page where it was', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(
      themedHost(_FolderTree(page: page, leaves: 10, children: 12, open: true)),
    );
    await moveDown(tester, 10);
    final offset = page.offset;
    page.jumpTo(offset - 20);
    await tester.pump();

    await tester.tap(_chevronOf('Folder'));
    await tester.pumpAndSettle();

    expect(page.offset, offset - 20);
  });

  testWidgets('keyboard and focus: Tab back into a tree while a row opens on '
      'the web shows the focused row', (tester) async {
    debugTreeViewRefocusOverride = true;
    addTearDown(() => debugTreeViewRefocusOverride = null);
    final panel = FocusNode();
    addTearDown(panel.dispose);
    await tester.pumpWidget(
      themedHost(
        _FolderTree(
          page: page,
          leaves: 10,
          children: 3,
          open: false,
          panel: panel,
          selectedId: 'folder',
        ),
      ),
    );
    await moveDown(tester, 0);

    await pressMidSlide(tester, LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(panel.hasFocus, isTrue);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expectShown(tester, 'Folder');
  });
}
