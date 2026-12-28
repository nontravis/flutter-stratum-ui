import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ColorFilterLayer;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

const _box = SizedBox(width: 40, height: 20);

/// [child] inside a host node labelled [label], so a test can tell whether
/// [child] formed a node of its own.
Widget _host(Widget child, {String label = 'host'}) =>
    themedHost(Semantics(container: true, label: label, child: child));

/// A button with a State of its own, for the structure checks. Its own
/// `Semantics` sits inside it, so [_chain] sees only the wrapper's layers.
class _Kept extends StatefulWidget {
  const new();

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) =>
      Semantics(button: true, label: 'Save', child: _box);
}

/// The widget types from the parent of [_Kept] up to [StratumDisabled].
List<Type> _chain(WidgetTester tester) {
  final types = <Type>[];
  tester.element(find.byType(_Kept)).visitAncestorElements((element) {
    types.add(element.widget.runtimeType);
    return element.widget is! StratumDisabled;
  });
  return types;
}

void main() {
  group('StratumDisabled semantics', () {
    testWidgets(
      'screen reader: a disabled component that declares semantics reads as '
      'disabled on one node',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDisabled(
              disabled: true,
              child: Semantics(button: true, label: 'Save', child: _box),
            ),
          ),
        );

        expect(
          tester.getSemantics(find.byType(StratumDisabled)),
          isSemantics(
            label: 'Save',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('a disabled component inside another disabled '
        'one reports one node each, unmerged', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: Semantics(
              label: 'Form',
              child: StratumDisabled(
                disabled: true,
                child: Semantics(button: true, label: 'Save', child: _box),
              ),
            ),
          ),
        ),
      );

      final outer = tester.getSemantics(find.byType(StratumDisabled).first);
      final inner = tester.getSemantics(find.byType(StratumDisabled).last);
      expect(
        outer,
        isSemantics(label: 'Form', hasEnabledState: true, isEnabled: false),
      );
      expect(
        inner,
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(outer.childrenCount, 1);
      handle.dispose();
    });

    testWidgets('a component node of its own sits inside the '
        'disabled node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: Semantics(
              container: true,
              button: true,
              label: 'Save',
              child: _box,
            ),
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(StratumDisabled));
      expect(node, isSemantics(hasEnabledState: true, isEnabled: false));
      expect(node.childrenCount, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(label: 'Save', isButton: true),
      );
      handle.dispose();
    });

    testWidgets('a disabled component that declares '
        'no semantics adds no node and no flag', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumDisabled(
            disabled: true,
            contributesSemantics: false,
            child: _box,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'host', hasEnabledState: false),
      );
      handle.dispose();
    });

    testWidgets('an enabled component gets no node and no '
        'flag from the wrapper', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: false,
            child: Semantics(
              container: true,
              button: true,
              label: 'Save',
              child: _box,
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'host', hasEnabledState: false),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(hasEnabledState: false),
      );
      handle.dispose();
    });

    testWidgets('with dims off it still reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            dims: false,
            child: Semantics(button: true, label: 'Save', child: _box),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'Save', hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('the flag stays on the component, never on '
        'the card around it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          label: 'card',
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Title'),
              StratumDisabled(
                disabled: true,
                child: Semantics(button: true, label: 'Save', child: _box),
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('Title')),
        isSemantics(hasEnabledState: false),
      );
      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'Save', hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('a first mount with a layer between the wrapper '
        "and the component's node is right after one pump", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_box));

      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Semantics(button: true, label: 'Save', child: _box),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('a semantics-only change under a disabled component is right '
        'after one pump', (tester) async {
      final handle = tester.ensureSemantics();
      final label = ValueNotifier<String?>(null);
      addTearDown(label.dispose);
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: ValueListenableBuilder<String?>(
              valueListenable: label,
              builder: (_, value, _) => Semantics(label: value, child: _box),
            ),
          ),
        ),
      );

      for (final value in ['Save', null, 'Send']) {
        label.value = value;
        await tester.pump();

        final node = tester.getSemantics(find.byType(StratumDisabled));
        expect(node, isSemantics(hasEnabledState: true, isEnabled: false));
        expect(node.label, value ?? '');
      }
      handle.dispose();
    });
  });

  group('StratumDisabled structure', () {
    testWidgets('a toggle changes '
        'values only; the semantics layer, the elements, and the State '
        'stay', (tester) async {
      final handle = tester.ensureSemantics();
      Widget build({required bool disabled}) =>
          _host(StratumDisabled(disabled: disabled, child: const _Kept()));
      await tester.pumpWidget(build(disabled: false));
      final element = tester.element(find.byType(_Kept));
      final state = tester.state(find.byType(_Kept));
      final chain = _chain(tester);
      expect(chain, contains(ItemRootPassSemantics));

      await tester.pumpWidget(build(disabled: true));
      expect(tester.element(find.byType(_Kept)), same(element));
      expect(tester.state(find.byType(_Kept)), same(state));
      expect(_chain(tester), chain);
      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'Save', hasEnabledState: true, isEnabled: false),
      );

      await tester.pumpWidget(build(disabled: false));
      expect(tester.element(find.byType(_Kept)), same(element));
      expect(tester.state(find.byType(_Kept)), same(state));
      expect(_chain(tester), chain);
      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(hasEnabledState: false),
      );
      handle.dispose();
    });
  });

  group('StratumDisabledScope', () {
    bool scopeAt(WidgetTester tester) =>
        StratumDisabledScope.of(tester.element(find.byType(_Kept)));

    testWidgets('true inside a disabled component, '
        'false inside an enabled one and outside every component', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const _Kept()));
      expect(scopeAt(tester), isFalse);

      await tester.pumpWidget(
        themedHost(const StratumDisabled(disabled: false, child: _Kept())),
      );
      expect(scopeAt(tester), isFalse);

      await tester.pumpWidget(
        themedHost(const StratumDisabled(disabled: true, child: _Kept())),
      );
      expect(scopeAt(tester), isTrue);
    });

    testWidgets('an enabled component inside a disabled one '
        'passes the disabled scope on', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumDisabled(
            disabled: true,
            child: StratumDisabled(disabled: false, child: _Kept()),
          ),
        ),
      );

      expect(scopeAt(tester), isTrue);
    });
  });

  group('StratumDisabled look and input', () {
    double opacityOf(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(
          find
              .descendant(
                of: find.byType(StratumDisabled),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    Future<TestGesture> hover(WidgetTester tester, {Finder? over}) async {
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        pointer: 1,
      );
      await gesture.addPointer(
        location: tester.getCenter(over ?? find.byType(StratumDisabled)),
      );
      addTearDown(gesture.removePointer);
      await tester.pump();
      return gesture;
    }

    /// A plain box beside a tap surface, both inside one disabled component.
    Widget surfaceBesideBox({required bool disabled}) => themedHost(
      StratumDisabled(
        disabled: disabled,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(key: Key('plain'), width: 40, height: 20),
            StratumInkWell(
              key: const Key('surface'),
              onTap: () {},
              tapTargetSize: TapTargetSize.shrinkWrap,
              child: const SizedBox(width: 40, height: 20),
            ),
          ],
        ),
      ),
    );

    MouseCursor? cursor(WidgetTester tester) =>
        tester.binding.mouseTracker.debugDeviceActiveCursor(1);

    testWidgets('theme look: a disabled component paints at its theme '
        'dimming, 0.5 by default and 0.3 under another theme', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumDisabled(disabled: true, child: _box)),
      );
      expect(opacityOf(tester), 0.5);

      final theme = fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap(const {
          'disabled': 0.3,
          'scrim': 0.5,
          'media-plate': 0.6,
        }),
      );
      await tester.pumpWidget(
        themedHost(
          theme: theme,
          const StratumDisabled(disabled: true, child: _box),
        ),
      );
      expect(opacityOf(tester), 0.3);
    });

    testWidgets('a theme dimming of 1 paints at full opacity', (tester) async {
      final theme = fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap(const {
          'disabled': 1.0,
          'scrim': 0.5,
          'media-plate': 0.6,
        }),
      );
      await tester.pumpWidget(
        themedHost(
          theme: theme,
          const StratumDisabled(disabled: true, child: _box),
        ),
      );

      expect(opacityOf(tester), 1.0);
    });

    testWidgets('full opacity while enabled, and while dims is off', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumDisabled(disabled: false, child: _box)),
      );
      expect(opacityOf(tester), 1.0);

      await tester.pumpWidget(
        themedHost(
          const StratumDisabled(disabled: true, dims: false, child: _box),
        ),
      );
      expect(opacityOf(tester), 1.0);
    });

    testWidgets('every layer stays across a toggle', (tester) async {
      Widget build({required bool disabled}) =>
          themedHost(StratumDisabled(disabled: disabled, child: const _Kept()));
      await tester.pumpWidget(build(disabled: false));
      final chain = _chain(tester);
      final state = tester.state(find.byType(_Kept));

      await tester.pumpWidget(build(disabled: true));

      expect(_chain(tester), chain);
      expect(tester.state(find.byType(_Kept)), same(state));
      expect(
        chain,
        containsAll(<Type>[
          ItemRootPassSemantics,
          MouseRegion,
          StratumPointerBlock,
          ExcludeFocus,
          AnimatedOpacity,
        ]),
      );
    });

    testWidgets('a widget with no theme above builds while enabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: StratumDisabled(disabled: false, child: _box),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('a theme of opacity 0 still reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = fakeTheme.copyWith(
        opacity: StratumOpacityTokens.fromMap(const {
          'disabled': 0.0,
          'scrim': 0.5,
          'media-plate': 0.6,
        }),
      );
      await tester.pumpWidget(
        themedHost(
          theme: theme,
          StratumDisabled(
            disabled: true,
            child: Semantics(button: true, label: 'Save', child: _box),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'Save', hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets(
      'mouse cursor: a mouse over a disabled component with no tap surface '
      'keeps the normal cursor and shows no hover look',
      (tester) async {
        var entered = 0;
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: true,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => entered++,
                child: _box,
              ),
            ),
          ),
        );
        await hover(tester);

        expect(cursor(tester), SystemMouseCursors.basic);
        expect(entered, 0);
      },
    );

    testWidgets('mouse cursor: a mouse over the tap surface of a disabled '
        'component shows the forbidden cursor there only', (tester) async {
      await tester.pumpWidget(surfaceBesideBox(disabled: true));

      final gesture = await hover(tester, over: find.byKey(const Key('plain')));
      expect(cursor(tester), SystemMouseCursors.basic);

      await gesture.moveTo(tester.getCenter(find.byKey(const Key('surface'))));
      await tester.pump();
      expect(cursor(tester), SystemMouseCursors.forbidden);

      await gesture.moveTo(tester.getCenter(find.byKey(const Key('plain'))));
      await tester.pump();
      expect(cursor(tester), SystemMouseCursors.basic);
    });

    testWidgets('mouse cursor: a tap surface with a cursor of its own shows '
        'the forbidden cursor while its component is disabled', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: StratumInkWell(
              onTap: () {},
              mouseCursor: SystemMouseCursors.text,
              tapTargetSize: TapTargetSize.shrinkWrap,
              child: _box,
            ),
          ),
        ),
      );
      await hover(tester, over: find.byType(StratumInkWell));

      expect(cursor(tester), SystemMouseCursors.forbidden);
    });

    testWidgets(
      'mouse cursor: a tap surface with no activation callback shows the '
      'default pointer, not its own cursor, under a disabled ancestor',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumDisabled(
              disabled: true,
              child: StratumInkWell(
                mouseCursor: SystemMouseCursors.text,
                tapTargetSize: TapTargetSize.shrinkWrap,
                child: _box,
              ),
            ),
          ),
        );
        await hover(tester, over: find.byType(StratumInkWell));

        expect(cursor(tester), SystemMouseCursors.basic);
      },
    );

    testWidgets(
      'mouse cursor: a tap surface with only a long press shows the forbidden '
      'cursor while its component is disabled',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: true,
              child: StratumInkWell(
                onLongPress: () {},
                mouseCursor: SystemMouseCursors.text,
                tapTargetSize: TapTargetSize.shrinkWrap,
                child: _box,
              ),
            ),
          ),
        );
        await hover(tester, over: find.byType(StratumInkWell));

        expect(cursor(tester), SystemMouseCursors.forbidden);
      },
    );

    testWidgets('a disabled tap surface still gives an ancestor detector the '
        'tap and runs none of its own', (tester) async {
      var outer = 0;
      var inner = 0;
      await tester.pumpWidget(
        themedHost(
          GestureDetector(
            onTap: () => outer++,
            child: StratumDisabled(
              disabled: true,
              child: StratumInkWell(
                onTap: () => inner++,
                tapTargetSize: TapTargetSize.shrinkWrap,
                child: _box,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(StratumInkWell));
      await tester.pump(kDoubleTapTimeout);

      expect(outer, 1);
      expect(inner, 0);
    });

    testWidgets('color-only meaning: under high contrast a disabled tap '
        'surface shows the forbidden cursor', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: StratumDisabled(
                disabled: true,
                child: StratumInkWell(
                  onTap: () {},
                  tapTargetSize: TapTargetSize.shrinkWrap,
                  child: _box,
                ),
              ),
            ),
          ),
        ),
      );
      await hover(tester, over: find.byType(StratumInkWell));

      expect(cursor(tester), SystemMouseCursors.forbidden);
    });

    testWidgets(
      'mouse cursor: an enabled component keeps its own cursor and hover',
      (tester) async {
        var entered = 0;
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: false,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => entered++,
                child: _box,
              ),
            ),
          ),
        );
        await hover(tester);

        expect(cursor(tester), SystemMouseCursors.click);
        expect(entered, 1);
      },
    );

    testWidgets('a pointer rest on a disabled component reaches the tooltip '
        'trigger inside, while taps and the hover below it stay blocked', (
      tester,
    ) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      var taps = 0;
      var hovers = 0;
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: TooltipTrigger(
              overlayBuilder: (_, _, _) => const SizedBox.square(dimension: 8),
              side: StratumOverlaySide.top,
              triggerLabel: 'Save',
              controller: controller,
              touchTrigger: StratumTouchTrigger.longPress,
              interactive: false,
              child: StratumInkWell(
                onTap: () => taps++,
                onHover: (_) => hovers++,
                tapTargetSize: TapTargetSize.shrinkWrap,
                child: _box,
              ),
            ),
          ),
        ),
      );

      final gesture = await hover(tester, over: find.byType(StratumInkWell));
      await tester.pump(tooltipHoverDelay + const Duration(milliseconds: 1));

      expect(controller.isOpen, isTrue);
      expect(cursor(tester), SystemMouseCursors.forbidden);
      expect(hovers, 0);

      await gesture.down(tester.getCenter(find.byType(StratumInkWell)));
      await gesture.up();
      await tester.pump();
      expect(taps, 0);

      await gesture.moveTo(Offset.zero);
      await tester.pump(tooltipLeaveDelay + const Duration(milliseconds: 1));
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a long press on a disabled component reaches the tooltip '
        'trigger inside, while the tap and long press below it stay blocked', (
      tester,
    ) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      var taps = 0;
      var longPresses = 0;
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: TooltipTrigger(
              overlayBuilder: (_, _, _) => const SizedBox.square(dimension: 8),
              side: StratumOverlaySide.top,
              triggerLabel: 'Save',
              controller: controller,
              touchTrigger: StratumTouchTrigger.longPress,
              interactive: false,
              child: StratumInkWell(
                onTap: () => taps++,
                onLongPress: () => longPresses++,
                tapTargetSize: TapTargetSize.shrinkWrap,
                child: _box,
              ),
            ),
          ),
        ),
      );

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await tester.pump(
        tooltipLongPressTimeout + const Duration(milliseconds: 1),
      );
      expect(controller.isOpen, isTrue);

      await finger.up();
      await tester.pump(tooltipTouchHold + const Duration(milliseconds: 1));
      expect(controller.isOpen, isFalse);
      expect(taps, 0);
      expect(longPresses, 0);
    });

    testWidgets('a hovered component that turns disabled ends its hover', (
      tester,
    ) async {
      var exited = 0;
      Widget build({required bool disabled}) => themedHost(
        StratumDisabled(
          disabled: disabled,
          child: MouseRegion(onExit: (_) => exited++, child: _box),
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      await hover(tester);

      await tester.pumpWidget(build(disabled: true));
      await tester.pump();

      expect(exited, 1);
      expect(cursor(tester), SystemMouseCursors.basic);
    });

    Widget target({
      required bool disabled,
      bool dims = true,
      required void Function() onTap,
      required void Function() onLongPress,
      required void Function() onDrag,
    }) => themedHost(
      StratumDisabled(
        disabled: disabled,
        dims: dims,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          onHorizontalDragUpdate: (_) => onDrag(),
          child: const SizedBox(width: 100, height: 100),
        ),
      ),
    );

    for (final dims in [true, false]) {
      testWidgets(
        'pointer and drag: a tap, a long press, or a drag runs nothing '
        '(dims $dims)',
        (tester) async {
          var calls = 0;
          await tester.pumpWidget(
            target(
              disabled: true,
              dims: dims,
              onTap: () => calls++,
              onLongPress: () => calls++,
              onDrag: () => calls++,
            ),
          );

          await tester.tap(find.byType(StratumDisabled), warnIfMissed: false);
          await tester.longPress(
            find.byType(StratumDisabled),
            warnIfMissed: false,
          );
          await tester.drag(
            find.byType(StratumDisabled),
            const Offset(40, 0),
            warnIfMissed: false,
          );
          await tester.pumpAndSettle();

          expect(calls, 0);
        },
      );
    }

    testWidgets('a drag that a gesture detector of the app '
        'already runs finishes after the flip; a new one is refused', (
      tester,
    ) async {
      final log = <String>[];
      Widget build({required bool disabled}) => themedHost(
        StratumDisabled(
          disabled: disabled,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (_) => log.add('update'),
            onHorizontalDragEnd: (_) => log.add('end'),
            child: const SizedBox(width: 100, height: 100),
          ),
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      final center = tester.getCenter(find.byType(StratumDisabled));
      final drag = await tester.startGesture(center);
      await drag.moveBy(const Offset(30, 0));
      await drag.moveBy(const Offset(10, 0));
      expect(log, contains('update'));
      log.clear();

      await tester.pumpWidget(build(disabled: true));
      await drag.moveBy(const Offset(10, 0));
      await drag.up();
      await tester.pump();
      expect(log, ['update', 'end']);

      log.clear();
      await tester.dragFrom(center, const Offset(40, 0));
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('a scroll that already took the '
        'finger on a tap surface inside keeps going after the flip', (
      tester,
    ) async {
      var taps = 0;
      final controller = ScrollController();
      addTearDown(controller.dispose);
      Widget build({required bool disabled}) => themedHost(
        SizedBox(
          width: 200,
          height: 200,
          child: ListView(
            controller: controller,
            children: [
              StratumDisabled(
                disabled: disabled,
                child: StratumInkWell(
                  onTap: () => taps++,
                  child: const SizedBox(height: 100),
                ),
              ),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      );
      await tester.pumpWidget(build(disabled: false));
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(StratumInkWell)),
      );
      await drag.moveBy(const Offset(0, -30));
      await drag.moveBy(const Offset(0, -10));
      await tester.pump();
      final before = controller.offset;
      expect(before, greaterThan(0));

      await tester.pumpWidget(build(disabled: true));
      await drag.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(controller.offset, before + 20);

      await drag.up();
      await tester.pumpAndSettle();
      expect(taps, 0);
    });

    testWidgets('enabled again, it takes taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        target(
          disabled: true,
          onTap: () => taps++,
          onLongPress: () {},
          onDrag: () {},
        ),
      );
      await tester.pumpWidget(
        target(
          disabled: false,
          onTap: () => taps++,
          onLongPress: () {},
          onDrag: () {},
        ),
      );

      await tester.tap(find.byType(StratumDisabled));
      await tester.pump(kDoubleTapTimeout);

      expect(taps, 1);
    });

    Widget form(
      FocusNode first,
      FocusNode inner,
      FocusNode third, {
      required bool disabled,
      bool dims = true,
    }) => themedHost(
      Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: first, child: _box),
              StratumDisabled(
                disabled: disabled,
                dims: dims,
                child: Focus(focusNode: inner, child: _box),
              ),
              Focus(focusNode: third, child: _box),
            ],
          ),
        ),
      ),
    );

    for (final dims in [true, false]) {
      testWidgets('keyboard and focus: Tab passes over a disabled component '
          '(dims $dims)', (tester) async {
        final first = FocusNode(debugLabel: 'first');
        final inner = FocusNode(debugLabel: 'inner');
        final third = FocusNode(debugLabel: 'third');
        addTearDown(first.dispose);
        addTearDown(inner.dispose);
        addTearDown(third.dispose);
        await tester.pumpWidget(
          form(first, inner, third, disabled: true, dims: dims),
        );
        first.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(third.hasPrimaryFocus, isTrue);
        expect(inner.hasFocus, isFalse);
      });
    }

    testWidgets(
      'keyboard and focus: a focused component that turns disabled loses '
      'focus, and enabled again it is a Tab stop',
      (tester) async {
        final first = FocusNode(debugLabel: 'first');
        final inner = FocusNode(debugLabel: 'inner');
        final third = FocusNode(debugLabel: 'third');
        addTearDown(first.dispose);
        addTearDown(inner.dispose);
        addTearDown(third.dispose);
        await tester.pumpWidget(form(first, inner, third, disabled: false));
        inner.requestFocus();
        await tester.pump();
        expect(inner.hasPrimaryFocus, isTrue);

        await tester.pumpWidget(form(first, inner, third, disabled: true));
        await tester.pump();
        expect(inner.hasFocus, isFalse);

        await tester.pumpWidget(form(first, inner, third, disabled: false));
        first.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(inner.hasPrimaryFocus, isTrue);
      },
    );
  });

  group('StratumDisabled nesting', () {
    const leafKey = Key('leaf');
    const leaf = SizedBox(key: leafKey, width: 40, height: 20);

    /// The product of every `AnimatedOpacity` above [leafKey].
    double pathOpacity(WidgetTester tester) {
      var product = 1.0;
      for (final element
          in find
              .ancestor(
                of: find.byKey(leafKey),
                matching: find.byType(AnimatedOpacity),
              )
              .evaluate()) {
        product *= (element.widget as AnimatedOpacity).opacity;
      }
      return product;
    }

    int filterLayers(WidgetTester tester) =>
        tester.layers.whereType<ColorFilterLayer>().length;

    Widget nested({
      bool outerGray = false,
      bool innerGray = false,
      bool outerDims = true,
      double? outerOpacity,
      bool innerDisabled = true,
    }) => themedHost(
      StratumDisabled(
        disabled: true,
        dims: outerDims,
        opacity: outerOpacity,
        grayscale: outerGray,
        child: StratumDisabled(
          disabled: innerDisabled,
          grayscale: innerGray,
          child: leaf,
        ),
      ),
    );

    double dim(WidgetTester tester) =>
        StratumThemeApplication.of(tester.element(find.byKey(leafKey)))
            .opacity
            .disabled;

    testWidgets('a disabled component inside a disabled one shows its content '
        'at the disabled opacity once, not its square', (tester) async {
      await tester.pumpWidget(nested());

      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });

    testWidgets('grayscale on at both levels holds one color filter layer and '
        'one fade', (tester) async {
      await tester.pumpWidget(nested(outerGray: true, innerGray: true));

      expect(filterLayers(tester), 1);
      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });

    testWidgets('a gray component under a plain-faded ancestor paints gray at '
        'alpha 1 over the ancestor single fade', (tester) async {
      await tester.pumpWidget(nested(innerGray: true));

      final looks = tester.allRenderObjects
          .whereType<RenderGrayLook>()
          .toSet()
          .where((look) => look.gray > 0);
      expect(looks, hasLength(1));
      expect(filterLayers(tester), 1);
      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });

    testWidgets('a disabled component under a gray ancestor adds no second '
        'gray', (tester) async {
      await tester.pumpWidget(nested(outerGray: true, innerGray: true));

      final looks = tester.allRenderObjects
          .whereType<RenderGrayLook>()
          .toSet()
          .where((look) => look.gray > 0);
      expect(looks, hasLength(1));
    });

    testWidgets('the inner component still reports disabled and blocks '
        'pointer input under a fading ancestor', (tester) async {
      await tester.pumpWidget(nested());

      expect(
        StratumDisabledScope.of(tester.element(find.byKey(leafKey))),
        isTrue,
      );
      final blocks = tester.widgetList<StratumPointerBlock>(
        find.byType(StratumPointerBlock),
      );
      expect(blocks.every((block) => block.ignoring), isTrue);
      expect(blocks, hasLength(2));
    });

    testWidgets('the inner component still excludes focus and reports a '
        'disabled node under a fading ancestor', (tester) async {
      final handle = tester.ensureSemantics();
      final node = FocusNode(debugLabel: 'inner');
      addTearDown(node.dispose);
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: StratumDisabled(
              disabled: true,
              child: Focus(
                focusNode: node,
                child: Semantics(button: true, label: 'Save', child: leaf),
              ),
            ),
          ),
        ),
      );

      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isFalse);
      final excludes = tester.widgetList<ExcludeFocus>(
        find.ancestor(
          of: find.byType(Focus).last,
          matching: find.byType(ExcludeFocus),
        ),
      );
      expect(excludes.where((exclude) => exclude.excluding), hasLength(2));
      final inner = tester.getSemantics(find.byType(StratumDisabled).last);
      expect(
        inner,
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('an outer grayscale that turns on later makes an unchanged '
        'inner gray wrapper drop its own gray', (tester) async {
      const inner = StratumDisabled(
        disabled: true,
        grayscale: true,
        child: leaf,
      );
      Widget host({required bool outerGray}) => themedHost(
        StratumDisabled(disabled: true, grayscale: outerGray, child: inner),
      );
      Iterable<RenderGrayLook> looks() =>
          tester.allRenderObjects.whereType<RenderGrayLook>().toSet();

      await tester.pumpWidget(host(outerGray: false));
      await tester.pumpAndSettle();
      expect(filterLayers(tester), 1);

      await tester.pumpWidget(host(outerGray: true));
      await tester.pumpAndSettle();

      final deepest = looks().reduce((a, b) => a.depth >= b.depth ? a : b);
      expect(deepest.gray, 0);
      expect(looks().where((look) => look.gray > 0), hasLength(1));
      expect(filterLayers(tester), 1);
      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });

    testWidgets('under an ancestor with dims false the inner component fades '
        'itself', (tester) async {
      await tester.pumpWidget(nested(outerDims: false));

      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });

    testWidgets('under an ancestor with opacity 1 the inner component fades '
        'itself', (tester) async {
      await tester.pumpWidget(nested(outerOpacity: 1));

      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });

    testWidgets('an enabled inner component under a fading ancestor shows '
        'the ancestor fade once', (tester) async {
      await tester.pumpWidget(nested(innerDisabled: false));

      expect(pathOpacity(tester), closeTo(dim(tester), 0.001));
    });
  });
}
