import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _endHandle = Key('slider_track.handle.end');

void main() {
  for (final (platform, side) in const [
    (TargetPlatform.macOS, 40.0),
    (TargetPlatform.iOS, 56.0),
  ]) {
    for (final axis in Axis.values) {
      for (final start in [null, 20.0]) {
        final form = start == null ? 'one value' : 'a range';
        testWidgets('a ${side.toInt()} px handle of $form takes a drag from '
            'either edge on the ${axis.name} axis, on ${platform.name}', (
          tester,
        ) async {
          debugDefaultTargetPlatformOverride = platform;
          try {
            final across = axis == Axis.horizontal
                ? const Offset(0, 1)
                : const Offset(1, 0);
            final along = axis == Axis.horizontal
                ? const Offset(1, 0)
                : const Offset(0, -1);
            for (final (distance, moves) in [
              (side / 2 - 0.5, true),
              (side / 2 + 0.5, false),
            ]) {
              for (final edge in [-1.0, 1.0]) {
                final seen = <double>[];
                await tester.pumpWidget(
                  themedHost(
                    HitOnlyRegion(
                      child: Center(
                        child: SliderTrack(
                          key: UniqueKey(),
                          axis: axis,
                          scale: const SliderScale(min: 0, max: 100),
                          start: start,
                          end: 50,
                          lengths: sliderTrackLengths(
                            StratumSliderMetrics.of(WidgetSize.large)
                                .copyWith(handle: side),
                          ),
                          look: SliderTrackLook.of(
                            fakeTheme.color,
                            colored: true,
                          ),
                          length: 280,
                          semanticLabel: 'Volume',
                          onChanged: (_, end) => seen.add(end),
                        ),
                      ),
                    ),
                  ),
                );
                final drag = await tester.startGesture(
                  tester.getCenter(find.byKey(_endHandle)) +
                      across * (edge * distance),
                );
                await drag.moveBy(along * 40);
                await drag.up();

                expect(seen.isNotEmpty, moves, reason: 'edge $edge $distance');
              }
            }
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        });
      }
    }
  }
}
