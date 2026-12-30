import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

/// [child] under the app's key shortcuts, so Tab moves the focus.
Widget _keyed(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: child),
  ),
);

Widget _host(Widget child, {bool reducesMotion = false}) => themedHost(
  MediaQuery(
    data: MediaQueryData(disableAnimations: reducesMotion),
    child: Localizations(
      locale: const Locale('en'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: HitOnlyRegion(child: Center(child: _keyed(child))),
    ),
  ),
);

Widget _track({
  bool showHandleOnlyInUse = true,
  bool showTooltip = false,
  ValueChanged<double>? onChanged,
}) => StratumTrackHorizontal(
  value: 20,
  showHandleOnlyInUse: showHandleOnlyInUse,
  showTooltip: showTooltip,
  semanticLabel: 'Position',
  onChanged: onChanged ?? (_) {},
);

/// The share of its paint that the fades above [handle] let through.
double _opacity(WidgetTester tester, [Key handle = _endHandle]) => tester
    .widgetList<FadeTransition>(
      find.ancestor(
        of: find.byKey(handle),
        matching: find.byType(FadeTransition),
      ),
    )
    .fold(1, (shown, fade) => shown * fade.opacity.value);

/// A mouse that is on the screen and off every track.
Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 599));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _moveTo(
  WidgetTester tester,
  TestGesture gesture,
  Offset point,
) async {
  await gesture.moveTo(point);
  await tester.pumpAndSettle();
}

void main() {
  group('a handle shown only in use', () {
    testWidgets('the handle is hidden at rest and shows on hover', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track()));
      expect(_opacity(tester), 0);
      final mouse = await _mouse(tester);

      await _moveTo(tester, mouse, tester.getCenter(find.byKey(_rail)));
      expect(_opacity(tester), 1);

      await _moveTo(tester, mouse, const Offset(1, 599));
      expect(_opacity(tester), 0);
    });

    testWidgets("the handle shows on the keyboard's focus", (tester) async {
      await tester.pumpWidget(_host(_track()));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_opacity(tester), 1);
    });

    testWidgets('the handle shows in a drag by finger and hides on lift', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track()));
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(_rail)),
      );

      await finger.moveBy(const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);

      await finger.up();
      await tester.pumpAndSettle();
      expect(_opacity(tester), 0);
    });

    testWidgets('a tap by finger shows no handle after it ends', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track()));

      await tester.tap(find.byKey(_rail));
      await tester.pumpAndSettle();

      expect(_opacity(tester), 0);
    });

    testWidgets('the handle stays while the mouse is on its tooltip', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track(showTooltip: true)));
      final mouse = await _mouse(tester);
      await _moveTo(tester, mouse, tester.getCenter(find.byKey(_endHandle)));

      await _moveTo(
        tester,
        mouse,
        tester.getCenter(find.byType(StratumSimpleTooltip)),
      );

      expect(_opacity(tester), 1);
    });

    testWidgets('Escape on the tooltip under the mouse hides the handle', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_track(showTooltip: true)));
      final mouse = await _mouse(tester);
      await _moveTo(tester, mouse, tester.getCenter(find.byKey(_endHandle)));
      await _moveTo(
        tester,
        mouse,
        tester.getCenter(find.byType(StratumSimpleTooltip)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(StratumSimpleTooltip), findsNothing);
      expect(_opacity(tester), 0);
    });

    testWidgets('both handles of a range show while either is in use', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 200,
            child: StratumTrackVertical.range(
              startValue: 20,
              endValue: 80,
              showHandleOnlyInUse: true,
              semanticLabel: 'Fade',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(_opacity(tester, _startHandle), 0);
      expect(_opacity(tester), 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_opacity(tester, _startHandle), 1);
      expect(_opacity(tester), 1);
    });

    testWidgets('every other form of a bare track hides its handles too', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumTrackHorizontal.range(
            startValue: 20,
            endValue: 80,
            showHandleOnlyInUse: true,
            semanticLabel: 'Clip',
          ),
        ),
      );
      expect(_opacity(tester), 0);

      await tester.pumpWidget(
        _host(
          const SizedBox(
            height: 200,
            child: StratumTrackVertical(
              value: 20,
              showHandleOnlyInUse: true,
              semanticLabel: 'Bass',
            ),
          ),
        ),
      );
      expect(_opacity(tester), 0);
    });

    testWidgets('a hidden handle still takes Tab and reads as a slider', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = <double>[];
      await tester.pumpWidget(_host(_track(onChanged: changes.add)));
      expect(_opacity(tester), 0);
      expect(
        find.semantics.byLabel('Position').evaluate().single,
        matchesSemantics(
          label: 'Position',
          value: '20',
          increasedValue: '30',
          decreasedValue: '10',
          isSlider: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocused: false,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);

      expect(changes, [21]);
      semantics.dispose();
    });

    testWidgets('by default the handle always shows', (tester) async {
      await tester.pumpWidget(_host(_track(showHandleOnlyInUse: false)));

      expect(_opacity(tester), 1);
    });

    testWidgets('reduced motion: the handle shows at once', (tester) async {
      for (final reducesMotion in [false, true]) {
        await tester.pumpWidget(_host(_track(), reducesMotion: reducesMotion));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));

        expect(_opacity(tester), reducesMotion ? 1 : lessThan(1));
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
