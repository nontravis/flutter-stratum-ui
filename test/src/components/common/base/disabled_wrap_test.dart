import 'package:flutter/gestures.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

/// An app component on the stateless base: a button that shows its state.
class _Button extends StratumStatelessWidget {
  const new({super.disabled, super.state, super.loading, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Save',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 100,
        height: 40,
        // Excluded so the merged node reads only the explicit label
        // above, not the visual state text too.
        child: ExcludeSemantics(child: Text(state.name)),
      ),
    ),
  );
}

/// A component that draws its own disabled look.
class _OwnLook extends StratumStatelessWidget {
  const new({super.disabled, this.onTap});

  final VoidCallback? onTap;

  @override
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: const SizedBox(width: 100, height: 40),
  );
}

/// An app subclass of a component that turns the dimming off.
class _BrandButton extends _Button {
  const new({super.disabled, super.onTap});

  @override
  bool get dimsWhenDisabled => false;
}

/// A decorative component that declares no semantics, as a caret does.
class _Caret extends StratumStatelessWidget {
  const new({super.disabled});

  @override
  bool get contributesSemantics => false;

  @override
  Widget build(BuildContext context) => const SizedBox(width: 2, height: 20);
}

/// The same declaration on the stateful base.
class _BlinkingCaret extends StratumStatefulWidget {
  const new({super.disabled});

  @override
  bool get contributesSemantics => false;

  @override
  State<_BlinkingCaret> createState() => _BlinkingCaretState();
}

class _BlinkingCaretState extends State<_BlinkingCaret> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 2, height: 20);
}

/// A component on the stateful base that holds an open section.
class _Section extends StratumStatefulWidget {
  const new({super.disabled});

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => open = !open),
    child: SizedBox(
      width: 100,
      height: 40,
      child: Text(open ? 'open' : 'closed'),
    ),
  );
}

class _Plain extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// A stateless component that breaks the box-root rule.
class _ExpandedStateless extends StratumStatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Expanded(child: SizedBox());
}

/// A stateful component that breaks the box-root rule.
class _ExpandedStateful extends StratumStatefulWidget {
  const new();

  @override
  State<_ExpandedStateful> createState() => _ExpandedStatefulState();
}

class _ExpandedStatefulState extends State<_ExpandedStateful> {
  @override
  Widget build(BuildContext context) => const Expanded(child: SizedBox());
}

const _outerKey = Key('outer');

/// A stateless component whose wrapOutside adds a keyed box.
class _OuterStateless extends StratumStatelessWidget {
  const new();

  @override
  Widget wrapOutside(Widget child) =>
      KeyedSubtree(key: _outerKey, child: child);

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// A stateful component whose wrapOutside adds a keyed box.
class _OuterStateful extends StratumStatefulWidget {
  const new();

  @override
  Widget wrapOutside(Widget child) =>
      KeyedSubtree(key: _outerKey, child: child);

  @override
  State<_OuterStateful> createState() => _OuterStatefulState();
}

class _OuterStatefulState extends State<_OuterStateful> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

/// A component that paints a box and takes no input of its own.
class _Badge extends StratumStatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFF000000),
    child: SizedBox(width: 100, height: 40),
  );
}

/// A component whose tap surface is a [StratumInkWell].
class _Pressable extends StratumStatelessWidget {
  const new({super.disabled, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => StratumInkWell(
    onTap: onTap,
    child: const SizedBox(width: 100, height: 40),
  );
}

StratumDisabled _wrapOf(WidgetTester tester, Finder component) =>
    tester.widget<StratumDisabled>(
      find.descendant(of: component, matching: find.byType(StratumDisabled)),
    );

AnimatedOpacity _fadeOf(WidgetTester tester, Finder component) =>
    tester.widget<AnimatedOpacity>(
      find.descendant(of: component, matching: find.byType(AnimatedOpacity)),
    );

double _opacityOf(WidgetTester tester, Finder component) =>
    _fadeOf(tester, component).opacity;

/// The opacity the component paints in this frame, mid-fade included.
double _paintedOpacityOf(WidgetTester tester, Finder component) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.descendant(
          of: component,
          matching: find.byType(AnimatedOpacity),
        ),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

const _fadeDuration = Duration(milliseconds: 200);
const _midFade = Duration(milliseconds: 100);

Widget _fadingHost(Widget child) =>
    themedHost(child, theme: motionTheme(fast: _fadeDuration));

void main() {
  group('the bases wrap every component', () {
    testWidgets('an app component on the '
        'stateless base dims at 0.5', (tester) async {
      await tester.pumpWidget(themedHost(const _Button(disabled: true)));

      expect(_wrapOf(tester, find.byType(_Button)).disabled, isTrue);
      expect(_opacityOf(tester, find.byType(_Button)), 0.5);
    });

    testWidgets('a component on the stateful base dims at 0.5', (tester) async {
      await tester.pumpWidget(themedHost(const _Section(disabled: true)));

      expect(_wrapOf(tester, find.byType(_Section)).disabled, isTrue);
      expect(_opacityOf(tester, find.byType(_Section)), 0.5);
    });

    testWidgets('enabled again, a section keeps its '
        'state at full opacity', (tester) async {
      await tester.pumpWidget(themedHost(const _Section()));
      await tester.tap(find.byType(_Section));
      await tester.pump();
      final state = tester.state(find.byType(_Section));

      await tester.pumpWidget(themedHost(const _Section(disabled: true)));
      await tester.pumpWidget(themedHost(const _Section()));

      expect(tester.state(find.byType(_Section)), same(state));
      expect(find.text('open'), findsOneWidget);
      expect(_opacityOf(tester, find.byType(_Section)), 1.0);
    });

    testWidgets('disabled with pressed and loading: the wrap '
        'reads disabled alone, and the component keeps its own look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const _Button(
            disabled: true,
            state: FullWidgetState.pressed,
            loading: true,
          ),
        ),
      );

      expect(find.text('pressed'), findsOneWidget);
      expect(_wrapOf(tester, find.byType(_Button)).disabled, isTrue);
      expect(_opacityOf(tester, find.byType(_Button)), 0.5);
    });

    testWidgets('a widget on neither base, the wrapper '
        'included, gets no wrapper', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [_Plain(), _Button()],
          ),
        ),
      );

      expect(
        find.ancestor(
          of: find.byType(_Plain),
          matching: find.byType(StratumDisabled),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(StratumDisabled),
          matching: find.byType(StratumDisabled),
        ),
        findsNothing,
      );
    });

    testWidgets('a disabled button refuses a tap and reads '
        'as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      var saved = 0;
      await tester.pumpWidget(
        themedHost(_Button(disabled: true, onTap: () => saved++)),
      );

      await tester.tap(find.byType(_Button), warnIfMissed: false);
      await tester.pump(kDoubleTapTimeout);

      expect(saved, 0);
      expect(
        tester.getSemantics(find.byType(StratumDisabled)),
        isSemantics(label: 'Save', hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('a component with no theme above builds while enabled, on '
        'either base', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_Button(), _Section()],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('an app gesture detector around a component', () {
    testWidgets('it gets a tap on an enabled component', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        themedHost(GestureDetector(onTap: () => taps++, child: const _Badge())),
      );

      await tester.tap(find.byType(_Badge));
      await tester.pump(kDoubleTapTimeout);

      expect(taps, 1);
    });

    testWidgets('it gets a tap on a disabled component, while the '
        "component's own tap surface gets none", (tester) async {
      var outer = 0;
      var inner = 0;
      await tester.pumpWidget(
        themedHost(
          GestureDetector(
            onTap: () => outer++,
            child: _Pressable(disabled: true, onTap: () => inner++),
          ),
        ),
      );

      await tester.tap(find.byType(_Pressable));
      await tester.pump(kDoubleTapTimeout);

      expect(outer, 1);
      expect(inner, 0);
    });
  });

  group('box root', () {
    final cases = <(String, Widget, Type)>[
      ('the stateless base', const _ExpandedStateless(), _ExpandedStateless),
      ('the stateful base', const _ExpandedStateful(), _ExpandedStateful),
    ];
    for (final (name, component, type) in cases) {
      testWidgets('a component on $name whose build returns '
          'Expanded fails the debug assertion that names the fix', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(component));

        expect(
          tester.takeException(),
          isA<AssertionError>().having(
            (error) => error.message.toString(),
            'message',
            allOf(
              contains('Incorrect use of ParentDataWidget'),
              contains(type.toString()),
              contains('Expanded'),
              contains('call site'),
            ),
          ),
        );
      });
    }
  });

  group('dimsWhenDisabled', () {
    final cases = <(String, Widget Function(VoidCallback), Type)>[
      (
        'a component with its own disabled look',
        (onTap) => _OwnLook(disabled: true, onTap: onTap),
        _OwnLook,
      ),
      (
        'an app subclass of a component',
        (onTap) => _BrandButton(disabled: true, onTap: onTap),
        _BrandButton,
      ),
    ];
    for (final (name, build, type) in cases) {
      testWidgets('$name keeps full opacity and every '
          'other disabled rule', (tester) async {
        var taps = 0;
        await tester.pumpWidget(themedHost(build(() => taps++)));

        expect(_opacityOf(tester, find.byType(type)), 1.0);
        expect(_wrapOf(tester, find.byType(type)).dims, isFalse);
        expect(_wrapOf(tester, find.byType(type)).disabled, isTrue);

        await tester.tap(find.byType(type), warnIfMissed: false);
        await tester.pump(kDoubleTapTimeout);
        expect(taps, 0);
      });
    }
  });

  group('contributesSemantics', () {
    final cases = <(String, Widget, Type)>[
      ('the stateless base', const _Caret(disabled: true), _Caret),
      (
        'the stateful base',
        const _BlinkingCaret(disabled: true),
        _BlinkingCaret,
      ),
    ];
    for (final (name, component, type) in cases) {
      testWidgets('a component on $name '
          'that declares no semantics gets no disabled node and still '
          'dims', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            Semantics(container: true, label: 'host', child: component),
          ),
        );

        expect(
          _wrapOf(tester, find.byType(type)).contributesSemantics,
          isFalse,
        );
        expect(
          tester.getSemantics(find.byType(type)),
          isSemantics(label: 'host', hasEnabledState: false),
        );
        expect(_opacityOf(tester, find.byType(type)), 0.5);
        handle.dispose();
      });
    }

    testWidgets('both bases declare semantics by default', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [_Button(disabled: true), _Section(disabled: true)],
          ),
        ),
      );

      expect(
        _wrapOf(tester, find.byType(_Button)).contributesSemantics,
        isTrue,
      );
      expect(
        _wrapOf(tester, find.byType(_Section)).contributesSemantics,
        isTrue,
      );
    });
  });

  group('the dimming fades', () {
    testWidgets('a toggle fades the dimming both ways, between its two ends', (
      tester,
    ) async {
      await tester.pumpWidget(_fadingHost(const _Button()));
      await tester.pumpWidget(_fadingHost(const _Button(disabled: true)));
      await tester.pump(_midFade);

      final dimming = _paintedOpacityOf(tester, find.byType(_Button));
      expect(dimming, lessThan(1.0));
      expect(dimming, greaterThan(0.5));
      await tester.pumpAndSettle();
      expect(_paintedOpacityOf(tester, find.byType(_Button)), 0.5);

      await tester.pumpWidget(_fadingHost(const _Button()));
      await tester.pump(_midFade);

      final restoring = _paintedOpacityOf(tester, find.byType(_Button));
      expect(restoring, greaterThan(0.5));
      expect(restoring, lessThan(1.0));
      await tester.pumpAndSettle();
      expect(_paintedOpacityOf(tester, find.byType(_Button)), 1.0);
    });

    testWidgets('the fade runs on the theme default level duration and curve', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const _Button(disabled: true),
          theme: motionTheme(
            fast: const Duration(milliseconds: 321),
            standard: const StratumNamedCurve('easeOut'),
          ),
        ),
      );

      final fade = _fadeOf(tester, find.byType(_Button));
      expect(fade.duration, const Duration(milliseconds: 321));
      expect(fade.curve, Curves.easeOut);
    });

    testWidgets('a first build paints at its end opacity in frame one', (
      tester,
    ) async {
      await tester.pumpWidget(_fadingHost(const _Button(disabled: true)));

      expect(_paintedOpacityOf(tester, find.byType(_Button)), 0.5);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: the fade still runs', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(_fadingHost(const _Button()));
      await tester.pumpWidget(_fadingHost(const _Button(disabled: true)));
      await tester.pump(_midFade);

      final dimming = _paintedOpacityOf(tester, find.byType(_Button));
      expect(dimming, lessThan(1.0));
      expect(dimming, greaterThan(0.5));
    });

    testWidgets('reduced motion: an app that disables animations still fades', (
      tester,
    ) async {
      Widget host({required bool disabled}) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _fadingHost(_Button(disabled: disabled)),
      );
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpWidget(host(disabled: true));
      await tester.pump(_midFade);

      final dimming = _paintedOpacityOf(tester, find.byType(_Button));
      expect(dimming, lessThan(1.0));
      expect(dimming, greaterThan(0.5));
    });

    testWidgets('a component that dims itself starts no fade on a toggle', (
      tester,
    ) async {
      await tester.pumpWidget(_fadingHost(const _OwnLook()));
      await tester.pumpWidget(_fadingHost(const _OwnLook(disabled: true)));

      expect(tester.hasRunningAnimations, isFalse);
      expect(_paintedOpacityOf(tester, find.byType(_OwnLook)), 1.0);
    });

    testWidgets('a toggle mid-fade keeps the component state', (tester) async {
      await tester.pumpWidget(_fadingHost(const _Section()));
      await tester.tap(find.byType(_Section));
      await tester.pump();
      final state = tester.state(find.byType(_Section));

      await tester.pumpWidget(_fadingHost(const _Section(disabled: true)));
      await tester.pump(_midFade);

      expect(tester.state(find.byType(_Section)), same(state));
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('a toggle back mid-fade turns the fade from where it is, '
        'with no jump', (tester) async {
      await tester.pumpWidget(_fadingHost(const _Button()));
      await tester.pumpWidget(_fadingHost(const _Button(disabled: true)));
      await tester.pump(_midFade);
      var opacity = _paintedOpacityOf(tester, find.byType(_Button));
      expect(opacity, inExclusiveRange(0.5, 1.0));

      await tester.pumpWidget(_fadingHost(const _Button()));
      expect(
        _paintedOpacityOf(tester, find.byType(_Button)),
        closeTo(opacity, 0.01),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        final now = _paintedOpacityOf(tester, find.byType(_Button));
        expect(now, greaterThanOrEqualTo(opacity), reason: 'frame $i');
        opacity = now;
      }
      await tester.pumpAndSettle();
      expect(_paintedOpacityOf(tester, find.byType(_Button)), 1.0);
    });

    testWidgets('with no theme above, an enabled build fades on the package '
        'default duration', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: _Button(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        _fadeOf(tester, find.byType(_Button)).duration,
        StratumAnimation.packageDefault.defaultStyle.duration,
      );
    });

    for (final (name, component) in [
      ('stateless', const _OuterStateless()),
      ('stateful', const _OuterStateful()),
    ]) {
      testWidgets('a component on the $name base wraps the disabled wrapper '
          'from the outside through wrapOutside', (tester) async {
        await tester.pumpWidget(themedHost(component));

        expect(
          find.ancestor(
            of: find.byType(StratumDisabled),
            matching: find.byKey(_outerKey),
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('a component that keeps the default wrapOutside adds no box '
        'above the disabled wrapper', (tester) async {
      await tester.pumpWidget(themedHost(const _Button()));

      expect(find.byKey(_outerKey), findsNothing);
      expect(
        find.ancestor(
          of: find.byType(StratumDisabled),
          matching: find.byType(KeyedSubtree),
        ),
        findsNothing,
      );
    });
  });
}
