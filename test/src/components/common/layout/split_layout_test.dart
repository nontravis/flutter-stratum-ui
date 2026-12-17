import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/side_divider.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_step_buttons.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_pane.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_setting/widget_setting_key.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_setting_store.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/widget_settings/widget_settings_scope.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/assertion_matchers.dart';
import '../fakes/cursor_probe.dart';
import '../fakes/fake_stratum_theme.dart';

/// A 1000 x 400 test view, so a 300 px list pane is 30% of the split;
/// reset after the test.
void _view(WidgetTester tester, [Size size = const Size(1000, 400)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A pane that shows [label], a Tab stop of its own when [node] is set.
Widget _pane(String label, [FocusNode? node]) =>
    node == null ? Text(label) : Focus(focusNode: node, child: Text(label));

/// The list pane: 300 px, from 200 to [max].
SplitPane _list({double? max = 500, FocusNode? node}) =>
    SplitPane(size: 300, min: 200, max: max, child: _pane('List', node));

/// The detail pane: the rest of the split, at least 300 px.
SplitPane _detail({FocusNode? node}) =>
    SplitPane(flex: 1, min: 300, child: _pane('Detail', node));

/// A list and detail split under the app's default Tab and activation
/// keys, in a focused scope so the first Tab press reaches the keys, under
/// a [StratumWidgetSettings] over [settings] when it is set, and under a
/// tap handler that runs [onOuterTap] when it is set.
Widget _split({
  List<SplitPane?>? panes,
  bool resizable = true,
  bool detail = true,
  bool endPrimary = false,
  double dividerThickness = 0,
  double? dividerPaintedThickness,
  String? label,
  SplitDividerBuilder? dividerBuilder = _noDivider,
  SplitLayoutController? controller,
  TextDirection direction = TextDirection.ltr,
  Axis axis = Axis.horizontal,
  StratumThemeData? theme,
  bool highContrast = false,
  Map<Type, Object> componentParts = const {},
  SplitLayoutStyle? customStyle,
  WidgetSettingKey? setting,
  StratumWidgetSettingsController? settings,
  VoidCallback? onOuterTap,
}) {
  final split = SplitLayout(
    axis: axis,
    resizable: resizable,
    endPrimary: endPrimary,
    dividerThickness: dividerThickness,
    dividerPaintedThickness: dividerPaintedThickness,
    dividerLabel: label,
    dividerBuilder: dividerBuilder,
    controller: controller,
    customStyle: customStyle,
    setting: setting,
    panes: panes ?? [_list(), if (detail) _detail() else null],
  );
  final settled = settings == null
      ? split
      : StratumWidgetSettings(controller: settings, child: split);
  return (highContrast ? _highContrastHost : themedHost)(
    StratumComponentDefaults(
      styles: const {},
      parts: componentParts,
      child: Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          // The surface and the opaque page behind the split, as an app's
          // root provides, which route a tap to the tap regions.
          child: TapRegionSurface(
            child: ColoredBox(
              color: const Color(0x00000000),
              child: FocusScope(
                autofocus: true,
                // Opaque, as an app's tap-to-dismiss handler is, so it takes
                // part in every press over the split.
                child: onOuterTap == null
                    ? settled
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onOuterTap,
                        child: settled,
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
    textDirection: direction,
    theme: theme,
  );
}

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: textDirection,
    child: Center(child: child),
  ),
);

double _listWidth(WidgetTester tester) =>
    tester.getSize(find.text('List')).width;

Finder get _divider => find.bySemanticsLabel('Resize panes');

/// The divider's hit area: the box the seam's builder, ring, and node fill.
Finder get _hitArea =>
    find.ancestor(of: _divider, matching: find.byType(Positioned)).first;

/// The glyph of the step button drawn with [icon], found only while the
/// buttons show.
Finder _step(IconData icon) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is SplitStepButtons && widget.shown,
  ),
  matching: find.byIcon(icon),
);

/// The step button drawn with [icon].
Finder _stepButton(IconData icon) => find
    .ancestor(of: _step(icon), matching: find.byType(ContainerLayout))
    .first;

/// The opacity the step buttons of the [index]th divider have reached.
double _stepsOpacity(WidgetTester tester, [int index = 0]) => tester
    .widget<FadeTransition>(
      find
          .descendant(
            of: find.byType(SplitStepButtons).at(index),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

/// Taps the divider's center and lets the frame build.
Future<void> _tapSeam(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(_divider));
  await tester.pump();
}

/// The color the divider's focus ring paints, alpha 0 while hidden.
Color _ring(WidgetTester tester) {
  Color? color;
  expect(
    tester.renderObject(
      find.descendant(of: _divider, matching: find.byType(DecoratedBox)).first,
    ),
    paints..everything((method, arguments) {
      color ??= arguments.whereType<Paint>().firstOrNull?.color;
      return true;
    }),
  );
  return color!;
}

/// Whether every paint call under [finder] paints a clear color.
bool _paintsNothingVisible(WidgetTester tester, Finder finder) {
  var visible = false;
  expect(
    tester.renderObject(finder),
    paints..everything((method, arguments) {
      for (final paint in arguments.whereType<Paint>()) {
        if (paint.color.a > 0) visible = true;
      }
      return true;
    }),
  );
  return !visible;
}

/// A divider that paints nothing: what [_split] passes unless a test asks for
/// the split's own default divider with an explicit null.
Widget _noDivider(BuildContext context, SplitDividerState state) =>
    const SizedBox.shrink();

/// A painted 1 px line, keyed [_lineKey], that records each state it gets.
SplitDividerBuilder _line(List<SplitDividerState> states) => (context, state) {
  states.add(state);
  return Center(
    child: SizedBox(
      key: _lineKey,
      width: 1,
      height: double.infinity,
      child: ColoredBox(
        color: StratumTheme.of(context).color.border.defaults.normal,
      ),
    ),
  );
};

const ValueKey<String> _lineKey = ValueKey('line');

/// A controller that counts its notifications in [notifies], disposed
/// after the test.
SplitLayoutController _counted(List<int> notifies, {List<double>? fractions}) {
  final controller = SplitLayoutController(fractions: fractions)
    ..addListener(() => notifies[0]++);
  addTearDown(controller.dispose);
  return controller;
}

/// Kept values that are no finite number of at least 0, as storage can hand
/// back: NaN, both infinities, a negative, and a JSON number past the
/// double range.
final _unusable = <double>[
  double.nan,
  double.infinity,
  double.negativeInfinity,
  -0.5,
  (jsonDecode('1e309') as num).toDouble(),
];

/// A controller whose getter hands the split [raw] unchecked, as a subclass
/// may, so a test reaches the split's own read of the fractions.
class _Unchecked extends SplitLayoutController {
  new(this.raw);

  final List<double?> raw;

  @override
  List<double?>? get fractions => raw;
}

/// The divider's own focus node.
FocusNode _dividerNode(WidgetTester tester) => tester
    .widget<Focus>(
      find.descendant(of: _divider, matching: find.byType(Focus)).first,
    )
    .focusNode!;

/// Presses Tab, which reaches the divider first when no pane holds a Tab
/// stop.
Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

/// Presses [key] while Shift is held.
Future<void> _shift(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

/// Presses [key] and lets the frame build.
Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  group('splitStep', () {
    test('a step stops at the start pane maximum', () {
      expect(splitStep(start: 490, end: 510, delta: 16, startMax: 500), 500);
    });

    test('a step stops at the neighbor minimum', () {
      expect(splitStep(start: 600, end: 310, delta: 64, endMin: 300), 610);
    });

    test('a step stops at the start pane minimum', () {
      expect(splitStep(start: 210, end: 790, delta: -64, startMin: 200), 200);
    });

    test('a step stops at the neighbor maximum', () {
      expect(splitStep(start: 600, end: 400, delta: -64, endMax: 450), 550);
    });

    test('a free step moves by the whole delta', () {
      expect(splitStep(start: 300, end: 700, delta: 16), 316);
    });
  });

  group('SplitLayout panes', () {
    testWidgets('two panes side by side with one divider', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      expect(_listWidth(tester), 300);
      expect(tester.getSize(find.text('Detail')).width, 700);
      expect(
        tester.getTopLeft(find.text('Detail')).dx,
        tester.getTopRight(find.text('List')).dx,
      );
      expect(_divider, findsOneWidget);
    });

    for (final (direction, a, b, c, centers) in [
      (
        TextDirection.ltr,
        (0.0, 200.0),
        (208.0, 308.0),
        (316.0, 1000.0),
        [204.0, 312.0],
      ),
      (
        TextDirection.rtl,
        (800.0, 1000.0),
        (692.0, 792.0),
        (0.0, 684.0),
        [688.0, 796.0],
      ),
    ]) {
      testWidgets('a divider thickness takes layout space between three panes '
          'and each hit area centers on its strip, $direction', (tester) async {
        _view(tester);
        await tester.pumpWidget(
          _split(
            direction: direction,
            dividerThickness: 8,
            panes: [
              SplitPane(size: 200, child: _pane('A')),
              SplitPane(size: 100, child: _pane('B')),
              SplitPane(child: _pane('C')),
            ],
          ),
        );
        for (final (label, (left, right)) in [('A', a), ('B', b), ('C', c)]) {
          final rect = tester.getRect(find.text(label));
          expect((rect.left, rect.right), (left, right), reason: label);
        }
        expect(_divider, findsNWidgets(2));
        expect(
          [for (var i = 0; i < 2; i++) tester.getCenter(_divider.at(i)).dx]
            ..sort(),
          centers,
        );
      });
    }

    test('a negative or infinite divider thickness asserts', () {
      for (final bad in [-1.0, double.infinity, double.nan]) {
        expect(
          () => SplitLayout(panes: const [], dividerThickness: bad),
          throwsAssertionError,
          reason: '$bad',
        );
        expect(
          () => SplitLayout(panes: const [], dividerPaintedThickness: bad),
          throwsAssertionError,
          reason: 'painted $bad',
        );
      }
    });

    testWidgets('a divider thickness with one pane shown takes no space', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split(detail: false, dividerThickness: 8));
      expect(_listWidth(tester), 1000);
    });

    testWidgets('a null pane leaves no divider', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(detail: false));
      expect(_divider, findsNothing);
      expect(_listWidth(tester), 1000);
    });

    testWidgets('RTL puts the first pane on the right', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(direction: TextDirection.rtl));
      expect(tester.getTopRight(find.text('List')).dx, 1000);
      expect(_listWidth(tester), 300);
      expect(tester.getTopLeft(find.text('Detail')).dx, 0);
    });

    testWidgets('a vertical split stacks the first pane on top', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(
        _split(
          axis: Axis.vertical,
          panes: [
            SplitPane(size: 100, child: _pane('List')),
            SplitPane(child: _pane('Detail')),
          ],
        ),
      );
      expect(tester.getSize(find.text('List')).height, 100);
      expect(tester.getTopLeft(find.text('Detail')).dy, 100);
    });

    testWidgets('a pane keeps its State when its neighbor hides and shows', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final list = tester.element(find.text('List'));
      await tester.pumpWidget(_split(detail: false));
      await tester.pumpWidget(_split());
      expect(tester.element(find.text('List')), same(list));
    });
  });

  group('SplitLayout keyboard', () {
    testWidgets('Tab reaches the divider and the right '
        'arrow steps 16', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tab(tester);
      expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_listWidth(tester), closeTo(316, 1));
    });

    testWidgets('Shift with an arrow steps 64', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tab(tester);
      await _shift(tester, LogicalKeyboardKey.arrowRight);
      expect(_listWidth(tester), closeTo(364, 1));
    });

    testWidgets('End takes the start pane maximum, Home its minimum', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      expect(_listWidth(tester), closeTo(500, 1));
      await _press(tester, LogicalKeyboardKey.home);
      expect(_listWidth(tester), closeTo(200, 1));
    });

    for (final direction in TextDirection.values) {
      testWidgets('with the end pane primary under '
          '${direction.name}, End takes the end pane to its maximum and Home '
          'to its minimum, and the arrows still move by screen direction', (
        tester,
      ) async {
        _view(tester);
        await tester.pumpWidget(_split(endPrimary: true, direction: direction));
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        expect(_listWidth(tester), closeTo(200, 1));
        await _press(tester, LogicalKeyboardKey.home);
        expect(_listWidth(tester), closeTo(500, 1));
        // From its maximum the list narrows toward the divider's side.
        final ltr = direction == TextDirection.ltr;
        final before = tester.getCenter(_divider).dx;
        await _press(
          tester,
          ltr ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
        );
        expect(
          tester.getCenter(_divider).dx,
          closeTo(before + (ltr ? -16 : 16), 1),
        );
        expect(_listWidth(tester), closeTo(484, 1));
      });
    }

    testWidgets('End stops at the neighbor minimum when the start '
        'pane has no '
        'maximum', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(panes: [_list(max: null), _detail()]));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      expect(_listWidth(tester), closeTo(700, 1));
    });

    testWidgets('an arrow step past a limit stops there', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(_listWidth(tester), closeTo(500, 1));
    });

    testWidgets('under RTL the left arrow moves the divider left on '
        'screen and Shift stops at the limit', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(direction: TextDirection.rtl));
      final before = tester.getCenter(_divider).dx;
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(tester.getCenter(_divider).dx, closeTo(before - 16, 1));
      for (var i = 0; i < 10; i++) {
        await _shift(tester, LogicalKeyboardKey.arrowLeft);
      }
      expect(_listWidth(tester), closeTo(500, 1));
    });

    testWidgets('under RTL the right arrow moves the divider '
        'right on screen', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(direction: TextDirection.rtl));
      final before = tester.getCenter(_divider).dx;
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(tester.getCenter(_divider).dx, closeTo(before + 16, 1));
      expect(_listWidth(tester), closeTo(284, 1));
    });

    testWidgets('the up arrow on a horizontal split passes on', (tester) async {
      _view(tester);
      final upKeys = <KeyEvent>[];
      await tester.pumpWidget(
        Focus(
          onKeyEvent: (node, event) {
            if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
              upKeys.add(event);
            }
            return KeyEventResult.ignored;
          },
          child: _split(),
        ),
      );
      await _tab(tester);
      expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
      await _press(tester, LogicalKeyboardKey.arrowUp);
      expect(_listWidth(tester), closeTo(300, 1));
      expect(upKeys, isNotEmpty);
    });

    testWidgets('a vertical split steps by the down arrow and '
        'passes the '
        'left arrow on', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _split(
          axis: Axis.vertical,
          panes: [
            SplitPane(size: 100, child: _pane('List')),
            SplitPane(child: _pane('Detail')),
          ],
        ),
      );
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(tester.getSize(find.text('List')).height, closeTo(116, 1));
      await _press(tester, LogicalKeyboardKey.arrowLeft);
      expect(tester.getSize(find.text('List')).height, closeTo(116, 1));
    });

    testWidgets('Tab visits the start pane, the divider, then '
        'the end pane', (tester) async {
      _view(tester);
      final list = FocusNode();
      final detail = FocusNode();
      addTearDown(list.dispose);
      addTearDown(detail.dispose);
      await tester.pumpWidget(
        _split(
          panes: [
            _list(node: list),
            _detail(node: detail),
          ],
        ),
      );
      await _tab(tester);
      expect(list.hasPrimaryFocus, isTrue);
      await _tab(tester);
      expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
      await _tab(tester);
      expect(detail.hasPrimaryFocus, isTrue);
    });

    for (final direction in TextDirection.values) {
      testWidgets('Tab finishes the start pane before the '
          'divider and the end pane, two stops a pane, ${direction.name}', (
        tester,
      ) async {
        _view(tester);
        final nodes = [for (var i = 0; i < 4; i++) FocusNode()];
        for (final node in nodes) {
          addTearDown(node.dispose);
        }
        Widget rows(String label, FocusNode top, FocusNode bottom) => Column(
          children: [
            Focus(
              focusNode: top,
              child: SizedBox(height: 50, child: Text('$label 1')),
            ),
            Focus(
              focusNode: bottom,
              child: SizedBox(height: 50, child: Text('$label 2')),
            ),
          ],
        );
        await tester.pumpWidget(
          _split(
            direction: direction,
            panes: [
              SplitPane(size: 300, child: rows('List', nodes[0], nodes[1])),
              SplitPane(child: rows('Detail', nodes[2], nodes[3])),
            ],
          ),
        );
        final order = <String>[];
        for (var i = 0; i < 5; i++) {
          await _tab(tester);
          order.add(
            _dividerNode(tester).hasPrimaryFocus
                ? 'divider'
                : 'pane ${nodes.indexWhere((node) => node.hasPrimaryFocus)}',
          );
        }
        expect(order, ['pane 0', 'pane 1', 'divider', 'pane 2', 'pane 3']);
      });
    }

    testWidgets('with resizing off Tab never stops on a '
        'divider', (tester) async {
      _view(tester);
      final list = FocusNode();
      final detail = FocusNode();
      addTearDown(list.dispose);
      addTearDown(detail.dispose);
      await tester.pumpWidget(
        _split(
          resizable: false,
          panes: [
            _list(node: list),
            _detail(node: detail),
          ],
        ),
      );
      await _tab(tester);
      expect(list.hasPrimaryFocus, isTrue);
      await _tab(tester);
      expect(detail.hasPrimaryFocus, isTrue);
    });
  });

  group('SplitLayout slider node', () {
    testWidgets('screen reader: a slider node with label, '
        'percent, focus, and step actions', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      expect(
        tester.getSemantics(_divider),
        matchesSemantics(
          label: 'Resize panes',
          value: '30%',
          increasedValue: '32%',
          decreasedValue: '28%',
          isSlider: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      await _tab(tester);
      expect(
        tester.getSemantics(_divider),
        matchesSemantics(
          label: 'Resize panes',
          value: '30%',
          increasedValue: '32%',
          decreasedValue: '28%',
          isSlider: true,
          isFocusable: true,
          isFocused: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      tester.semantics.performAction(
        find.semantics.byLabel('Resize panes'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_listWidth(tester), closeTo(316, 1));
      expect(tester.getSemantics(_divider).value, '32%');
    });

    testWidgets('pointer: the slider node lets the pointer through to the '
        'canvas so the resize cursor shows on the web', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      expect(
        tester.getSemantics(_divider).getSemanticsData().hitTestBehavior,
        SemanticsHitTestBehavior.transparent,
      );
    });

    testWidgets('screen reader: the slider reads the restored 40% on the '
        'first frame', (tester) async {
      _view(tester);
      final settings = await StratumWidgetSettingsController.preload(
        store: StratumMemorySettingStore(
          values: {
            'stratum/d/stratum.split_layout/i/mail/fractions': ['0.4', '0.6'],
          },
        ),
      );
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        _split(setting: const WidgetSettingKey.id('mail'), settings: settings),
      );
      expect(
        tester.getSemantics(_divider),
        matchesSemantics(
          label: 'Resize panes',
          value: '40%',
          increasedValue: '42%',
          decreasedValue: '38%',
          isSlider: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
    });

    testWidgets('with the end pane primary the slider reads the '
        "end pane's share, and increase widens the end pane", (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(endPrimary: true));
      expect(
        tester.getSemantics(_divider),
        matchesSemantics(
          label: 'Resize panes',
          value: '70%',
          increasedValue: '72%',
          decreasedValue: '68%',
          isSlider: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      tester.semantics.performAction(
        find.semantics.byLabel('Resize panes'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_listWidth(tester), closeTo(284, 1));
      expect(tester.getSemantics(_divider).value, '72%');
      tester.semantics.performAction(
        find.semantics.byLabel('Resize panes'),
        SemanticsAction.decrease,
      );
      await tester.pump();
      expect(_listWidth(tester), closeTo(300, 1));
    });

    testWidgets('the decrease action steps the divider toward the start', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      tester.semantics.performAction(
        find.semantics.byLabel('Resize panes'),
        SemanticsAction.decrease,
      );
      await tester.pump();
      expect(_listWidth(tester), closeTo(284, 1));
    });

    testWidgets('increase at the start pane maximum keeps the '
        'divider and its value', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      tester.semantics.performAction(
        find.semantics.byLabel('Resize panes'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_listWidth(tester), closeTo(500, 1));
      expect(tester.getSemantics(_divider).value, '50%');
    });

    testWidgets('an app label replaces the built-in one', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(label: 'List width'));
      expect(find.bySemanticsLabel('List width'), findsOneWidget);
      expect(_divider, findsNothing);
    });

    testWidgets('in Thai the node reads the Thai built-in '
        'label', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('th'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: _split(),
        ),
      );
      expect(
        find.bySemanticsLabel(
          builtInLabelsFor(const Locale('th')).dividerLabel,
        ),
        findsOneWidget,
      );
      expect(_divider, findsNothing);
    });
  });

  group('SplitLayout divider look', () {
    testWidgets('with an empty dividerBuilder nothing paints, yet '
        'the hit area and focus ring work', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      expect(_paintsNothingVisible(tester, _hitArea), isTrue);
      expect(tester.getSize(_divider).width, greaterThanOrEqualTo(48));
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(_ring(tester).a, greaterThan(0));
    });

    testWidgets('with no dividerBuilder a horizontal split paints the side '
        'divider on each seam with the page side pane handle, and a ring '
        'as wide as it', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _split(
          dividerBuilder: null,
          panes: [
            _list(),
            const SplitPane(size: 200, min: 100, child: Text('Middle')),
            _detail(),
          ],
        ),
      );
      final dividers = tester.widgetList<StratumSideDivider>(
        find.byType(StratumSideDivider),
      );
      expect(dividers, hasLength(2));
      expect(
        dividers.map((divider) => divider.handle),
        everyElement(StratumSideDividerHandle.divider),
      );
      expect(_listWidth(tester), 300);
      await _tab(tester);
      await tester.pumpAndSettle();
      final ring = find.descendant(
        of: _divider.first,
        matching: find.byType(StratumFocusBorder),
      );
      expect(tester.getSize(ring).width, StratumSideDivider.thickness);
    });

    testWidgets('with no dividerBuilder the side divider follows the hover, '
        'the drag, and the focus of its seam', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(dividerBuilder: null));
      SplitDividerState look() => tester
          .widget<StratumSideDivider>(find.byType(StratumSideDivider))
          .state;
      expect(look(), const SplitDividerState());

      await _tab(tester);
      await tester.pumpAndSettle();
      expect(look().focused, isTrue);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(_divider));
      await tester.pump();
      expect(look().hovered, isTrue);

      await mouse.down(tester.getCenter(_divider));
      await mouse.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(look().dragging, isTrue);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(look().dragging, isFalse);
    });

    testWidgets('with no dividerBuilder a vertical split paints no side '
        'divider, and an empty or explicit builder replaces the default', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(
        _split(axis: Axis.vertical, dividerBuilder: null),
      );
      expect(find.byType(StratumSideDivider), findsNothing);

      await tester.pumpWidget(_split());
      expect(find.byType(StratumSideDivider), findsNothing);

      await tester.pumpWidget(_split(dividerBuilder: _line([])));
      expect(find.byType(StratumSideDivider), findsNothing);
      expect(find.byKey(_lineKey), findsOneWidget);
    });

    testWidgets(
      'target size: a seam with a painted width has a 24 px hit area on a '
      'pointer platform and the platform minimum on a touch platform, never '
      'less than the painted width, centered on the seam, with the ring at '
      'the painted width',
      (tester) async {
        _view(tester);
        final platform = defaultTargetPlatform;
        final touch = switch (platform) {
          TargetPlatform.iOS => 44.0,
          TargetPlatform.android || TargetPlatform.fuchsia => 48.0,
          _ => 24.0,
        };
        final ring = find.descendant(
          of: _divider,
          matching: find.byType(StratumFocusBorder),
        );
        await tester.pumpWidget(_split(dividerPaintedThickness: 5));
        expect(tester.getSize(_divider).width, touch);
        expect(tester.getCenter(_divider).dx, 300);
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(tester.getSize(ring).width, 5);

        await tester.pumpWidget(_split(dividerPaintedThickness: 30));
        expect(tester.getSize(_divider).width, math.max(touch, 30));
        expect(tester.getCenter(_divider).dx, 300);
        await tester.pumpAndSettle();
        expect(tester.getSize(ring).width, 30);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('a seam with layout width gets a 24 px hit area centered on it '
        'and a focus ring as wide as the seam, and a 0 px seam keeps the '
        'platform-size hit area and ring', (tester) async {
      _view(tester);
      final ring = find.descendant(
        of: _divider,
        matching: find.byType(StratumFocusBorder),
      );
      await tester.pumpWidget(_split(dividerThickness: 5));
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(_ring(tester).a, greaterThan(0));
      expect(tester.getSize(ring).width, 5);
      expect(tester.getSize(ring).height, tester.getSize(_divider).height);
      expect(tester.getCenter(ring), tester.getCenter(_divider));
      expect(tester.getSize(_divider).width, 24);

      await tester.pumpWidget(_split());
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(tester.getRect(ring), tester.getRect(_divider));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a painted thickness on a 0 px seam keeps the panes flush, '
        'centers a 24 px hit area on their edge, and hugs the ring to the '
        'painted strip', (tester) async {
      _view(tester);
      final ring = find.descendant(
        of: _divider,
        matching: find.byType(StratumFocusBorder),
      );
      await tester.pumpWidget(_split(dividerPaintedThickness: 5));
      expect(_listWidth(tester), 300);
      expect(tester.getTopLeft(find.text('Detail')).dx, 300);
      expect(tester.getSize(_divider).width, 24);
      expect(tester.getCenter(_divider).dx, 300);
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(_ring(tester).a, greaterThan(0));
      expect(tester.getSize(ring).width, 5);
      expect(tester.getCenter(ring).dx, 300);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a drag starting half the platform hit area less 0.5 px from '
        'a 0 px seam with a painted thickness resizes, one starting half the '
        'hit area plus 1 px away does not', (tester) async {
      final half = TapTargetSize.minimumFor(defaultTargetPlatform).width / 2;
      _view(tester);
      await tester.pumpWidget(_split(dividerPaintedThickness: 5));
      await tester.dragFrom(Offset(300 + half - 0.5, 200), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(340, 1));

      final edge = _listWidth(tester);
      await tester.dragFrom(Offset(edge + half + 1, 200), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(edge, 0.01));
    }, variant: TargetPlatformVariant.all());

    testWidgets('a painted thickness above 24 px widens the hit area and the '
        'ring to the whole painted divider', (tester) async {
      _view(tester);
      final ring = find.descendant(
        of: _divider,
        matching: find.byType(StratumFocusBorder),
      );
      await tester.pumpWidget(_split(dividerPaintedThickness: 30));
      expect(tester.getSize(_divider).width, 30);
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(tester.getSize(ring).width, 30);

      await tester.dragFrom(const Offset(314, 200), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(340, 1));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a painted divider overlays the seam and takes no '
        'layout space', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(dividerBuilder: _line([])));
      expect(_listWidth(tester), 300);
      expect(tester.getTopLeft(find.text('Detail')).dx, 300);
      expect(tester.getCenter(find.byKey(_lineKey)).dx, 300);
      expect(tester.getSize(find.byKey(_lineKey)).height, 400);
    });

    testWidgets('the builder receives hovered, dragging, and focused', (
      tester,
    ) async {
      _view(tester);
      final states = <SplitDividerState>[];
      await tester.pumpWidget(_split(dividerBuilder: _line(states)));
      expect(states.last, const SplitDividerState());

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(100, 100));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_divider));
      await tester.pump();
      expect(states.last, const SplitDividerState(hovered: true));
      await mouse.moveTo(const Offset(100, 100));
      await tester.pump();
      expect(states.last, const SplitDividerState());

      final touch = await tester.startGesture(tester.getCenter(_divider));
      await touch.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(states.last.dragging, isTrue);
      await touch.up();
      await tester.pumpAndSettle();
      expect(states.last.dragging, isFalse);

      await _tab(tester);
      expect(states.last, const SplitDividerState(focused: true));
    });

    testWidgets('mouse cursor: a resize cursor shows on hover', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_divider));
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(
        tester.binding.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.resizeColumn,
      );
    });

    testWidgets('mouse cursor: a mouse on the divider between stacked panes '
        'shows the up-down resize cursor', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(axis: Axis.vertical));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_divider));
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(
        tester.binding.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.resizeRow,
      );
    });

    testWidgets('mouse cursor: the divider keeps its resize cursor while it '
        'drags, side by side and stacked', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      var rest = tester.getCenter(_divider);
      expect(
        await cursorWhileMouseDrags(
          tester,
          rest,
          const Offset(30, 0),
          whileHeld: (_) async =>
              expect(tester.getCenter(_divider).dx, closeTo(rest.dx + 30, 1)),
        ),
        SystemMouseCursors.resizeColumn,
      );
      _view(tester, const Size(400, 1000));
      await tester.pumpWidget(_split(axis: Axis.vertical));
      rest = tester.getCenter(_divider);
      expect(
        await cursorWhileMouseDrags(
          tester,
          rest,
          const Offset(0, 30),
          whileHeld: (_) async =>
              expect(tester.getCenter(_divider).dy, closeTo(rest.dy + 30, 1)),
        ),
        SystemMouseCursors.resizeRow,
      );
    });

    testWidgets('with resizing off the painted divider stays, '
        'with no focus ring or slider node', (tester) async {
      _view(tester);
      final states = <SplitDividerState>[];
      await tester.pumpWidget(
        _split(resizable: false, dividerBuilder: _line(states)),
      );
      expect(find.byKey(_lineKey), findsOneWidget);
      expect(states.last, const SplitDividerState());
      expect(
        find.descendant(
          of: find.byType(SplitLayout),
          matching: find.byType(StratumFocusBorder),
        ),
        findsNothing,
      );
    });

    testWidgets('a painted divider restyles with the theme '
        'token its builder reads', (tester) async {
      _view(tester);
      Color line() => tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byKey(_lineKey),
              matching: find.byType(ColoredBox),
            ),
          )
          .color;
      await tester.pumpWidget(
        _split(dividerBuilder: _line([]), theme: defaultThemeSet.light),
      );
      final light = line();
      await tester.pumpWidget(
        _split(dividerBuilder: _line([]), theme: defaultThemeSet.dark),
      );
      expect(line(), isNot(light));
    });
  });

  group('SplitLayoutController', () {
    testWidgets('a kept fraction opens the pane at it', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies, fractions: [0.4, 0.6]);
      await tester.pumpWidget(_split(controller: controller));
      expect(_listWidth(tester), closeTo(400, 1));
      expect(notifies.single, 0);
    });

    test('a kept fraction that is NaN, infinite, or negative '
        'reads as none, from the constructor and from a set', () {
      for (final bad in _unusable) {
        final controller = SplitLayoutController(fractions: [bad, 0.6]);
        addTearDown(controller.dispose);
        expect(controller.fractions, [null, 0.6], reason: '$bad');
        controller.fractions = [0.4, bad];
        expect(controller.fractions, [0.4, null], reason: '$bad');
      }
    });

    testWidgets('a pane whose kept fraction is not finite '
        'opens as if none were chosen', (tester) async {
      _view(tester);
      for (final bad in _unusable) {
        final controller = SplitLayoutController(fractions: [bad, 0.6]);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          KeyedSubtree(
            key: ValueKey(controller),
            child: _split(controller: controller),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$bad');
        expect(_listWidth(tester), closeTo(300, 1), reason: '$bad');
      }
    });

    testWidgets('the split reads an unusable fraction a '
        'controller hands it as none, and a key step stays finite', (
      tester,
    ) async {
      _view(tester);
      final controller = _Unchecked([double.infinity, double.nan]);
      addTearDown(controller.dispose);
      await tester.pumpWidget(_split(controller: controller));
      expect(tester.takeException(), isNull);
      expect(_listWidth(tester), closeTo(300, 1));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(tester.takeException(), isNull);
      expect(_listWidth(tester), closeTo(316, 1));
    });

    testWidgets('a drag notifies once at its end and never during its '
        'frames', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      // The app rebuilds on each notification, as the SKILL text shows:
      // a notification during a build would assert here.
      var appBuilds = 0;
      late StateSetter rebuildApp;
      controller.addListener(() => rebuildApp(() {}));
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            appBuilds++;
            rebuildApp = setState;
            return _split(controller: controller);
          },
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_divider));
      for (var i = 0; i < 5; i++) {
        await gesture.moveBy(const Offset(10, 0));
        await tester.pump();
      }
      expect(notifies.single, 0);
      expect(_listWidth(tester), closeTo(350, 1));
      await gesture.up();
      await tester.pump();
      expect(notifies.single, 1);
      expect(tester.takeException(), isNull);
      expect(appBuilds, 2);
      expect(controller.fractions![0], closeTo(0.35, 1e-3));
      expect(controller.fractions![1], closeTo(0.65, 1e-3));
    });

    testWidgets('each arrow-key step and slider action notifies once', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      await tester.pumpWidget(_split(controller: controller));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(notifies.single, 1);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(notifies.single, 2);
      expect(controller.fractions![0], closeTo(0.332, 1e-3));
      tester.semantics.performAction(
        find.semantics.byLabel('Resize panes'),
        SemanticsAction.decrease,
      );
      await tester.pump();
      expect(notifies.single, 3);
      expect(controller.fractions![0], closeTo(0.316, 1e-3));
    });

    testWidgets('a key at a limit moves nothing and notifies nothing', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      await tester.pumpWidget(_split(controller: controller));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      expect(notifies.single, 1);
      await _press(tester, LogicalKeyboardKey.end);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(notifies.single, 1);
    });

    testWidgets('a window clamp changes only the drawn size '
        'and notifies nothing', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      await tester.pumpWidget(_split(controller: controller));
      await tester.dragFrom(tester.getCenter(_divider), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(notifies.single, 1);
      final chosen = controller.fractions;

      tester.view.physicalSize = const Size(560, 400);
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(200, 1));
      expect(tester.getSize(find.text('Detail')).width, closeTo(360, 1));
      expect(notifies.single, 1);
      expect(controller.fractions, chosen);

      tester.view.physicalSize = const Size(1000, 400);
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(350, 1));
      expect(notifies.single, 1);
    });

    testWidgets('fractions the app sets in code move the panes', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      await tester.pumpWidget(_split(controller: controller));
      controller.fractions = [0.25, 0.75];
      await tester.pump();
      expect(_listWidth(tester), closeTo(250, 1));
      expect(notifies.single, 1);
    });

    testWidgets('fractions keep each pane inside its limits', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies, fractions: [0.9, 0.1]);
      await tester.pumpWidget(_split(controller: controller));
      expect(_listWidth(tester), closeTo(500, 1));
      expect(controller.fractions, [0.9, 0.1]);
    });

    testWidgets('with resizing off a drag notifies nothing', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      await tester.pumpWidget(_split(resizable: false, controller: controller));
      await tester.dragFrom(const Offset(300, 200), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(notifies.single, 0);
      expect(controller.fractions, isNull);
    });

    testWidgets('a parent rebuild during a drag keeps the dragged size', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final gesture = await tester.startGesture(tester.getCenter(_divider));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      await tester.pumpWidget(_split());
      expect(_listWidth(tester), closeTo(350, 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(350, 1));
    });

    testWidgets('a hidden pane keeps its fraction for when it shows again', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies, fractions: [0.2, 0.3, 0.5]);
      Widget three({required bool last}) => _split(
        controller: controller,
        panes: [
          SplitPane(child: _pane('List')),
          SplitPane(child: _pane('Detail')),
          if (last) SplitPane(child: _pane('Extra')) else null,
        ],
      );
      await tester.pumpWidget(three(last: false));
      expect(_listWidth(tester), closeTo(400, 1));
      await tester.dragFrom(tester.getCenter(_divider), const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(controller.fractions![0], closeTo(0.25, 1e-3));
      expect(controller.fractions![1], closeTo(0.25, 1e-3));
      expect(controller.fractions![2], 0.5);
      await tester.pumpWidget(three(last: true));
      expect(_listWidth(tester), closeTo(250, 1));
      expect(tester.getSize(find.text('Extra')).width, closeTo(500, 1));
      expect(notifies.single, 1);
    });

    testWidgets('a drag under a window clamp stores only the '
        'two moved panes; a clamped third pane keeps its fraction', (
      tester,
    ) async {
      _view(tester, const Size(600, 400));
      final notifies = [0];
      final controller = _counted(notifies, fractions: [0.2, 0.5, 0.3]);
      await tester.pumpWidget(
        _split(
          controller: controller,
          panes: [
            SplitPane(min: 200, child: _pane('List')),
            SplitPane(min: 100, child: _pane('Detail')),
            SplitPane(size: 300, min: 250, child: _pane('Extra')),
          ],
        ),
      );
      expect(_listWidth(tester), closeTo(200, 1));
      expect(tester.getSize(find.text('Extra')).width, closeTo(250, 1));
      // A mouse, whose 10 px is past its drag slop, unlike a touch's.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.down(tester.getCenter(_divider.first));
      await mouse.moveBy(const Offset(10, 0));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(notifies.single, 1);
      expect(
        controller.fractions![0]! + controller.fractions![1]!,
        closeTo(0.7, 1e-9),
      );
      expect(controller.fractions![0], closeTo(0.42, 1e-3));
      expect(controller.fractions![2], 0.3);

      tester.view.physicalSize = const Size(1000, 400);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.text('Extra')).width, closeTo(300, 1));
      expect(notifies.single, 1);
    });

    testWidgets('a pane collapsed to 0 stays collapsed on '
        'resize and on restore', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      final panes = [
        SplitPane(size: 300, child: _pane('List')),
        SplitPane(child: _pane('Detail')),
      ];
      await tester.pumpWidget(_split(controller: controller, panes: panes));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      expect(_listWidth(tester), closeTo(1000, 1));
      expect(controller.fractions, [1.0, 0.0]);

      tester.view.physicalSize = const Size(900, 400);
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(900, 1));

      final kept = SplitLayoutController(fractions: controller.fractions);
      addTearDown(kept.dispose);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_split(controller: kept, panes: panes));
      expect(_listWidth(tester), closeTo(900, 1));
    });

    testWidgets('a pane hidden at the first settle opens at its own '
        'size and leaves the chosen panes their ratio', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      Widget three({required bool extra}) => _split(
        controller: controller,
        panes: [
          _list(),
          _detail(),
          if (extra) SplitPane(size: 200, child: _pane('Extra')) else null,
        ],
      );
      await tester.pumpWidget(three(extra: false));
      await tester.dragFrom(tester.getCenter(_divider), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(controller.fractions![2], isNull);
      await tester.pumpWidget(three(extra: true));
      expect(tester.getSize(find.text('Extra')).width, closeTo(200, 1));
      expect(_listWidth(tester), closeTo(280, 1));
      expect(tester.getSize(find.text('Detail')).width, closeTo(520, 1));
      expect(notifies.single, 1);
    });

    testWidgets('a passed controller outlives the layout', (tester) async {
      _view(tester);
      final controller = SplitLayoutController();
      await tester.pumpWidget(_split(controller: controller));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(() => controller.addListener(() {}), returnsNormally);
      controller.dispose();
    });

    testWidgets('a controller swapped in drives the panes, and '
        'dropping it '
        'keeps its fractions', (tester) async {
      _view(tester);
      final first = SplitLayoutController(fractions: [0.4, 0.6]);
      final second = SplitLayoutController(fractions: [0.45, 0.55]);
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(_split(controller: first));
      await tester.pumpWidget(_split(controller: second));
      expect(_listWidth(tester), closeTo(450, 1));
      first.fractions = [0.3, 0.7];
      await tester.pump();
      expect(_listWidth(tester), closeTo(450, 1));
      await tester.pumpWidget(_split());
      expect(_listWidth(tester), closeTo(450, 1));
    });
  });

  group('SplitLayout accessibility gate', () {
    testWidgets(
      'keyboard and focus: Tab reaches the divider and shows its focus ring',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        final idle = _ring(tester);
        expect(idle.a, 0);
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
        expect(_ring(tester), isNot(isSameColorAs(idle)));
      },
    );

    testWidgets(
      'keyboard and focus: a mouse press after Tab hides the divider ring, '
      'and a key brings it back',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(_ring(tester).a, greaterThan(0));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.down(const Offset(100, 100));
        await mouse.up();
        await tester.pumpAndSettle();
        expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
        expect(_ring(tester).a, 0);

        await _press(tester, LogicalKeyboardKey.keyA);
        await tester.pumpAndSettle();
        expect(_ring(tester).a, greaterThan(0));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'keyboard and focus: a mouse drag on the divider after Tab leaves no '
      'ring',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(_ring(tester).a, greaterThan(0));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.down(tester.getCenter(_divider));
        await mouse.moveBy(const Offset(30, 0));
        await mouse.up();
        await tester.pumpAndSettle();
        expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
        expect(_ring(tester).a, 0);

        await _press(tester, LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(_ring(tester).a, greaterThan(0));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      "keyboard and focus: the divider builder's focused value follows the "
      'ring',
      (tester) async {
        _view(tester);
        final states = <SplitDividerState>[];
        await tester.pumpWidget(_split(dividerBuilder: _line(states)));
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(states.last.focused, isTrue);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.down(const Offset(100, 100));
        await mouse.up();
        await tester.pumpAndSettle();
        expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
        expect(states.last.focused, isFalse);

        await _press(tester, LogicalKeyboardKey.keyA);
        await tester.pumpAndSettle();
        expect(states.last.focused, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('target size: the hit area spans the platform '
        'minimum centered on the seam, and a drag beside the seam moves it', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
      expect(tester.getSize(_divider).width, minimum.width);
      expect(tester.getCenter(_divider).dx, 300);
      await tester.dragFrom(
        tester.getCenter(_divider) + const Offset(8, 0),
        const Offset(30, 0),
      );
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(330, 1));
    }, variant: TargetPlatformVariant.all());

    testWidgets(
      'color-only meaning: the focused divider shows the ring shape under '
      'high contrast',
      (tester) async {
        _view(tester);
        await tester.pumpWidget(_split(highContrast: true));
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(_ring(tester).a, greaterThan(0));
      },
    );

    testWidgets('keyboard and focus: the drag action completes by key alone', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      await tester.pumpWidget(_split(controller: controller));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      expect(_listWidth(tester), closeTo(500, 1));
      expect(notifies.single, 1);
    });

    testWidgets('theme look: the focus ring follows the theme', (tester) async {
      _view(tester);
      Future<Color> focusedRing(StratumThemeData theme) async {
        await tester.pumpWidget(_split(theme: theme));
        await _tab(tester);
        await tester.pumpAndSettle();
        return _ring(tester);
      }

      final light = await focusedRing(defaultThemeSet.light);
      await tester.pumpWidget(const SizedBox.shrink());
      final dark = await focusedRing(defaultThemeSet.dark!);
      expect(dark, isNot(isSameColorAs(light)));
    });

    testWidgets('the app-wide StratumFocusBorder style restyles the ring', (
      tester,
    ) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _split(
          componentParts: const {
            StratumFocusBorder: StratumFocusBorderStyle(
              color: WidgetStatePropertyAll(red),
            ),
          },
        ),
      );
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(_ring(tester), isSameColorAs(red));
    });

    testWidgets("one split's customStyle restyles its "
        'divider ring over the app-wide split style', (tester) async {
      _view(tester);
      const red = Color(0xFFFF0000);
      const green = Color(0xFF00FF00);
      await tester.pumpWidget(
        _split(
          componentParts: const {
            SplitLayout: SplitLayoutStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(green),
              ),
            ),
          },
          customStyle: const SplitLayoutStyle(
            focus: StratumFocusBorderStyle(color: WidgetStatePropertyAll(red)),
          ),
        ),
      );
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(_ring(tester), isSameColorAs(red));

      await tester.pumpWidget(
        _split(
          componentParts: const {
            SplitLayout: SplitLayoutStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(green),
              ),
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(_ring(tester), isSameColorAs(green));
    });

    testWidgets(
      "custom style: focus, the split style's one field, shows on the "
      'divider ring, and the ring width keeps the theme default',
      (tester) async {
        _view(tester);
        const red = Color(0xFFFF0000);
        await tester.pumpWidget(
          _split(
            customStyle: const SplitLayoutStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(red),
              ),
            ),
          ),
        );
        await _tab(tester);
        await tester.pumpAndSettle();
        expect(_ring(tester), isSameColorAs(red));
        final side =
            ((tester
                                .widget<DecoratedBox>(
                                  find
                                      .descendant(
                                        of: find.byType(StratumFocusBorder),
                                        matching: find.byType(DecoratedBox),
                                      )
                                      .first,
                                )
                                .decoration
                            as ShapeDecoration)
                        .shape
                    as RoundedRectangleBorder)
                .side;
        expect(side.width, fakeTheme.focus.outsideWidth);
      },
    );
  });

  group('SplitLayout presses near the seam', () {
    /// A list pane with a 20 px button at its end edge, inside the
    /// divider's hit band, over a vertical list that scrolls.
    Widget band({
      required VoidCallback onTap,
      required ScrollController scroll,
      bool resizable = true,
      SplitDividerBuilder? dividerBuilder = _noDivider,
    }) => _split(
      resizable: resizable,
      dividerBuilder: dividerBuilder,
      panes: [
        SplitPane(
          size: 300,
          min: 200,
          max: 500,
          child: Stack(
            children: [
              ListView(
                controller: scroll,
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 50, child: Text('Row $i')),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: GestureDetector(
                  onTap: onTap,
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: Text('List'),
                  ),
                ),
              ),
            ],
          ),
        ),
        _detail(),
      ],
    );

    double paneWidth(WidgetTester tester) =>
        tester.getSize(find.byType(ListView)).width;

    testWidgets('a tap on a pane button inside the hit band '
        'reaches the button', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var taps = 0;
      await tester.pumpWidget(band(onTap: () => taps++, scroll: scroll));
      await tester.tapAt(const Offset(290, 200));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(paneWidth(tester), 300);
    });

    testWidgets('a vertical drag inside the hit band scrolls '
        'the pane', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(band(onTap: () {}, scroll: scroll));
      await tester.dragFrom(const Offset(285, 300), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(paneWidth(tester), 300);
    });

    testWidgets('a horizontal drag inside the hit band '
        'resizes the panes', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(band(onTap: () {}, scroll: scroll));
      await tester.dragFrom(const Offset(290, 300), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(paneWidth(tester), closeTo(340, 1));
      expect(scroll.offset, 0);
    });

    testWidgets('with resizing off a painted divider takes no '
        'press', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var taps = 0;
      await tester.pumpWidget(
        band(
          onTap: () => taps++,
          scroll: scroll,
          resizable: false,
          dividerBuilder: (context, state) =>
              const ColoredBox(color: Color(0xFF000000)),
        ),
      );
      await tester.tapAt(const Offset(290, 200));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('a tap on a pane button inside the hit band reaches the '
        'button and shows the step buttons', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var taps = 0;
      await tester.pumpWidget(band(onTap: () => taps++, scroll: scroll));
      await tester.tapAt(const Offset(290, 200));
      await tester.pump();
      expect(taps, 1);
      expect(paneWidth(tester), 300);
      expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
    });

    testWidgets('a press on a pane button inside the hit band shows no '
        'dragging look on the divider', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final states = <SplitDividerState>[];
      var taps = 0;
      await tester.pumpWidget(
        band(
          onTap: () => taps++,
          scroll: scroll,
          dividerBuilder: _line(states),
        ),
      );
      final press = await tester.startGesture(const Offset(290, 200));
      await tester.pump();
      await press.up();
      await tester.pump();
      expect(taps, 1);
      expect(states.where((state) => state.dragging), isEmpty);
    });

    testWidgets('a vertical drag inside the hit band shows no step '
        'button', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(band(onTap: () {}, scroll: scroll));
      await tester.dragFrom(const Offset(285, 300), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('a touch that travels across the axis past the platform '
        'touch slop shows no step button', (tester) async {
      _view(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            gestureSettings: DeviceGestureSettings(touchSlop: 8),
          ),
          child: band(onTap: () {}, scroll: scroll),
        ),
      );
      final touch = await tester.createGesture();
      await touch.down(const Offset(285, 300));
      await touch.moveBy(const Offset(0, -12));
      await touch.up();
      await tester.pumpAndSettle();
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });
  });

  group('SplitLayout step buttons', () {
    testWidgets('pointer and drag: a tap on the divider shows two step '
        'buttons on the seam at once', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      await _tapSeam(tester);
      final left = tester.getCenter(_step(PhosphorIconsRegular.caretLeft));
      final right = tester.getCenter(_step(PhosphorIconsRegular.caretRight));
      expect(left.dx, lessThan(300));
      expect(right.dx, greaterThan(300));
      expect(left.dy, 200);
      expect(right.dy, 200);
      await tester.pumpAndSettle();
      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byWidgetPredicate(
                (widget) => widget is SplitStepButtons && widget.shown,
              ),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, 1);
    });

    testWidgets('pointer and drag: a primary mouse click on the divider shows '
        'the step buttons, and a double click resets', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      final seam = tester.getCenter(_divider) + const Offset(0, 120);
      await mouse.down(seam);
      await mouse.up();
      await tester.pump();
      expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
      await tester.pump(kDoubleTapTimeout);
      await _press(tester, LogicalKeyboardKey.end);
      expect(_listWidth(tester), closeTo(500, 1));
      final widened = tester.getCenter(_divider) + const Offset(0, 120);
      await mouse.down(widened);
      await mouse.up();
      await tester.pump(kDoubleTapMinTime);
      await mouse.down(widened);
      await mouse.up();
      await tester.pump();
      expect(_listWidth(tester), closeTo(300, 1));
    });

    testWidgets('a tap on a vertical divider shows up and down step '
        'buttons', (tester) async {
      _view(tester, const Size(400, 1000));
      await tester.pumpWidget(_split(axis: Axis.vertical));
      await _tapSeam(tester);
      final seam = tester.getCenter(_divider);
      final up = tester.getCenter(_step(PhosphorIconsRegular.caretUp));
      final down = tester.getCenter(_step(PhosphorIconsRegular.caretDown));
      expect(up.dy, lessThan(seam.dy));
      expect(down.dy, greaterThan(seam.dy));
      expect(up.dx, 200);
      expect(down.dx, 200);
    });

    testWidgets('under right-to-left text the step buttons still point by '
        'screen direction', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(direction: TextDirection.rtl));
      await _tapSeam(tester);
      final seam = tester.getCenter(_divider).dx;
      expect(
        tester.getCenter(_step(PhosphorIconsRegular.caretLeft)).dx,
        lessThan(seam),
      );
      expect(
        tester.getCenter(_step(PhosphorIconsRegular.caretRight)).dx,
        greaterThan(seam),
      );
    });

    testWidgets('keyboard and focus: the step buttons add no Tab stop', (
      tester,
    ) async {
      _view(tester);
      final list = FocusNode();
      final detail = FocusNode();
      addTearDown(list.dispose);
      addTearDown(detail.dispose);
      await tester.pumpWidget(
        _split(
          panes: [
            _list(node: list),
            _detail(node: detail),
          ],
        ),
      );
      await _tapSeam(tester);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
      expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
      await _tab(tester);
      expect(detail.hasPrimaryFocus, isTrue);
    });

    testWidgets('screen reader: the step buttons add no node and the '
        'divider stays one slider', (tester) async {
      final handle = tester.ensureSemantics();
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
      expect(find.semantics.byFlag(SemanticsFlag.isSlider), findsOneWidget);
      expect(find.semantics.byFlag(SemanticsFlag.isButton), findsNothing);
      handle.dispose();
    });

    testWidgets('target size: each step button meets the platform size', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
      for (final icon in [
        PhosphorIconsRegular.caretLeft,
        PhosphorIconsRegular.caretRight,
      ]) {
        final size = tester.getSize(_stepButton(icon));
        expect(size.width, greaterThanOrEqualTo(minimum.width));
        expect(size.height, greaterThanOrEqualTo(minimum.height));
      }
    }, variant: TargetPlatformVariant.all());

    testWidgets('reduced motion: the step buttons fade in with no move or '
        'resize', (tester) async {
      _view(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(
            reduceMotion: true,
            disableAnimations: true,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(_split(theme: defaultThemeSet.light));
      await _tapSeam(tester);
      final left = tester.getRect(_stepButton(PhosphorIconsRegular.caretLeft));
      final right = tester.getRect(
        _stepButton(PhosphorIconsRegular.caretRight),
      );
      await tester.pump(const Duration(milliseconds: 1));
      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(SplitStepButtons),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, lessThan(1));
      await tester.pumpAndSettle();
      expect(fade.opacity.value, 1);
      expect(tester.getRect(_stepButton(PhosphorIconsRegular.caretLeft)), left);
      expect(
        tester.getRect(_stepButton(PhosphorIconsRegular.caretRight)),
        right,
      );
    });

    testWidgets('theme look: the step button fill follows the theme', (
      tester,
    ) async {
      Future<Color?> fill(StratumThemeData theme) async {
        await tester.pumpWidget(
          KeyedSubtree(
            key: ObjectKey(theme),
            child: _split(theme: theme),
          ),
        );
        await _tapSeam(tester);
        return tester
            .widget<ContainerLayout>(
              _stepButton(PhosphorIconsRegular.caretLeft),
            )
            .style!
            .backgroundColor;
      }

      _view(tester);
      final light = await fill(defaultThemeSet.light);
      final dark = await fill(defaultThemeSet.dark!);
      expect(light, isNotNull);
      expect(dark, isNot(light));
    });

    testWidgets('a drag along the axis on the divider shows no step '
        'button', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await tester.dragFrom(tester.getCenter(_divider), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(340, 1));
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('a mouse drag of 10 px along the axis resizes and shows no '
        'step button', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.down(tester.getCenter(_divider));
      await mouse.moveBy(const Offset(10, 0));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(310, 1));
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('a secondary-button click on the divider shows no step '
        'button', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      addTearDown(mouse.removePointer);
      await mouse.down(tester.getCenter(_divider));
      await mouse.up();
      await tester.pump();
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('a tap on a focusable pane control inside the hit band keeps '
        'its focus and shows no step button', (tester) async {
      _view(tester);
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _split(
          panes: [
            SplitPane(
              size: 300,
              min: 200,
              max: 500,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Focus(
                  focusNode: node,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: node.requestFocus,
                    child: const SizedBox(width: 20, height: 20),
                  ),
                ),
              ),
            ),
            _detail(),
          ],
        ),
      );
      await tester.tapAt(const Offset(290, 200));
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
    });

    testWidgets('a long press on a pane control inside the hit band that '
        'takes focus as it lifts shows no step button', (tester) async {
      _view(tester);
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _split(
          panes: [
            SplitPane(
              size: 300,
              min: 200,
              max: 500,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Focus(
                  focusNode: node,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onLongPressUp: node.requestFocus,
                    child: const SizedBox(width: 20, height: 20),
                  ),
                ),
              ),
            ),
            _detail(),
          ],
        ),
      );
      final press = await tester.startGesture(const Offset(290, 200));
      await tester.pump(const Duration(milliseconds: 700));
      await press.up();
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('a tap on a pane button that takes no focus inside the hit '
        'band keeps a focused field focused and shows the step buttons', (
      tester,
    ) async {
      _view(tester);
      final field = FocusNode();
      addTearDown(field.dispose);
      var taps = 0;
      await tester.pumpWidget(
        _split(
          panes: [
            SplitPane(
              size: 300,
              min: 200,
              max: 500,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: const SizedBox(width: 20, height: 20),
                ),
              ),
            ),
            _detail(node: field),
          ],
        ),
      );
      field.requestFocus();
      await tester.pump();
      await tester.tapAt(const Offset(290, 200));
      await tester.pump();
      expect(taps, 1);
      expect(field.hasPrimaryFocus, isTrue);
      expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
    });

    testWidgets('a second tap on a focused field inside the hit band keeps '
        'it focused', (tester) async {
      _view(tester);
      final field = FocusNode();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        _split(
          panes: [
            SplitPane(
              size: 300,
              min: 200,
              max: 500,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Focus(
                  focusNode: field,
                  // As a text field does, it asks for focus only without it.
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (!field.hasFocus) field.requestFocus();
                    },
                    child: const SizedBox(width: 20, height: 20),
                  ),
                ),
              ),
            ),
            _detail(),
          ],
        ),
      );
      await tester.tapAt(const Offset(290, 200));
      await tester.pump(kDoubleTapMinTime);
      expect(field.hasPrimaryFocus, isTrue);
      await tester.tapAt(const Offset(290, 200));
      await tester.pump();
      expect(field.hasPrimaryFocus, isTrue);
    });

    group('under a tap handler around the split', () {
      testWidgets('a seam tap shows the step buttons, focuses the divider, '
          'and takes the tap from the handler', (tester) async {
        _view(tester);
        final detail = FocusNode();
        addTearDown(detail.dispose);
        var outerTaps = 0;
        await tester.pumpWidget(
          _split(
            panes: [
              _list(),
              _detail(node: detail),
            ],
            onOuterTap: () {
              outerTaps++;
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
        );
        detail.requestFocus();
        await tester.pump();
        await _tapSeam(tester);
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
        expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
        expect(_dividerNode(tester).hasPrimaryFocus, isTrue);
        expect(outerTaps, 0);
      });

      testWidgets('a seam double tap returns the panes to their own sizes', (
        tester,
      ) async {
        _view(tester);
        await tester.pumpWidget(_split(onOuterTap: () {}));
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        expect(_listWidth(tester), closeTo(500, 1));
        final at = tester.getCenter(_divider) + const Offset(0, 120);
        await tester.tapAt(at);
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(at);
        await tester.pump();
        expect(_listWidth(tester), closeTo(300, 1));
      });
    });

    group('taps on pane controls inside the hit band', () {
      /// [child], a Tab stop of its own when [node] is set.
      Widget control(FocusNode? node, Widget child) =>
          node == null ? child : Focus(focusNode: node, child: child);

      /// A list pane with a 20 px button at its end edge, at each of [tops],
      /// that counts its taps in [taps] and takes focus on one when [node]
      /// is set, under a tap handler that runs [onOuterTap] when it is set.
      Widget controls({
        required List<double> tops,
        required List<int> taps,
        FocusNode? node,
        VoidCallback? onOuterTap,
      }) => _split(
        onOuterTap: onOuterTap,
        panes: [
          SplitPane(
            size: 300,
            min: 200,
            max: 500,
            child: Stack(
              children: [
                const Positioned.fill(child: Text('List')),
                for (final top in tops)
                  PositionedDirectional(
                    end: 0,
                    top: top,
                    child: control(
                      node,
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          taps[0]++;
                          node?.requestFocus();
                        },
                        child: const SizedBox(width: 20, height: 20),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _detail(),
        ],
      );

      /// Drags the divider out to the list pane's largest, 500 px, so a reset
      /// shows.
      Future<void> widen(WidgetTester tester) async {
        await tester.dragFrom(const Offset(300, 350), const Offset(200, 0));
        await tester.pumpAndSettle();
        expect(_listWidth(tester), closeTo(500, 1));
      }

      testWidgets('a double click on a text-field-like control resets '
          'nothing and reaches the control twice', (tester) async {
        _view(tester);
        final taps = [0];
        final node = FocusNode();
        addTearDown(node.dispose);
        await tester.pumpWidget(controls(tops: [190], taps: taps, node: node));
        await widen(tester);
        await tester.tapAt(const Offset(490, 200));
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(const Offset(490, 200));
        await tester.pump();
        expect(taps.single, 2);
        expect(_listWidth(tester), closeTo(500, 1));
      });

      testWidgets('under a tap handler around the split a double click on a '
          'control resets nothing and reaches the control twice', (
        tester,
      ) async {
        _view(tester);
        final taps = [0];
        var outerTaps = 0;
        final node = FocusNode();
        addTearDown(node.dispose);
        await tester.pumpWidget(
          controls(
            tops: [190],
            taps: taps,
            node: node,
            onOuterTap: () => outerTaps++,
          ),
        );
        await widen(tester);
        await tester.tapAt(const Offset(490, 200));
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(const Offset(490, 200));
        await tester.pump();
        expect(taps.single, 2);
        expect(outerTaps, 0);
        expect(_listWidth(tester), closeTo(500, 1));
      });

      testWidgets('two taps on two controls 60 px apart reset nothing', (
        tester,
      ) async {
        _view(tester);
        final taps = [0];
        await tester.pumpWidget(controls(tops: [90, 150], taps: taps));
        await widen(tester);
        await tester.tapAt(const Offset(490, 100));
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(const Offset(490, 160));
        await tester.pump();
        expect(taps.single, 2);
        expect(_listWidth(tester), closeTo(500, 1));
      });

      testWidgets('a second tap on a control that the step buttons now cover '
          'steps and does not reset', (tester) async {
        _view(tester);
        final taps = [0];
        await tester.pumpWidget(controls(tops: [190], taps: taps));
        await widen(tester);
        await tester.tapAt(const Offset(490, 200));
        await tester.pump(kDoubleTapMinTime);
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
        await tester.tapAt(const Offset(490, 200));
        await tester.pump();
        expect(taps.single, 1);
        expect(_listWidth(tester), closeTo(484, 1));
      });

      testWidgets('a tap on the seam after a tap on a control is a first '
          'tap, not the second of a double tap', (tester) async {
        _view(tester);
        final taps = [0];
        await tester.pumpWidget(controls(tops: [90], taps: taps));
        await widen(tester);
        await tester.tapAt(const Offset(500, 300));
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(const Offset(490, 100));
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(const Offset(500, 300));
        await tester.pump();
        expect(taps.single, 1);
        expect(_listWidth(tester), closeTo(500, 1));
      });
    });

    testWidgets(
      'pointer and drag: a tap on a step button moves the divider one '
      'arrow-key step and notifies once',
      (tester) async {
        _view(tester);
        final notifies = [0];
        await tester.pumpWidget(_split(controller: _counted(notifies)));
        await _tapSeam(tester);
        await tester.pump(kDoubleTapTimeout);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
        await tester.pump();
        expect(_listWidth(tester), closeTo(316, 1));
        expect(notifies.single, 1);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretLeft));
        await tester.pump();
        expect(_listWidth(tester), closeTo(300, 1));
        expect(notifies.single, 2);
      },
    );

    testWidgets('pointer and drag: a tap on a vertical step button moves the '
        'divider one step along the axis', (tester) async {
      _view(tester, const Size(400, 1000));
      await tester.pumpWidget(_split(axis: Axis.vertical));
      await _tapSeam(tester);
      await tester.pump(kDoubleTapTimeout);
      final seam = tester.getCenter(_divider).dy;
      await tester.tap(_stepButton(PhosphorIconsRegular.caretDown));
      await tester.pump();
      expect(tester.getCenter(_divider).dy, closeTo(seam + 16, 1));
      await tester.tap(_stepButton(PhosphorIconsRegular.caretUp));
      await tester.pump();
      expect(tester.getCenter(_divider).dy, closeTo(seam, 1));
    });

    testWidgets('pointer and drag: under right-to-left text a vertical split '
        'still steps by screen direction', (tester) async {
      _view(tester, const Size(400, 1000));
      await tester.pumpWidget(
        _split(axis: Axis.vertical, direction: TextDirection.rtl),
      );
      await _tapSeam(tester);
      await tester.pump(kDoubleTapTimeout);
      final seam = tester.getCenter(_divider).dy;
      await tester.tap(_stepButton(PhosphorIconsRegular.caretDown));
      await tester.pump();
      expect(tester.getCenter(_divider).dy, closeTo(seam + 16, 1));
      await tester.tap(_stepButton(PhosphorIconsRegular.caretUp));
      await tester.pump();
      expect(tester.getCenter(_divider).dy, closeTo(seam, 1));
    });

    testWidgets('under right-to-left text the right step button moves the '
        'divider right on screen', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(direction: TextDirection.rtl));
      await _tapSeam(tester);
      await tester.pump(kDoubleTapTimeout);
      final seam = tester.getCenter(_divider).dx;
      await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
      await tester.pump();
      expect(tester.getCenter(_divider).dx, closeTo(seam + 16, 1));
      await tester.tap(_stepButton(PhosphorIconsRegular.caretLeft));
      await tester.pump();
      expect(tester.getCenter(_divider).dx, closeTo(seam, 1));
    });

    testWidgets("pointer and drag: at the start pane's largest width the step "
        'button toward it is disabled and takes no tap', (tester) async {
      _view(tester);
      final notifies = [0];
      await tester.pumpWidget(_split(controller: _counted(notifies)));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      final before = notifies.single;
      expect(_listWidth(tester), closeTo(500, 1));
      await _tapSeam(tester);
      await tester.pump(kDoubleTapTimeout);
      ContainerLayout button(IconData icon) =>
          tester.widget<ContainerLayout>(_stepButton(icon));
      expect(
        button(PhosphorIconsRegular.caretRight).interaction!.disabled,
        isTrue,
      );
      expect(
        button(PhosphorIconsRegular.caretLeft).interaction!.disabled,
        isFalse,
      );
      await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
      await tester.pump();
      expect(_listWidth(tester), closeTo(500, 1));
      expect(notifies.single, before);
    });

    for (final (name, direction, axis, toward, away) in [
      (
        'right-to-left',
        TextDirection.rtl,
        Axis.horizontal,
        PhosphorIconsRegular.caretLeft,
        PhosphorIconsRegular.caretRight,
      ),
      (
        'vertical',
        TextDirection.ltr,
        Axis.vertical,
        PhosphorIconsRegular.caretDown,
        PhosphorIconsRegular.caretUp,
      ),
    ]) {
      testWidgets('pointer and drag: at the start pane limit the step button '
          'toward it is disabled, $name', (tester) async {
        _view(
          tester,
          axis == Axis.vertical ? const Size(400, 1000) : const Size(1000, 400),
        );
        await tester.pumpWidget(_split(direction: direction, axis: axis));
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        await _tapSeam(tester);
        ContainerLayout button(IconData icon) =>
            tester.widget<ContainerLayout>(_stepButton(icon));
        expect(button(toward).interaction!.disabled, isTrue);
        expect(button(away).interaction!.disabled, isFalse);
      });
    }

    testWidgets('a seam closer than half the buttons to the split edge keeps '
        'both step buttons inside the split and tappable', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _split(
          panes: [
            SplitPane(size: 20, child: _pane('List')),
            _detail(),
          ],
        ),
      );
      await tester.tapAt(const Offset(20, 300));
      await tester.pump(kDoubleTapTimeout);
      final narrower = tester.getRect(
        _stepButton(PhosphorIconsRegular.caretLeft),
      );
      expect(narrower.left, greaterThanOrEqualTo(0));
      await tester.tapAt(narrower.center);
      await tester.pump();
      expect(_listWidth(tester), closeTo(4, 1));
    });

    testWidgets('the shown step buttons fade out, not vanish in one frame, '
        'when resizing turns off', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      await tester.pumpAndSettle();
      await tester.pumpWidget(_split(resizable: false));
      expect(find.byType(SplitStepButtons), findsOneWidget);
      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(SplitStepButtons),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(fade.opacity.value, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(fade.opacity.value, 0);
    });

    testWidgets('color-only meaning: a disabled step button shows the tap '
        "surface's disabled look under high contrast", (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(highContrast: true));
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      await _tapSeam(tester);
      final colors = <IconData, List<Color>>{};
      for (final icon in [
        PhosphorIconsRegular.caretLeft,
        PhosphorIconsRegular.caretRight,
      ]) {
        final painted = <Color>[];
        expect(
          tester.renderObject(_stepButton(icon)),
          paints..everything((method, arguments) {
            painted.addAll(arguments.whereType<Paint>().map((p) => p.color));
            return true;
          }),
        );
        colors[icon] = painted;
      }
      expect(
        colors[PhosphorIconsRegular.caretRight],
        isNot(colors[PhosphorIconsRegular.caretLeft]),
      );
    });

    testWidgets('mouse cursor: a mouse over a disabled step button shows the '
        'forbidden cursor, and over an enabled one the tap cursor', (
      tester,
    ) async {
      _view(tester);
      final plain = await plainInkWellCursor(tester, themedHost);
      await tester.pumpWidget(_split());
      await _tab(tester);
      await _press(tester, LogicalKeyboardKey.end);
      await _tapSeam(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(
        location: tester.getCenter(
          _stepButton(PhosphorIconsRegular.caretRight),
        ),
      );
      await tester.pump();
      // A test mouse is device 1.
      MouseCursor? cursor() =>
          tester.binding.mouseTracker.debugDeviceActiveCursor(1);
      expect(cursor(), SystemMouseCursors.forbidden);
      await mouse.moveTo(
        tester.getCenter(_stepButton(PhosphorIconsRegular.caretLeft)),
      );
      await tester.pump();
      expect(cursor(), plain);
    });

    testWidgets('with resizing off a tap or a double tap on the seam shows '
        'no step button', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(resizable: false));
      const seam = Offset(300, 200);
      await tester.tapAt(seam);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(seam);
      await tester.pump();
      expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
      expect(_step(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('the step buttons hide when the divider loses focus', (
      tester,
    ) async {
      _view(tester);
      final list = FocusNode();
      final detail = FocusNode();
      addTearDown(list.dispose);
      addTearDown(detail.dispose);
      await tester.pumpWidget(
        _split(
          panes: [
            _list(node: list),
            _detail(node: detail),
          ],
        ),
      );
      await _tapSeam(tester);
      await tester.pumpAndSettle();
      expect(_stepsOpacity(tester), 1);
      await _tab(tester);
      await tester.pumpAndSettle();
      expect(detail.hasPrimaryFocus, isTrue);
      expect(_stepsOpacity(tester), 0);
      await tester.tapAt(
        tester.getCenter(find.byType(SplitStepButtons)) + const Offset(-24, 0),
      );
      await tester.pump();
      expect(_listWidth(tester), closeTo(300, 1));
    });

    testWidgets('a tap outside the divider and its buttons hides them', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      await tester.pumpAndSettle();
      expect(_stepsOpacity(tester), 1);
      await tester.tapAt(const Offset(700, 200));
      await tester.pumpAndSettle();
      expect(_stepsOpacity(tester), 0);
    });

    testWidgets('a tap on a step button keeps the step buttons shown', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      await tester.pump(kDoubleTapTimeout);
      await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
      await tester.pumpAndSettle();
      expect(_stepsOpacity(tester), 1);
    });

    testWidgets('a drag on the divider hides the step buttons', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      await tester.pumpAndSettle();
      await tester.dragFrom(
        tester.getCenter(_divider) + const Offset(0, 120),
        const Offset(30, 0),
      );
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(330, 1));
      expect(_stepsOpacity(tester), 0);
    });

    testWidgets('turning resizing off hides the step buttons', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      await tester.pumpAndSettle();
      await tester.pumpWidget(_split(resizable: false));
      await tester.pumpAndSettle();
      expect(_stepsOpacity(tester), 0);
      await tester.pumpWidget(_split());
      await tester.pumpAndSettle();
      expect(_stepsOpacity(tester), 0);
    });

    testWidgets('the arrow keys move the divider while the step buttons '
        'show', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await _tapSeam(tester);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(316, 1));
      expect(_stepsOpacity(tester), 1);
    });

    group('a double tap', () {
      /// Taps [at] twice, the second tap [gap] after the first.
      Future<void> doubleTap(
        WidgetTester tester,
        Offset at, {
        Duration gap = kDoubleTapMinTime,
      }) async {
        await tester.tapAt(at);
        await tester.pump(gap);
        await tester.tapAt(at);
        await tester.pump();
      }

      testWidgets('pointer and drag: a double tap on the divider returns the '
          'panes to their own sizes and notifies once', (tester) async {
        _view(tester);
        final notifies = [0];
        final controller = _counted(notifies);
        await tester.pumpWidget(_split(controller: controller));
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        expect(_listWidth(tester), closeTo(500, 1));
        expect(notifies.single, 1);
        await doubleTap(
          tester,
          tester.getCenter(_divider) + const Offset(0, 120),
        );
        expect(_listWidth(tester), closeTo(300, 1));
        expect(notifies.single, 2);
        expect(controller.fractions![0], isNull);
        expect(controller.fractions![1], isNotNull);
      });

      testWidgets("a double tap at the seam's middle resets with no step", (
        tester,
      ) async {
        _view(tester);
        final controller = _counted([0]);
        await tester.pumpWidget(_split(controller: controller));
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_listWidth(tester), closeTo(316, 1));
        final seam = tester.getCenter(_divider);
        await tester.tapAt(seam);
        await tester.pump(kDoubleTapMinTime);
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
        expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
        await tester.tapAt(seam);
        await tester.pump();
        expect(_listWidth(tester), closeTo(300, 1));
        expect(controller.fractions![0], isNull);
      });

      testWidgets('a mouse double click on a step button whose up lands a few '
          'pixels from its down resets with no step', (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        await _tapSeam(tester);
        await tester.pump(kDoubleTapMinTime);
        final mouse = await tester.startGesture(
          tester.getCenter(_stepButton(PhosphorIconsRegular.caretRight)),
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveBy(const Offset(8, 0));
        await mouse.up();
        await tester.pump();
        expect(_listWidth(tester), closeTo(300, 1));
      });

      testWidgets('a touch released past the platform touch slop from its down '
          'on a step button neither resets nor steps', (tester) async {
        _view(tester);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              gestureSettings: DeviceGestureSettings(touchSlop: 8),
            ),
            child: _split(),
          ),
        );
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        await _tapSeam(tester);
        await tester.pump(kDoubleTapMinTime);
        final touch = await tester.startGesture(
          tester.getCenter(_stepButton(PhosphorIconsRegular.caretRight)),
        );
        await touch.moveBy(const Offset(12, 0));
        await touch.up();
        await tester.pump();
        expect(_listWidth(tester), closeTo(316, 1));
      });

      testWidgets('turning resizing off between a step button press that '
          'closes a double tap and its lift resets nothing', (tester) async {
        _view(tester);
        final controller = _counted([0]);
        await tester.pumpWidget(_split(controller: controller));
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        await _tapSeam(tester);
        await tester.pump(kDoubleTapMinTime);
        final press = await tester.startGesture(
          tester.getCenter(_stepButton(PhosphorIconsRegular.caretRight)),
        );
        await tester.pumpWidget(
          _split(controller: controller, resizable: false),
        );
        await press.up();
        await tester.pumpAndSettle();
        expect(_listWidth(tester), closeTo(316, 1));
        expect(controller.fractions![0], isNotNull);
        // The disabled button's tap surface waits out an unsettled press.
        await tester.pump(kDoubleTapTimeout);
      });

      testWidgets('a double tap closed on a step button resets and leaves '
          'the next button tap to step', (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        await doubleTap(tester, tester.getCenter(_divider));
        await tester.pump(kDoubleTapTimeout);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
        await tester.pump();
        expect(_listWidth(tester), closeTo(316, 1));
      });

      testWidgets('a double tap at the default size notifies nothing', (
        tester,
      ) async {
        _view(tester);
        final notifies = [0];
        await tester.pumpWidget(_split(controller: _counted(notifies)));
        await doubleTap(
          tester,
          tester.getCenter(_divider) + const Offset(0, 120),
        );
        expect(_listWidth(tester), closeTo(300, 1));
        expect(notifies.single, 0);
      });

      testWidgets('two taps further apart than the double-tap timeout show '
          'the buttons and reset nothing', (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        await doubleTap(
          tester,
          tester.getCenter(_divider) + const Offset(0, 120),
          gap: kDoubleTapTimeout + const Duration(milliseconds: 50),
        );
        expect(_listWidth(tester), closeTo(500, 1));
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      });

      testWidgets(
        'a second press that comes down inside the double-tap timeout '
        'and lifts after it still resets',
        (tester) async {
          _view(tester);
          await tester.pumpWidget(_split());
          await _tab(tester);
          await _press(tester, LogicalKeyboardKey.end);
          final at = tester.getCenter(_divider) + const Offset(0, 120);
          await tester.tapAt(at);
          await tester.pump(
            kDoubleTapTimeout - const Duration(milliseconds: 50),
          );
          final press = await tester.startGesture(at);
          await tester.pump(const Duration(milliseconds: 80));
          await press.up();
          await tester.pump();
          expect(_listWidth(tester), closeTo(300, 1));
        },
      );

      testWidgets(
        'a second press under the double-tap minimum time is a bounce '
        'that resets nothing',
        (tester) async {
          _view(tester);
          await tester.pumpWidget(_split());
          await _tab(tester);
          await _press(tester, LogicalKeyboardKey.end);
          await doubleTap(
            tester,
            tester.getCenter(_divider) + const Offset(0, 120),
            gap: const Duration(milliseconds: 10),
          );
          expect(_listWidth(tester), closeTo(500, 1));
          expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
        },
      );

      testWidgets('a seam tap that the pane set or resizing ends is forgotten, '
          'so a tap soon after is a first tap', (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        final at = tester.getCenter(_divider) + const Offset(0, 120);
        await tester.tapAt(at);
        await tester.pump(kDoubleTapMinTime);
        await tester.pumpWidget(_split(resizable: false));
        await tester.pump(kDoubleTapMinTime);
        await tester.pumpWidget(_split());
        await tester.tapAt(at);
        await tester.pump();
        expect(_listWidth(tester), closeTo(500, 1));
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      });

      testWidgets('a click on a step button soon after a click on the seam '
          'resets, as the second tap of a double tap', (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_listWidth(tester), closeTo(316, 1));
        await _tapSeam(tester);
        await tester.pump(kDoubleTapMinTime);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
        await tester.pump();
        expect(_listWidth(tester), closeTo(300, 1));
      });

      testWidgets('a third tap at the seam steps once the second reset', (
        tester,
      ) async {
        _view(tester);
        await tester.pumpWidget(_split());
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        await doubleTap(tester, tester.getCenter(_divider));
        expect(_listWidth(tester), closeTo(300, 1));
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(tester.getCenter(_divider));
        await tester.pump();
        expect(_listWidth(tester), closeTo(316, 1));
      });

      testWidgets('with the end pane primary a double tap returns the end '
          'pane to its own size', (tester) async {
        _view(tester);
        final controller = _counted([0]);
        await tester.pumpWidget(
          _split(endPrimary: true, controller: controller),
        );
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.end);
        expect(_listWidth(tester), closeTo(200, 1));
        await doubleTap(
          tester,
          tester.getCenter(_divider) + const Offset(0, 120),
        );
        expect(_listWidth(tester), closeTo(300, 1));
        expect(controller.fractions![0], isNotNull);
        expect(controller.fractions![1], isNull);
      });
    });

    group('with three panes', () {
      Widget three({bool first = true}) => _split(
        panes: [
          if (first)
            SplitPane(size: 250, min: 100, child: _pane('A'))
          else
            null,
          SplitPane(size: 250, min: 100, child: _pane('B')),
          SplitPane(flex: 1, min: 100, child: _pane('C')),
        ],
      );

      testWidgets('shown step buttons hide when a pane is removed and the '
          'dividers renumber', (tester) async {
        _view(tester);
        await tester.pumpWidget(three());
        await tester.tapAt(tester.getCenter(_divider.first));
        await tester.pump();
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
        await tester.pumpWidget(three(first: false));
        await tester.pumpAndSettle();
        expect(_step(PhosphorIconsRegular.caretLeft), findsNothing);
        expect(_stepsOpacity(tester), 0);
      });

      testWidgets('only the divider whose buttons show holds step '
          'callbacks', (tester) async {
        _view(tester);
        await tester.pumpWidget(three());
        await tester.tapAt(tester.getCenter(_divider.first));
        await tester.pump();
        final buttons = tester
            .widgetList<SplitStepButtons>(find.byType(SplitStepButtons))
            .toList();
        expect(buttons, hasLength(2));
        expect(buttons[0].shown, isTrue);
        expect(buttons[0].onBackward, isNotNull);
        expect(buttons[0].onForward, isNotNull);
        expect(buttons[1].shown, isFalse);
        expect(buttons[1].onBackward, isNull);
        expect(buttons[1].onForward, isNull);
      });

      testWidgets('a hidden divider keeps its step callbacks while it '
          'fades out', (tester) async {
        _view(tester);
        await tester.pumpWidget(three());
        await tester.tapAt(tester.getCenter(_divider.first));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(900, 200));
        await tester.pump();
        final first = tester.widget<SplitStepButtons>(
          find.byType(SplitStepButtons).first,
        );
        expect(first.shown, isFalse);
        expect(_stepsOpacity(tester), greaterThan(0));
        expect(first.onBackward, isNotNull);
        expect(first.onForward, isNotNull);
      });

      testWidgets("a tap on a second divider hides the first divider's "
          "step buttons and shows the second's", (tester) async {
        _view(tester);
        await tester.pumpWidget(three());
        await tester.tapAt(tester.getCenter(_divider.first));
        await tester.pumpAndSettle();
        await tester.tapAt(tester.getCenter(_divider.last));
        await tester.pumpAndSettle();
        expect(_stepsOpacity(tester, 0), 0);
        expect(_stepsOpacity(tester, 1), 1);
      });

      double paneWidth(WidgetTester tester, String label) =>
          tester.getSize(find.text(label)).width;

      testWidgets('a step tap and a double tap on the second divider move '
          'and reset its panes', (tester) async {
        _view(tester);
        final controller = _counted([0]);
        await tester.pumpWidget(
          _split(
            controller: controller,
            panes: [
              SplitPane(size: 250, min: 100, child: _pane('A')),
              SplitPane(size: 250, min: 100, child: _pane('B')),
              SplitPane(flex: 1, min: 100, child: _pane('C')),
            ],
          ),
        );
        await tester.tapAt(tester.getCenter(_divider.last));
        await tester.pump(kDoubleTapTimeout);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
        await tester.pump();
        expect(paneWidth(tester, 'A'), closeTo(250, 1));
        expect(paneWidth(tester, 'B'), closeTo(266, 1));
        await tester.tapAt(const Offset(900, 200));
        await tester.pumpAndSettle();
        final seam = tester.getCenter(_divider.last) + const Offset(0, 120);
        await tester.tapAt(seam);
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(seam);
        await tester.pump();
        expect(paneWidth(tester, 'B'), closeTo(250, 1));
        expect(controller.fractions![1], isNull);
      });

      testWidgets('a double tap resets the pane before the divider when a '
          'pane further start is hidden', (tester) async {
        _view(tester);
        final controller = _counted([0]);
        await tester.pumpWidget(
          _split(
            controller: controller,
            panes: [
              null,
              SplitPane(size: 250, min: 100, child: _pane('B')),
              SplitPane(flex: 1, min: 100, child: _pane('C')),
            ],
          ),
        );
        await tester.tapAt(tester.getCenter(_divider));
        await tester.pump(kDoubleTapTimeout);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
        await tester.pump();
        expect(paneWidth(tester, 'B'), closeTo(266, 1));
        expect(controller.fractions![1], isNotNull);
        await tester.tapAt(const Offset(900, 200));
        await tester.pumpAndSettle();
        final seam = tester.getCenter(_divider) + const Offset(0, 120);
        await tester.tapAt(seam);
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(seam);
        await tester.pump();
        expect(paneWidth(tester, 'B'), closeTo(250, 1));
        expect(controller.fractions![1], isNull);
      });

      testWidgets('taps on the first divider, then twice on the second '
          'inside one window reset only the second', (tester) async {
        _view(tester);
        final notifies = [0];
        await tester.pumpWidget(
          _split(
            controller: _counted(notifies),
            panes: [
              SplitPane(size: 250, min: 100, child: _pane('A')),
              SplitPane(size: 250, min: 100, child: _pane('B')),
              SplitPane(flex: 1, min: 100, child: _pane('C')),
            ],
          ),
        );
        await tester.tapAt(tester.getCenter(_divider.last));
        await tester.pump(kDoubleTapTimeout);
        await tester.tap(_stepButton(PhosphorIconsRegular.caretRight));
        await tester.pump();
        await tester.tapAt(const Offset(900, 200));
        await tester.pumpAndSettle();
        final first = tester.getCenter(_divider.first) + const Offset(0, 120);
        final second = tester.getCenter(_divider.last) + const Offset(0, 120);
        final before = notifies.single;
        const gap = Duration(milliseconds: 50);
        await tester.tapAt(first);
        await tester.pump(gap);
        await tester.tapAt(second);
        await tester.pump(gap);
        expect(paneWidth(tester, 'B'), closeTo(266, 1));
        expect(notifies.single, before);
        await tester.tapAt(second);
        await tester.pump();
        expect(paneWidth(tester, 'B'), closeTo(250, 1));
        expect(paneWidth(tester, 'A'), closeTo(250, 1));
        expect(notifies.single, before + 1);
      });

      testWidgets("a double tap where two seams' hit bands overlap resets "
          'the pane of the nearer divider', (tester) async {
        _view(tester);
        final controller = _counted([0]);
        await tester.pumpWidget(
          _split(
            controller: controller,
            panes: [
              SplitPane(size: 250, min: 100, child: _pane('A')),
              SplitPane(size: 40, min: 20, child: _pane('B')),
              SplitPane(flex: 1, min: 100, child: _pane('C')),
            ],
          ),
        );
        await _tab(tester);
        await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(paneWidth(tester, 'A'), closeTo(266, 1));
        expect(paneWidth(tester, 'B'), closeTo(24, 1));
        // Six pixels past the first seam, inside the second seam's band too.
        const at = Offset(272, 320);
        await tester.tapAt(at);
        await tester.pump(kDoubleTapMinTime);
        await tester.tapAt(at);
        await tester.pump();
        expect(paneWidth(tester, 'A'), closeTo(250, 1));
        expect(controller.fractions![0], isNull);
      });
    });

    for (final (name, wiggle) in [
      ('a move with no travel', Offset.zero),
      ('a move across the axis', const Offset(0, 5)),
    ]) {
      testWidgets('a touch tap on the divider with $name still shows the '
          'step buttons', (tester) async {
        _view(tester);
        await tester.pumpWidget(_split());
        final touch = await tester.createGesture();
        await touch.down(tester.getCenter(_divider));
        await touch.moveBy(wiggle);
        await touch.up();
        await tester.pump();
        expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
        expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
      });
    }

    testWidgets('a touch tap whose lift lands 0.3 px along the axis from its '
        'down, as the engine sends it with the lift, shows the step '
        'buttons', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final at = tester.getCenter(_divider);
      final touch = TestPointer(41);
      tester.binding.handlePointerEvent(touch.down(at));
      await tester.pump();
      // One packet: no microtask runs between the move and the lift.
      tester.binding
        ..handlePointerEvent(touch.move(at + const Offset(0.3, 0)))
        ..handlePointerEvent(touch.up());
      await tester.pump();
      expect(_listWidth(tester), closeTo(300, 1));
      expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
    });

    testWidgets('a touch that moves 10 px along the axis, inside the touch '
        'slop, is a tap that keeps the panes and shows the step buttons', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split());
      final touch = await tester.createGesture();
      await touch.down(tester.getCenter(_divider));
      await touch.moveBy(const Offset(10, 0));
      await touch.up();
      await tester.pump();
      expect(_listWidth(tester), closeTo(300, 1));
      expect(_step(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(_step(PhosphorIconsRegular.caretRight), findsOneWidget);
    });

    testWidgets('a press on the divider shows the dragging look before the '
        'pointer moves, and a lift ends it', (tester) async {
      _view(tester);
      final states = <SplitDividerState>[];
      await tester.pumpWidget(_split(dividerBuilder: _line(states)));
      final press = await tester.startGesture(tester.getCenter(_divider));
      await tester.pump();
      expect(states.last.dragging, isTrue);
      await press.up();
      await tester.pump();
      expect(states.last.dragging, isFalse);
    });
  });

  group('SplitLayout drag interrupted', () {
    /// A list pane with a tap target in its middle beside the detail pane.
    Widget host({
      required SplitLayoutController controller,
      required VoidCallback onTap,
      bool resizable = true,
      bool detail = true,
    }) => _split(
      controller: controller,
      resizable: resizable,
      panes: [
        SplitPane(
          size: 300,
          min: 200,
          max: 500,
          child: Center(
            child: GestureDetector(
              onTap: onTap,
              child: const SizedBox(width: 40, height: 40, child: Text('Tap')),
            ),
          ),
        ),
        if (detail) _detail() else null,
      ],
    );

    double detailWidth(WidgetTester tester) =>
        tester.getSize(find.text('Detail')).width;

    /// Starts a drag on the divider and moves it 40 px toward the end.
    Future<TestGesture> dragHalfway(WidgetTester tester) async {
      final gesture = await tester.startGesture(tester.getCenter(_divider));
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      expect(detailWidth(tester), closeTo(660, 1));
      return gesture;
    }

    /// Expects the split to take a tap and a divider drag again, the drag
    /// notifying once more than [before].
    Future<void> expectAlive(
      WidgetTester tester,
      List<int> notifies,
      int before,
    ) async {
      await tester.dragFrom(tester.getCenter(_divider), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(detailWidth(tester), closeTo(650, 1));
      expect(notifies.single, before + 1);
    }

    testWidgets('resizing turned off mid-drag ends the drag '
        'with no notify, and the split takes taps and drags again', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      var taps = 0;
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++),
      );
      final gesture = await dragHalfway(tester);
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++, resizable: false),
      );
      await tester.pump();
      expect(detailWidth(tester), closeTo(700, 1));
      await tester.tap(find.text('Tap'));
      expect(taps, 1);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(notifies.single, 0);
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++),
      );
      await tester.tap(find.text('Tap'));
      expect(taps, 2);
      await expectAlive(tester, notifies, 0);
    });

    testWidgets('the end pane hiding mid-drag ends the drag '
        'with no notify, and the split takes taps and drags again', (
      tester,
    ) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      var taps = 0;
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++),
      );
      final gesture = await dragHalfway(tester);
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++, detail: false),
      );
      await tester.pump();
      await tester.tap(find.text('Tap'));
      expect(taps, 1);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(notifies.single, 0);
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++),
      );
      await tester.tap(find.text('Tap'));
      expect(taps, 2);
      await expectAlive(tester, notifies, 0);
    });

    testWidgets('a split unmounted mid-drag notifies nothing, and '
        'a new one takes taps and drags', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      var taps = 0;
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++),
      );
      final gesture = await dragHalfway(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(notifies.single, 0);
      await tester.pumpWidget(
        host(controller: controller, onTap: () => taps++),
      );
      await tester.tap(find.text('Tap'));
      expect(taps, 1);
      await expectAlive(tester, notifies, 0);
    });

    testWidgets('a pane before the dragged divider hiding keeps '
        'the drag on its pair, from the new layout', (tester) async {
      _view(tester);
      final notifies = [0];
      final controller = _counted(notifies);
      Widget three({required bool first}) => _split(
        controller: controller,
        panes: [
          if (first) SplitPane(size: 200, child: _pane('A')) else null,
          SplitPane(child: _pane('B')),
          SplitPane(child: _pane('C')),
        ],
      );
      await tester.pumpWidget(three(first: true));
      final gesture = await tester.startGesture(
        tester.getCenter(_divider.last),
      );
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(tester.getSize(find.text('B')).width, closeTo(430, 1));
      await tester.pumpWidget(three(first: false));
      expect(tester.getSize(find.text('B')).width, closeTo(500, 1));
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      final b = tester.getSize(find.text('B')).width;
      final c = tester.getSize(find.text('C')).width;
      expect(b + c, closeTo(1000, 1));
      expect(b, closeTo(520, 1));
      await gesture.up();
      await tester.pump();
      expect(notifies.single, 1);
      expect(controller.fractions![1], closeTo(0.52, 1e-3));
    });
  });

  group('SplitLayout drag', () {
    testWidgets('a drag resizes both panes', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await tester.dragFrom(tester.getCenter(_divider), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(350, 1));
      expect(tester.getSize(find.text('Detail')).width, closeTo(650, 1));
    });

    testWidgets('a drag with a divider thickness resizes both panes and keeps '
        'the strip', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(dividerThickness: 8));
      await tester.dragFrom(tester.getCenter(_divider), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(350, 1));
      expect(tester.getSize(find.text('Detail')).width, closeTo(642, 1));
      expect(tester.getCenter(_divider).dx, closeTo(354, 1));
    });

    testWidgets('a drag past the maximum stops there', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split());
      await tester.dragFrom(tester.getCenter(_divider), const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(500, 1));
    });

    testWidgets('a drag past the neighbor minimum stops there', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(panes: [_list(max: null), _detail()]));
      await tester.dragFrom(tester.getCenter(_divider), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(700, 1));
      expect(tester.getSize(find.text('Detail')).width, closeTo(300, 1));
    });

    testWidgets('a drag under RTL moves the divider with the pointer', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(_split(direction: TextDirection.rtl));
      await tester.dragFrom(tester.getCenter(_divider), const Offset(-50, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), closeTo(350, 1));
    });

    testWidgets('resizing off takes no drag, focus, '
        'or slider node', (tester) async {
      _view(tester);
      await tester.pumpWidget(_split(resizable: false));
      expect(_divider, findsNothing);
      await tester.dragFrom(const Offset(300, 200), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(_listWidth(tester), 300);
    });
  });

  test('an empty dividerLabel asserts in debug builds', () {
    var label = 'Divider';
    SplitLayout build() => SplitLayout(panes: const [], dividerLabel: label);
    label = '';
    expect(build, throwsAssertionNaming('SplitLayout.dividerLabel'));
  });
}
