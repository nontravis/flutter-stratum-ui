import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_level_space.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

const _desktop = TargetPlatformVariant(<TargetPlatform>{TargetPlatform.macOS});

const ValueKey<String> _docsIcon = ValueKey('docs icon');
const ValueKey<String> _picsIcon = ValueKey('pics icon');
const ValueKey<String> _noteIcon = ValueKey('note icon');

const _labels = ['Docs', 'Note', 'Bare', 'Plain'];

List<StratumTreeNode> _nodes({
  bool docsDisabled = false,
  bool bareDisabled = false,
  bool docsLoading = false,
}) => [
  StratumTreeNode(
    id: 'docs',
    label: 'Docs',
    icon: const SizedBox.expand(key: _docsIcon),
    disabled: docsDisabled,
    loading: docsLoading,
    children: const [StratumTreeNode(id: 'readme', label: 'Readme')],
  ),
  const StratumTreeNode(
    id: 'pics',
    label: 'Pics',
    icon: SizedBox.expand(key: _picsIcon),
    children: [StratumTreeNode(id: 'photo', label: 'Photo')],
  ),
  const StratumTreeNode(
    id: 'note',
    label: 'Note',
    icon: SizedBox.expand(key: _noteIcon),
  ),
  StratumTreeNode(
    id: 'bare',
    label: 'Bare',
    disabled: bareDisabled,
    children: const [StratumTreeNode(id: 'inside', label: 'Inside')],
  ),
  const StratumTreeNode(id: 'plain', label: 'Plain'),
];

Widget _tree({
  List<StratumTreeNode>? nodes,
  StratumTreeExpandButtonMode showExpandButton =
      StratumTreeExpandButtonMode.onHover,
  String? selectedId,
  Set<String> expandedIds = const {'pics'},
  WidgetSize? size,
  StratumTreeViewMetrics? metrics,
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  ValueChanged<String>? onSelected,
  void Function(String id, bool expanded)? onExpandChanged,
}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    Localizations(
      locale: const Locale('en'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: textDirection,
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: ColoredBox(
                color: data.color.background.defaults.normal,
                child: SizedBox(
                  width: 300,
                  height: 500,
                  child: StratumTreeView(
                    nodes: nodes ?? _nodes(),
                    expandedIds: expandedIds,
                    selectedId: selectedId,
                    showExpandButton: showExpandButton,
                    size: size,
                    metrics: metrics,
                    onSelected: onSelected ?? (_) {},
                    onExpandChanged: onExpandChanged ?? (_, _) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    theme: data,
  );
}

Finder _rowOf(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TreeViewRow));

Finder _buttonOf(String label) =>
    find.descendant(of: _rowOf(label), matching: find.byType(TreeExpandButton));

Finder _slotOf(String label) => find
    .descendant(of: _rowOf(label), matching: find.byType(TreeRowSlot))
    .first;

/// The fades between the row's slot and its button, which only the trade with
/// an icon adds.
Finder _fadesOf(String label) => find.ancestor(
  of: _buttonOf(label),
  matching: find.descendant(
    of: _slotOf(label),
    matching: find.byType(AnimatedOpacity),
  ),
);

double _shown(WidgetTester tester, Finder part) => tester
    .widget<FadeTransition>(
      find.ancestor(of: part, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

void _expectIconShows(WidgetTester tester, String label, Key icon) {
  expect(_shown(tester, find.byKey(icon)), 1, reason: '$label icon');
  expect(_shown(tester, _buttonOf(label)), 0, reason: '$label button');
}

void _expectButtonShows(WidgetTester tester, String label, Key icon) {
  expect(_shown(tester, _buttonOf(label)), 1, reason: '$label button');
  expect(_shown(tester, find.byKey(icon)), 0, reason: '$label icon');
}

/// The box the expand button of the row paints.
WidgetStyle _boxOf(WidgetTester tester, String label) => tester
    .widget<ContainerLayout>(
      find
          .descendant(
            of: _buttonOf(label),
            matching: find.byType(ContainerLayout),
          )
          .at(1),
    )
    .style!;

Future<TestGesture> _mouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  return gesture;
}

/// Expects the button beside the icon, with no fade of its own on either.
void _expectSideBySide(WidgetTester tester) {
  int fadesOver(Finder part) => find
      .ancestor(of: part, matching: find.byType(AnimatedOpacity))
      .evaluate()
      .length;

  expect(fadesOver(find.byKey(_docsIcon)), fadesOver(find.text('Docs')));
  expect(_fadesOf('Docs'), findsNothing);
  expect(
    tester.getRect(find.byKey(_docsIcon)).left,
    greaterThanOrEqualTo(tester.getRect(_slotOf('Docs')).right),
  );
  expect(_buttonOf('Docs'), findsOneWidget);
}

void _expectGuideThroughIcon(WidgetTester tester, String reason) {
  final space = find.descendant(
    of: _rowOf('Photo'),
    matching: find.byType(TreeLevelSpace),
  );
  final level = tester.widget<TreeLevelSpace>(space);
  expect(
    tester.getRect(space).left + level.base + level.guideOffset,
    moreOrLessEquals(tester.getCenter(find.byKey(_picsIcon)).dx, epsilon: 0.01),
    reason: reason,
  );
}

/// An icon that keeps a state of its own, as an animated one does.
class _StatefulIcon extends StatefulWidget {
  const new();

  @override
  State<_StatefulIcon> createState() => _StatefulIconState();
}

class _StatefulIconState extends State<_StatefulIcon> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  testWidgets('at rest a folder shows its icon, open, closed, or selected', (
    tester,
  ) async {
    await tester.pumpWidget(_tree());

    _expectIconShows(tester, 'Docs', _docsIcon);
    _expectIconShows(tester, 'Pics', _picsIcon);

    await tester.pumpWidget(_tree(selectedId: 'docs'));
    await tester.pumpAndSettle();

    _expectIconShows(tester, 'Docs', _docsIcon);
  }, variant: _desktop);

  testWidgets('a hovered folder shows its button in the place of its icon', (
    tester,
  ) async {
    await tester.pumpWidget(_tree());
    final mouse = await _mouse(tester);

    for (final target in [find.text('Docs'), _buttonOf('Docs')]) {
      await mouse.moveTo(tester.getCenter(target));
      await tester.pumpAndSettle();

      _expectButtonShows(tester, 'Docs', _docsIcon);
      expect(
        tester.getCenter(_buttonOf('Docs')),
        offsetMoreOrLessEquals(
          tester.getCenter(find.byKey(_docsIcon)),
          epsilon: 0.01,
        ),
      );
      _expectIconShows(tester, 'Pics', _picsIcon);
    }

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    _expectIconShows(tester, 'Docs', _docsIcon);
  }, variant: _desktop);

  testWidgets('a pressed folder keeps its button', (tester) async {
    await tester.pumpWidget(_tree());

    final gesture = await pressPart(tester, find.text('Docs'));
    await tester.pumpAndSettle();

    _expectButtonShows(tester, 'Docs', _docsIcon);
    await gesture.up();
  }, variant: _desktop);

  testWidgets('keyboard and focus: the row with the focus ring shows its '
      'button, and a row focused by pointer does not', (tester) async {
    await tester.pumpWidget(_tree());

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    _expectButtonShows(tester, 'Docs', _docsIcon);
    _expectIconShows(tester, 'Pics', _picsIcon);

    await tester.tap(find.text('Docs'));
    await tester.pumpAndSettle();

    _expectIconShows(tester, 'Docs', _docsIcon);
  }, variant: _desktop);

  testWidgets('a row with no icon shows its button at all times, and a leaf '
      'keeps its icon on hover', (tester) async {
    await tester.pumpWidget(_tree());

    expect(_buttonOf('Bare'), findsOneWidget);
    expect(_fadesOf('Bare'), findsNothing);
    expect(_buttonOf('Plain'), findsNothing);

    await hoverOver(tester, find.text('Note'));
    await tester.pumpAndSettle();

    expect(find.byKey(_noteIcon), findsOneWidget);
    expect(_buttonOf('Note'), findsNothing);
  }, variant: _desktop);

  testWidgets('labels of one level start at one place, with or without an '
      'icon', (tester) async {
    await tester.pumpWidget(_tree());

    final starts = {
      for (final label in _labels) tester.getTopLeft(find.text(label)).dx,
    };

    expect(starts, hasLength(1));
  }, variant: _desktop);

  testWidgets(
    'on iOS and Android the button stands beside the icon',
    (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 300,
            height: 500,
            child: StratumTreeView(nodes: _nodes()),
          ),
        ),
      );
      _expectSideBySide(tester);

      await tester.pumpWidget(_tree());
      await tester.pumpAndSettle();

      _expectSideBySide(tester);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('always keeps the button beside the icon on a desktop', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tree(showExpandButton: StratumTreeExpandButtonMode.always),
    );

    _expectSideBySide(tester);
  }, variant: _desktop);

  testWidgets('the label starts nearer by the icon column at each size', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      for (final (size, nearer) in [
        (WidgetSize.large, 32),
        (WidgetSize.medium, 28),
        (WidgetSize.small, 22),
      ]) {
        final starts = <double>[];
        final heights = <double>[];
        for (final mode in [
          StratumTreeExpandButtonMode.always,
          StratumTreeExpandButtonMode.onHover,
        ]) {
          await tester.pumpWidget(
            _tree(size: size, showExpandButton: mode, textDirection: direction),
          );
          await tester.pumpAndSettle();
          final row = tester.getRect(_rowOf('Docs'));
          final label = tester.getRect(find.text('Docs'));
          starts.add(
            direction == TextDirection.ltr
                ? label.left - row.left
                : row.right - label.right,
          );
          heights.add(row.height);
        }

        expect(starts[0] - starts[1], nearer, reason: '$size $direction');
        expect(heights[0], heights[1], reason: '$size $direction');
      }
    }
  }, variant: _desktop);

  testWidgets('the trade fades over the theme fast duration and moves '
      'nothing', (tester) async {
    const fast = Duration(milliseconds: 200);
    await tester.pumpWidget(_tree(theme: motionTheme(fast: fast)));
    List<Rect> rects() => [
      tester.getRect(find.byKey(_docsIcon)),
      tester.getRect(_buttonOf('Docs')),
      tester.getRect(find.text('Docs')),
    ];
    final rest = rects();

    await hoverOver(tester, find.text('Docs'));
    await tester.pump(fast ~/ 2);

    expect(_shown(tester, _buttonOf('Docs')), inExclusiveRange(0, 1));
    expect(_shown(tester, find.byKey(_docsIcon)), inExclusiveRange(0, 1));
    expect(rects(), rest);

    await tester.pump(fast ~/ 2);

    _expectButtonShows(tester, 'Docs', _docsIcon);
    expect(rects(), rest);
  }, variant: _desktop);

  testWidgets('reduced motion: the button and the icon trade places at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _tree(),
      ),
    );
    final mouse = await _mouse(tester);
    Future<void> trade() async {
      await mouse.moveTo(tester.getCenter(find.text('Docs')));
      await tester.pump();
      _expectButtonShows(tester, 'Docs', _docsIcon);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      _expectIconShows(tester, 'Docs', _docsIcon);
    }

    await trade();

    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await tester.pumpWidget(_tree());

    await trade();
  }, variant: _desktop);

  testWidgets('a disabled folder shows its icon and never the button', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tree(nodes: _nodes(docsDisabled: true, bareDisabled: true)),
    );

    await hoverOver(tester, find.text('Docs'));
    await tester.pumpAndSettle();

    expect(find.byKey(_docsIcon), findsOneWidget);
    expect(_buttonOf('Docs'), findsNothing);
    expect(_buttonOf('Bare'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('a loading folder shows its icon at rest and its button on '
      'hover, with the spinner at its end', (tester) async {
    await tester.pumpWidget(_tree(nodes: _nodes(docsLoading: true)));
    final spinner = find.descendant(
      of: _rowOf('Docs'),
      matching: find.byType(StratumSpinnerIndeterminate),
    );

    _expectIconShows(tester, 'Docs', _docsIcon);
    expect(spinner, findsOneWidget);

    await hoverOver(tester, find.text('Docs'));
    await tester.pump(const Duration(seconds: 1));

    _expectButtonShows(tester, 'Docs', _docsIcon);
    expect(spinner, findsOneWidget);
  }, variant: _desktop);

  testWidgets('guide lines run through the center of the icon of the folder '
      'above', (tester) async {
    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      await tester.pumpWidget(_tree(size: size));
      await tester.pumpAndSettle();

      _expectGuideThroughIcon(tester, '$size');
    }
  }, variant: _desktop);

  testWidgets('an icon wider than the slot widens the slot of every row, and '
      'the guide lines move with its center', (tester) async {
    await tester.pumpWidget(
      _tree(
        size: WidgetSize.large,
        metrics: StratumTreeViewMetrics.of(WidgetSize.large).copyWith(icon: 32),
      ),
    );

    final starts = {
      for (final label in _labels) tester.getTopLeft(find.text(label)).dx,
    };
    expect(starts, hasLength(1));
    expect(tester.getSize(_slotOf('Plain')).width, 32);
    expect(
      tester.getRect(find.byKey(_docsIcon)).right,
      lessThanOrEqualTo(tester.getRect(find.text('Docs')).left),
    );
    _expectGuideThroughIcon(tester, 'icon 32');
  }, variant: _desktop);

  testWidgets('a tree with no icon keeps the slot at its own width', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tree(
        nodes: const [StratumTreeNode(id: 'plain', label: 'Plain')],
        size: WidgetSize.large,
        metrics: StratumTreeViewMetrics.of(WidgetSize.large).copyWith(icon: 32),
      ),
    );

    expect(tester.getSize(_slotOf('Plain')).width, 24);
  }, variant: _desktop);

  testWidgets("the button in the icon's place is shaded, and a button that "
      'always shows is a bare caret', (tester) async {
    await tester.pumpWidget(_tree());
    final color = fakeTheme.color;
    final radius = BorderRadius.circular(
      StratumTheme.of(tester.element(_rowOf('Docs'))).radius.sm,
    );

    final shaded = _boxOf(tester, 'Docs');
    expect(shaded.backgroundColor, color.button.shaded.normal);
    expect(shaded.border, Border.all(color: color.border.control.shaded));
    expect(shaded.borderRadius, radius);

    final ghost = _boxOf(tester, 'Bare');
    expect(ghost.backgroundColor, isNull);
    expect(ghost.border, isNull);
    expect(ghost.borderRadius, radius);

    await tester.pumpWidget(
      _tree(showExpandButton: StratumTreeExpandButtonMode.always),
    );
    await tester.pumpAndSettle();

    expect(_boxOf(tester, 'Docs').backgroundColor, isNull);
    expect(_boxOf(tester, 'Docs').border, isNull);
  }, variant: _desktop);

  testWidgets('a button takes its hover and press fill from the pointer on it, '
      'not from the row around it', (tester) async {
    await tester.pumpWidget(_tree());
    final color = fakeTheme.color;
    final shaded = color.button.shaded.normal;
    final mouse = await _mouse(tester);

    for (final (label, rest, hovered, pressed) in [
      (
        'Docs',
        shaded,
        Color.alphaBlend(color.state.hover, shaded),
        Color.alphaBlend(color.state.pressLight, shaded),
      ),
      ('Bare', null, color.state.hover, color.state.pressLight),
    ]) {
      await mouse.moveTo(tester.getCenter(find.text(label)));
      await tester.pumpAndSettle();
      expect(_boxOf(tester, label).backgroundColor, rest, reason: label);

      await mouse.moveTo(tester.getCenter(_buttonOf(label)));
      await tester.pumpAndSettle();
      expect(_boxOf(tester, label).backgroundColor, hovered, reason: label);

      await mouse.down(tester.getCenter(_buttonOf(label)));
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
      expect(_boxOf(tester, label).backgroundColor, pressed, reason: label);
      await mouse.up();
    }
  }, variant: _desktop);

  testWidgets('a touch press in the slot at rest opens the row', (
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

    await tester.tapAt(tester.getCenter(_slotOf('Docs')));
    await tester.pump();

    expect(changes, [('docs', true)]);
    expect(selected, isEmpty);
  }, variant: _desktop);

  testWidgets('contrast in every theme: the caret stands at least 3 to 1 on '
      'the shaded button', (tester) async {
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
      final state = theme.color.state;
      final selected = Color.alphaBlend(state.pressLight, page);
      // The button shows on a row that is hovered, pressed, or focused.
      final rows = [
        page,
        selected,
        for (final row in [page, selected]) ...[
          Color.alphaBlend(state.hoverLight, row),
          Color.alphaBlend(state.pressLight, row),
        ],
      ];
      final caret = tester.widget<StratumCaret>(
        find.descendant(
          of: _buttonOf('Docs'),
          matching: find.byType(StratumCaret),
        ),
      );

      for (final row in rows) {
        final rest = theme.color.button.shaded.normal;
        // The pointer on the button lays its own hover or press over the fill.
        for (final fill in [
          rest,
          Color.alphaBlend(state.hover, rest),
          Color.alphaBlend(state.pressLight, rest),
        ]) {
          final back = Color.alphaBlend(fill, row);
          expect(
            contrast(caret.customColor!, back),
            greaterThanOrEqualTo(3),
            reason: 'theme $index on $back',
          );
        }
      }
    }
  }, variant: _desktop);

  testWidgets('an icon that ignores the icon theme keeps the icon size in both '
      'modes at each size', (tester) async {
    final image = (await tester.runAsync(
      () => createTestImage(width: 64, height: 64),
    ))!;
    addTearDown(image.dispose);
    final nodes = [
      StratumTreeNode(
        id: 'folder',
        label: 'Folder',
        icon: RawImage(key: const ValueKey('folder image'), image: image),
        children: const [StratumTreeNode(id: 'kid', label: 'Kid')],
      ),
      StratumTreeNode(
        id: 'leaf',
        label: 'Leaf',
        icon: RawImage(key: const ValueKey('leaf image'), image: image),
      ),
    ];

    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      final step = StratumTreeViewMetrics.of(size);
      for (final side in [step.icon, 12.0]) {
        for (final mode in StratumTreeExpandButtonMode.values) {
          await tester.pumpWidget(
            _tree(
              nodes: nodes,
              size: size,
              showExpandButton: mode,
              metrics: step.copyWith(icon: side),
            ),
          );
          await tester.pumpAndSettle();

          for (final key in ['folder image', 'leaf image']) {
            expect(
              tester.getSize(find.byKey(ValueKey(key))),
              Size.square(side),
              reason: '$key, $size, $mode',
            );
          }
        }
      }
    }
  }, variant: _desktop);

  testWidgets('a finger held on the slot at rest shows the pressed button', (
    tester,
  ) async {
    await tester.pumpWidget(_tree());

    final gesture = await tester.startGesture(
      tester.getCenter(_slotOf('Docs')),
    );
    await tester.pump(kPressTimeout);
    await tester.pumpAndSettle();

    _expectButtonShows(tester, 'Docs', _docsIcon);

    await gesture.up();
    await tester.pumpAndSettle();

    _expectIconShows(tester, 'Docs', _docsIcon);
  }, variant: _desktop);

  testWidgets('a folder disabled under a held finger shows its icon once it '
      'is enabled again', (tester) async {
    await tester.pumpWidget(_tree());
    final gesture = await tester.startGesture(
      tester.getCenter(_slotOf('Docs')),
    );
    await tester.pump(kPressTimeout);
    await tester.pumpAndSettle();

    await tester.pumpWidget(_tree(nodes: _nodes(docsDisabled: true)));
    await gesture.up();
    await tester.pumpWidget(_tree());
    // Outlasts the press the released surface still holds.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    _expectIconShows(tester, 'Docs', _docsIcon);
  }, variant: _desktop);

  testWidgets('a row that becomes expandable or disabled keeps the state of '
      'its icon', (tester) async {
    Widget tree({bool isExpandable = false, bool disabled = false}) => _tree(
      nodes: [
        StratumTreeNode(
          id: 'lazy',
          label: 'Lazy',
          icon: const _StatefulIcon(),
          disabled: disabled,
          expandable: isExpandable,
        ),
      ],
    );
    State<_StatefulIcon> state() =>
        tester.state<State<_StatefulIcon>>(find.byType(_StatefulIcon));
    await tester.pumpWidget(tree());
    final first = state();

    for (final (isExpandable, disabled) in [
      (true, false),
      (true, true),
      (false, false),
    ]) {
      await tester.pumpWidget(
        tree(isExpandable: isExpandable, disabled: disabled),
      );
      await tester.pumpAndSettle();

      expect(state(), same(first), reason: '$isExpandable $disabled');
    }
  }, variant: _desktop);

  testWidgets('a capped row on a desktop takes one level more once its button '
      'leaves the icon column, in the same tree', (tester) async {
    StratumTreeNode folder(int level) => StratumTreeNode(
      id: 'n$level',
      label: 'Level $level',
      icon: const SizedBox.expand(),
      trailingCaption: '12',
      children: level == 9 ? const [] : [folder(level + 1)],
    );
    Widget tree(StratumTreeExpandButtonMode mode) => _tree(
      nodes: [folder(0)],
      expandedIds: {for (var level = 0; level < 9; level++) 'n$level'},
      size: WidgetSize.large,
      showExpandButton: mode,
    );
    double indent() => tester
        .getSize(
          find.descendant(
            of: _rowOf('Level 9'),
            matching: find.byType(TreeLevelSpace),
          ),
        )
        .width;
    await tester.pumpWidget(tree(StratumTreeExpandButtonMode.always));
    final beside = indent();

    await tester.pumpWidget(tree(StratumTreeExpandButtonMode.onHover));
    await tester.pumpAndSettle();

    expect(indent(), beside + 32);
  }, variant: _desktop);

  testWidgets('a long trailing caption takes the width of the icon column '
      'once the button leaves it', (tester) async {
    final caption = 'm' * 80;
    final widths = <double>[];
    for (final mode in [
      StratumTreeExpandButtonMode.always,
      StratumTreeExpandButtonMode.onHover,
    ]) {
      await tester.pumpWidget(
        _tree(
          nodes: [
            StratumTreeNode(
              id: 'long',
              label: 'Long',
              icon: const SizedBox.expand(),
              trailingCaption: caption,
            ),
          ],
          size: WidgetSize.large,
          showExpandButton: mode,
        ),
      );
      await tester.pumpAndSettle();
      widths.add(tester.getSize(find.text(caption)).width);
    }

    expect(widths[1] - widths[0], 32);
  }, variant: _desktop);
}
