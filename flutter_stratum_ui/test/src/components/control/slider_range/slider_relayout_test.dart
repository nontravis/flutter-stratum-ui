import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _endHandle = Key('slider_track.handle.end');

/// Counts the layouts of the box around [child].
class _Counted extends SingleChildRenderObjectWidget {
  const new({required this.log, required super.child});

  final List<Size> log;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCounted(log);
}

class _RenderCounted extends RenderProxyBox {
  new(this.log);

  final List<Size> log;

  @override
  void performLayout() {
    super.performLayout();
    log.add(size);
  }
}

typedef _Slider = Widget Function(double value, ValueChanged<double> change);

final Map<String, _Slider> _sliders = {
  'a horizontal slider': (value, change) => StratumHorizontalSlider(
    label: 'Volume',
    helperText: 'Helper',
    value: value,
    onChanged: change,
  ),
  'a vertical slider': (value, change) => StratumVerticalSlider(
    semanticLabel: 'Volume',
    minLabel: 'Low',
    maxLabel: 'High',
    value: value,
    onChanged: change,
  ),
  'a horizontal track': (value, change) => StratumTrackHorizontal(
    semanticLabel: 'Volume',
    value: value,
    onChanged: change,
  ),
  'a vertical track': (value, change) => StratumTrackVertical(
    semanticLabel: 'Volume',
    value: value,
    onChanged: change,
  ),
};

Widget _host(Widget child) => themedHost(
  HitOnlyRegion(
    child: Center(child: SizedBox(width: 400, child: child)),
  ),
  theme: motionTheme(fast: const Duration(milliseconds: 200)),
);

/// The internal track along [axis] with [length], in a counted box.
Widget _track(
  List<Size> log, {
  Axis axis = Axis.horizontal,
  double length = 200,
  WidgetSize step = WidgetSize.medium,
}) => _host(
  Center(
    child: _Counted(
      log: log,
      child: SliderTrack(
        axis: axis,
        scale: const SliderScale(min: 0, max: 100),
        end: 50,
        lengths: sliderTrackLengths(StratumSliderMetrics.of(step)),
        look: SliderTrackLook.of(fakeTheme.color, colored: true),
        length: length,
        semanticLabel: 'Volume',
      ),
    ),
  ),
);

void main() {
  for (final MapEntry(key: name, value: slider) in _sliders.entries) {
    testWidgets('the parent of $name lays out not once while its handle moves '
        'and glides', (tester) async {
      final log = <Size>[];
      var value = 50.0;
      late StateSetter set;
      await tester.pumpWidget(
        _host(
          _Counted(
            log: log,
            child: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return slider(value, (next) => setState(() => value = next));
              },
            ),
          ),
        ),
      );
      final isVertical = name.contains('vertical');
      final step = isVertical ? const Offset(0, -3) : const Offset(3, 0);
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(SliderTrack)),
      );
      await drag.moveBy(step * 10);
      await tester.pumpAndSettle();
      final from = tester.getCenter(find.byKey(_endHandle));
      final held = value;
      log.clear();

      for (var i = 0; i < 10; i++) {
        await drag.moveBy(step);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await drag.up();
      await tester.pumpAndSettle();

      expect(value, greaterThan(held));
      expect(tester.getCenter(find.byKey(_endHandle)), isNot(from));
      expect(log, isEmpty);

      await tester.pump(const Duration(seconds: 1));
      final before = tester.getCenter(find.byKey(_endHandle));
      set(() => value = 10);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getCenter(find.byKey(_endHandle)), isNot(before));
      await tester.pumpAndSettle();
      expect(log, isEmpty);
    });
  }

  testWidgets('a new length, thickness, or axis lays the track and its parent '
      'out', (tester) async {
    final log = <Size>[];
    await tester.pumpWidget(_track(log));
    expect(log.last, const Size(200, 4));

    for (final (change, size) in [
      (_track(log, length: 300), const Size(300, 4)),
      (_track(log, length: 300, step: WidgetSize.large), const Size(300, 8)),
      (
        _track(log, length: 300, step: WidgetSize.large, axis: Axis.vertical),
        const Size(8, 300),
      ),
    ]) {
      log.clear();
      await tester.pumpWidget(change);

      expect(log, [size]);
      expect(tester.getSize(find.byKey(_rail)), size);
    }
  });
}
