import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';

const _endHandle = Key('slider_track.handle.end');

/// A slider before and after the app's rebuild: [on] flips at the first change.
typedef _Slider = Widget Function(
  bool on,
  double value,
  ValueChanged<double> change,
  ValueChanged<double> end,
);

final Map<String, _Slider> _horizontal = {
  'a label and a helper show': (on, value, change, end) =>
      StratumHorizontalSlider(
        semanticLabel: 'Volume',
        label: on ? 'Label' : null,
        helperText: on ? 'Helper' : null,
        value: value,
        onChanged: change,
        onChangeEnd: end,
      ),
  'a label shows': (on, value, change, end) => StratumHorizontalSlider(
    semanticLabel: 'Volume',
    label: on ? 'Label' : null,
    value: value,
    onChanged: change,
    onChangeEnd: end,
  ),
  'a helper shows': (on, value, change, end) => StratumHorizontalSlider(
    semanticLabel: 'Volume',
    helperText: on ? 'Helper' : null,
    value: value,
    onChanged: change,
    onChangeEnd: end,
  ),
  'the ticks go': (on, value, change, end) => StratumHorizontalSlider(
    semanticLabel: 'Volume',
    showTickMark: !on,
    value: value,
    onChanged: change,
    onChangeEnd: end,
  ),
  'the boundary labels move from above to below': (on, value, change, end) =>
      StratumHorizontalSlider(
        semanticLabel: 'Volume',
        label: 'Label',
        helperText: 'Helper',
        minLabel: 'Low',
        maxLabel: 'High',
        minMaxPosition: on
            ? StratumSliderMinMaxPosition.bottom
            : StratumSliderMinMaxPosition.top,
        value: value,
        onChanged: change,
        onChangeEnd: end,
      ),
  'the boundary labels move from beside to below': (on, value, change, end) =>
      StratumHorizontalSlider(
        semanticLabel: 'Volume',
        minLabel: 'Low',
        maxLabel: 'High',
        minMaxPosition: on
            ? StratumSliderMinMaxPosition.bottom
            : StratumSliderMinMaxPosition.leftRight,
        value: value,
        onChanged: change,
        onChangeEnd: end,
      ),
  'a custom width is set': (on, value, change, end) => StratumHorizontalSlider(
    semanticLabel: 'Volume',
    customWidth: on ? 300 : null,
    value: value,
    onChanged: change,
    onChangeEnd: end,
  ),
};

final Map<String, _Slider> _vertical = {
  'both boundary labels show': (on, value, change, end) =>
      StratumVerticalSlider(
        semanticLabel: 'Volume',
        minLabel: on ? 'Low' : null,
        maxLabel: on ? 'High' : null,
        value: value,
        onChanged: change,
        onChangeEnd: end,
      ),
  'the lower boundary label shows': (on, value, change, end) =>
      StratumVerticalSlider(
        semanticLabel: 'Volume',
        minLabel: on ? 'Low' : null,
        value: value,
        onChanged: change,
        onChangeEnd: end,
      ),
  'a custom height is set': (on, value, change, end) => StratumVerticalSlider(
    semanticLabel: 'Volume',
    customHeight: on ? 200 : null,
    value: value,
    onChanged: change,
    onChangeEnd: end,
  ),
  'the ticks go': (on, value, change, end) => StratumVerticalSlider(
    semanticLabel: 'Volume',
    showTickMark: !on,
    value: value,
    onChanged: change,
    onChangeEnd: end,
  ),
};

/// The app around a slider: it holds the value, and [rebuild] flips [on].
class _App {
  bool on = false;
  double value = 50;
  final List<String> log = [];
  late StateSetter _setState;

  Widget build(_Slider slider, {bool flipsOnChange = true}) => themedHost(
    Localizations(
      locale: const Locale('en'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: HitOnlyRegion(
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: Center(
                child: SizedBox(
                  width: 400,
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      _setState = setState;
                      return slider(
                        on,
                        value,
                        (next) => setState(() {
                          value = next;
                          if (flipsOnChange) on = true;
                          log.add('change');
                        }),
                        (_) => log.add('end'),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    theme: motionTheme(fast: const Duration(milliseconds: 200)),
  );

  void rebuild(VoidCallback update) => _setState(update);
}

State _track(WidgetTester tester) => tester.state(find.byType(SliderTrack));

Offset _handle(WidgetTester tester) => tester.getCenter(find.byKey(_endHandle));

void main() {
  for (final (axis, cases, step) in [
    ('horizontal', _horizontal, const Offset(25, 0)),
    ('vertical', _vertical, const Offset(0, -25)),
  ]) {
    group('a $axis slider keeps its drag when', () {
      for (final MapEntry(key: name, value: slider) in cases.entries) {
        testWidgets(name, (tester) async {
          final app = _App();
          await tester.pumpWidget(app.build(slider));
          final track = _track(tester);
          final drag = await tester.startGesture(
            tester.getCenter(find.byType(SliderTrack)),
          );
          for (var i = 0; i < 3; i++) {
            await drag.moveBy(step);
            await tester.pump();
          }
          await drag.up();
          await tester.pump();

          expect(app.on, isTrue);
          expect(_track(tester), same(track));
          expect(app.log, ['change', 'change', 'change', 'end']);
        });
      }
    });
  }

  for (final (axis, slider) in [
    ('horizontal', _horizontal['a label and a helper show']!),
    ('vertical', _vertical['both boundary labels show']!),
  ]) {
    testWidgets('a $axis slider keeps its keyboard focus when its texts '
        'change', (tester) async {
      final app = _App();
      await tester.pumpWidget(app.build(slider));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(app.on, isTrue);
      expect(focusRingAlpha(tester, find.byKey(_endHandle)), greaterThan(0));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(app.value, 52);
    });
  }

  testWidgets('an open tooltip stays with its handle when the texts change', (
    tester,
  ) async {
    final app = _App();
    await tester.pumpWidget(
      app.build(
        (on, value, change, end) => StratumHorizontalSlider(
          semanticLabel: 'Volume',
          label: on ? 'Label' : null,
          helperText: on ? 'Helper' : null,
          showTooltip: true,
          value: value,
          onChanged: change,
        ),
        flipsOnChange: false,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final tooltip = find.byType(StratumSimpleTooltip);
    final before = _handle(tester);
    final gap = tester.getCenter(tooltip) - before;

    app.rebuild(() => app.on = true);
    await tester.pumpAndSettle();

    expect(_handle(tester), isNot(before));
    expect(tooltip, findsOneWidget);
    expect(tester.getCenter(tooltip) - _handle(tester), gap);
  });

  testWidgets('a glide ends in place when the texts change during it', (
    tester,
  ) async {
    final app = _App();
    await tester.pumpWidget(
      app.build(
        _horizontal['a label and a helper show']!,
        flipsOnChange: false,
      ),
    );
    final track = _track(tester);
    final start = _handle(tester).dx;

    app.rebuild(() => app.value = 90);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final halfway = _handle(tester).dx;
    app.rebuild(() => app.on = true);
    await tester.pump();

    expect(_track(tester), same(track));
    expect(_handle(tester).dx, halfway);
    expect(halfway, greaterThan(start));
    await tester.pumpAndSettle();
    expect(_handle(tester).dx, greaterThan(halfway));
  });
}
