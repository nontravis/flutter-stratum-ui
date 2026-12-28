// Text scale n/a: the surface paints no text of its own; the child owns any
// text and scales on its own.
// Pointer and drag n/a: every gesture the surface offers is a single tap, and
// Enter runs the same action.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show BoxHitTestResult, RenderMouseRegion, RenderPointerListener;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/application/stratum_application.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../themes/theme_runtime_fakes.dart';
import 'fakes/assertion_matchers.dart';
import 'fakes/fake_stratum_theme.dart';

const _box = SizedBox(width: 40, height: 20);

/// Smaller than every platform's minimum tap target.
const _small = SizedBox(width: 20, height: 20);

/// Larger than every platform's minimum tap target.
const _large = SizedBox(width: 60, height: 60);

void _noop() {}

/// Clips to the left half of its child, so the right edge is hidden.
class _LeftHalfClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width / 2, size.height);

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => false;
}

/// Runs the one tap action on screen, as a screen reader's
/// activate gesture does.
Future<void> _semanticTap(WidgetTester tester) async {
  tester.semantics.tap(find.semantics.byAction(SemanticsAction.tap));
  await tester.pump();
}

/// The labels of the custom actions [node] holds, as a set so a test does not
/// depend on their order.
Set<String?> _customLabels(SemanticsNode node) => {
  for (final id in node.getSemanticsData().customSemanticsActionIds ?? <int>[])
    CustomSemanticsAction.getAction(id)?.label,
};

/// Runs the custom action [label] names on [node] through the semantics owner.
void _performCustom(SemanticsNode node, String label) =>
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
    );

class _Probe extends StatefulWidget {
  const new();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => _box;
}

/// A component on the stateless base that holds a tap surface, as a button
/// built on the base does.
class _Component extends StratumStatelessWidget {
  const new({super.disabled, super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A component on the stateless base that resolves its own [WidgetStyle]
/// (own default, then the app-wide default) and passes the resolved
/// radius to its tap surface, as a real button would stand on
/// [StratumInkWell] and share its app-wide shape.
class _ButtonStandIn extends StratumStatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => StratumInkWell(
    onTap: _noop,
    borderRadius: resolveStyle(context, const WidgetStyle(), null).borderRadius,
    child: _box,
  );
}

/// The overlay inside [InkWell]; the ring above it paints a foreground
/// [DecoratedBox] too.
Finder get _overlay => find.descendant(
  of: find.byType(InkWell),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.position == DecorationPosition.foreground,
  ),
);

/// The overlay color, or null when the overlay paints nothing.
Color? _overlayColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(_overlay);
  final color = (box.decoration as BoxDecoration).color;
  return color == null || color.a == 0 ? null : color;
}

/// Every overlay [DecoratedBox] below an [InkWell] on screen, as [_overlay]
/// finds the one below a single surface.
Finder get _overlays => find.descendant(
  of: find.byType(InkWell),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.position == DecorationPosition.foreground,
  ),
);

/// The rendered shape of every [StratumInkWell] on screen: each overlay's
/// own [BoxDecoration.borderRadius], the surface's actual painted corners,
/// not only its resolved style.
List<BorderRadiusGeometry?> _overlayBorderRadii(WidgetTester tester) => [
  for (final box in tester.widgetList<DecoratedBox>(_overlays))
    (box.decoration as BoxDecoration).borderRadius,
];

/// The color the ring of the [index]th surface on screen paints, alpha 0
/// while the ring hides: the last `drawDRRect` under its outer foreground box,
/// read from the paint calls and never from the ring's state.
Color _ringPaintedColor(WidgetTester tester, int index) {
  Color? color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: find.byType(StratumFocusBorder).at(index),
            matching: find.byType(DecoratedBox),
          )
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color ?? const Color(0x00000000);
}

/// Whether the ring shows: it paints a color with alpha above 0.
bool _ring(WidgetTester tester) => _ringPaintedColor(tester, 0).a > 0;

/// Whether the ring of the [index]th surface on screen shows.
bool _ringAt(WidgetTester tester, int index) =>
    _ringPaintedColor(tester, index).a > 0;

/// The side the ring paints, from the [DecoratedBox] right below it.
BorderSide _ringSide(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(StratumFocusBorder),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  final shape = (box.decoration as ShapeDecoration).shape;
  return (shape as RoundedRectangleBorder).side;
}

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns so the test framework's invariant check,
/// which runs ahead of a widget test's own `addTearDown` queue, never sees
/// it still set.
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// Pumps [home] centred under a [StratumApplication], which places the root
/// [HitOnlyRegion].
Future<void> _pumpInApplication(WidgetTester tester, Widget home) async {
  final controller = await StratumThemeController.preload(
    bundle: FakeThemeBundle(),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    StratumApplication(
      controller: controller,
      themeMode: ThemeMode.light,
      appBuilder: (context, stratum) => MaterialApp(
        theme: stratum.theme,
        builder: stratum.builder,
        home: Center(child: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// [node]'s rect in logical pixels of the screen, [pixelRatio] undone.
Rect _globalRect(SemanticsNode node, double pixelRatio) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    final transform = n.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return Rect.fromLTRB(
    rect.left / pixelRatio,
    rect.top / pixelRatio,
    rect.right / pixelRatio,
    rect.bottom / pixelRatio,
  );
}

/// A 40x40 hit-only surface that counts its taps in [onTap].
Widget _hitOnlySurface({VoidCallback onTap = _noop, String? label}) =>
    StratumInkWell(
      onTap: onTap,
      tapTargetSize: TapTargetSize.hitOnly,
      semantics: label == null ? null : SemanticsProperties(label: label),
      child: const SizedBox(width: 40, height: 40),
    );

void _useHighlightStrategy(FocusHighlightStrategy strategy) {
  FocusManager.instance.highlightStrategy = strategy;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

WidgetStatesController _states(Set<WidgetState> value) {
  final controller = WidgetStatesController(value);
  addTearDown(controller.dispose);
  return controller;
}

FocusNode _node() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}

/// An activation key with the physical key its press travels on.
class _ActivationKey {
  const new(this.logical, this.physical);

  final LogicalKeyboardKey logical;
  final PhysicalKeyboardKey physical;
}

const _enterKey = _ActivationKey(
  LogicalKeyboardKey.enter,
  PhysicalKeyboardKey.enter,
);
const _spaceKey = _ActivationKey(
  LogicalKeyboardKey.space,
  PhysicalKeyboardKey.space,
);
const _numpadEnterKey = _ActivationKey(
  LogicalKeyboardKey.numpadEnter,
  PhysicalKeyboardKey.numpadEnter,
);
const _selectKey = _ActivationKey(
  LogicalKeyboardKey.select,
  PhysicalKeyboardKey.select,
);
const _gamepadAKey = _ActivationKey(
  LogicalKeyboardKey.gameButtonA,
  PhysicalKeyboardKey.gameButtonA,
);

const _activationKeys = <_ActivationKey>[
  _enterKey,
  _numpadEnterKey,
  _spaceKey,
  _selectKey,
  _gamepadAKey,
];

// The raw data of every key travels as Android's: the key simulator maps
// Select and gamepad A only there, whatever the target platform a test sets.
Future<void> _keyDown(WidgetTester tester, _ActivationKey key) =>
    tester.sendKeyDownEvent(
      key.logical,
      platform: 'android',
      physicalKey: key.physical,
    );

Future<void> _keyRepeat(WidgetTester tester, _ActivationKey key) =>
    tester.sendKeyRepeatEvent(
      key.logical,
      platform: 'android',
      physicalKey: key.physical,
    );

Future<void> _keyUp(WidgetTester tester, _ActivationKey key) =>
    tester.sendKeyUpEvent(
      key.logical,
      platform: 'android',
      physicalKey: key.physical,
    );

/// Sends [key] as a synthesized down or up event, the way the engine reports
/// a key that changed while the app had no window focus.
bool _synthesizeKey(_ActivationKey key, {required bool down}) =>
    // The key event manager is the only route that reaches the focus tree.
    // ignore: deprecated_member_use
    ServicesBinding.instance.keyEventManager.handleKeyData(
      ui.KeyData(
        timeStamp: Duration.zero,
        type: down ? ui.KeyEventType.down : ui.KeyEventType.up,
        logical: key.logical.keyId,
        physical: key.physical.usbHidUsage,
        character: null,
        synthesized: true,
      ),
    );

/// Settles the overlay, then expects the pressed overlay shown or gone.
Future<void> _expectPressedOverlay(
  WidgetTester tester, {
  required bool shown,
}) async {
  await tester.pumpAndSettle();
  expect(_overlayColor(tester), shown ? fakeActive : isNull);
}

class _CountIntent extends Intent {
  const new();
}

/// [child] under an ancestor that runs [onRun] when [bindings] match a key.
Widget _countingAncestor({
  required Map<ShortcutActivator, Intent> bindings,
  required VoidCallback onRun,
  required Widget child,
}) => Shortcuts(
  shortcuts: bindings,
  child: Actions(
    actions: {
      _CountIntent: CallbackAction<_CountIntent>(
        onInvoke: (_) {
          onRun();
          return null;
        },
      ),
    },
    child: child,
  ),
);

/// An action dispatcher that counts the runs of [_CountIntent].
class _CountingDispatcher extends ActionDispatcher {
  int countIntentCalls = 0;

  // A key shortcut reaches the dispatcher through this method alone.
  @override
  (bool, Object?) invokeActionIfEnabled(
    Action<Intent> action,
    Intent intent, [
    BuildContext? context,
  ]) {
    if (intent is _CountIntent) countIntentCalls++;
    return super.invokeActionIfEnabled(action, intent, context);
  }
}

/// Material localizations whose menu tooltip differs from the default.
class _MenuLocalizations extends DefaultMaterialLocalizations {
  const new();

  @override
  String get showMenuTooltip => 'Open menu';
}

class _MenuLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const new();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const _MenuLocalizations());

  @override
  bool shouldReload(_MenuLocalizationsDelegate old) => false;
}

/// [child] under a bare [Localizations] for [locale] that holds widgets
/// localizations only, so material localizations are absent.
Widget _localeHost(Locale locale, Widget child) {
  return Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: themedHost(child),
  );
}

/// [child] under a [MaterialApp], which a [TextField] needs.
Widget _appHost(Widget child) {
  return MaterialApp(home: Material(child: themedHost(child)));
}

/// [child] under [_appHost] with directional navigation, as on a TV.
Widget _directionalAppHost(Widget child) => _appHost(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(navigationMode: NavigationMode.directional),
      child: child,
    ),
  ),
);

Future<void> _controlK(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
}

const _keyA = SingleActivator(LogicalKeyboardKey.keyA);
const _controlKey = SingleActivator(LogicalKeyboardKey.keyK, control: true);

Future<void> _shiftF10(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.f10);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();
  return gesture;
}

/// The widgets the one [StratumInkWell] builds, from its root down to
/// [InkWell]'s child, skipping the SDK's own internals.
List<Widget> _surfaceChain(WidgetTester tester) {
  final chain = <Widget>[];
  late Widget root;
  tester
      .element(find.byType(StratumInkWell))
      .visitChildElements((element) => root = element.widget);
  for (Widget? widget = root; widget != null;) {
    chain.add(widget);
    widget = switch (widget) {
      Semantics(:final child) => child,
      StratumFocusBorder(:final child) => child,
      MouseRegion(:final child) => child,
      CallbackShortcuts(:final child) => child,
      Focus(:final child) => child,
      Material(:final child) => child,
      InkWell(:final child) => child,
      // Matches the private `TapTargetPadding` by its public supertype.
      SingleChildRenderObjectWidget(:final child) => child,
      _ => null,
    };
  }
  return chain;
}

/// A text field with no controller, so only its State holds the text.
const _noteField = SizedBox(width: 200, child: TextField());

/// Types 'note' into the one [TextField], which takes focus; returns its
/// [EditableText] State.
Future<State> _typeNote(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), 'note');
  await tester.pump();
  return tester.state(find.byType(EditableText));
}

/// Expects the [EditableText] State [before], its text 'note', the cursor
/// after it, and primary focus.
void _expectNoteKept(WidgetTester tester, State before) {
  final field = tester.widget<EditableText>(find.byType(EditableText));
  expect(tester.state(find.byType(EditableText)), same(before));
  expect(field.controller.text, 'note');
  expect(field.controller.selection, const TextSelection.collapsed(offset: 4));
  expect(field.focusNode.hasPrimaryFocus, isTrue);
}

/// [_surfaceChain]'s types on the plain tap path, with the ring inside the
/// tap-target padding so it hugs the real child, not the grown hit box:
/// an activation callback, empty shortcuts, and no
/// onSecondaryTap. The first `Focus` is the activation key handler, the
/// second holds the surface's own node.
const _plainTapPathTypes = [
  '_SurfaceSemantics',
  'MouseRegion',
  'Listener',
  'Focus',
  'Focus',
  'TapTargetPadding',
  'StratumFocusBorder',
  'Material',
  'InkWell',
  '_StateOverlay',
];

/// The gestures a matrix surface sets; each counts as a run, but the double
/// tap beside a tap.
enum _MatrixGestures {
  tap,
  tapAndDoubleTap,
  tapAndLongPress,
  tapAndSecondaryTap,
  doubleTapOnly,
}

final StratumThemeSet _modeThemes = StratumThemeSet(
  light: fakeStratumTheme(hover: _lightHover, active: _lightActive),
  dark: fakeStratumTheme(hover: _darkHover, active: _darkActive),
);

const _lightHover = Color(0x11111111);
const _lightActive = Color(0x22222222);
const _darkHover = Color(0x33333333);
const _darkActive = Color(0x44444444);

/// Places [child] under a light app whose light and dark theme data paint
/// different overlay colors.
Widget _modeHost(Widget child) => StratumThemeApplication(
  themes: _modeThemes,
  themeMode: ThemeMode.light,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// The hover, then the press, overlay color of the one surface on screen
/// whose states [states] holds.
Future<List<Color?>> _hoverAndPressColors(
  WidgetTester tester,
  WidgetStatesController states,
) async {
  final colors = <Color?>[];
  for (final state in [WidgetState.hovered, WidgetState.pressed]) {
    states.value = {state};
    await tester.pumpAndSettle();
    colors.add(_overlayColor(tester));
  }
  return colors;
}

void main() {
  group('StratumInkWell overlay', () {
    testWidgets('an idle overlay has no color to paint', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );

      final box = tester.widget<DecoratedBox>(_overlay);
      expect((box.decoration as BoxDecoration).color, isNull);
    });

    testWidgets('a hovered state paints overlayHover', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            statesController: _states({WidgetState.hovered}),
            child: _box,
          ),
        ),
      );

      expect(_overlayColor(tester), fakeHover);
    });

    testWidgets('pressed wins over hovered', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            statesController: _states({
              WidgetState.hovered,
              WidgetState.pressed,
            }),
            child: _box,
          ),
        ),
      );

      expect(_overlayColor(tester), fakeActive);
    });

    testWidgets('disabled paints nothing', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            disabled: true,
            statesController: _states({
              WidgetState.hovered,
              WidgetState.pressed,
            }),
            child: _box,
          ),
        ),
      );

      expect(_overlayColor(tester), isNull);
    });

    testWidgets('disabledPressAnimation paints nothing', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            disabledPressAnimation: true,
            statesController: _states({WidgetState.pressed}),
            child: _box,
          ),
        ),
      );

      expect(_overlayColor(tester), isNull);
    });

    testWidgets('no activation callback paints nothing', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onHover: (_) {},
            statesController: _states({WidgetState.hovered}),
            child: _box,
          ),
        ),
      );

      expect(_overlayColor(tester), isNull);
    });

    testWidgets(
      'a surface with no theme mode paints the overlay colors of the mode '
      'a component above gives',
      (tester) async {
        final states = _states({});
        Widget tree(ThemeMode? mode) => _modeHost(
          _Component(
            themeMode: mode,
            child: StratumInkWell(
              onTap: _noop,
              statesController: states,
              child: _box,
            ),
          ),
        );
        await tester.pumpWidget(
          _modeHost(
            StratumInkWell(
              onTap: _noop,
              themeMode: ThemeMode.dark,
              statesController: states,
              child: _box,
            ),
          ),
        );
        final direct = await _hoverAndPressColors(tester, states);

        await tester.pumpWidget(tree(ThemeMode.dark));
        final below = await _hoverAndPressColors(tester, states);
        await tester.pumpWidget(tree(ThemeMode.light));
        final afterChange = await _hoverAndPressColors(tester, states);

        expect(direct, [_darkHover, _darkActive]);
        expect(below, direct);
        expect(afterChange, [_lightHover, _lightActive]);
      },
    );

    testWidgets('a new theme changes the overlay color', (tester) async {
      final states = _states({WidgetState.hovered});
      Widget build(StratumThemeData theme) => themedHost(
        StratumInkWell(onTap: _noop, statesController: states, child: _box),
        theme: theme,
      );
      const next = Color(0x33000000);

      await tester.pumpWidget(build(fakeTheme));
      await tester.pumpWidget(build(fakeStratumTheme(hover: next)));
      await tester.pumpAndSettle();

      expect(_overlayColor(tester), next);
    });

    testWidgets("fades over the theme's fast level", (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );
      final standard = tester.widget<TweenAnimationBuilder<Color?>>(
        find.byType(TweenAnimationBuilder<Color?>),
      );
      expect(standard.duration, const Duration(milliseconds: 100));
      expect(standard.curve, Curves.easeInOutSine);

      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(onTap: _noop, child: _box),
          theme: motionTheme(standard: const StratumNamedCurve('easeOut')),
        ),
      );
      final themed = tester.widget<TweenAnimationBuilder<Color?>>(
        find.byType(TweenAnimationBuilder<Color?>),
      );
      expect(themed.duration, const Duration(milliseconds: 77));
      expect(themed.curve, Curves.easeOut);
    });

    testWidgets(
      'reduced motion: disableAnimations snaps the overlay to hover on '
      'one pump',
      (tester) async {
        final states = _states({});
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(
              StratumInkWell(
                onTap: _noop,
                statesController: states,
                child: _box,
              ),
              theme: motionTheme(),
            ),
          ),
        );

        states.update(WidgetState.hovered, true);
        await tester.pump();

        expect(
          tester
              .widget<TweenAnimationBuilder<Color?>>(
                find.byType(TweenAnimationBuilder<Color?>),
              )
              .duration,
          Duration.zero,
        );
        expect(_overlayColor(tester), fakeHover);
      },
    );

    testWidgets(
      'reduced motion: FakeAccessibilityFeatures.reduceMotion snaps the '
      'overlay to hover on one pump',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final states = _states({});
        await tester.pumpWidget(
          themedHost(
            StratumInkWell(onTap: _noop, statesController: states, child: _box),
            theme: motionTheme(),
          ),
        );

        states.update(WidgetState.hovered, true);
        await tester.pump();

        expect(
          tester
              .widget<TweenAnimationBuilder<Color?>>(
                find.byType(TweenAnimationBuilder<Color?>),
              )
              .duration,
          Duration.zero,
        );
        expect(_overlayColor(tester), fakeHover);
      },
    );

    testWidgets('a fast level with no duration or curve fades at '
        'zero duration on easeInOutSine', (tester) async {
      final theme = fakeTheme.copyWith(
        animation: StratumAnimation(
          micro: StratumAnimation.packageDefault.micro,
          veryFast: StratumAnimation.packageDefault.veryFast,
          fast: const AnimationStyle(),
          normal: StratumAnimation.packageDefault.normal,
          slow: StratumAnimation.packageDefault.slow,
          verySlow: StratumAnimation.packageDefault.verySlow,
          macro: StratumAnimation.packageDefault.macro,
          appear: StratumAnimation.packageDefault.appear,
          defaultLevel: StratumMotionLevel.fast,
        ),
      );

      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(onTap: _noop, child: _box),
          theme: theme,
        ),
      );

      final builder = tester.widget<TweenAnimationBuilder<Color?>>(
        find.byType(TweenAnimationBuilder<Color?>),
      );
      expect(builder.duration, Duration.zero);
      expect(builder.curve, Curves.easeInOutSine);
    });

    testWidgets('paints over the child, inside InkWell', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _Probe())),
      );

      expect(
        find.descendant(of: find.byType(InkWell), matching: _overlay),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _overlay, matching: find.byType(_Probe)),
        findsOneWidget,
      );
    });

    testWidgets('turning disabled on while pressed clears the overlay', (
      tester,
    ) async {
      final states = _states({WidgetState.hovered, WidgetState.pressed});
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          disabled: disabled,
          statesController: states,
          child: _box,
        ),
      );

      await tester.pumpWidget(build(disabled: false));
      await tester.pumpWidget(build(disabled: true));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_overlayColor(tester), isNull);
    });

    testWidgets('a new statesController drives the overlay', (tester) async {
      final first = _states({WidgetState.hovered});
      final second = _states({});
      Widget build(WidgetStatesController states) => themedHost(
        StratumInkWell(onTap: _noop, statesController: states, child: _box),
      );

      await tester.pumpWidget(build(first));
      await tester.pumpWidget(build(second));
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), isNull);

      first.update(WidgetState.pressed, true);
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), isNull);

      second.update(WidgetState.hovered, true);
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeHover);
    });

    testWidgets('a real hover and press drive the overlay', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );
      final center = tester.getCenter(find.byType(StratumInkWell));
      final mouse = await _mouse(tester);

      await mouse.moveTo(center);
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeHover);

      await mouse.down(center);
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeActive);

      await mouse.up();
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeHover);
    });

    testWidgets('returning to the internal controller drops a stale hover', (
      tester,
    ) async {
      final caller = _states({});
      Widget build(WidgetStatesController? states) => themedHost(
        StratumInkWell(onTap: _noop, statesController: states, child: _box),
      );
      await tester.pumpWidget(build(null));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(StratumInkWell)));
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeHover);

      await tester.pumpWidget(build(caller));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await tester.pumpWidget(build(null));
      await tester.pumpAndSettle();

      expect(_overlayColor(tester), isNull);
    });

    testWidgets('a directional radius paints under right-to-left text', (
      tester,
    ) async {
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            focusType: FocusType.focused,
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(8),
            ),
            statesController: _states({WidgetState.hovered}),
            child: _box,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_overlayColor(tester), fakeHover);
      expect(_ring(tester), isTrue);
    });

    testWidgets('toggling disabled keeps the child State', (tester) async {
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHover: (_) {},
          disabled: disabled,
          child: const _Probe(),
        ),
      );

      await tester.pumpWidget(build(disabled: false));
      final before = tester.state(find.byType(_Probe));
      await tester.pumpWidget(build(disabled: true));

      expect(tester.state(find.byType(_Probe)), same(before));
    });

    testWidgets('toggling onHover keeps the child State', (tester) async {
      Widget build(ValueChanged<bool>? onHover) => themedHost(
        StratumInkWell(onTap: _noop, onHover: onHover, child: const _Probe()),
      );

      await tester.pumpWidget(build(null));
      final before = tester.state(find.byType(_Probe));
      await tester.pumpWidget(build((_) {}));

      expect(tester.state(find.byType(_Probe)), same(before));
    });
  });

  group('StratumInkWell in a modal layout', () {
    /// [surface] 12 px in from the top-left of a centered modal layout with
    /// 40 px corners, so a corner of it bends to 28 px.
    Widget inModal(
      Widget surface, {
      TextDirection textDirection = TextDirection.ltr,
    }) => themedHost(
      textDirection: textDirection,
      ModalLayout(
        style: ModalLayoutStyle.modal,
        showClose: false,
        scrollBody: false,
        borderRadius: BorderRadius.circular(40),
        customStyle: const ModalLayoutCustomStyle(
          surface: WidgetStyle(padding: EdgeInsets.all(12)),
        ),
        body: Align(alignment: AlignmentDirectional.topStart, child: surface),
      ),
    );

    /// Every rounded rect the overlay paints.
    List<RRect> overlayRRects(WidgetTester tester) {
      final found = <RRect>[];
      expect(
        tester.renderObject(_overlay),
        paints..everything((method, arguments) {
          if (method == #drawRRect) found.add(arguments[0] as RRect);
          return true;
        }),
      );
      return found;
    }

    for (final (name, states) in [
      ('hover', {WidgetState.hovered}),
      ('press', {WidgetState.pressed}),
    ]) {
      testWidgets('the $name overlay takes the bent radius near a modal '
          'corner and keeps its own elsewhere', (tester) async {
        await tester.pumpWidget(
          inModal(
            StratumInkWell(
              onTap: _noop,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              statesController: _states(states),
              child: const SizedBox(width: 100, height: 64),
            ),
          ),
        );
        await tester.pump();

        final overlay = overlayRRects(tester).single;
        expect(overlay.tlRadius, const Radius.circular(28));
        expect(overlay.trRadius, const Radius.circular(8));
        expect(overlay.blRadius, const Radius.circular(8));
      });
    }

    testWidgets('under right-to-left text the overlay at the start of a '
        'modal bends at the top-right corner it sits in', (tester) async {
      await tester.pumpWidget(
        inModal(
          StratumInkWell(
            onTap: _noop,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            statesController: _states({WidgetState.hovered}),
            child: const SizedBox(width: 100, height: 64),
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();

      final overlay = overlayRRects(tester).single;
      expect(overlay.trRadius, const Radius.circular(28));
      expect(overlay.tlRadius, const Radius.circular(8));
    });

    testWidgets('a hovered and focused box under 48 px tall bends its fill, '
        'overlay, and ring to one radius from its drawn box', (tester) async {
      const key = Key('box');
      await tester.pumpWidget(
        inModal(
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ContainerLayout(
              key: key,
              interaction: Interaction(
                onTap: _noop,
                focusType: FocusType.focused,
                autofocus: true,
                statesController: _states({WidgetState.hovered}),
              ),
              style: const WidgetStyle(
                width: 100,
                height: 40,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                backgroundColor: Color(0xFF0000FF),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final drawn = tester.getRect(
        find.descendant(of: find.byKey(key), matching: find.byType(InkWell)),
      );
      // The tap padding grows the box to 48 px; the drawn box sits 4 px
      // lower, 24 px below the top of the 40 px corner, so it bends to 16.
      expect(drawn.height, 40);
      // The fill, then the hover overlay, then the ring's inner edge 2 px
      // out from the drawn box.
      final radii = <double>[];
      expect(
        tester.renderObject(find.byKey(key)),
        paints..everything((method, arguments) {
          if (method == #drawRRect) {
            radii.add((arguments[0] as RRect).tlRadiusX);
          } else if (method == #drawDRRect) {
            radii.add((arguments[1] as RRect).tlRadiusX);
          }
          return true;
        }),
      );
      expect(radii, [16, 16, 16 + 2]);
    });

    testWidgets('the tap target keeps its own radius near a modal corner', (
      tester,
    ) async {
      var taps = 0;
      const key = Key('surface');
      await tester.pumpWidget(
        inModal(
          StratumInkWell(
            key: key,
            onTap: () => taps++,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            child: const SizedBox(width: 100, height: 64),
          ),
        ),
      );
      await tester.pump();

      // Inside the own 8 px corner, outside the bent 28 px one: the overlay
      // over a child that hits nothing still takes the point.
      const corner = Offset(4, 4);
      final overlay = tester.renderObject<RenderBox>(_overlay);
      expect(overlay.hitTest(BoxHitTestResult(), position: corner), isTrue);
      expect(
        overlay.hitTest(BoxHitTestResult(), position: const Offset(1, 1)),
        isFalse,
      );
      await tester.tapAt(tester.getTopLeft(find.byKey(key)) + corner);
      await tester.pump(const Duration(seconds: 1));
      expect(taps, 1);
    });
  });

  group('StratumInkWell focus', () {
    testWidgets('unmounting leaves a caller focusNode usable', (tester) async {
      final node = _node();
      await tester.pumpWidget(
        themedHost(StratumInkWell(onTap: _noop, focusNode: node, child: _box)),
      );
      await tester.pumpWidget(themedHost(_box));

      expect(() => node.addListener(_noop), returnsNormally);
    });

    testWidgets('the focus node swaps between internal and '
        'caller', (tester) async {
      final node = _node();
      Widget build(FocusNode? focusNode) => themedHost(
        StratumInkWell(onTap: _noop, focusNode: focusNode, child: _box),
      );

      await tester.pumpWidget(build(null));
      await tester.pumpWidget(build(node));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      await tester.pumpWidget(build(null));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(node.hasFocus, isFalse);
    });

    testWidgets('unmounting while the ring is mid-fade throws nothing', (
      tester,
    ) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      await tester.pumpWidget(
        themedHost(StratumInkWell(onTap: _noop, focusNode: node, child: _box)),
      );
      node.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      await tester.pumpWidget(themedHost(_box));

      expect(tester.takeException(), isNull);
    });

    testWidgets('focusedVisible shows the ring only in traditional mode', (
      tester,
    ) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      await tester.pumpWidget(
        themedHost(StratumInkWell(onTap: _noop, focusNode: node, child: _box)),
      );

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(_ring(tester), isTrue);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      await tester.pumpAndSettle();
      expect(_ring(tester), isFalse);
    });

    testWidgets('focused takes focus on tap and shows the ring', (
      tester,
    ) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTouch);
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            focusType: FocusType.focused,
            child: _box,
          ),
        ),
      );

      await tester.tap(find.byType(StratumInkWell));
      await tester.pumpAndSettle();

      expect(node.hasFocus, isTrue);
      expect(_ring(tester), isTrue);
    });

    testWidgets('focusedVisible leaves focus on another node '
        'after a tap', (tester) async {
      final other = _node();
      await tester.pumpWidget(
        themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(
                focusNode: other,
                child: const SizedBox(width: 10, height: 10),
              ),
              const StratumInkWell(onTap: _noop, child: _box),
            ],
          ),
        ),
      );
      other.requestFocus();
      await tester.pump();

      await tester.tap(find.byType(StratumInkWell));
      await tester.pump();

      expect(other.hasFocus, isTrue);
    });

    testWidgets('none cannot take focus and has no ring', (tester) async {
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            focusType: FocusType.none,
            child: _box,
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();

      expect(node.hasFocus, isFalse);
      expect(find.byType(StratumFocusBorder), findsNothing);
    });

    testWidgets('invisible takes focus and has no ring', (tester) async {
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            focusType: FocusType.invisible,
            child: _box,
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();

      expect(node.hasFocus, isTrue);
      expect(find.byType(StratumFocusBorder), findsNothing);
    });

    testWidgets('disabled cannot take focus', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            disabled: true,
            focusNode: node,
            child: _box,
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();

      expect(node.hasFocus, isFalse);
      expect(_ring(tester), isFalse);
    });

    testWidgets('the ring is the outside style at the surface radius, in '
        "the theme's border.subtle.blue while focused", (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      const radius = BorderRadius.all(Radius.circular(8));
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            borderRadius: radius,
            child: _box,
          ),
        ),
      );
      final ring = tester.widget<StratumFocusBorder>(
        find.byType(StratumFocusBorder),
      );
      expect(ring.insideEdge, isFalse);
      expect(ring.borderRadius, radius);
      expect(ring.customStyle, isNull);
      expect(_ringSide(tester).color.a, 0);

      node.requestFocus();
      await tester.pumpAndSettle();

      expect(
        _ringSide(tester).color,
        isSameColorAs(fakeTheme.color.border.subtle.blue),
      );
    });

    testWidgets('a hovered and focused surface shows the '
        'focused look', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      await tester.pumpWidget(
        themedHost(StratumInkWell(onTap: _noop, focusNode: node, child: _box)),
      );
      node.requestFocus();
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(StratumInkWell)));
      await tester.pumpAndSettle();

      expect(_overlayColor(tester), fakeHover);
      expect(_ring(tester), isTrue);
      expect(
        _ringSide(tester).color,
        isSameColorAs(fakeTheme.color.border.subtle.blue),
      );
    });

    testWidgets('a focused surface in another state still shows the '
        'ring; a disabled one takes no focus and shows none', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      final states = _states({WidgetState.error, WidgetState.selected});
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          key: ValueKey(disabled),
          onTap: _noop,
          focusNode: node,
          statesController: states,
          disabled: disabled,
          child: _box,
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(_ring(tester), isTrue);

      // A new, disabled surface on the same node and states.
      await tester.pumpWidget(build(disabled: true));
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(node.hasFocus, isFalse);
      expect(_ring(tester), isFalse);
      expect(_ringSide(tester).color.a, 0);
    });

    for (final mode in NavigationMode.values) {
      testWidgets('a focused surface that turns disabled loses focus and '
          'its ring in ${mode.name} mode', (tester) async {
        _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
        final node = _node();
        Widget build({required bool disabled}) => MediaQuery(
          data: MediaQueryData(navigationMode: mode),
          child: themedHost(
            StratumInkWell(
              onTap: _noop,
              focusNode: node,
              disabled: disabled,
              child: _box,
            ),
          ),
        );
        await tester.pumpWidget(build(disabled: false));
        node.requestFocus();
        await tester.pumpAndSettle();
        expect(_ring(tester), isTrue);

        await tester.pumpWidget(build(disabled: true));
        await tester.pumpAndSettle();
        expect(node.hasFocus, isFalse);
        expect(_ring(tester), isFalse);
      });
    }

    testWidgets('onFocusChange reports each change', (tester) async {
      final node = _node();
      final changes = <bool>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            onFocusChange: changes.add,
            child: _box,
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();
      node.unfocus();
      await tester.pump();

      expect(changes, [true, false]);
    });

    final directionalSurfaces =
        <String, StratumInkWell Function(FocusNode, {required bool autofocus})>{
          'a disabled surface': (node, {required autofocus}) => StratumInkWell(
            onTap: _noop,
            disabled: true,
            autofocus: autofocus,
            focusNode: node,
            child: _box,
          ),
          'a surface with focus type none': (node, {required autofocus}) =>
              StratumInkWell(
                onTap: _noop,
                focusType: FocusType.none,
                autofocus: autofocus,
                focusNode: node,
                child: _box,
              ),
          'a surface that cannot request focus': (node, {required autofocus}) =>
              StratumInkWell(
                onTap: _noop,
                canRequestFocus: false,
                autofocus: autofocus,
                focusNode: node,
                child: _box,
              ),
          'a hover-only surface': (node, {required autofocus}) =>
              StratumInkWell(
                onHover: (_) {},
                autofocus: autofocus,
                focusNode: node,
                child: _box,
              ),
        };

    for (final MapEntry(key: name, value: surface)
        in directionalSurfaces.entries) {
      testWidgets('keyboard and focus: $name takes no focus in directional '
          'mode', (tester) async {
        final node = _node();
        final sibling = _node();
        Widget host({required bool autofocus}) => _directionalAppHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumInkWell(onTap: _noop, focusNode: sibling, child: _box),
              surface(node, autofocus: autofocus),
            ],
          ),
        );

        await tester.pumpWidget(host(autofocus: true));
        await tester.pump();
        expect(node.hasFocus, isFalse, reason: 'autofocus');

        await tester.pumpWidget(host(autofocus: false));
        node.requestFocus();
        await tester.pump();
        expect(node.hasFocus, isFalse, reason: 'requestFocus');

        sibling.requestFocus();
        await tester.pump();
        final stops = <FocusNode?>[];
        for (var i = 0; i < 3; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          stops.add(FocusManager.instance.primaryFocus);
        }
        expect(stops, [sibling, sibling, sibling], reason: 'traversal');
      });
    }

    testWidgets('keyboard and focus: an enabled surface with a tap callback '
        'takes focus in directional mode', (tester) async {
      final node = _node();
      await tester.pumpWidget(
        _directionalAppHost(
          StratumInkWell(onTap: _noop, focusNode: node, child: _box),
        ),
      );
      node.requestFocus();
      await tester.pump();

      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets(
      'keyboard and focus: autofocus with no activation takes no focus in '
      'directional mode',
      (tester) async {
        final node = _node();
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              navigationMode: NavigationMode.directional,
            ),
            child: themedHost(
              StratumInkWell(
                onHover: (_) {},
                autofocus: true,
                focusNode: node,
                child: _box,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(node.hasFocus, isFalse);
      },
    );

    testWidgets(
      '(pin) autofocus with no activation stays unfocused in traditional '
      'mode',
      (tester) async {
        final node = _node();
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              navigationMode: NavigationMode.traditional,
            ),
            child: themedHost(
              StratumInkWell(
                onHover: (_) {},
                autofocus: true,
                focusNode: node,
                child: _box,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(node.hasFocus, isFalse);
      },
    );

    Widget twoSurfaces(
      FocusNode first,
      FocusNode second, {
      FocusType focusType = FocusType.focusedVisible,
    }) => _appHost(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumInkWell(
            onTap: _noop,
            focusNode: first,
            focusType: focusType,
            child: _box,
          ),
          StratumInkWell(
            onTap: _noop,
            focusNode: second,
            focusType: focusType,
            child: _box,
          ),
        ],
      ),
    );

    Future<void> mousePress(WidgetTester tester, Finder target) =>
        tester.tap(target, kind: PointerDeviceKind.mouse);

    Future<void> tabToFirst(WidgetTester tester, FocusNode first) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(first.hasPrimaryFocus, isTrue);
      expect(_ringAt(tester, 0), isTrue);
    }

    testWidgets(
      'keyboard and focus: a mouse press after Tab hides the ring and focus '
      'stays',
      (tester) async {
        final first = _node();
        await tester.pumpWidget(twoSurfaces(first, _node()));
        await tabToFirst(tester, first);

        await mousePress(tester, find.byType(StratumInkWell).last);
        await tester.pumpAndSettle();

        expect(_ringAt(tester, 0), isFalse);
        expect(first.hasPrimaryFocus, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'keyboard and focus: a key after the press brings the ring back with '
      'no focus move',
      (tester) async {
        final first = _node();
        await tester.pumpWidget(twoSurfaces(first, _node()));
        await tabToFirst(tester, first);
        await mousePress(tester, find.byType(StratumInkWell).last);
        await tester.pumpAndSettle();
        expect(_ringAt(tester, 0), isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.pumpAndSettle();

        expect(_ringAt(tester, 0), isTrue);
        expect(first.hasPrimaryFocus, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('keyboard and focus: a press on a blank area hides the ring', (
      tester,
    ) async {
      final first = _node();
      await tester.pumpWidget(twoSurfaces(first, _node()));
      await tabToFirst(tester, first);

      await tester.tapAt(const Offset(2, 2), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(_ringAt(tester, 0), isFalse);
      expect(first.hasPrimaryFocus, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'keyboard and focus: the focused type shows its ring after a mouse '
      'press',
      (tester) async {
        final node = _node();
        await tester.pumpWidget(
          themedHost(
            StratumInkWell(
              onTap: _noop,
              focusNode: node,
              focusType: FocusType.focused,
              child: _box,
            ),
          ),
        );

        await mousePress(tester, find.byType(StratumInkWell));
        await tester.pumpAndSettle();

        expect(node.hasFocus, isTrue);
        expect(_ring(tester), isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'keyboard and focus: focus moved by code follows the last input',
      (tester) async {
        final first = _node();
        final second = _node();
        await tester.pumpWidget(twoSurfaces(first, second));

        await tester.tapAt(const Offset(2, 2), kind: PointerDeviceKind.mouse);
        first.requestFocus();
        await tester.pumpAndSettle();
        expect(_ringAt(tester, 0), isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        second.requestFocus();
        await tester.pumpAndSettle();
        first.requestFocus();
        await tester.pumpAndSettle();

        expect(first.hasPrimaryFocus, isTrue);
        expect(_ringAt(tester, 0), isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('StratumInkWell semantics', () {
    testWidgets('an activation callback gives an enabled button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled gives a dimmed button with no action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(onTap: _noop, disabled: true, child: _box),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('onHover alone gives no button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(StratumInkWell(onHover: (_) {}, child: _box)),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(isButton: false, hasEnabledState: false),
      );
      handle.dispose();
    });

    testWidgets('semantics hands the role to the caller', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(checked: true),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: false,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a label-only semantics keeps the button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(label: 'Open settings'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Open settings',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('button false opts out even with a label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(button: false, label: 'Close'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Close',
          isButton: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('an image semantics keeps the button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(image: true, label: 'Avatar'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Avatar',
          isImage: true,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a header semantics keeps the button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(header: true, label: 'Recent'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Recent',
          isHeader: true,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a selected semantics keeps the button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(selected: true, label: 'Week'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Week',
          hasSelectedState: true,
          isSelected: true,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('an enabled semantics keeps the button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(enabled: true, label: 'Save'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a caller enabled false wins over the surface', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(enabled: false, label: 'Save'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a none role keeps the button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(
              role: SemanticsRole.none,
              label: 'Save',
            ),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a label-only semantics with no activation callback '
        'adds no button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onHover: (_) {},
            semantics: const SemanticsProperties(label: 'Status'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Status',
          isButton: false,
          hasEnabledState: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('a false-valued role field still removes the '
        'button role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            semantics: SemanticsProperties(checked: false, label: 'Mute'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Mute',
          isButton: false,
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a disabled label-only semantics reads as a dimmed '
        'button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            disabled: true,
            semantics: SemanticsProperties(label: 'Open settings'),
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          label: 'Open settings',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('excludeFromSemantics adds nothing', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            excludeFromSemantics: true,
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(isButton: false, hasTapAction: false),
      );
      handle.dispose();
    });

    testWidgets('excludeFromSemantics keeps the caller semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            excludeFromSemantics: true,
            semantics: SemanticsProperties(label: 'Open settings'),
            child: _box,
          ),
        ),
      );

      expect(find.bySemanticsLabel('Open settings'), findsOneWidget);
      handle.dispose();
    });

    testWidgets("a caller identifier sits on the surface's one "
        'node', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('en');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            onSecondaryTap: _noop,
            semantics: SemanticsProperties(
              identifier: 'surface',
              label: 'Open',
            ),
            child: _box,
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(
        node,
        isSemantics(
          identifier: 'surface',
          label: 'Open',
          isButton: true,
          hasTapAction: true,
          customActions: [const CustomSemanticsAction(label: 'Show menu')],
        ),
      );
      expect(node.childrenCount, 0);
      handle.dispose();
    });

    testWidgets('a caller identifier set after the first build '
        "still sits on the surface's one node", (tester) async {
      final handle = tester.ensureSemantics();
      Widget host(String? identifier) => themedHost(
        StratumInkWell(
          onTap: _noop,
          semantics: SemanticsProperties(identifier: identifier, label: 'Open'),
          child: _box,
        ),
      );
      await tester.pumpWidget(host(null));
      await tester.pumpWidget(host('surface'));

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(
        node,
        isSemantics(
          identifier: 'surface',
          label: 'Open',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(node.childrenCount, 0);
      handle.dispose();
    });

    testWidgets('with excludeFromSemantics a caller '
        'identifier keeps its own node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            onSecondaryTap: _noop,
            excludeFromSemantics: true,
            semantics: SemanticsProperties(
              identifier: 'surface',
              label: 'Open',
            ),
            child: _box,
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(node, isSemantics(identifier: 'surface', label: 'Open'));
      expect(node.rect.size, tester.getSize(find.byType(StratumInkWell)));
      handle.dispose();
    });

    testWidgets("a caller's custom actions share the surface "
        'node with its secondary action', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('en');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: () => log.add('tap'),
            onSecondaryTap: () => log.add('secondary'),
            semantics: SemanticsProperties(
              label: 'Row',
              customSemanticsActions: {
                const CustomSemanticsAction(label: 'Archive'): () =>
                    log.add('archive'),
              },
            ),
            child: _box,
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(
        node,
        isSemantics(label: 'Row', isButton: true, hasTapAction: true),
      );
      expect(_customLabels(node), {'Archive', 'Show menu'});
      expect(node.childrenCount, 0);

      _performCustom(node, 'Archive');
      expect(log, ['archive']);
      _performCustom(node, 'Show menu');
      expect(log, ['archive', 'secondary']);
      handle.dispose();
    });

    testWidgets('a caller action with the secondary '
        "action's label wins", (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: () => log.add('tap'),
            onSecondaryTap: () => log.add('secondary'),
            secondaryTapSemanticsLabel: 'More',
            semantics: SemanticsProperties(
              customSemanticsActions: {
                const CustomSemanticsAction(label: 'More'): () =>
                    log.add('caller'),
              },
            ),
            child: _box,
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(node.getSemanticsData().customSemanticsActionIds?.length, 1);
      expect(_customLabels(node), {'More'});

      _performCustom(node, 'More');
      expect(log, ['caller']);
      handle.dispose();
    });

    testWidgets("a caller's semantic tap on a surface with no onTap sits on "
        'its one node and runs in place of the primary action', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onDoubleTap: () => log.add('double'),
            semantics: SemanticsProperties(
              label: 'Open',
              onTap: () => log.add('caller'),
            ),
            child: _box,
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(
        node,
        isSemantics(label: 'Open', isButton: true, hasTapAction: true),
      );
      expect(node.childrenCount, 0);

      await _semanticTap(tester);
      expect(log, ['caller']);
      handle.dispose();
    });

    testWidgets('with excludeFromSemantics the caller keeps '
        'its custom actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            excludeFromSemantics: true,
            semantics: SemanticsProperties(
              label: 'Row',
              customSemanticsActions: {
                const CustomSemanticsAction(label: 'Archive'): _noop,
              },
            ),
            child: _box,
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(_customLabels(node), contains('Archive'));
      expect(node.rect.size, tester.getSize(find.byType(StratumInkWell)));
      handle.dispose();
    });

    test('_withoutCustomActions copies every field of '
        'SemanticsProperties but the custom actions', () {
      // `flutter test` disables `Isolate.resolvePackageUri`, so read the
      // package config the project resolved against.
      final config = File('../.dart_tool/package_config.json');
      final packages =
          (jsonDecode(config.readAsStringSync())
                  as Map<String, Object?>)['packages']!
              as List<Object?>;
      final flutter = packages.cast<Map<String, Object?>>().singleWhere(
        (package) => package['name'] == 'flutter',
      );
      // A package root names a directory, with or without the final slash.
      final root = config.absolute.uri.resolve('${flutter['rootUri']}/');
      final source = File.fromUri(
        root.resolve('lib/src/semantics/semantics.dart'),
      ).readAsStringSync();
      final start = source.indexOf('const SemanticsProperties({');
      final end = source.indexOf('}) : assert(', start);
      final parameters = RegExp(r'this\.\w+')
          .allMatches(source.substring(start, end))
          .length;

      // The fields `_withoutCustomActions` copies, plus the custom actions.
      const copiedFields = 77;
      expect(
        parameters,
        copiedFields + 1,
        reason:
            'Flutter changed the SemanticsProperties constructor: copy the '
            'new field in _withoutCustomActions in ink_well.dart, then update '
            'this count',
      );
    });
  });

  group('tapSurfaceHeadingLevel', () {
    int? level(
      SemanticsProperties? semantics, {
      bool isWeb = true,
      bool hasActivation = true,
      bool excludeFromSemantics = false,
    }) => tapSurfaceHeadingLevel(
      isWeb: isWeb,
      hasActivation: hasActivation,
      excludeFromSemantics: excludeFromSemantics,
      semantics: semantics,
    );

    test('a header button on web takes level 2', () {
      expect(
        level(const SemanticsProperties(header: true, label: 'Recent')),
        2,
      );
    });

    test('a caller button true splits with no callback', () {
      const semantics = SemanticsProperties(button: true, header: true);
      expect(level(semantics, hasActivation: false), 2);
    });

    test('a caller button true wins over a link', () {
      const semantics = SemanticsProperties(
        button: true,
        link: true,
        header: true,
      );
      expect(level(semantics, hasActivation: false), 2);
    });

    test('native platforms never split', () {
      expect(
        level(const SemanticsProperties(header: true), isWeb: false),
        isNull,
      );
      expect(
        level(const SemanticsProperties(headingLevel: 3), isWeb: false),
        isNull,
      );
    });

    test('no header and no headingLevel gives no split', () {
      expect(level(null), isNull);
      expect(level(const SemanticsProperties(label: 'Recent')), isNull);
      expect(
        level(const SemanticsProperties(header: false, label: 'Recent')),
        isNull,
      );
      expect(
        level(const SemanticsProperties(image: true, label: 'Avatar')),
        isNull,
      );
    });

    test('a headingLevel from 1 to 6 sets the level', () {
      for (var value = 1; value <= 6; value++) {
        expect(level(SemanticsProperties(headingLevel: value)), value);
      }
    });

    test('a headingLevel wins over header', () {
      expect(
        level(const SemanticsProperties(header: true, headingLevel: 4)),
        4,
      );
    });

    test('a role of none still splits', () {
      expect(
        level(
          const SemanticsProperties(role: SemanticsRole.none, header: true),
        ),
        2,
      );
    });

    test('a node that is no button gives no split', () {
      expect(
        level(const SemanticsProperties(header: true), hasActivation: false),
        isNull,
      );
      expect(
        level(const SemanticsProperties(link: true, header: true)),
        isNull,
      );
      expect(
        level(const SemanticsProperties(role: SemanticsRole.tab, header: true)),
        isNull,
      );
    });

    test('a caller button false gives no split', () {
      expect(
        level(const SemanticsProperties(button: false, header: true)),
        isNull,
      );
    });

    test('excludeFromSemantics gives no split', () {
      expect(
        level(
          const SemanticsProperties(header: true),
          excludeFromSemantics: true,
        ),
        isNull,
      );
      expect(
        level(
          const SemanticsProperties(button: true, header: true),
          excludeFromSemantics: true,
        ),
        isNull,
      );
    });
  });

  group('tapSurfaceCallerSemantics', () {
    /// A caller semantics with many fields set besides `header` and
    /// `headingLevel`, so the tripwire sees any field the subclass drops.
    SemanticsProperties properties({
      bool? header,
      int? headingLevel,
      TextDirection? textDirection = TextDirection.ltr,
    }) => SemanticsProperties(
      header: header,
      headingLevel: headingLevel,
      textDirection: textDirection,
      label: 'Recent',
      value: '3 new',
      hint: 'Opens the list',
      tooltip: 'Recent items',
      identifier: 'recent',
      enabled: true,
      selected: false,
      focused: true,
      image: true,
      liveRegion: true,
      onTap: _noop,
      onLongPress: _noop,
    );

    /// Pumps [node] under one container node and returns that node's data.
    Future<SemanticsData> dataOf(
      WidgetTester tester,
      Widget node, {
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: Center(child: Semantics(container: true, child: node)),
        ),
      );
      return tester.getSemantics(find.byWidget(node)).getSemanticsData();
    }

    testWidgets('drops header and headingLevel and keeps every other '
        'field', (tester) async {
      final handle = tester.ensureSemantics();
      final plain = await dataOf(
        tester,
        Semantics.fromProperties(
          properties: properties(header: true, headingLevel: 3),
          child: _box,
        ),
      );
      final stripped = await dataOf(
        tester,
        tapSurfaceCallerSemantics(
          withoutHeading: true,
          underSurface: false,
          properties: properties(header: true, headingLevel: 3),
          child: _box,
        ),
      );
      final expected = await dataOf(
        tester,
        Semantics.fromProperties(properties: properties(), child: _box),
      );

      expect(plain.flagsCollection.isHeader, isTrue);
      expect(plain.headingLevel, 3);
      expect(stripped.flagsCollection.isHeader, isFalse);
      expect(stripped.headingLevel, 0);
      expect(stripped, expected);
      handle.dispose();
    });

    testWidgets('takes the ambient direction like Semantics', (tester) async {
      final handle = tester.ensureSemantics();
      final stripped = await dataOf(
        tester,
        tapSurfaceCallerSemantics(
          withoutHeading: true,
          underSurface: false,
          properties: properties(
            header: true,
            headingLevel: 3,
            textDirection: null,
          ),
          child: _box,
        ),
        direction: TextDirection.rtl,
      );
      final expected = await dataOf(
        tester,
        Semantics.fromProperties(
          properties: properties(textDirection: null),
          child: _box,
        ),
        direction: TextDirection.rtl,
      );

      expect(stripped.textDirection, TextDirection.rtl);
      expect(stripped, expected);
      handle.dispose();
    });

    testWidgets('an update keeps header and headingLevel off', (tester) async {
      final handle = tester.ensureSemantics();
      await dataOf(
        tester,
        tapSurfaceCallerSemantics(
          withoutHeading: true,
          underSurface: false,
          properties: const SemanticsProperties(header: true, label: 'Old'),
          child: _box,
        ),
      );
      final updated = await dataOf(
        tester,
        tapSurfaceCallerSemantics(
          withoutHeading: true,
          underSurface: false,
          properties: const SemanticsProperties(headingLevel: 4, label: 'New'),
          child: _box,
        ),
      );

      expect(updated.label, 'New');
      expect(updated.flagsCollection.isHeader, isFalse);
      expect(updated.headingLevel, 0);
      handle.dispose();
    });
  });

  group('StratumInkWell gestures', () {
    testWidgets('tap, long press, and secondary tap call back', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: () => calls.add('tap'),
            onLongPress: () => calls.add('long'),
            onSecondaryTap: () => calls.add('secondary'),
            child: _box,
          ),
        ),
      );
      final target = find.byType(StratumInkWell);

      await tester.tap(target);
      await tester.pumpAndSettle();
      await tester.longPress(target);
      await tester.pumpAndSettle();
      await tester.tap(
        target,
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(calls, ['tap', 'long', 'secondary']);
    });

    testWidgets('a double tap calls onDoubleTap', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        themedHost(StratumInkWell(onDoubleTap: () => count++, child: _box)),
      );
      final target = find.byType(StratumInkWell);

      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(target);
      await tester.pumpAndSettle();

      expect(count, 1);
    });

    testWidgets('disabled calls nothing', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: () => calls.add('tap'),
            onLongPress: () => calls.add('long'),
            disabled: true,
            child: _box,
          ),
        ),
      );
      final target = find.byType(StratumInkWell);

      await tester.tap(target);
      await tester.longPress(target);
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
    });

    testWidgets('Enter calls onTap on a focused widget', (tester) async {
      var taps = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: StratumInkWell(
              onTap: () => taps++,
              focusNode: node,
              child: _box,
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('onHover alone reports enter and exit', (tester) async {
      final hovers = <bool>[];
      await tester.pumpWidget(
        themedHost(StratumInkWell(onHover: hovers.add, child: _box)),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();

      await gesture.moveTo(tester.getCenter(find.byType(StratumInkWell)));
      await tester.pump();
      await gesture.moveTo(Offset.zero);
      await tester.pump();

      expect(hovers, [true, false]);
    });
  });

  group('StratumInkWell inside a disabled component', () {
    testWidgets('a press already down is '
        'cancelled when the component turns disabled and runs no tap', (
      tester,
    ) async {
      var taps = 0;
      final states = _states({});
      // One instance across both pumps, so only the disabled scope tells
      // the surface about the flip.
      final surface = StratumInkWell(
        onTap: () => taps++,
        statesController: states,
        child: _box,
      );
      Widget build({required bool disabled}) =>
          themedHost(_Component(disabled: disabled, child: surface));
      await tester.pumpWidget(build(disabled: false));
      final press = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kPressTimeout);
      expect(states.value, contains(WidgetState.pressed));

      await tester.pumpWidget(build(disabled: true));
      expect(states.value, isNot(contains(WidgetState.pressed)));
      await press.up();
      await tester.pump(kDoubleTapTimeout);

      expect(taps, 0);
    });

    testWidgets('a long press already down never fires once '
        'the component turns disabled', (tester) async {
      var longPresses = 0;
      Widget build({required bool disabled}) => themedHost(
        _Component(
          disabled: disabled,
          child: StratumInkWell(onLongPress: () => longPresses++, child: _box),
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      final press = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kPressTimeout);

      await tester.pumpWidget(build(disabled: true));
      await tester.pump(kLongPressTimeout);
      await press.up();
      await tester.pumpAndSettle();

      expect(longPresses, 0);
    });

    testWidgets('it reads as a dimmed button with no action, '
        'as its own disabled gives', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const _Component(
            disabled: true,
            child: StratumInkWell(onTap: _noop, child: _box),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('enabled again, it takes taps', (tester) async {
      var taps = 0;
      Widget build({required bool disabled}) => themedHost(
        _Component(
          disabled: disabled,
          child: StratumInkWell(onTap: () => taps++, child: _box),
        ),
      );
      await tester.pumpWidget(build(disabled: true));
      await tester.pumpWidget(build(disabled: false));

      await tester.tap(find.byType(StratumInkWell));
      await tester.pump(kDoubleTapTimeout);

      expect(taps, 1);
    });
  });

  group('StratumInkWell hover on a disabled flip', () {
    Future<TestGesture> hoverOver(WidgetTester tester) async {
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(StratumInkWell)));
      await tester.pump();
      return mouse;
    }

    testWidgets('turning disabled under the pointer calls '
        'onHover(false) once', (tester) async {
      final hovers = <bool>[];
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHover: hovers.add,
          disabled: disabled,
          child: _box,
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      await hoverOver(tester);

      await tester.pumpWidget(build(disabled: true));
      await tester.pump();

      expect(hovers, [true, false]);
    });

    testWidgets('a component turning disabled under the '
        'pointer calls onHover(false) once', (tester) async {
      final hovers = <bool>[];
      // One instance across the pumps, so only the disabled scope tells
      // the surface about the flip.
      final surface = StratumInkWell(
        onTap: _noop,
        onHover: hovers.add,
        child: _box,
      );
      Widget build({required bool disabled}) =>
          themedHost(_Component(disabled: disabled, child: surface));
      await tester.pumpWidget(build(disabled: false));
      await hoverOver(tester);

      await tester.pumpWidget(build(disabled: true));
      await tester.pump();

      expect(hovers, [true, false]);
    });

    testWidgets('while disabled, the pointer leaving and '
        'coming back calls nothing', (tester) async {
      final hovers = <bool>[];
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHover: hovers.add,
          disabled: disabled,
          child: _box,
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      final mouse = await hoverOver(tester);
      await tester.pumpWidget(build(disabled: true));
      await tester.pump();

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await mouse.moveTo(tester.getCenter(find.byType(StratumInkWell)));
      await tester.pump();

      expect(hovers, [true, false]);
    });

    testWidgets('enabled again under a still pointer, '
        'onHover(true) fires once within one frame', (tester) async {
      final hovers = <bool>[];
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHover: hovers.add,
          disabled: disabled,
          child: _box,
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      await hoverOver(tester);
      await tester.pumpWidget(build(disabled: true));
      await tester.pump();

      await tester.pumpWidget(build(disabled: false));
      await tester.pump();

      expect(hovers, [true, false, true]);
    });

    testWidgets('a component enabled again under a still '
        'pointer calls onHover(true) once within one frame', (tester) async {
      final hovers = <bool>[];
      final surface = StratumInkWell(
        onTap: _noop,
        onHover: hovers.add,
        child: _box,
      );
      Widget build({required bool disabled}) =>
          themedHost(_Component(disabled: disabled, child: surface));
      await tester.pumpWidget(build(disabled: false));
      await hoverOver(tester);
      await tester.pumpWidget(build(disabled: true));
      await tester.pump();

      await tester.pumpWidget(build(disabled: false));
      await tester.pump();

      expect(hovers, [true, false, true]);
    });

    testWidgets('enabled again after the pointer left, '
        'onHover is not called', (tester) async {
      final hovers = <bool>[];
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHover: hovers.add,
          disabled: disabled,
          child: _box,
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      final mouse = await hoverOver(tester);
      await tester.pumpWidget(build(disabled: true));
      await tester.pump();
      await mouse.moveTo(Offset.zero);
      await tester.pump();

      await tester.pumpWidget(build(disabled: false));
      await tester.pump();

      expect(hovers, [true, false]);
    });

    testWidgets('with no '
        'activation callback, onHover follows the flip both ways', (
      tester,
    ) async {
      final hovers = <bool>[];
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(onHover: hovers.add, disabled: disabled, child: _box),
      );
      await tester.pumpWidget(build(disabled: false));
      await hoverOver(tester);

      await tester.pumpWidget(build(disabled: true));
      await tester.pump();
      await tester.pumpWidget(build(disabled: false));
      await tester.pump();

      expect(hovers, [true, false, true]);
    });

    testWidgets("an onHover that sets an ancestor's state on "
        'the flip runs after the frame, with no build error', (tester) async {
      final hovers = <bool>[];
      var disabled = false;
      late StateSetter setHost;
      await tester.pumpWidget(
        themedHost(
          StatefulBuilder(
            builder: (context, setState) {
              setHost = setState;
              return StratumInkWell(
                onTap: _noop,
                disabled: disabled,
                onHover: (value) => setState(() => hovers.add(value)),
                child: _box,
              );
            },
          ),
        ),
      );
      await hoverOver(tester);

      setHost(() => disabled = true);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(hovers, [true, false]);
    });
  });

  group('StratumInkWell context-menu key', () {
    testWidgets('the context-menu key calls '
        'onSecondaryTap', (tester) async {
      var calls = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onSecondaryTap: () => calls++,
            focusNode: node,
            child: _box,
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);

      expect(calls, 1);
    });

    testWidgets('Shift+F10 calls onSecondaryTap', (tester) async {
      var calls = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onSecondaryTap: () => calls++,
            focusNode: node,
            child: _box,
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await _shiftF10(tester);

      expect(calls, 1);
    });

    testWidgets('neither key fires while disabled', (tester) async {
      var calls = 0;
      final inner = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onSecondaryTap: () => calls++,
            disabled: true,
            child: Focus(focusNode: inner, child: _box),
          ),
        ),
      );
      inner.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await _shiftF10(tester);

      expect(calls, 0);
    });

    testWidgets('the semantics action takes secondaryTapSemanticsLabel', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onSecondaryTap: _noop,
            secondaryTapSemanticsLabel: 'Row options',
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Row options')],
        ),
      );
      handle.dispose();
    });

    testWidgets('the semantics action falls back to showMenuTooltip', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('en'),
          delegates: const [
            _MenuLocalizationsDelegate(),
            DefaultWidgetsLocalizations.delegate,
          ],
          child: themedHost(
            const StratumInkWell(onSecondaryTap: _noop, child: _box),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Open menu')],
        ),
      );
      handle.dispose();
    });

    testWidgets("without localizations the semantics action reads 'Show "
        "menu'", (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('en');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onSecondaryTap: _noop, child: _box)),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Show menu')],
        ),
      );
      handle.dispose();
    });

    testWidgets('under th the action reads the Thai '
        'built-in label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _localeHost(
          const Locale('th'),
          const StratumInkWell(onSecondaryTap: _noop, child: _box),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'แสดงเมนู')],
        ),
      );
      handle.dispose();
    });

    testWidgets('under ja the action reads the English '
        'built-in label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _localeHost(
          const Locale('ja'),
          const StratumInkWell(onSecondaryTap: _noop, child: _box),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Show menu')],
        ),
      );
      handle.dispose();
    });

    testWidgets('under th secondaryTapSemanticsLabel wins '
        'over the built-in label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _localeHost(
          const Locale('th'),
          const StratumInkWell(
            onSecondaryTap: _noop,
            secondaryTapSemanticsLabel: 'Row options',
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Row options')],
        ),
      );
      handle.dispose();
    });

    testWidgets('under th the material showMenuTooltip wins over '
        'the built-in label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('th'),
          delegates: const [
            _MenuLocalizationsDelegate(),
            DefaultWidgetsLocalizations.delegate,
          ],
          child: themedHost(
            const StratumInkWell(onSecondaryTap: _noop, child: _box),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Open menu')],
        ),
      );
      handle.dispose();
    });

    testWidgets('the action label follows the app language from '
        'English to Thai', (tester) async {
      final handle = tester.ensureSemantics();
      const surface = StratumInkWell(onSecondaryTap: _noop, child: _box);
      await tester.pumpWidget(_localeHost(const Locale('en'), surface));
      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'Show menu')],
        ),
      );

      await tester.pumpWidget(_localeHost(const Locale('th'), surface));

      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          customActions: [const CustomSemanticsAction(label: 'แสดงเมนู')],
        ),
      );
      handle.dispose();
    });

    testWidgets('toggling disabled keeps the child State', (tester) async {
      Widget build({required bool disabled}) => themedHost(
        StratumInkWell(
          onSecondaryTap: _noop,
          disabled: disabled,
          child: const _Probe(),
        ),
      );

      await tester.pumpWidget(build(disabled: false));
      final before = tester.state(find.byType(_Probe));
      await tester.pumpWidget(build(disabled: true));

      expect(tester.state(find.byType(_Probe)), same(before));
    });

    testWidgets('a disabled surface has no semantics action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onSecondaryTap: _noop,
            disabled: true,
            child: _box,
          ),
        ),
      );

      final data = tester
          .getSemantics(find.byType(StratumInkWell))
          .getSemanticsData();
      expect(data.customSemanticsActionIds ?? const <int>[], isEmpty);
      handle.dispose();
    });
  });

  group('StratumInkWell shortcuts', () {
    testWidgets('a binding fires only while the surface '
        'has focus', (tester) async {
      var calls = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            shortcuts: {_controlKey: () => calls++},
            focusNode: node,
            child: _box,
          ),
        ),
      );

      await _controlK(tester);
      expect(calls, 0);

      node.requestFocus();
      await tester.pump();
      await _controlK(tester);
      expect(calls, 1);
    });

    testWidgets('a binding never fires while disabled', (tester) async {
      var calls = 0;
      final inner = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            disabled: true,
            shortcuts: {_controlKey: () => calls++},
            child: Focus(focusNode: inner, child: _box),
          ),
        ),
      );
      inner.requestFocus();
      await tester.pump();

      await _controlK(tester);

      expect(calls, 0);
    });

    testWidgets('an empty map builds no CallbackShortcuts', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );
      expect(find.byType(CallbackShortcuts), findsNothing);

      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(
            onTap: _noop,
            shortcuts: {_keyA: _noop},
            child: _box,
          ),
        ),
      );
      expect(find.byType(CallbackShortcuts), findsOneWidget);
    });

    testWidgets('an unmodified binding is skipped inside a TextField', (
      tester,
    ) async {
      var letters = 0;
      var commands = 0;
      final field = _node();
      await tester.pumpWidget(
        _appHost(
          StratumInkWell(
            onTap: _noop,
            shortcuts: {_keyA: () => letters++, _controlKey: () => commands++},
            child: SizedBox(width: 200, child: TextField(focusNode: field)),
          ),
        ),
      );
      field.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await _controlK(tester);

      expect(letters, 0);
      expect(commands, 1);
    });

    testWidgets('a binding does not fire while focus rests on '
        'another surface', (tester) async {
      var calls = 0;
      final rowNode = _node();
      final otherNode = _node();
      await tester.pumpWidget(
        themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumInkWell(
                onTap: _noop,
                shortcuts: {_controlKey: () => calls++},
                focusNode: rowNode,
                child: _box,
              ),
              StratumInkWell(onTap: _noop, focusNode: otherNode, child: _box),
            ],
          ),
        ),
      );

      otherNode.requestFocus();
      await tester.pump();
      await _controlK(tester);

      expect(calls, 0);
    });

    testWidgets('a shortcut-only surface takes focus on the caller node', (
      tester,
    ) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final handle = tester.ensureSemantics();
      var calls = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            shortcuts: {_keyA: () => calls++},
            focusNode: node,
            child: _box,
          ),
        ),
      );

      node.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);

      expect(node.hasPrimaryFocus, isTrue);
      expect(calls, 1);
      expect(_ring(tester), isTrue);
      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(isButton: false, isFocusable: true, isFocused: true),
      );
      handle.dispose();
    });
  });

  group('StratumInkWell activation keys', () {
    /// Pumps the surface [build] returns with its node focused.
    Future<FocusNode> pumpFocused(
      WidgetTester tester,
      StratumInkWell Function(FocusNode node) build,
    ) async {
      final node = _node();
      await tester.pumpWidget(themedHost(build(node)));
      node.requestFocus();
      await tester.pump();
      return node;
    }

    /// Presses and releases [key] once.
    Future<void> tapKey(WidgetTester tester, _ActivationKey key) async {
      await _keyDown(tester, key);
      await _keyUp(tester, key);
    }

    /// A surface above a plain focusable node, so a test can move focus off
    /// the surface and back.
    Future<(FocusNode, FocusNode)> pumpBesideOther(
      WidgetTester tester,
      StratumInkWell Function(FocusNode node) build,
    ) async {
      final node = _node();
      final other = _node();
      await tester.pumpWidget(
        themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              build(node),
              Focus(focusNode: other, child: _box),
            ],
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      return (node, other);
    }

    testWidgets('enter and space run onTap on key up, never on key down', (
      tester,
    ) async {
      var taps = 0;
      await pumpFocused(
        tester,
        (node) =>
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
      );

      for (final key in [_enterKey, _spaceKey]) {
        final before = taps;
        await _keyDown(tester, key);
        expect(taps, before);
        await _keyUp(tester, key);
        expect(taps, before + 1);
      }
    });

    testWidgets(
      'every activation key works on every platform with no shortcut table '
      'above',
      (tester) async {
        var taps = 0;
        final node = _node();
        Widget host({required bool withTable}) {
          final surface = StratumInkWell(
            onTap: () => taps++,
            focusNode: node,
            child: _box,
          );
          return themedHost(
            withTable
                ? Shortcuts(shortcuts: const {}, child: surface)
                : surface,
          );
        }

        for (final withTable in [false, true]) {
          await tester.pumpWidget(host(withTable: withTable));
          node.requestFocus();
          await tester.pump();
          for (final key in _activationKeys) {
            final before = taps;
            await _keyDown(tester, key);
            expect(taps, before, reason: '${key.logical} runs on down');
            await _keyUp(tester, key);
            expect(taps, before + 1, reason: '${key.logical} runs on up');
          }
        }
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('a held key runs nothing on repeat and keeps the pressed '
        'overlay', (tester) async {
      var taps = 0;
      await pumpFocused(
        tester,
        (node) =>
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
      );

      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      for (var i = 0; i < 3; i++) {
        await _keyRepeat(tester, _enterKey);
      }
      await _expectPressedOverlay(tester, shown: true);
      expect(taps, 0);

      await _keyUp(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: false);
      expect(taps, 1);
    });

    testWidgets('a second activation key during a press runs nothing; the '
        "first key's release runs once", (tester) async {
      var taps = 0;
      await pumpFocused(
        tester,
        (node) =>
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
      );

      await _keyDown(tester, _spaceKey);
      await _keyDown(tester, _enterKey);
      await _keyUp(tester, _enterKey);
      expect(taps, 0);
      await _expectPressedOverlay(tester, shown: true);

      await _keyUp(tester, _spaceKey);
      expect(taps, 1);
      await _expectPressedOverlay(tester, shown: false);
    });

    testWidgets('focus leaving mid-press clears the overlay and runs nothing', (
      tester,
    ) async {
      var taps = 0;
      final (node, other) = await pumpBesideOther(
        tester,
        (node) =>
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
      );

      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      other.requestFocus();
      await tester.pump();
      await _expectPressedOverlay(tester, shown: false);
      await _keyUp(tester, _enterKey);
      expect(taps, 0);

      node.requestFocus();
      await tester.pump();
      await tapKey(tester, _enterKey);
      expect(taps, 1);
    });

    testWidgets('turning disabled mid-press clears the overlay and runs '
        'nothing', (tester) async {
      var taps = 0;
      final node = _node();
      // One instance across the flip, so only the disabled scope tells the
      // surface.
      final scopedSurface = StratumInkWell(
        onTap: () => taps++,
        focusNode: node,
        child: _box,
      );
      final builds = <String, Widget Function({required bool disabled})>{
        'the disabled flag': ({required disabled}) => MediaQuery(
          data: const MediaQueryData(
            navigationMode: NavigationMode.directional,
          ),
          child: themedHost(
            StratumInkWell(
              onTap: () => taps++,
              disabled: disabled,
              focusNode: node,
              child: _box,
            ),
          ),
        ),
        'a disabled component': ({required disabled}) => MediaQuery(
          data: const MediaQueryData(
            navigationMode: NavigationMode.directional,
          ),
          child: themedHost(
            _Component(disabled: disabled, child: scopedSurface),
          ),
        ),
      };

      for (final MapEntry(key: name, value: build) in builds.entries) {
        taps = 0;
        await tester.pumpWidget(build(disabled: false));
        node.requestFocus();
        await tester.pump();

        await _keyDown(tester, _enterKey);
        await _expectPressedOverlay(tester, shown: true);
        await tester.pumpWidget(build(disabled: true));
        await _expectPressedOverlay(tester, shown: false);
        await _keyUp(tester, _enterKey);
        expect(taps, 0, reason: name);

        await tester.pumpWidget(build(disabled: false));
        node.requestFocus();
        await tester.pump();
        await tapKey(tester, _enterKey);
        expect(taps, 1, reason: name);
      }
    });

    testWidgets('an activation key plays the tap sound once per press', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var sounds = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'SystemSound.play') sounds++;
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        final node = _node();
        Widget host({required bool feedback}) => themedHost(
          StratumInkWell(
            onTap: _noop,
            enableFeedback: feedback,
            focusNode: node,
            child: _box,
          ),
        );
        await tester.pumpWidget(host(feedback: true));
        node.requestFocus();
        await tester.pump();

        await _keyDown(tester, _enterKey);
        await _keyRepeat(tester, _enterKey);
        expect(sounds, 0);
        await _keyUp(tester, _enterKey);
        expect(sounds, 1);

        await tester.pumpWidget(host(feedback: false));
        await tapKey(tester, _enterKey);
        expect(sounds, 1);
      });
    });

    testWidgets('a pointer press and a key press that overlap give one '
        'feedback, as a plain pointer gesture and a plain key press each do', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var feedback = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'SystemSound.play' ||
                call.method == 'HapticFeedback.vibrate') {
              feedback++;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );

        for (final (name, isLongPress) in [
          ('tap', false),
          ('long press', true),
        ]) {
          final node = _node();
          await tester.pumpWidget(
            themedHost(
              StratumInkWell(
                key: ValueKey(name),
                onTap: isLongPress ? null : _noop,
                onLongPress: isLongPress ? _noop : null,
                focusNode: node,
                child: _box,
              ),
            ),
          );
          node.requestFocus();
          await tester.pump();
          final center = tester.getCenter(find.byType(StratumInkWell));
          // The hold that completes the pointer gesture once it is down.
          final hold = isLongPress ? kLongPressTimeout : kPressTimeout;

          feedback = 0;
          var gesture = await tester.startGesture(center);
          await tester.pump(kPressTimeout);
          await tapKey(tester, _enterKey);
          await tester.pump(hold);
          await gesture.up();
          await tester.pumpAndSettle();
          expect(feedback, 1, reason: '$name: the key release first');

          feedback = 0;
          await _keyDown(tester, _enterKey);
          gesture = await tester.startGesture(center);
          await tester.pump(hold);
          await gesture.up();
          await _keyUp(tester, _enterKey);
          await tester.pumpAndSettle();
          expect(feedback, 1, reason: '$name: the pointer gesture first');

          feedback = 0;
          gesture = await tester.startGesture(center);
          await tester.pump(hold);
          await gesture.up();
          await tester.pumpAndSettle();
          expect(feedback, 1, reason: '$name: a plain pointer gesture');

          feedback = 0;
          await tapKey(tester, _enterKey);
          expect(feedback, 1, reason: '$name: a plain key press');
        }

        // A tap and a long press with feedback off, and a double tap and a
        // secondary tap, which play none, as InkWell plays none for them.
        Future<void> press(Offset at, Duration hold) async {
          final gesture = await tester.startGesture(at);
          await tester.pump(hold);
          await gesture.up();
        }

        var runs = 0;
        void run() => runs++;
        for (final (name, surface, gesture) in [
          (
            'a tap with feedback off',
            StratumInkWell(onTap: run, enableFeedback: false, child: _box),
            (Offset at) => press(at, kPressTimeout),
          ),
          (
            'a long press with feedback off',
            StratumInkWell(
              onLongPress: run,
              enableFeedback: false,
              child: _box,
            ),
            (Offset at) => press(at, kLongPressTimeout),
          ),
          (
            'a double tap',
            StratumInkWell(onDoubleTap: run, child: _box),
            (Offset at) async {
              await tester.tapAt(at);
              await tester.pump(kDoubleTapMinTime);
              await tester.tapAt(at);
            },
          ),
          (
            'a secondary tap',
            StratumInkWell(onSecondaryTap: run, child: _box),
            (Offset at) => tester.tapAt(
              at,
              buttons: kSecondaryButton,
              kind: PointerDeviceKind.mouse,
            ),
          ),
        ]) {
          await tester.pumpWidget(
            themedHost(KeyedSubtree(key: ValueKey(name), child: surface)),
          );
          runs = 0;
          feedback = 0;
          await gesture(tester.getCenter(find.byType(StratumInkWell)));
          await tester.pumpAndSettle();
          expect(runs, 1, reason: name);
          expect(feedback, 0, reason: name);
        }
      });
    });

    testWidgets('numpad enter, select, and gamepad A each run once on key up '
        'with the overlay from key down', (tester) async {
      var taps = 0;
      await pumpFocused(
        tester,
        (node) =>
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
      );

      for (final key in [_numpadEnterKey, _selectKey, _gamepadAKey]) {
        final before = taps;
        await _keyDown(tester, key);
        await _expectPressedOverlay(tester, shown: true);
        expect(taps, before, reason: '${key.logical} runs on down');
        await _keyUp(tester, key);
        await _expectPressedOverlay(tester, shown: false);
        expect(taps, before + 1, reason: '${key.logical} runs on up');
      }
    });

    testWidgets('a key already held when focus arrives starts no press', (
      tester,
    ) async {
      var taps = 0;
      final plain = _node();
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: plain, child: _box),
              StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
            ],
          ),
        ),
      );
      plain.requestFocus();
      await tester.pump();

      await _keyDown(tester, _enterKey);
      node.requestFocus();
      await tester.pump();
      await _keyRepeat(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: false);
      await _keyUp(tester, _enterKey);
      expect(taps, 0);

      await tapKey(tester, _enterKey);
      expect(taps, 1);
    });

    testWidgets('a synthesized key down starts no press and fires no ancestor '
        'binding', (tester) async {
      var taps = 0;
      var intents = 0;
      final node = _node();
      await tester.pumpWidget(
        _countingAncestor(
          bindings: const {
            SingleActivator(LogicalKeyboardKey.enter): _CountIntent(),
          },
          onRun: () => intents++,
          child: themedHost(
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      _synthesizeKey(_enterKey, down: true);
      await tester.pump();
      await _keyUp(tester, _enterKey);

      await _expectPressedOverlay(tester, shown: false);
      expect(taps, 0);
      expect(intents, 0);
    });

    testWidgets('a synthesized key up cancels the press; a new press runs '
        'once', (tester) async {
      var taps = 0;
      await pumpFocused(
        tester,
        (node) =>
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
      );

      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      _synthesizeKey(_enterKey, down: false);
      await tester.pump();
      await _expectPressedOverlay(tester, shown: false);
      expect(taps, 0);

      await tapKey(tester, _enterKey);
      expect(taps, 1);
    });

    testWidgets("a focused descendant's held enter sends its repeats to an "
        'ancestor binding', (tester) async {
      var taps = 0;
      var intents = 0;
      final inner = _node();
      final node = _node();
      Widget host({required bool directional}) => MediaQuery(
        data: MediaQueryData(
          navigationMode: directional
              ? NavigationMode.directional
              : NavigationMode.traditional,
        ),
        child: _countingAncestor(
          bindings: const {
            SingleActivator(LogicalKeyboardKey.enter): _CountIntent(),
          },
          onRun: () => intents++,
          child: themedHost(
            StratumInkWell(
              onTap: () => taps++,
              focusNode: node,
              child: Focus(focusNode: inner, child: _box),
            ),
          ),
        ),
      );

      await tester.pumpWidget(host(directional: false));
      inner.requestFocus();
      await tester.pump();
      await _keyDown(tester, _enterKey);
      for (var i = 0; i < 3; i++) {
        await _keyRepeat(tester, _enterKey);
      }
      await _keyUp(tester, _enterKey);
      expect(intents, 4);
      expect(taps, 0);

      intents = 0;
      await tester.pumpWidget(host(directional: true));
      inner.requestFocus();
      await tester.pump();
      expect(inner.hasPrimaryFocus, isTrue);
      await _keyDown(tester, _enterKey);
      for (var i = 0; i < 3; i++) {
        await _keyRepeat(tester, _enterKey);
      }
      await _keyUp(tester, _enterKey);
      expect(intents, 4);
      expect(taps, 0);
    });

    testWidgets('the activation key handler adds no semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );
      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(tester.getSemantics(find.byType(StratumInkWell)).childrenCount, 0);

      await tester.pumpWidget(
        themedHost(StratumInkWell(onHover: (_) {}, child: _box)),
      );
      expect(tester.getSemantics(find.byType(StratumInkWell)), isSemantics());
      expect(tester.getSemantics(find.byType(StratumInkWell)).childrenCount, 0);
      semantics.dispose();
    });

    testWidgets('onHighlightChanged reports true at key down and false at '
        'release or cancel', (tester) async {
      final log = <Object>[];
      final node = _node();
      final other = _node();
      Widget host({bool tappable = true, bool disabled = false}) => MediaQuery(
        data: const MediaQueryData(navigationMode: NavigationMode.directional),
        child: themedHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumInkWell(
                onTap: tappable ? () => log.add('tap') : null,
                disabled: disabled,
                onHighlightChanged: log.add,
                focusNode: node,
                child: _box,
              ),
              Focus(focusNode: other, child: _box),
            ],
          ),
        ),
      );
      await tester.pumpWidget(host());
      node.requestFocus();
      await tester.pump();

      await _keyDown(tester, _enterKey);
      await _keyRepeat(tester, _enterKey);
      expect(log, [true]);
      await _keyUp(tester, _enterKey);
      expect(log, [true, false, 'tap']);

      log.clear();
      await _keyDown(tester, _enterKey);
      other.requestFocus();
      await tester.pump();
      expect(log, [true, false]);
      await _keyUp(tester, _enterKey);
      node.requestFocus();
      await tester.pump();

      log.clear();
      await _keyDown(tester, _enterKey);
      _synthesizeKey(_enterKey, down: false);
      await tester.pump();
      expect(log, [true, false]);

      log.clear();
      await _keyDown(tester, _enterKey);
      await tester.pumpWidget(host(tappable: false));
      await tester.pump();
      expect(log, [true, false]);
      await _keyUp(tester, _enterKey);

      log.clear();
      await tester.pumpWidget(host(disabled: true));
      await tapKey(tester, _enterKey);
      expect(log, isEmpty);
    });

    testWidgets("the caller's shortcut for enter or space wins over the "
        'activation', (tester) async {
      var taps = 0;
      var caller = 0;
      await pumpFocused(
        tester,
        (node) => StratumInkWell(
          onTap: () => taps++,
          shortcuts: {
            const SingleActivator(LogicalKeyboardKey.enter): () => caller++,
            const SingleActivator(LogicalKeyboardKey.space): () => caller++,
          },
          focusNode: node,
          child: _box,
        ),
      );

      for (final key in [_enterKey, _spaceKey]) {
        final before = caller;
        await _keyDown(tester, key);
        expect(caller, before + 1);
        await _expectPressedOverlay(tester, shown: false);
        await _keyUp(tester, key);
      }

      expect(taps, 0);
    });

    testWidgets('a modified enter or space passes to an ancestor binding and '
        'runs nothing', (tester) async {
      var taps = 0;
      var ancestor = 0;
      final node = _node();
      await tester.pumpWidget(
        _countingAncestor(
          bindings: const {
            SingleActivator(LogicalKeyboardKey.enter, control: true):
                _CountIntent(),
            SingleActivator(LogicalKeyboardKey.space, shift: true):
                _CountIntent(),
          },
          onRun: () => ancestor++,
          child: themedHost(
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tapKey(tester, _enterKey);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(ancestor, 1);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tapKey(tester, _spaceKey);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(ancestor, 2);
      expect(taps, 0);

      await _keyDown(tester, _spaceKey);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _keyUp(tester, _spaceKey);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(taps, 1);
      expect(ancestor, 2);
    });

    testWidgets('dropping every callback mid-press clears the overlay and '
        'runs nothing', (tester) async {
      var taps = 0;
      final node = _node();
      Widget host({required bool tappable}) => themedHost(
        StratumInkWell(
          onTap: tappable ? () => taps++ : null,
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(tappable: true));
      node.requestFocus();
      await tester.pump();

      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await tester.pumpWidget(host(tappable: false));
      await _expectPressedOverlay(tester, shown: false);
      await _keyUp(tester, _enterKey);
      expect(taps, 0);

      await tester.pumpWidget(host(tappable: true));
      node.requestFocus();
      await tester.pump();
      await tapKey(tester, _enterKey);
      expect(taps, 1);
    });

    testWidgets('swapping the focus node mid-press runs nothing and throws '
        'nothing', (tester) async {
      var taps = 0;
      final callerNode = _node();
      Widget host({FocusNode? node}) => themedHost(
        StratumInkWell(
          onTap: () => taps++,
          focusNode: node,
          autofocus: true,
          child: _box,
        ),
      );

      // From the surface's own node to the caller's.
      await tester.pumpWidget(host());
      await tester.pump();
      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await tester.pumpWidget(host(node: callerNode));
      await _expectPressedOverlay(tester, shown: false);
      await _keyUp(tester, _enterKey);
      expect(taps, 0);
      callerNode.requestFocus();
      await tester.pump();
      await tapKey(tester, _enterKey);
      expect(taps, 1);

      // From the caller's node to the surface's own.
      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await tester.pumpWidget(host());
      await _expectPressedOverlay(tester, shown: false);
      await _keyUp(tester, _enterKey);

      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('removing the surface mid-press runs nothing and throws '
        'nothing', (tester) async {
      var taps = 0;
      final log = <bool>[];
      await pumpFocused(
        tester,
        (node) => StratumInkWell(
          onTap: () => taps++,
          onHighlightChanged: log.add,
          focusNode: node,
          child: _box,
        ),
      );

      await _keyDown(tester, _enterKey);
      await tester.pumpWidget(themedHost(const SizedBox()));
      await _keyUp(tester, _enterKey);

      expect(tester.takeException(), isNull);
      expect(taps, 0);
      expect(log, [true]);
    });

    for (final (label, key) in [('enter', _enterKey), ('space', _spaceKey)]) {
      testWidgets('$label released during a held pointer press runs the tap '
          'once and ends the press, and the pointer release runs nothing', (
        tester,
      ) async {
        var taps = 0;
        final log = <bool>[];
        await pumpFocused(
          tester,
          (node) => StratumInkWell(
            onTap: () => taps++,
            onHighlightChanged: log.add,
            focusNode: node,
            child: _box,
          ),
        );
        final center = tester.getCenter(find.byType(StratumInkWell));

        final gesture = await tester.startGesture(center);
        await _expectPressedOverlay(tester, shown: true);
        await tapKey(tester, key);
        expect(taps, 1);
        await _expectPressedOverlay(tester, shown: false);
        expect(log, [true, false]);
        await gesture.up();
        await _expectPressedOverlay(tester, shown: false);
        expect(taps, 1);
        expect(log, [true, false]);

        await tester.tapAt(center);
        await tester.pumpAndSettle();
        expect(taps, 2, reason: 'a later plain pointer tap runs once');
        await tapKey(tester, key);
        expect(taps, 3, reason: 'a later plain key press runs once');
      });

      testWidgets('a pointer press released while $label is held runs the '
          'tap once and ends the press, and the $label release runs nothing', (
        tester,
      ) async {
        var taps = 0;
        final log = <bool>[];
        await pumpFocused(
          tester,
          (node) => StratumInkWell(
            onTap: () => taps++,
            onHighlightChanged: log.add,
            focusNode: node,
            child: _box,
          ),
        );
        final center = tester.getCenter(find.byType(StratumInkWell));

        await _keyDown(tester, key);
        final gesture = await tester.startGesture(center);
        await _expectPressedOverlay(tester, shown: true);
        await gesture.up();
        expect(taps, 1);
        await _expectPressedOverlay(tester, shown: false);
        expect(log, [true, false]);
        await _keyUp(tester, key);
        await _expectPressedOverlay(tester, shown: false);
        expect(taps, 1);
        expect(log, [true, false]);

        await tester.tapAt(center);
        await tester.pumpAndSettle();
        expect(taps, 2, reason: 'a later plain pointer tap runs once');
        await tapKey(tester, key);
        expect(taps, 3, reason: 'a later plain key press runs once');
      });
    }

    // On a surface whose primary action is the double tap, the pointer's half
    // of an overlap is the completed double tap; with the long press, it is
    // the long press firing.
    testWidgets('a double tap completed while enter is held runs the double '
        'tap once, and the enter release runs nothing', (tester) async {
      var runs = 0;
      final log = <bool>[];
      await pumpFocused(
        tester,
        (node) => StratumInkWell(
          onDoubleTap: () => runs++,
          onHighlightChanged: log.add,
          focusNode: node,
          child: _box,
        ),
      );
      final center = tester.getCenter(find.byType(StratumInkWell));

      await _keyDown(tester, _enterKey);
      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      expect(runs, 1);
      await _expectPressedOverlay(tester, shown: false);
      await _keyUp(tester, _enterKey);
      await tester.pumpAndSettle();
      expect(runs, 1);
      expect(log, [true, false]);
    });

    testWidgets('enter released during the first tap of a double tap runs the '
        'double tap once, and completing that double tap runs nothing', (
      tester,
    ) async {
      var runs = 0;
      final log = <bool>[];
      await pumpFocused(
        tester,
        (node) => StratumInkWell(
          onDoubleTap: () => runs++,
          onHighlightChanged: log.add,
          focusNode: node,
          child: _box,
        ),
      );
      final center = tester.getCenter(find.byType(StratumInkWell));

      final first = await tester.startGesture(center);
      await tester.pump(kPressTimeout);
      await tapKey(tester, _enterKey);
      expect(runs, 1);
      await first.up();
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(runs, 1);
      expect(log, [true, false]);

      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(runs, 2, reason: 'a later plain double tap runs once');
    });

    testWidgets('a long press firing while enter is held runs the long press '
        'once, and the enter release runs nothing', (tester) async {
      var runs = 0;
      final log = <bool>[];
      await pumpFocused(
        tester,
        (node) => StratumInkWell(
          onLongPress: () => runs++,
          onHighlightChanged: log.add,
          focusNode: node,
          child: _box,
        ),
      );

      await _keyDown(tester, _enterKey);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kLongPressTimeout);
      expect(runs, 1);
      await _expectPressedOverlay(tester, shown: false);
      await gesture.up();
      await _keyUp(tester, _enterKey);
      await tester.pumpAndSettle();
      expect(runs, 1);
      expect(log, [true, false]);
    });

    testWidgets('enter released during a pointer press runs the long press '
        'once, and the long press that pointer then fires runs nothing', (
      tester,
    ) async {
      var runs = 0;
      final log = <bool>[];
      await pumpFocused(
        tester,
        (node) => StratumInkWell(
          onLongPress: () => runs++,
          onHighlightChanged: log.add,
          focusNode: node,
          child: _box,
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kPressTimeout);
      await tapKey(tester, _enterKey);
      expect(runs, 1);
      await tester.pump(kLongPressTimeout);
      expect(runs, 1);
      await gesture.up();
      await _expectPressedOverlay(tester, shown: false);
      expect(log, [true, false]);
    });

    testWidgets('a focused state the caller sets on its states controller '
        'stays through the mount', (tester) async {
      final states = _states({WidgetState.focused});
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(onTap: _noop, statesController: states, child: _box),
        ),
      );

      expect(states.value, contains(WidgetState.focused));
    });

    testWidgets('a disabled surface sends no notification at mount to a caller '
        'controller that starts disabled', (tester) async {
      for (final (name, surface) in [
        (
          'the disabled flag',
          (WidgetStatesController states) => StratumInkWell(
            onTap: _noop,
            disabled: true,
            statesController: states,
            child: _box,
          ),
        ),
        (
          'no activation callback',
          (WidgetStatesController states) => StratumInkWell(
            onHover: (_) {},
            statesController: states,
            child: _box,
          ),
        ),
      ]) {
        final states = _states({WidgetState.disabled});
        var notifications = 0;
        states.addListener(() => notifications++);
        await tester.pumpWidget(
          themedHost(KeyedSubtree(key: ValueKey(name), child: surface(states))),
        );

        expect(notifications, 0, reason: name);
        expect(states.value, contains(WidgetState.disabled), reason: name);
      }
    });

    Future<void> heldKeyTap(
      WidgetTester tester,
      Rect surface,
      FocusNode _,
      List<bool> _,
    ) async {
      final gesture = await tester.startGesture(surface.center);
      await tapKey(tester, _enterKey);
      await gesture.up();
    }

    Widget plain(Widget surface) => surface;
    Widget inList(Widget surface) => SizedBox(
      height: 200,
      child: ListView(children: [surface, const SizedBox(height: 1000)]),
    );
    Widget underDoubleTap(Widget surface) =>
        GestureDetector(onDoubleTap: () {}, child: surface);

    for (final (name, host, gestures, runs, script)
        in <
          (
            String,
            Widget Function(Widget),
            _MatrixGestures,
            int,
            Future<void> Function(WidgetTester, Rect, FocusNode, List<bool>),
          )
        >[
          // A competing recognizer delays InkWell's tap down past the key.
          ('in a list', inList, _MatrixGestures.tap, 1, heldKeyTap),
          (
            'with a long press',
            plain,
            _MatrixGestures.tapAndLongPress,
            1,
            heldKeyTap,
          ),
          // A double tap holds the tap's arena past the finger up.
          (
            'a quick tap on a double-tap surface with the key up after it',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            1,
            (tester, surface, _, _) async {
              await _keyDown(tester, _enterKey);
              await tester.tapAt(surface.center);
              await tester.pump(kDoubleTapMinTime);
              await _keyUp(tester, _enterKey);
            },
          ),
          // The tap tracks its first finger, which a later down does not end.
          (
            'a second finger down before the first finger up',
            plain,
            _MatrixGestures.tap,
            1,
            (tester, surface, _, _) async {
              final first = await tester.startGesture(
                surface.center,
                pointer: 1,
              );
              await tapKey(tester, _enterKey);
              final second = await tester.startGesture(
                surface.center,
                pointer: 2,
              );
              await first.up();
              await second.up();
            },
          ),
          (
            'a quick tap on a double-tap surface, then a key press before the '
                'double tap times out',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            2,
            (tester, surface, _, _) async {
              await tester.tapAt(surface.center);
              await tester.pump(kDoubleTapMinTime);
              await tapKey(tester, _enterKey);
            },
          ),
          // A second down out of the double tap's reach drops the first press.
          (
            'a quick tap the key overlaps, then a tap out of double-tap reach',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            2,
            (tester, surface, _, _) async {
              await _keyDown(tester, _enterKey);
              await tester.tapAt(surface.centerLeft + const Offset(10, 0));
              await tester.pump(kDoubleTapMinTime);
              await _keyUp(tester, _enterKey);
              final far = await tester.startGesture(
                surface.centerRight - const Offset(10, 0),
              );
              // Past the overlay's fade, still inside the double tap's
              // timeout of the first tap.
              await tester.pump(kPressTimeout);
              await tester.pump(kPressTimeout);
              expect(_overlayColor(tester), fakeActive);
              await far.up();
            },
          ),
          // An ancestor's double tap holds the arena past the finger up.
          (
            'a tap the key overlaps under an ancestor double tap, with the '
                'key up after the finger',
            underDoubleTap,
            _MatrixGestures.tap,
            1,
            (tester, surface, _, _) async {
              final gesture = await tester.startGesture(surface.center);
              await _keyDown(tester, _enterKey);
              await gesture.up();
              await tester.pump(kDoubleTapMinTime);
              await _keyUp(tester, _enterKey);
            },
          ),
          // Every finger from the first down to the last up is one press.
          (
            'two fingers, the key between the ups, the first held by the '
                'double tap',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            1,
            (tester, surface, _, _) async {
              final first = await tester.startGesture(
                surface.center,
                pointer: 1,
              );
              final second = await tester.startGesture(
                surface.center + const Offset(20, 0),
                pointer: 2,
              );
              await first.up();
              await tapKey(tester, _enterKey);
              await second.up();
            },
          ),
          (
            'two fingers, the key while only the first is down, the first '
                'held by the double tap',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            1,
            (tester, surface, _, _) async {
              final first = await tester.startGesture(
                surface.center,
                pointer: 1,
              );
              await tapKey(tester, _enterKey);
              final second = await tester.startGesture(
                surface.center + const Offset(20, 0),
                pointer: 2,
              );
              await first.up();
              await second.up();
            },
          ),
          // The key runs the tap; the double tap is not the primary action
          // here, and the held finger's tap belongs to the spent press.
          (
            'a quick tap, a far finger held over the key, then a double tap '
                'near the first tap',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            1,
            (tester, surface, _, _) async {
              final near = surface.centerLeft + const Offset(10, 0);
              await tester.tapAt(near, pointer: 1);
              await tester.pump(kDoubleTapMinTime);
              final far = await tester.startGesture(
                surface.centerRight - const Offset(10, 0),
                pointer: 3,
              );
              await tapKey(tester, _enterKey);
              await tester.tapAt(near + const Offset(10, 0), pointer: 2);
              await far.up();
            },
          ),
          // A key cancelled mid-press overlaps nothing; a later key press
          // does not overlap the press, which runs on its own late tap.
          (
            'a key cancelled by focus loss during a press, then a second key '
                'press before the double tap times out',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            2,
            (tester, surface, node, _) async {
              final gesture = await tester.startGesture(surface.center);
              await _keyDown(tester, _enterKey);
              node.unfocus();
              await tester.pump();
              await gesture.up();
              await _keyUp(tester, _enterKey);
              node.requestFocus();
              await tester.pump();
              await tapKey(tester, _enterKey);
            },
          ),
          // A button no InkWell gesture tracks opens no session.
          (
            'a mouse click the key overlaps, then a secondary-button down '
                'before the double tap times out',
            plain,
            _MatrixGestures.tapAndDoubleTap,
            1,
            (tester, surface, _, _) async {
              await _keyDown(tester, _enterKey);
              await tester.tapAt(surface.center, kind: PointerDeviceKind.mouse);
              await tester.pump(kDoubleTapMinTime);
              await _keyUp(tester, _enterKey);
              final secondary = await tester.startGesture(
                surface.center,
                kind: PointerDeviceKind.mouse,
                buttons: kSecondaryButton,
              );
              await secondary.up();
              await secondary.removePointer();
            },
          ),
          (
            'a finger tap with an untracked mouse button held across it, then '
                'a key press',
            plain,
            _MatrixGestures.tap,
            2,
            (tester, surface, _, _) async {
              final finger = await tester.startGesture(
                surface.center,
                pointer: 1,
              );
              final secondary = await tester.startGesture(
                surface.center + const Offset(20, 0),
                pointer: 2,
                kind: PointerDeviceKind.mouse,
                buttons: kSecondaryButton,
              );
              await finger.up();
              await tapKey(tester, _enterKey);
              await secondary.up();
              await secondary.removePointer();
            },
          ),
          // A double tap pairs its first tap by position, as Flutter does.
          (
            'a tap the key overlaps, a far tap, then a tap near the first',
            plain,
            _MatrixGestures.doubleTapOnly,
            1,
            (tester, surface, _, _) async {
              final near = surface.centerLeft + const Offset(10, 0);
              await _keyDown(tester, _enterKey);
              await tester.tapAt(near);
              await tester.pump(kDoubleTapMinTime);
              await _keyUp(tester, _enterKey);
              await tester.tapAt(surface.centerRight - const Offset(10, 0));
              await tester.tapAt(near + const Offset(10, 0));
            },
          ),
          // A key over a press whose gesture already ran is the same press.
          (
            'a long press held, then a key press',
            plain,
            _MatrixGestures.tapAndLongPress,
            1,
            (tester, surface, _, highlights) async {
              final gesture = await tester.startGesture(surface.center);
              await tester.pump(kLongPressTimeout);
              await tester.pumpAndSettle();
              final before = [...highlights];
              await _keyDown(tester, _enterKey);
              await _expectPressedOverlay(tester, shown: false);
              await _keyUp(tester, _enterKey);
              expect(highlights, before, reason: 'the key press shows nothing');
              await gesture.up();
            },
          ),
          // A secondary tap that runs ends the held key press it overlaps.
          (
            'a secondary click while a key is held',
            plain,
            _MatrixGestures.tapAndSecondaryTap,
            1,
            (tester, surface, _, highlights) async {
              await _keyDown(tester, _enterKey);
              final click = await tester.startGesture(
                surface.center,
                kind: PointerDeviceKind.mouse,
                buttons: kSecondaryButton,
              );
              await click.up();
              await tester.pumpAndSettle();
              expect(_overlayColor(tester), isNot(fakeActive));
              expect(highlights, [true, false]);
              await _keyUp(tester, _enterKey);
              await click.removePointer();
              expect(highlights, [true, false]);
            },
          ),
          (
            'a tap by the first of two fingers, then a key press while the '
                'second is down',
            plain,
            _MatrixGestures.tap,
            1,
            (tester, surface, _, _) async {
              final first = await tester.startGesture(
                surface.center,
                pointer: 1,
              );
              final second = await tester.startGesture(
                surface.center + const Offset(20, 0),
                pointer: 2,
              );
              await first.up();
              await tapKey(tester, _enterKey);
              await second.up();
            },
          ),
        ]) {
      testWidgets('a pointer press and a key press run the tap once when they '
          'overlap and once each when not: $name', (tester) async {
        var taps = 0;
        final node = _node();
        final highlights = <bool>[];
        void run() => taps++;
        final surface = StratumInkWell(
          onHighlightChanged: highlights.add,
          onTap: gestures == _MatrixGestures.doubleTapOnly ? null : run,
          onDoubleTap: switch (gestures) {
            _MatrixGestures.tapAndDoubleTap => _noop,
            _MatrixGestures.doubleTapOnly => run,
            _ => null,
          },
          onLongPress: gestures == _MatrixGestures.tapAndLongPress ? run : null,
          onSecondaryTap: gestures == _MatrixGestures.tapAndSecondaryTap
              ? run
              : null,
          focusNode: node,
          // Wider than the double tap's slop, so one row taps out of reach.
          child: const SizedBox(width: 300, height: 48),
        );
        await tester.pumpWidget(_appHost(host(surface)));
        node.requestFocus();
        await tester.pump();

        await script(
          tester,
          tester.getRect(find.byType(StratumInkWell)),
          node,
          highlights,
        );
        // Past every double tap's hold, so a late tap lands before the count.
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        expect(taps, runs);
        expect(_overlayColor(tester), isNull);
      });
    }

    testWidgets('a semantic long press runs the long press once with its '
        'feedback and leaves no pressed state', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var vibrations = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'HapticFeedback.vibrate') vibrations++;
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        var runs = 0;
        final states = _states({});
        final node = _node();
        await tester.pumpWidget(
          themedHost(
            StratumInkWell(
              onLongPress: () => runs++,
              statesController: states,
              focusNode: node,
              child: _box,
            ),
          ),
        );
        node.requestFocus();
        await tester.pump();

        tester.semantics.longPress(
          find.semantics.byAction(SemanticsAction.longPress),
        );
        await tester.pump();
        expect(runs, 1);
        expect(vibrations, 1);
        await _expectPressedOverlay(tester, shown: false);
        expect(states.value, isNot(contains(WidgetState.pressed)));

        await tapKey(tester, _enterKey);
        expect(runs, 2, reason: 'a later key press runs once');
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(StratumInkWell)),
        );
        await tester.pump(kLongPressTimeout);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(runs, 3, reason: 'a later pointer long press runs once');
      });
    });

    testWidgets('a pointer press that ends after the surface moved leaves a '
        'later key press its overlay and highlight', (tester) async {
      final log = <bool>[];
      final node = _node();
      // Adding shortcuts wraps the surface, which moves InkWell in the tree.
      Widget host({required bool withShortcuts}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHighlightChanged: log.add,
          shortcuts: withShortcuts ? {_keyA: _noop} : const {},
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(withShortcuts: false));
      node.requestFocus();
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await _expectPressedOverlay(tester, shown: true);
      await tester.pumpWidget(host(withShortcuts: true));
      await gesture.up();
      await _expectPressedOverlay(tester, shown: false);

      log.clear();
      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await _keyUp(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: false);
      expect(log, [true, false]);
    });

    testWidgets('a key press during a pointer press held across a states '
        'controller swap runs once, reports one highlight, and ends the '
        'overlay at the key release', (tester) async {
      var taps = 0;
      final log = <bool>[];
      final node = _node();
      final first = _states({});
      final second = _states({});
      Widget host(WidgetStatesController states) => themedHost(
        StratumInkWell(
          onTap: () => taps++,
          onHighlightChanged: log.add,
          statesController: states,
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(first));
      node.requestFocus();
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await _expectPressedOverlay(tester, shown: true);
      await tester.pumpWidget(host(second));
      await tapKey(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: false);
      expect(second.value, isNot(contains(WidgetState.pressed)));
      expect(log, [true, false]);
      await gesture.up();
      await _expectPressedOverlay(tester, shown: false);
      expect(taps, 1);
      expect(log, [true, false]);
    });

    testWidgets('a pointer press that ends after a states controller swap and '
        'a move of the surface leaves a later key press its overlay and '
        'highlight', (tester) async {
      final log = <bool>[];
      final node = _node();
      final first = _states({});
      final second = _states({});
      // Adding shortcuts wraps the surface, which moves InkWell in the tree.
      Widget host(
        WidgetStatesController states, {
        required bool withShortcuts,
      }) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onHighlightChanged: log.add,
          statesController: states,
          shortcuts: withShortcuts ? {_keyA: _noop} : const {},
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(first, withShortcuts: false));
      node.requestFocus();
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await _expectPressedOverlay(tester, shown: true);
      await tester.pumpWidget(host(second, withShortcuts: false));
      await tester.pumpWidget(host(second, withShortcuts: true));
      await gesture.up();
      await tester.pumpAndSettle();

      log.clear();
      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await _keyUp(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: false);
      expect(second.value, isNot(contains(WidgetState.pressed)));
      expect(log, [true, false]);
    });

    testWidgets('a key press while a pointer stays down after a scroll won '
        'its gesture runs on key up and ends its overlay and highlight at '
        'key up', (tester) async {
      var taps = 0;
      final log = <bool>[];
      final node = _node();
      await tester.pumpWidget(
        _appHost(
          SizedBox(
            height: 200,
            child: ListView(
              children: [
                StratumInkWell(
                  onTap: () => taps++,
                  onHighlightChanged: log.add,
                  focusNode: node,
                  child: const SizedBox(width: 200, height: 48),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kPressTimeout);
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(log, [true, false], reason: 'the scroll cancels the tap');

      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await _keyUp(tester, _enterKey);
      expect(taps, 1);
      await _expectPressedOverlay(tester, shown: false);
      expect(log, [true, false, true, false]);
      await gesture.up();
      await _expectPressedOverlay(tester, shown: false);
      expect(taps, 1);
      expect(log, [true, false, true, false]);
    });

    testWidgets('turning disabled while a pointer press and a key press are '
        'both down clears the pressed state and ends the highlight at the '
        'flip', (tester) async {
      final log = <bool>[];
      final node = _node();
      final states = _states({});
      Widget host({required bool disabled}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          disabled: disabled,
          onHighlightChanged: log.add,
          statesController: states,
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(disabled: false));
      node.requestFocus();
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await _expectPressedOverlay(tester, shown: true);
      await _keyDown(tester, _enterKey);
      await tester.pumpWidget(host(disabled: true));
      expect(states.value, isNot(contains(WidgetState.pressed)));
      expect(log, [true, false]);

      await tester.pumpWidget(host(disabled: false));
      await _expectPressedOverlay(tester, shown: false);
      await gesture.up();
      await _keyUp(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: false);
      expect(log, [true, false]);
    });

    testWidgets('a double-tap surface moved mid-press ends the highlight when '
        'its pointer press ends', (tester) async {
      final log = <bool>[];
      final node = _node();
      // Adding shortcuts wraps the surface, which moves InkWell in the tree.
      Widget host({required bool withShortcuts}) => themedHost(
        StratumInkWell(
          onTap: _noop,
          onDoubleTap: _noop,
          onHighlightChanged: log.add,
          shortcuts: withShortcuts ? {_keyA: _noop} : const {},
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(withShortcuts: false));
      node.requestFocus();
      await tester.pump();

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kPressTimeout);
      expect(log, [true]);
      await tester.pumpWidget(host(withShortcuts: true));
      await gesture.up();
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(log, [true, false]);

      log.clear();
      await tapKey(tester, _enterKey);
      expect(log, [true, false]);
    });

    testWidgets('a hover the caller sets on its states controller stays '
        'through a key press and shows again after it', (tester) async {
      final states = _states({WidgetState.hovered});
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            statesController: states,
            focusNode: node,
            child: _box,
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await _keyDown(tester, _enterKey);
      await _expectPressedOverlay(tester, shown: true);
      await _keyUp(tester, _enterKey);
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeHover);
      expect(states.value, contains(WidgetState.hovered));
    });

    testWidgets('swapping the states controller mid-press moves the pressed '
        'state and still runs once', (tester) async {
      var taps = 0;
      final node = _node();
      final first = _states({});
      final second = _states({});
      Widget host({WidgetStatesController? states}) => themedHost(
        StratumInkWell(
          onTap: () => taps++,
          statesController: states,
          focusNode: node,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(states: first));
      node.requestFocus();
      await tester.pump();

      await _keyDown(tester, _enterKey);
      expect(first.value, contains(WidgetState.pressed));
      await tester.pumpWidget(host(states: second));
      expect(first.value, isNot(contains(WidgetState.pressed)));
      expect(second.value, contains(WidgetState.pressed));
      await _expectPressedOverlay(tester, shown: true);
      await _keyUp(tester, _enterKey);
      expect(taps, 1);
      expect(second.value, isNot(contains(WidgetState.pressed)));

      await tester.pumpWidget(host());
      await _keyDown(tester, _enterKey);
      await tester.pumpWidget(host(states: first));
      expect(first.value, contains(WidgetState.pressed));
      await _keyUp(tester, _enterKey);
      expect(taps, 2);
      expect(first.value, isNot(contains(WidgetState.pressed)));
    });

    testWidgets('a highlight listener that rebuilds an ancestor survives a '
        'cancel inside a build', (tester) async {
      final node = _node();
      // `fixed` is one instance across the flip, so only the disabled scope
      // tells the surface in the component case.
      final cases =
          <
            String,
            Widget Function({
              required bool flipped,
              required ValueChanged<bool> onHighlight,
              required StratumInkWell fixed,
            })
          >{
            'the disabled flag':
                ({required flipped, required onHighlight, required fixed}) =>
                    StratumInkWell(
                      onTap: _noop,
                      disabled: flipped,
                      onHighlightChanged: onHighlight,
                      focusNode: node,
                      child: _box,
                    ),
            'a disabled component': ({
              required flipped,
              required onHighlight,
              required fixed,
            }) => _Component(disabled: flipped, child: fixed),
            'a dropped callback':
                ({required flipped, required onHighlight, required fixed}) =>
                    StratumInkWell(
                      onTap: flipped ? null : _noop,
                      onHighlightChanged: onHighlight,
                      focusNode: node,
                      child: _box,
                    ),
          };

      for (final MapEntry(key: name, value: surface) in cases.entries) {
        final log = <bool>[];
        var flipped = false;
        late StateSetter setHost;
        void onHighlight(bool value) => setHost(() => log.add(value));
        final fixed = StratumInkWell(
          onTap: _noop,
          onHighlightChanged: onHighlight,
          focusNode: node,
          child: _box,
        );
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              navigationMode: NavigationMode.directional,
            ),
            child: themedHost(
              StatefulBuilder(
                builder: (context, setState) {
                  setHost = setState;
                  return surface(
                    flipped: flipped,
                    onHighlight: onHighlight,
                    fixed: fixed,
                  );
                },
              ),
            ),
          ),
        );
        node.requestFocus();
        await tester.pump();

        await _keyDown(tester, _enterKey);
        setHost(() => flipped = true);
        await tester.pump();
        await tester.pump();
        await _keyUp(tester, _enterKey);

        expect(tester.takeException(), isNull, reason: name);
        expect(log, [true, false], reason: name);
      }
    });

    testWidgets('a focused text field inside the surface keeps enter and '
        'space', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _appHost(StratumInkWell(onTap: () => taps++, child: _noteField)),
      );
      final before = await _typeNote(tester);

      for (final key in [_enterKey, _spaceKey]) {
        await _keyDown(tester, key);
        await _keyUp(tester, key);
      }

      expect(taps, 0);
      _expectNoteKept(tester, before);
    });

    testWidgets('a focused plain descendant gets no activation from the '
        'surface', (tester) async {
      var taps = 0;
      final inner = _node();
      for (final intent in const <Intent>[
        ActivateIntent(),
        ButtonActivateIntent(),
      ]) {
        await tester.pumpWidget(
          themedHost(
            Shortcuts(
              shortcuts: {
                const SingleActivator(LogicalKeyboardKey.enter): intent,
              },
              child: StratumInkWell(
                onTap: () => taps++,
                child: Focus(focusNode: inner, child: _box),
              ),
            ),
          ),
        );
        inner.requestFocus();
        await tester.pump();

        await tapKey(tester, _enterKey);
        expect(taps, 0, reason: '${intent.runtimeType}');
      }

      expect(taps, 0);
    });

    testWidgets('nested surfaces: enter runs only the focused inner one', (
      tester,
    ) async {
      var inner = 0;
      var outer = 0;
      final innerNode = _node();
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: StratumInkWell(
              onTap: () => outer++,
              child: StratumInkWell(
                onTap: () => inner++,
                focusNode: innerNode,
                child: _box,
              ),
            ),
          ),
        ),
      );
      innerNode.requestFocus();
      await tester.pump();

      await tapKey(tester, _enterKey);

      expect(inner, 1);
      expect(outer, 0);
    });

    testWidgets('under the default shortcut table a press still runs once, '
        'on key up', (tester) async {
      var taps = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: StratumInkWell(
              onTap: () => taps++,
              focusNode: node,
              child: _box,
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await _keyDown(tester, _enterKey);
      expect(taps, 0);
      await _keyUp(tester, _enterKey);
      expect(taps, 1);
    });

    testWidgets('an ancestor enter binding fires no times while the surface '
        'holds focus', (tester) async {
      var taps = 0;
      var submit = 0;
      final node = _node();
      await tester.pumpWidget(
        _countingAncestor(
          bindings: const {
            SingleActivator(LogicalKeyboardKey.enter): _CountIntent(),
          },
          onRun: () => submit++,
          child: themedHost(
            StratumInkWell(onTap: () => taps++, focusNode: node, child: _box),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tapKey(tester, _enterKey);

      expect(submit, 0);
      expect(taps, 1);
    });

    testWidgets('an ancestor shift+enter bound to the activate intent does '
        'not activate the surface', (tester) async {
      var taps = 0;
      final node = _node();
      for (final intent in const <Intent>[
        ActivateIntent(),
        ButtonActivateIntent(),
      ]) {
        await tester.pumpWidget(
          themedHost(
            Shortcuts(
              shortcuts: {
                const SingleActivator(LogicalKeyboardKey.enter, shift: true):
                    intent,
              },
              child: StratumInkWell(
                onTap: () => taps++,
                focusNode: node,
                child: _box,
              ),
            ),
          ),
        );
        node.requestFocus();
        await tester.pump();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tapKey(tester, _enterKey);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

        expect(taps, 0, reason: '${intent.runtimeType}');
      }
    });

    testWidgets('an ancestor shift+enter bound to a prioritized activate '
        'intent does not activate the surface', (tester) async {
      var taps = 0;
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.enter, shift: true):
                  PrioritizedIntents(orderedIntents: [ActivateIntent()]),
            },
            // The app's table maps the prioritized intent to its action.
            child: Actions(
              actions: {PrioritizedIntents: PrioritizedAction()},
              child: StratumInkWell(
                onTap: () => taps++,
                focusNode: node,
                child: _box,
              ),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tapKey(tester, _enterKey);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      expect(taps, 0);
    });

    testWidgets('invoking the activate intent directly runs no tap', (
      tester,
    ) async {
      var taps = 0;
      final node = _node();
      final inner = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: () => taps++,
            focusNode: node,
            child: Focus(focusNode: inner, child: _box),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      for (final intent in const <Intent>[
        ActivateIntent(),
        ButtonActivateIntent(),
      ]) {
        final ownContext = FocusManager.instance.primaryFocus!.context!;
        Actions.maybeInvoke(ownContext, intent);
        expect(taps, 0, reason: 'own node, ${intent.runtimeType}');
      }

      inner.requestFocus();
      await tester.pump();
      final descendantContext = FocusManager.instance.primaryFocus!.context!;
      for (final intent in const <Intent>[
        ActivateIntent(),
        ButtonActivateIntent(),
      ]) {
        expect(
          Actions.invoke(descendantContext, intent),
          isNull,
          reason: 'descendant, ${intent.runtimeType}',
        );
        expect(taps, 0, reason: 'descendant, ${intent.runtimeType}');
      }
    });

    testWidgets("other intents still reach an app's own action dispatcher", (
      tester,
    ) async {
      final dispatcher = _CountingDispatcher();
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: const {_keyA: _CountIntent()},
            child: Actions(
              dispatcher: dispatcher,
              actions: {
                _CountIntent: CallbackAction<_CountIntent>(
                  onInvoke: (_) => null,
                ),
              },
              child: StratumInkWell(onTap: _noop, focusNode: node, child: _box),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);

      expect(dispatcher.countIntentCalls, 1);
    });

    testWidgets('a surface holding focus keeps it and its ring while '
        'onSecondaryTap and shortcuts toggle', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      final focusLog = <bool>[];
      var taps = 0;
      final toggles = <String, StratumInkWell Function({required bool on})>{
        'onSecondaryTap': ({required on}) => StratumInkWell(
          onTap: () => taps++,
          onSecondaryTap: on ? _noop : null,
          focusNode: node,
          onFocusChange: focusLog.add,
          child: _box,
        ),
        'shortcuts': ({required on}) => StratumInkWell(
          onTap: () => taps++,
          shortcuts: on ? const {_keyA: _noop} : const {},
          focusNode: node,
          onFocusChange: focusLog.add,
          child: _box,
        ),
      };

      for (final MapEntry(key: name, value: surface) in toggles.entries) {
        await tester.pumpWidget(themedHost(surface(on: false)));
        node.requestFocus();
        await tester.pump();
        focusLog.clear();

        taps = 0;
        await _keyDown(tester, _enterKey);
        for (final on in [true, false]) {
          await tester.pumpWidget(themedHost(surface(on: on)));
          expect(node.hasPrimaryFocus, isTrue, reason: '$name on=$on');
          expect(
            tester
                .widget<StratumFocusBorder>(find.byType(StratumFocusBorder))
                .state,
            FullWidgetState.focused,
            reason: '$name on=$on',
          );
        }
        await _keyUp(tester, _enterKey);
        expect(taps, 1, reason: '$name: the held press still runs');
        expect(focusLog, isEmpty, reason: name);
      }
    });

    testWidgets('a caller statesController holds focused while the surface or '
        'a descendant has focus', (tester) async {
      final states = _states({});
      final node = _node();
      final inner = _node();
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onTap: _noop,
            focusNode: node,
            statesController: states,
            child: Focus(focusNode: inner, child: _box),
          ),
        ),
      );
      bool focused() => states.value.contains(WidgetState.focused);

      node.requestFocus();
      await tester.pump();
      expect(focused(), isTrue, reason: 'the surface');

      inner.requestFocus();
      await tester.pump();
      expect(focused(), isTrue, reason: 'a descendant');

      node.requestFocus();
      await tester.pump();
      expect(focused(), isTrue, reason: 'back on the surface');

      node.unfocus();
      await tester.pump();
      expect(focused(), isFalse, reason: 'unfocused');
    });

    testWidgets('swapping the states controller while focused moves focused '
        'to the new one', (tester) async {
      final first = _states({});
      final second = _states({});
      final node = _node();
      Widget host(WidgetStatesController states) => themedHost(
        StratumInkWell(
          onTap: _noop,
          focusNode: node,
          statesController: states,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(first));
      node.requestFocus();
      await tester.pump();
      expect(first.value, contains(WidgetState.focused));

      await tester.pumpWidget(host(second));

      expect(second.value, contains(WidgetState.focused));
      expect(first.value, isNot(contains(WidgetState.focused)));
    });

    testWidgets('swapping the focus node while focused drops focused for a '
        'node with no focus', (tester) async {
      final states = _states({});
      final first = _node();
      final second = _node();
      Widget host(FocusNode node) => themedHost(
        StratumInkWell(
          onTap: _noop,
          focusNode: node,
          statesController: states,
          child: _box,
        ),
      );
      await tester.pumpWidget(host(first));
      first.requestFocus();
      await tester.pump();
      expect(states.value, contains(WidgetState.focused));

      await tester.pumpWidget(host(second));
      await tester.pump();

      expect(second.hasFocus, isFalse);
      expect(states.value, isNot(contains(WidgetState.focused)));
    });

    testWidgets("directional navigation never stops on InkWell's inner node", (
      tester,
    ) async {
      final first = _node();
      final second = _node();
      await tester.pumpWidget(
        _appHost(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(navigationMode: NavigationMode.directional),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StratumInkWell(onTap: _noop, focusNode: first, child: _box),
                  StratumInkWell(onTap: _noop, focusNode: second, child: _box),
                ],
              ),
            ),
          ),
        ),
      );
      first.requestFocus();
      await tester.pump();

      final stops = <FocusNode?>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        stops.add(FocusManager.instance.primaryFocus);
      }

      expect(stops, [second, first, second, first]);
    });

    testWidgets('under directional navigation the surface reads as one '
        'semantics node', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _directionalAppHost(
          const StratumInkWell(onTap: _noop, child: Text('Save')),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumInkWell));
      expect(
        node,
        isSemantics(label: 'Save', isButton: true, hasTapAction: true),
      );
      expect(node.childrenCount, 0);
      semantics.dispose();
    });

    testWidgets(
      "under directional navigation a semantic focus and a child's focus "
      'request focus the surface, and enter runs once on key up',
      (tester) async {
        final semantics = tester.ensureSemantics();
        var taps = 0;
        final node = _node();
        late BuildContext childContext;
        await tester.pumpWidget(
          _directionalAppHost(
            StratumInkWell(
              onTap: () => taps++,
              focusNode: node,
              child: Builder(
                builder: (context) {
                  childContext = context;
                  return const Text('Save');
                },
              ),
            ),
          ),
        );
        final requests = <String, VoidCallback>{
          'a semantic focus': () {
            final target = find.semantics.byLabel('Save').evaluate().single;
            target.owner!.performAction(target.id, SemanticsAction.focus);
          },
          "a child's focus request": () =>
              Focus.of(childContext).requestFocus(),
        };

        for (final MapEntry(key: name, value: request) in requests.entries) {
          node.unfocus();
          await tester.pump();
          request();
          await tester.pump();
          expect(node.hasPrimaryFocus, isTrue, reason: name);

          final before = taps;
          await _keyDown(tester, _enterKey);
          expect(taps, before, reason: '$name: runs on down');
          await _keyUp(tester, _enterKey);
          expect(taps, before + 1, reason: '$name: runs on up');
        }
        semantics.dispose();
      },
    );

    testWidgets('a shortcut-only surface lets enter and space pass, and '
        'nothing activates it', (tester) async {
      var calls = 0;
      final seen = <LogicalKeyboardKey>[];
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          Focus(
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) seen.add(event.logicalKey);
              return KeyEventResult.ignored;
            },
            child: Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: StratumInkWell(
                shortcuts: {_keyA: () => calls++},
                focusNode: node,
                child: _box,
              ),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();

      await tapKey(tester, _enterKey);
      await tapKey(tester, _spaceKey);

      expect(seen, [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]);
      expect(calls, 0);
    });

    /// One surface per callback kind, each with only that callback set.
    final aloneBuilders =
        <String, StratumInkWell Function(VoidCallback, FocusNode)>{
          'double-tap': (run, node) =>
              StratumInkWell(focusNode: node, onDoubleTap: run, child: _box),
          'long-press': (run, node) =>
              StratumInkWell(focusNode: node, onLongPress: run, child: _box),
          'secondary-tap': (run, node) =>
              StratumInkWell(focusNode: node, onSecondaryTap: run, child: _box),
        };

    for (final entry in aloneBuilders.entries) {
      testWidgets(
        'with only a ${entry.key} callback, a key and the semantic tap run '
        'it once',
        (tester) async {
          final semantics = tester.ensureSemantics();
          var runs = 0;
          final node = _node();
          await tester.pumpWidget(themedHost(entry.value(() => runs++, node)));
          node.requestFocus();
          await tester.pump();

          await tapKey(tester, _enterKey);
          expect(runs, 1);
          await _semanticTap(tester);
          expect(runs, 2);
          semantics.dispose();
        },
      );
    }

    testWidgets('with several callbacks, a key and the semantic tap run only '
        'the first in the chain', (tester) async {
      final semantics = tester.ensureSemantics();
      final runs = <String>[];
      final node = _node();
      Future<void> pump(StratumInkWell surface) async {
        runs.clear();
        await tester.pumpWidget(themedHost(surface));
        node.requestFocus();
        await tester.pump();
        await tapKey(tester, _enterKey);
        await _semanticTap(tester);
      }

      await pump(
        StratumInkWell(
          focusNode: node,
          onTap: () => runs.add('tap'),
          onLongPress: () => runs.add('long'),
          child: _box,
        ),
      );
      expect(runs, ['tap', 'tap']);

      await pump(
        StratumInkWell(
          focusNode: node,
          onDoubleTap: () => runs.add('double'),
          onLongPress: () => runs.add('long'),
          child: _box,
        ),
      );
      expect(runs, ['double', 'double']);
      semantics.dispose();
    });

    testWidgets('a semantic tap reports no highlight change', (tester) async {
      final semantics = tester.ensureSemantics();
      var runs = 0;
      final highlights = <bool>[];
      await tester.pumpWidget(
        themedHost(
          StratumInkWell(
            onDoubleTap: () => runs++,
            onHighlightChanged: highlights.add,
            child: _box,
          ),
        ),
      );

      await _semanticTap(tester);

      expect(runs, 1);
      expect(highlights, isEmpty);
      semantics.dispose();
    });
  });

  group('StratumInkWell child State', () {
    testWidgets('the plain tap path keeps its widget tree', (tester) async {
      Key? materialKey() =>
          _surfaceChain(tester).whereType<Material>().single.key;
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _box)),
      );
      final key = materialKey();
      await tester.pumpWidget(
        themedHost(const StratumInkWell(onTap: _noop, child: _Probe())),
      );

      expect(
        _surfaceChain(tester).map((widget) => '${widget.runtimeType}'),
        _plainTapPathTypes,
      );
      // The one change from master: Material carries the State's own key.
      expect(key, isA<GlobalKey>());
      expect(materialKey(), same(key));
    });

    testWidgets('a shortcut-only surface hands InkWell a node it owns, so '
        "InkWell's Focus adds no listener per toggle", (tester) async {
      Widget build(Map<ShortcutActivator, VoidCallback> shortcuts) =>
          themedHost(StratumInkWell(shortcuts: shortcuts, child: _box));
      final inkFocus = find
          .descendant(of: find.byType(InkWell), matching: find.byType(Focus))
          .first;
      FocusNode? inkNode() => tester.widget<Focus>(inkFocus).focusNode;

      await tester.pumpWidget(build(const {_keyA: _noop}));
      final owned = inkNode();
      await tester.pumpWidget(build(const {}));
      await tester.pumpWidget(build(const {_keyA: _noop}));

      // A null node makes the SDK Focus keep its listener on its own node
      // across each null-to-node swap, one more per toggle.
      expect(owned, isNotNull);
      expect(inkNode(), same(owned));
    });

    // Each builder returns the surface with the toggled setting off or on.
    final toggles = <String, StratumInkWell Function({required bool on})>{
      'onTap': ({required on}) =>
          StratumInkWell(onTap: on ? _noop : null, child: const _Probe()),
      'onDoubleTap': ({required on}) =>
          StratumInkWell(onDoubleTap: on ? _noop : null, child: const _Probe()),
      'onLongPress': ({required on}) =>
          StratumInkWell(onLongPress: on ? _noop : null, child: const _Probe()),
      'onSecondaryTap': ({required on}) => StratumInkWell(
        onTap: _noop,
        onSecondaryTap: on ? _noop : null,
        child: const _Probe(),
      ),
      'onTap beside shortcuts': ({required on}) => StratumInkWell(
        onTap: on ? _noop : null,
        shortcuts: const {_keyA: _noop},
        child: const _Probe(),
      ),
      'disabled beside shortcuts': ({required on}) => StratumInkWell(
        disabled: on,
        shortcuts: const {_keyA: _noop},
        child: const _Probe(),
      ),
      'shortcuts beside onTap': ({required on}) => StratumInkWell(
        onTap: _noop,
        shortcuts: on ? const {_keyA: _noop} : const {},
        child: const _Probe(),
      ),
      'shortcuts with no activation callback': ({required on}) =>
          StratumInkWell(
            shortcuts: on ? const {_keyA: _noop} : const {},
            child: const _Probe(),
          ),
    };
    for (final MapEntry(key: name, value: surface) in toggles.entries) {
      testWidgets('toggling $name keeps the child State', (tester) async {
        await tester.pumpWidget(themedHost(surface(on: false)));
        final before = tester.state(find.byType(_Probe));

        await tester.pumpWidget(themedHost(surface(on: true)));
        expect(tester.state(find.byType(_Probe)), same(before));

        await tester.pumpWidget(themedHost(surface(on: false)));
        expect(tester.state(find.byType(_Probe)), same(before));
      });
    }

    final activations = <String, GestureTapCallback?>{
      'onTap': _noop,
      'no activation callback': null,
    };
    for (final MapEntry(key: name, value: onTap) in activations.entries) {
      testWidgets('with $name, toggling shortcuts keeps the typed text, the '
          'cursor, and focus, and a binding still fires', (tester) async {
        var calls = 0;
        final bindings = {_controlKey: () => calls++};
        Widget build(Map<ShortcutActivator, VoidCallback> shortcuts) =>
            _appHost(
              StratumInkWell(
                onTap: onTap,
                shortcuts: shortcuts,
                child: const SizedBox(width: 200, child: TextField()),
              ),
            );
        await tester.pumpWidget(build(const {}));
        final before = await _typeNote(tester);

        await tester.pumpWidget(build(bindings));
        _expectNoteKept(tester, before);
        await _controlK(tester);
        expect(calls, 1);

        await tester.pumpWidget(build(const {}));
        _expectNoteKept(tester, before);
      });
    }

    // Each builder returns the surface around [_noteField] with the setting
    // off or on.
    final focusToggles = <String, StratumInkWell Function({required bool on})>{
      'onSecondaryTap': ({required on}) => StratumInkWell(
        onTap: _noop,
        onSecondaryTap: on ? _noop : null,
        child: _noteField,
      ),
      'onTap beside shortcuts': ({required on}) => StratumInkWell(
        onTap: on ? _noop : null,
        shortcuts: const {_controlKey: _noop},
        child: _noteField,
      ),
      'onTap and disabled beside shortcuts': ({required on}) => StratumInkWell(
        onTap: on ? _noop : null,
        disabled: on,
        shortcuts: const {_controlKey: _noop},
        child: _noteField,
      ),
    };
    for (final MapEntry(key: name, value: surface) in focusToggles.entries) {
      testWidgets('toggling $name keeps the typed text, the cursor, and '
          'focus', (tester) async {
        await tester.pumpWidget(_appHost(surface(on: false)));
        final before = await _typeNote(tester);

        await tester.pumpWidget(_appHost(surface(on: true)));
        _expectNoteKept(tester, before);

        await tester.pumpWidget(_appHost(surface(on: false)));
        _expectNoteKept(tester, before);
      });
    }
  });

  group('StratumInkWell focus keep-alive', () {
    final surfaces = <String, Widget Function(FocusNode node)>{
      'a focused tap surface': (node) => StratumInkWell(
        onTap: _noop,
        focusNode: node,
        child: const SizedBox(height: 100),
      ),
      'a shortcut-only surface': (node) => StratumInkWell(
        shortcuts: const {_keyA: _noop},
        focusNode: node,
        child: const SizedBox(height: 100),
      ),
    };
    for (final MapEntry(key: name, value: surface) in surfaces.entries) {
      testWidgets('$name survives scrolling past the cache extent in '
          'touch mode', (tester) async {
        _useHighlightStrategy(FocusHighlightStrategy.alwaysTouch);
        final node = _node();
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              height: 300,
              child: ListView.builder(
                controller: controller,
                itemCount: 100,
                itemBuilder: (context, index) =>
                    index == 0 ? surface(node) : const SizedBox(height: 100),
              ),
            ),
          ),
        );
        node.requestFocus();
        await tester.pump();

        controller.jumpTo(5000);
        await tester.pump();

        expect(node.hasFocus, isTrue);
        expect(
          find.byType(StratumInkWell, skipOffstage: false),
          findsOneWidget,
        );
      });
    }

    testWidgets(
      'keyboard and focus: keeps a focused item alive while its ring is '
      'hidden by a pointer press',
      (tester) async {
        final node = _node();
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              height: 300,
              child: ListView.builder(
                controller: controller,
                itemCount: 100,
                itemBuilder: (context, index) => index == 0
                    ? StratumInkWell(
                        onTap: _noop,
                        focusNode: node,
                        child: const SizedBox(height: 100),
                      )
                    : const SizedBox(height: 100),
              ),
            ),
          ),
        );
        await tester.tapAt(const Offset(2, 2), kind: PointerDeviceKind.mouse);
        node.requestFocus();
        await tester.pump();
        expect(_ring(tester), isFalse);

        controller.jumpTo(5000);
        await tester.pump();

        expect(node.hasFocus, isTrue);
        expect(
          find.byType(StratumInkWell, skipOffstage: false),
          findsOneWidget,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('StratumInkWell on a card', () {
    testWidgets('pressing a card covers it with the pressed overlay, and '
        'releasing it runs its action', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        themedHost(StratumInkWell(onTap: () => taps++, child: _box)),
      );
      final press = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
      expect(_overlayColor(tester), fakeActive);
      expect(taps, 0);

      await press.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(_overlayColor(tester), isNull);
    });

    testWidgets('a pointer entering a card fades the hover overlay in over '
        "the theme's fast level", (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(onTap: _noop, child: _box),
          theme: motionTheme(fast: const Duration(milliseconds: 100)),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(StratumInkWell)));
      await tester.pump();
      expect(_overlayColor(tester), isNull);

      await tester.pump(const Duration(milliseconds: 50));
      final half = _overlayColor(tester)!;
      expect(half.a, greaterThan(0));
      expect(half.a, lessThan(fakeHover.a));

      await tester.pump(const Duration(milliseconds: 50));
      expect(_overlayColor(tester), fakeHover);
    });

    testWidgets('tabbing to a card shows the ring around it', (tester) async {
      await tester.pumpWidget(
        _appHost(const StratumInkWell(onTap: _noop, child: _box)),
      );
      expect(_ring(tester), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_ring(tester), isTrue);
      expect(
        _ringSide(tester).color,
        isSameColorAs(fakeTheme.color.border.subtle.blue),
      );
    });

    testWidgets('a tap on a card leaves focus and the on-screen keyboard on a '
        'text field', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _appHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _noteField,
              StratumInkWell(onTap: () => taps++, child: _box),
            ],
          ),
        ),
      );
      await tester.showKeyboard(find.byType(TextField));
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.byType(StratumInkWell));
      await tester.pump();

      expect(taps, 1);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasPrimaryFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('a disabled card runs nothing on a tap or Enter, shows no '
        'overlay, and reads as a dimmed button', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      final node = _node();
      await tester.pumpWidget(
        _appHost(
          StratumInkWell(
            onTap: () => taps++,
            disabled: true,
            focusNode: node,
            child: _box,
          ),
        ),
      );

      await tester.tap(find.byType(StratumInkWell));
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(taps, 0);
      expect(_overlayColor(tester), isNull);
      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });
  });

  group('StratumInkWell tap target', () {
    testWidgets('target size: pads a 20x20 child to 44x44 on '
        'iOS', (tester) async {
      await _withTargetPlatform(TargetPlatform.iOS, () async {
        await tester.pumpWidget(
          themedHost(const StratumInkWell(onTap: _noop, child: _small)),
        );

        expect(tester.getSize(find.byType(StratumInkWell)), const Size(44, 44));
      });
    });

    testWidgets('target size: pads a 20x20 child to 48x48 on android', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(const StratumInkWell(onTap: _noop, child: _small)),
        );

        expect(tester.getSize(find.byType(StratumInkWell)), const Size(48, 48));
      });
    });

    testWidgets('target size: pads a 20x20 child to 24x24 on macOS', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(const StratumInkWell(onTap: _noop, child: _small)),
        );

        expect(tester.getSize(find.byType(StratumInkWell)), const Size(24, 24));
      });
    });

    testWidgets(
      'target size: a tap 2px outside the child but inside the padded box '
      'still fires onTap',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          var taps = 0;
          await tester.pumpWidget(
            themedHost(StratumInkWell(onTap: () => taps++, child: _small)),
          );
          final topLeft = tester.getTopLeft(find.byType(StratumInkWell));

          await tester.tapAt(topLeft + const Offset(2, 2));

          expect(taps, 1);
        });
      },
    );

    testWidgets('target size: shrinkWrap keeps the child its own 20x20 size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(
            const StratumInkWell(
              onTap: _noop,
              tapTargetSize: TapTargetSize.shrinkWrap,
              child: _small,
            ),
          ),
        );

        expect(tester.getSize(find.byType(StratumInkWell)), const Size(20, 20));
      });
    });

    testWidgets('target size: a child larger than the minimum keeps its own '
        'size', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(const StratumInkWell(onTap: _noop, child: _large)),
        );

        expect(tester.getSize(find.byType(StratumInkWell)), const Size(60, 60));
      });
    });

    testWidgets(
      'target size: meets androidTapTargetGuideline on a labeled 20x20 child',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              const StratumInkWell(
                onTap: _noop,
                semantics: SemanticsProperties(label: 'Close'),
                child: _small,
              ),
            ),
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          handle.dispose();
        });
      },
    );

    testWidgets(
      'target size: meets iOSTapTargetGuideline on a labeled 20x20 child',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.iOS, () async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              const StratumInkWell(
                onTap: _noop,
                semantics: SemanticsProperties(label: 'Close'),
                child: _small,
              ),
            ),
          );

          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          handle.dispose();
        });
      },
    );

    testWidgets('target size: the padding adds no semantics node, so the '
        "child's semantics read unchanged", (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const StratumInkWell(
              onTap: _noop,
              semantics: SemanticsProperties(label: 'Close'),
              child: _small,
            ),
          ),
        );

        expect(
          tester.getSemantics(find.byType(StratumInkWell)),
          isSemantics(
            label: 'Close',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        handle.dispose();
      });
    });

    testWidgets(
      'target size: an IntrinsicWidth ancestor still reserves the platform '
      'minimum',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(
            themedHost(
              const IntrinsicWidth(
                child: StratumInkWell(onTap: _noop, child: _small),
              ),
            ),
          );

          expect(tester.getSize(find.byType(StratumInkWell)).width, 48);
        });
      },
    );

    testWidgets(
      'target size: an IntrinsicHeight ancestor still reserves the platform '
      'minimum',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(
            themedHost(
              const IntrinsicHeight(
                child: StratumInkWell(onTap: _noop, child: _small),
              ),
            ),
          );

          expect(tester.getSize(find.byType(StratumInkWell)).height, 48);
        });
      },
    );

    testWidgets(
      'target size: the dry baseline carries the centering offset once the '
      "box grows past the child's own size",
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          const probe = Text('A');
          await tester.pumpWidget(
            themedHost(const StratumInkWell(onTap: _noop, child: probe)),
          );

          const constraints = BoxConstraints();
          const baseline = TextBaseline.alphabetic;
          final surface = tester.renderObject<RenderBox>(
            find.byType(StratumInkWell),
          );
          final child = tester.renderObject<RenderBox>(find.byType(Text));
          final childBaseline = child.getDryBaseline(constraints, baseline)!;
          final childSize = child.getDryLayout(constraints);
          final boxSize = surface.getDryLayout(constraints);
          final centeringOffset = Alignment.center
              .alongOffset(boxSize - childSize as Offset)
              .dy;

          expect(
            surface.getDryBaseline(constraints, baseline),
            childBaseline + centeringOffset,
          );
        });
      },
    );

    testWidgets(
      'target size: the focus ring hugs the real 20x20 child, not the grown '
      'hit box',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(
            themedHost(const StratumInkWell(onTap: _noop, child: _small)),
          );

          expect(
            tester.getSize(find.byType(StratumFocusBorder)),
            const Size(20, 20),
          );
          expect(
            tester.getSize(find.byType(StratumInkWell)),
            const Size(48, 48),
          );
        });
      },
    );
  });

  group('StratumInkWell hit-only tap target', () {
    testWidgets('hit only: a lone 40x40 surface keeps its size and a tap 3px '
        'outside each edge runs onTap', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var taps = 0;
        await _pumpInApplication(tester, _hitOnlySurface(onTap: () => taps++));
        final rect = tester.getRect(find.byType(StratumInkWell));

        expect(rect.size, const Size(40, 40));
        for (final point in [
          rect.centerLeft - const Offset(3, 0),
          rect.centerRight + const Offset(3, 0),
          rect.topCenter - const Offset(0, 3),
          rect.bottomCenter + const Offset(0, 3),
        ]) {
          await tester.tapAt(point);
        }
        expect(taps, 4);

        await tester.tapAt(rect.centerRight + const Offset(6, 0));
        expect(taps, 4);
      });
    });

    testWidgets('hit only: its semantics node is 48x48 centred on the box and '
        'meets androidTapTargetGuideline', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        final handle = tester.ensureSemantics();
        await _pumpInApplication(tester, _hitOnlySurface(label: 'Close'));
        final node = tester.getSemantics(find.byType(StratumInkWell));

        expect(
          _globalRect(node, tester.view.devicePixelRatio),
          tester.getRect(find.byType(StratumInkWell)).inflate(4),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });
    });

    testWidgets('hit only: it meets iOSTapTargetGuideline', (tester) async {
      await _withTargetPlatform(TargetPlatform.iOS, () async {
        final handle = tester.ensureSemantics();
        await _pumpInApplication(tester, _hitOnlySurface(label: 'Close'));

        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        handle.dispose();
      });
    });

    testWidgets('hit only: two abutting surfaces split the shared strip at '
        'its midline', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var first = 0;
        var second = 0;
        await _pumpInApplication(
          tester,
          HitOnlyRegion(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _hitOnlySurface(onTap: () => first++),
                const SizedBox(width: 6),
                _hitOnlySurface(onTap: () => second++),
              ],
            ),
          ),
        );
        final firstRect = tester.getRect(find.byType(StratumInkWell).first);
        final midline = firstRect.right + 3;

        await tester.tapAt(Offset(midline + 2, firstRect.center.dy));
        expect((first, second), (0, 1));

        await tester.tapAt(Offset(midline - 2, firstRect.center.dy));
        expect((first, second), (1, 1));
      });
    });

    testWidgets('hit only: a neighbour that is not hit-only keeps its own '
        'strip', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var surface = 0;
        var neighbour = 0;
        await _pumpInApplication(
          tester,
          HitOnlyRegion(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _hitOnlySurface(onTap: () => surface++),
                const SizedBox(width: 2),
                StratumInkWell(
                  onTap: () => neighbour++,
                  tapTargetSize: TapTargetSize.shrinkWrap,
                  child: const SizedBox(width: 40, height: 40),
                ),
              ],
            ),
          ),
        );
        final rect = tester.getRect(find.byType(StratumInkWell).first);

        await tester.tapAt(Offset(rect.right + 1, rect.center.dy));
        await tester.tapAt(Offset(rect.right + 3, rect.center.dy));

        expect((surface, neighbour), (1, 1));
      });
    });

    testWidgets('hit only: a dialog over the strip keeps the tap', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var taps = 0;
        await _pumpInApplication(tester, _hitOnlySurface(onTap: () => taps++));
        final rect = tester.getRect(find.byType(StratumInkWell));
        final context = tester.element(find.byType(StratumInkWell));
        showDialog<void>(
          context: context,
          builder: (_) => const SizedBox.expand(),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(rect.centerRight + const Offset(3, 0));

        expect(taps, 0);
      });
    });

    for (final (name, wrap) in <(String, Widget Function(Widget))>[
      ('an Offstage', (child) => Offstage(child: child)),
      ('an IgnorePointer', (child) => IgnorePointer(child: child)),
      (
        'a ClipRect that hides the projected point',
        (child) => ClipRect(clipper: _LeftHalfClipper(), child: child),
      ),
    ]) {
      testWidgets('hit only: $name surface takes nothing in its strip', (
        tester,
      ) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          var taps = 0;
          await _pumpInApplication(
            tester,
            wrap(_hitOnlySurface(onTap: () => taps++)),
          );
          final rect = tester.getRect(
            find.byType(StratumInkWell, skipOffstage: false),
          );

          await tester.tapAt(rect.centerRight + const Offset(3, 0));

          expect(taps, 0);
        });
      });
    }

    testWidgets("hit only: the topmost hit that is not the nearest surface's "
        'ancestor keeps the point from a farther surface', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var near = 0;
        var far = 0;
        var wrapper = 0;
        await _pumpInApplication(
          tester,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _hitOnlySurface(onTap: () => near++),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => wrapper++,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: _hitOnlySurface(onTap: () => far++),
                ),
              ),
            ],
          ),
        );
        final rect = tester.getRect(find.byType(StratumInkWell).first);

        await tester.tapAt(Offset(rect.right + 1, rect.center.dy));

        expect((near, far, wrapper), (0, 0, 1));
      });
    });

    testWidgets('hit only: a zero-size surface throws nothing on a tap in '
        'its grown rect', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await _pumpInApplication(
          tester,
          const StratumInkWell(
            onTap: _noop,
            tapTargetSize: TapTargetSize.hitOnly,
            child: SizedBox.shrink(),
          ),
        );
        final center = tester.getCenter(find.byType(StratumInkWell));

        await tester.tapAt(center + const Offset(3, 0));

        expect(tester.takeException(), isNull);
      });
    });

    testWidgets("hit only: the strip reaches the surface's mouse region, "
        'listener, and hover', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        final hovers = <bool>[];
        await _pumpInApplication(
          tester,
          StratumInkWell(
            onTap: _noop,
            onHover: hovers.add,
            tapTargetSize: TapTargetSize.hitOnly,
            child: const SizedBox(width: 40, height: 40),
          ),
        );
        final rect = tester.getRect(find.byType(StratumInkWell));
        final strip = rect.centerRight + const Offset(3, 0);

        final path = tester.hitTestOnBinding(strip).path.map((e) => e.target);
        expect(path.whereType<RenderMouseRegion>(), isNotEmpty);
        expect(
          path.whereType<RenderPointerListener>().where(
            (listener) => listener.onPointerDown != null,
          ),
          isNotEmpty,
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: rect.center + const Offset(200, 0));
        addTearDown(mouse.removePointer);
        await mouse.moveTo(strip);
        await tester.pump();

        expect(hovers, [true]);
      });
    });

    testWidgets('hit only: a surface with no region above it fails the debug '
        'assert naming HitOnlyRegion', (tester) async {
      await tester.pumpWidget(themedHost(_hitOnlySurface()));

      expect(tester.takeException(), isAssertionNaming('HitOnlyRegion'));
    });

    testWidgets('hit only: the default surface still lays out at 48x48', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await _pumpInApplication(
          tester,
          const StratumInkWell(onTap: _noop, child: _small),
        );

        expect(tester.getSize(find.byType(StratumInkWell)), const Size(48, 48));
      });
    });
  });

  group('StratumInkWell focus style levels', () {
    const red = Color(0xFFFF0000);
    const green = Color(0xFF00FF00);

    Widget host({
      StratumInkWellStyle? customStyle,
      FocusNode? node,
      Key? key,
    }) => StratumInkWell(
      key: key,
      onTap: _noop,
      focusNode: node,
      customStyle: customStyle,
      child: _box,
    );

    Widget app(Widget child, {Map<Type, Object> parts = const {}}) =>
        themedHost(
          StratumComponentDefaults(
            styles: const {},
            parts: parts,
            child: child,
          ),
        );

    testWidgets('the tap surface '
        "style's focus wins field by field over the every-ring style", (
      tester,
    ) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      await tester.pumpWidget(
        app(
          host(node: node),
          parts: const {
            StratumFocusBorder: StratumFocusBorderStyle(
              color: WidgetStatePropertyAll(red),
              width: WidgetStatePropertyAll(5),
            ),
            StratumInkWell: StratumInkWellStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(green),
              ),
            ),
          },
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();

      final side = _ringSide(tester);
      expect(side.color, isSameColorAs(green));
      expect(side.width, 5);
    });

    testWidgets("one surface's customStyle restyles its "
        'own ring and no other', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final mine = _node();
      final other = _node();
      await tester.pumpWidget(
        app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              host(
                key: const ValueKey('mine'),
                node: mine,
                customStyle: const StratumInkWellStyle(
                  focus: StratumFocusBorderStyle(
                    color: WidgetStatePropertyAll(red),
                  ),
                ),
              ),
              host(key: const ValueKey('other'), node: other),
            ],
          ),
        ),
      );
      BorderSide ringOf(String key) {
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.descendant(
                  of: find.byKey(ValueKey(key)),
                  matching: find.byType(StratumFocusBorder),
                ),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final shape = (box.decoration as ShapeDecoration).shape;
        return (shape as RoundedRectangleBorder).side;
      }

      mine.requestFocus();
      await tester.pumpAndSettle();
      expect(ringOf('mine').color, isSameColorAs(red));

      other.requestFocus();
      await tester.pumpAndSettle();
      expect(
        ringOf('other').color,
        isSameColorAs(fakeTheme.color.border.subtle.blue),
      );
    });
  });

  group('StratumInkWell app-wide shape default', () {
    testWidgets('radius 0 as the app-wide default restyles every '
        "instance that sets no radius of its own to the surface's actual "
        'painted square corners', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumComponentDefaults(
            styles: {
              _ButtonStandIn: WidgetStyle(borderRadius: BorderRadius.zero),
            },
            child: Column(children: [_ButtonStandIn(), _ButtonStandIn()]),
          ),
        ),
      );

      final radii = _overlayBorderRadii(tester);

      expect(radii, hasLength(2));
      expect(radii, everyElement(BorderRadius.zero));
    });
  });

  group('StratumInkWell accessibility gate', () {
    testWidgets(
      'screen reader: a surface with an activation callback reads as an '
      'enabled button with its label',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const StratumInkWell(
              onTap: _noop,
              semantics: SemanticsProperties(label: 'Save'),
              child: _box,
            ),
          ),
        );
        expect(
          tester.getSemantics(find.byType(StratumInkWell)),
          isSemantics(
            label: 'Save',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab reaches the surface and its focused look '
      'differs from idle',
      (tester) async {
        await tester.pumpWidget(
          _appHost(const StratumInkWell(onTap: _noop, child: _box)),
        );
        expect(_ring(tester), isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ring(tester), isTrue);
        expect(_ringPaintedColor(tester, 0).a, greaterThan(0));
      },
    );

    testWidgets(
      'contrast and labels: a labeled surface passes the labeled tap target '
      'guideline',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const StratumInkWell(
              onTap: _noop,
              semantics: SemanticsProperties(label: 'Save'),
              child: _box,
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      },
    );

    testWidgets('contrast in every theme: the app-wide tap surface style '
        'replaces the ring token that fails 3:1', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      const strong = Color(0xFF1D4ED8);
      final node = _node();
      await tester.pumpWidget(
        themedHost(
          StratumComponentDefaults(
            styles: const {},
            parts: const {
              StratumInkWell: StratumInkWellStyle(
                focus: StratumFocusBorderStyle(
                  color: WidgetStatePropertyAll(strong),
                ),
              ),
            },
            child: StratumInkWell(onTap: _noop, focusNode: node, child: _box),
          ),
          theme: defaultThemeSet.light,
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(_ringSide(tester).color, isSameColorAs(strong));
    });

    Widget highContrast(Widget child) => StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      highContrast: StratumHighContrastMode.on,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );

    testWidgets('color-only meaning: under high contrast the focused surface '
        'shows the ring shape in the high-contrast token', (tester) async {
      _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
      final node = _node();
      await tester.pumpWidget(
        highContrast(
          StratumInkWell(onTap: _noop, focusNode: node, child: _box),
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();

      final side = _ringSide(tester);
      expect(side.width, 3);
      expect(
        side.color,
        isSameColorAs(defaultThemeSet.highContrastLight!.focus.outsideColor),
      );
    });

    testWidgets(
      'color-only meaning: a disabled surface announces disabled, not a '
      'color change alone',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const StratumInkWell(onTap: _noop, disabled: true, child: _box),
          ),
        );
        expect(
          tester.getSemantics(find.byType(StratumInkWell)),
          isSemantics(hasEnabledState: true, isEnabled: false),
        );
        semantics.dispose();
      },
    );

    testWidgets(
      "theme look: the hover overlay follows the theme's state.hover",
      (tester) async {
        Future<Color?> hovered(StratumThemeData theme) async {
          final states = _states({});
          await tester.pumpWidget(
            themedHost(
              StratumInkWell(
                onTap: _noop,
                statesController: states,
                child: _box,
              ),
              theme: theme,
            ),
          );
          states.update(WidgetState.hovered, true);
          await tester.pumpAndSettle();
          return _overlayColor(tester);
        }

        expect(await hovered(fakeTheme), fakeHover);
        expect(
          await hovered(fakeStratumTheme(hover: const Color(0x33000000))),
          const Color(0x33000000),
        );
      },
    );

    testWidgets(
      "custom style: focus, the tap surface style's one field, shows on "
      'its ring, and the ring width keeps the theme default',
      (tester) async {
        _useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
        const red = Color(0xFFFF0000);
        final node = _node();
        await tester.pumpWidget(
          themedHost(
            StratumInkWell(
              onTap: _noop,
              focusNode: node,
              customStyle: const StratumInkWellStyle(
                focus: StratumFocusBorderStyle(
                  color: WidgetStatePropertyAll(red),
                ),
              ),
              child: _box,
            ),
          ),
        );
        node.requestFocus();
        await tester.pumpAndSettle();

        final side = _ringSide(tester);
        expect(side.color, isSameColorAs(red));
        expect(side.width, fakeTheme.focus.outsideWidth);
      },
    );

    testWidgets('keyboard and focus: Tab reaches the surface, then enter and '
        'space each run onTap once', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _appHost(StratumInkWell(onTap: () => taps++, child: _box)),
      );
      final idle = _ringSide(tester);
      expect(idle.width == 0 || idle.color.a == 0, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = _ringSide(tester);
      expect(focused.width, greaterThan(0));
      expect(focused.color.a, greaterThan(0));
      expect(focused, isNot(idle));

      await _keyDown(tester, _enterKey);
      expect(taps, 0);
      await _keyUp(tester, _enterKey);
      expect(taps, 1);
      await _keyDown(tester, _spaceKey);
      expect(taps, 1);
      await _keyUp(tester, _spaceKey);
      expect(taps, 2);
    });

    testWidgets('reduced motion: a key down shows the pressed overlay after '
        'one pump', (tester) async {
      final node = _node();
      Future<void> expectSnap(Widget host) async {
        await tester.pumpWidget(host);
        node.requestFocus();
        await tester.pump();

        await _keyDown(tester, _enterKey);
        await tester.pump();
        expect(_overlayColor(tester), fakeActive);
        await _keyUp(tester, _enterKey);
        await tester.pump();
        expect(_overlayColor(tester), isNull);
      }

      final surface = StratumInkWell(
        onTap: _noop,
        focusNode: node,
        child: _box,
      );
      await expectSnap(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(surface, theme: motionTheme()),
        ),
      );

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await expectSnap(themedHost(surface, theme: motionTheme()));
    });

    testWidgets('screen reader: each activation callback alone reads as an '
        'enabled button with a tap action', (tester) async {
      final semantics = tester.ensureSemantics();
      final surfaces = <StratumInkWell>[
        const StratumInkWell(onDoubleTap: _noop, child: _box),
        const StratumInkWell(onSecondaryTap: _noop, child: _box),
      ];
      for (final surface in surfaces) {
        await tester.pumpWidget(themedHost(surface));
        expect(
          tester.getSemantics(find.byType(StratumInkWell)),
          isSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      }

      await tester.pumpWidget(
        themedHost(const StratumInkWell(onLongPress: _noop, child: _box)),
      );
      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasLongPressAction: true,
        ),
      );

      await tester.pumpWidget(
        themedHost(
          const StratumInkWell(onLongPress: _noop, disabled: true, child: _box),
        ),
      );
      expect(
        tester.getSemantics(find.byType(StratumInkWell)),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          hasLongPressAction: false,
        ),
      );
      semantics.dispose();
    });

    testWidgets('pointer and drag: a double tap or long press alone completes '
        'by enter or space', (tester) async {
      var runs = 0;
      final node = _node();
      final surfaces = <StratumInkWell>[
        StratumInkWell(focusNode: node, onDoubleTap: () => runs++, child: _box),
        StratumInkWell(focusNode: node, onLongPress: () => runs++, child: _box),
      ];
      for (final surface in surfaces) {
        runs = 0;
        await tester.pumpWidget(themedHost(surface));
        node.requestFocus();
        await tester.pump();

        await _keyDown(tester, _enterKey);
        await _keyUp(tester, _enterKey);
        await _keyDown(tester, _spaceKey);
        await _keyUp(tester, _spaceKey);

        expect(runs, 2);
      }
    });
  });

  test('an empty secondaryTapSemanticsLabel asserts in debug builds', () {
    var label = 'Menu';
    label = '';
    expect(
      () => StratumInkWell(
        onSecondaryTap: _noop,
        secondaryTapSemanticsLabel: label,
        child: _box,
      ),
      throwsAssertionNaming('StratumInkWell.secondaryTapSemanticsLabel'),
    );
  });
}
