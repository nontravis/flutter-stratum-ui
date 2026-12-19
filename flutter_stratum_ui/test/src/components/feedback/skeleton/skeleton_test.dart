import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart' hide ShimmerEffect;
import 'package:skeletonizer/skeletonizer.dart'
    as skeletonizer
    show ShimmerEffect;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

const _frame = Duration(milliseconds: 500);

Finder get _subject => find.byType(StratumSkeleton);
Finder get _modes => find.byWidgetPredicate((widget) => widget is Skeletonizer);
Finder get _bone => find.byType(BoneRenderObjectWidget);

Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection textDirection = TextDirection.ltr,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  child: Directionality(
    textDirection: textDirection,
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: Focus(autofocus: true, child: Center(child: child)),
      ),
    ),
  ),
);

Widget _screen({
  bool enabled = true,
  VoidCallback? onTap,
  FocusNode? focusNode,
}) => StratumSkeleton(
  enabled: enabled,
  child: SizedBox(
    width: 200,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Headline'),
        const Icon(IconData(0xe047), size: 24),
        const StratumSquareSkeleton(dimension: 48),
        GestureDetector(
          onTap: onTap,
          child: Focus(focusNode: focusNode, child: const Text('Tap me')),
        ),
      ],
    ),
  ),
);

SkeletonizerScope _scope(WidgetTester tester, Finder below) =>
    Skeletonizer.of(tester.element(below));

PaintingEffect _effect(WidgetTester tester, [Finder? below]) =>
    _scope(tester, below ?? _bone).config.effect;

class _FocusNodes {
  final outside = FocusNode();
  final sibling = FocusNode();
  final held = FocusNode();
  final scope = FocusScopeNode();

  void dispose() {
    outside.dispose();
    sibling.dispose();
    held.dispose();
    scope.dispose();
  }
}

Widget _focusLayout(
  _FocusNodes nodes, {
  required bool enabled,
  required Widget child,
}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    Focus(focusNode: nodes.outside, child: const Text('Outside')),
    StratumSkeleton(enabled: enabled, child: child),
  ],
);

void _expectFocusLeftSkeleton(_FocusNodes nodes) {
  expect(nodes.held.hasFocus, isFalse);
  expect(nodes.sibling.hasFocus, isFalse);
  expect(nodes.scope.hasFocus, isFalse);
  expect(nodes.outside.hasFocus, isFalse);
  var underSkeleton = false;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
    ancestor,
  ) {
    underSkeleton = ancestor.widget is StratumSkeleton;
    return !underSkeleton;
  });
  expect(underSkeleton, isFalse);
}

String _loadingLabel(WidgetTester tester) =>
    builtInLabelsOf(tester.element(_subject)).loadingLabel;

void main() {
  group('StratumSkeleton', () {
    testWidgets('draws the child tree as skeleton shapes on one shimmer', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_screen()));
      final colors = defaultThemeSet.light.color.background.control;
      expect(_modes, findsOneWidget);
      expect(_scope(tester, find.text('Headline')).enabled, isTrue);
      expect(_scope(tester, find.byType(Icon)).enabled, isTrue);
      expect(_effect(tester), isA<skeletonizer.ShimmerEffect>());
      final effect = _effect(tester) as skeletonizer.ShimmerEffect;
      expect(effect.colors.first, isSameColorAs(colors.skeletonLoading1));
      expect(effect.colors[1], isSameColorAs(colors.skeletonLoading2));
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('shows the child as normal when disabled', (tester) async {
      await tester.pumpWidget(_host(_screen(enabled: false)));
      expect(_scope(tester, find.text('Headline')).enabled, isFalse);
      expect(find.text('Headline'), findsOneWidget);
    });

    testWidgets('keyboard and focus: the child leaves the Tab order while '
        'enabled and returns once disabled', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(_host(_screen(focusNode: node)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(node.hasFocus, isFalse);
      await tester.pumpWidget(_host(_screen(enabled: false, focusNode: node)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(node.hasFocus, isTrue);
    });

    testWidgets('pointer and drag: taps on the child are ignored while '
        'enabled and work once disabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(_screen(onTap: () => taps++)));
      await tester.tap(find.text('Tap me'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      await tester.pumpWidget(
        _host(_screen(enabled: false, onTap: () => taps++)),
      );
      await tester.tap(find.text('Tap me'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('screen reader: one busy node with the built-in loading label '
        'and none of the child text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_screen()));
      final label = _loadingLabel(tester);
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.parent?.childrenCount, 1);
      expect(node.hasChildren, isFalse);
      expect(node.label, label);
      expect(node.getSemanticsData().role, SemanticsRole.loadingSpinner);
      expect(find.bySemanticsLabel('Headline'), findsNothing);
      expect(find.bySemanticsLabel('Tap me'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the child nodes come back once disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_screen(enabled: false)));
      expect(find.bySemanticsLabel(RegExp('Headline')), findsOneWidget);
      expect(find.bySemanticsLabel(_loadingLabel(tester)), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: enabled then disabled on one mount, the busy '
        'node goes and the child labels come back', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_screen()));
      final label = _loadingLabel(tester);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(find.bySemanticsLabel('Headline'), findsNothing);

      await tester.pumpWidget(_host(_screen(enabled: false)));
      expect(find.bySemanticsLabel(label), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Headline')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('keyboard and focus: a child holding focus loses it when the '
        'skeleton turns enabled', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(_host(_screen(enabled: false, focusNode: node)));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      await tester.pumpWidget(_host(_screen(focusNode: node)));
      await tester.pump();
      expect(node.hasFocus, isFalse);
    });

    testWidgets('keyboard and focus: a child inside a nested focus scope '
        'loses focus when the skeleton turns enabled', (tester) async {
      final nodes = _FocusNodes();
      addTearDown(nodes.dispose);
      Widget screen({required bool enabled}) => _focusLayout(
        nodes,
        enabled: enabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(focusNode: nodes.sibling, child: const Text('Sibling')),
            FocusScope(
              node: nodes.scope,
              child: Focus(focusNode: nodes.held, child: const Text('Held')),
            ),
          ],
        ),
      );
      await tester.pumpWidget(_host(screen(enabled: false)));
      nodes.held.requestFocus();
      await tester.pump();
      expect(nodes.held.hasFocus, isTrue);

      await tester.pumpWidget(_host(screen(enabled: true)));
      await tester.pump();
      _expectFocusLeftSkeleton(nodes);
    });

    testWidgets('keyboard and focus: a child that is itself a focus scope '
        'loses focus when the skeleton turns enabled', (tester) async {
      final nodes = _FocusNodes();
      addTearDown(nodes.dispose);
      Widget screen({required bool enabled}) => _focusLayout(
        nodes,
        enabled: enabled,
        child: FocusScope(
          node: nodes.scope,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: nodes.held, child: const Text('Held')),
              Focus(focusNode: nodes.sibling, child: const Text('Sibling')),
            ],
          ),
        ),
      );
      await tester.pumpWidget(_host(screen(enabled: false)));
      nodes.held.requestFocus();
      await tester.pump();
      expect(nodes.held.hasFocus, isTrue);

      await tester.pumpWidget(_host(screen(enabled: true)));
      await tester.pump();
      _expectFocusLeftSkeleton(nodes);
    });

    testWidgets('keyboard and focus: focus held outside the skeleton stays '
        'there when the skeleton turns enabled', (tester) async {
      final nodes = _FocusNodes();
      addTearDown(nodes.dispose);
      Widget screen({required bool enabled}) => _focusLayout(
        nodes,
        enabled: enabled,
        child: Focus(focusNode: nodes.held, child: const Text('Held')),
      );
      await tester.pumpWidget(_host(screen(enabled: false)));
      nodes.outside.requestFocus();
      await tester.pump();
      expect(nodes.outside.hasFocus, isTrue);

      await tester.pumpWidget(_host(screen(enabled: true)));
      await tester.pump();
      expect(nodes.outside.hasFocus, isTrue);
      expect(FocusManager.instance.primaryFocus, same(nodes.outside));
    });

    testWidgets('reduced motion: with app reduced motion the shimmer stops '
        'on the base color', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _host(_screen()),
        ),
      );
      final effect = _effect(tester);
      expect(effect, isA<SolidColorEffect>());
      expect(
        (effect as SolidColorEffect).color,
        isSameColorAs(
          defaultThemeSet.light.color.background.control.skeletonLoading1,
        ),
      );
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: with platform reduced motion the shimmer '
        'stops', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(_host(_screen()));
      await tester.pump(_frame);
      expect(_effect(tester), isA<SolidColorEffect>());
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: turned on mid-shimmer it stops on the base '
        'color', (tester) async {
      Widget page({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: _host(_screen()),
      );
      await tester.pumpWidget(page(reduced: false));
      await tester.pump(_frame);
      expect(_effect(tester), isA<skeletonizer.ShimmerEffect>());
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(page(reduced: true));
      await tester.pump(_frame);
      expect(_effect(tester), isA<SolidColorEffect>());
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: an offstage skeleton runs no shimmer', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Visibility(visible: false, maintainState: true, child: _screen()),
        ),
      );
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('right-to-left: the shimmer sweeps from the right, the mirror '
        'of its left-to-right sweep', (tester) async {
      final quarter =
          defaultThemeSet.light.component.skeleton.shimmerDuration ~/ 4;
      Future<RenderedPixels> shown(TextDirection direction) async {
        await unmountAll(tester);
        return renderPixels(
          tester,
          _host(
            const StratumSkeleton(
              child: SizedBox(width: 200, height: 20, child: Text('Headline')),
            ),
            textDirection: direction,
          ),
          after: quarter,
        );
      }

      final ltr = await shown(TextDirection.ltr);
      final rtl = await shown(TextDirection.rtl);
      expect(rtl.isMirrorOf(ltr), isTrue);
      expect(ltr.isMirrorOf(ltr), isFalse);
    });

    testWidgets('text scale: twice the text size renders with no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(_screen()),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('theme look: the shimmer colors differ between the light and '
        'dark themes', (tester) async {
      await tester.pumpWidget(_host(_screen()));
      final light =
          (_effect(tester) as skeletonizer.ShimmerEffect).colors.first;
      await tester.pumpWidget(_host(_screen(), mode: ThemeMode.dark));
      expect(
        (_effect(tester) as skeletonizer.ShimmerEffect).colors.first,
        isNot(isSameColorAs(light)),
      );
    });

    testWidgets('a Figma shape inside it runs on the one shared shimmer', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_screen()));
      expect(find.ancestor(of: _bone, matching: _modes), findsOneWidget);
      expect(_scope(tester, _bone).isZone, isFalse);
      expect(
        _scope(tester, _bone).config,
        _scope(tester, find.text('Headline')).config,
      );
    });

    testWidgets('toggled off and on twice it leaves one effect driving every '
        'bone', (tester) async {
      for (final enabled in [true, false, true, false, true]) {
        await tester.pumpWidget(_host(_screen(enabled: enabled)));
      }
      expect(find.ancestor(of: _bone, matching: _modes), findsOneWidget);
      expect(_scope(tester, _bone).isZone, isFalse);
      await tester.pump(_frame);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('toggled off it runs no animation and leaves its child bare', (
      tester,
    ) async {
      Widget plain({required bool enabled}) => _host(
        StratumSkeleton(enabled: enabled, child: const Text('Headline')),
      );
      for (final enabled in [true, false, true, false]) {
        await tester.pumpWidget(plain(enabled: enabled));
        await tester.pump(_frame);
        expect(tester.hasRunningAnimations, enabled);
      }
    });

    testWidgets('a Figma shape switches between the shared bone and its own '
        'zone as the mode toggles', (tester) async {
      for (final enabled in [true, false, true]) {
        await tester.pumpWidget(_host(_screen(enabled: enabled)));
        expect(_scope(tester, _bone).isZone, !enabled);
      }
    });

    testWidgets('a Figma shape under a disabled skeleton runs its own zone', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_screen(enabled: false)));
      expect(_scope(tester, _bone).isZone, isTrue);
      expect(_scope(tester, _bone).enabled, isTrue);
    });

    testWidgets('keeps the child state across a toggle on, off, and on', (
      tester,
    ) async {
      Widget counter({required bool enabled}) =>
          _host(StratumSkeleton(enabled: enabled, child: const _Counter()));
      await tester.pumpWidget(counter(enabled: false));
      await tester.tap(find.byType(_Counter));
      await tester.pump();
      for (final enabled in [true, false, true, false]) {
        await tester.pumpWidget(counter(enabled: enabled));
      }
      expect(find.text('count 1'), findsOneWidget);
    });
  });
}

/// A child that holds a tap count in its state.
class _Counter extends StatefulWidget {
  const new();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _count++),
    child: Text('count $_count'),
  );
}
