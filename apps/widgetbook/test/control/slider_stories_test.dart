import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/horizontal_slider.stories.dart';
import 'package:stratum_ui_widgetbook/control/track_horizontal.stories.dart';
import 'package:stratum_ui_widgetbook/control/track_vertical.stories.dart';
import 'package:stratum_ui_widgetbook/control/vertical_slider.stories.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

/// What the slider of a Playground was built with.
typedef _Shown = (
  double min,
  double max,
  double? one,
  double? start,
  double? end,
);

/// Opens the Playground of [page] with [knobs] and reads its slider.
typedef _Open = Future<_Shown> Function(
  WidgetTester tester,
  Map<String, String> knobs,
);

Future<T> _open<T extends Widget>(
  WidgetTester tester,
  Component page,
  Map<String, String> knobs,
) async {
  await openStory<T>(
    tester,
    '${page.fullPath}/${StoryNames.playground}',
    knobs: knobs,
    catalog: [page],
  );
  expect(tester.takeException(), isNull, reason: '$knobs');
  return tester.widget<T>(find.byType(T));
}

final _pages = <String, _Open>{
  'Horizontal slider': (tester, knobs) async {
    final s = await _open<StratumHorizontalSlider>(
      tester,
      StratumHorizontalSliderComponent,
      knobs,
    );
    return (s.minimum, s.maximum, s.value, s.startValue, s.endValue);
  },
  'Vertical slider': (tester, knobs) async {
    final s = await _open<StratumVerticalSlider>(
      tester,
      StratumVerticalSliderComponent,
      knobs,
    );
    return (s.minimum, s.maximum, s.value, s.startValue, s.endValue);
  },
  'Track horizontal': (tester, knobs) async {
    final s = await _open<StratumTrackHorizontal>(
      tester,
      StratumTrackHorizontalComponent,
      knobs,
    );
    return (s.minimum, s.maximum, s.value, s.startValue, s.endValue);
  },
  'Track vertical': (tester, knobs) async {
    final s = await _open<StratumTrackVertical>(
      tester,
      StratumTrackVerticalComponent,
      knobs,
    );
    return (s.minimum, s.maximum, s.value, s.startValue, s.endValue);
  },
};

/// The key step, the handle choice, and the screen reader's words for 65 of
/// the track the Playground of [page] builds with [knobs].
typedef _Passed = (double? keyStep, bool onlyInUse, String? spoken);

final _tracks =
    <String, Future<_Passed> Function(WidgetTester, Map<String, String>)>{
      'Track horizontal': (tester, knobs) async {
        final s = await _open<StratumTrackHorizontal>(
          tester,
          StratumTrackHorizontalComponent,
          knobs,
        );
        return (
          s.keyStep,
          s.showHandleOnlyInUse,
          s.semanticValueText?.call(65),
        );
      },
      'Track vertical': (tester, knobs) async {
        final s = await _open<StratumTrackVertical>(
          tester,
          StratumTrackVerticalComponent,
          knobs,
        );
        return (
          s.keyStep,
          s.showHandleOnlyInUse,
          s.semanticValueText?.call(65),
        );
      },
    };

/// 1e19 and 1e308. A knob value needs a decimal point or an exponent: on the
/// VM Widgetbook reads a whole number as an int, which its double field rejects.
const _huge = '10000000000000000000.0';
const _largest = '1e+308';

void main() {
  testWidgets('the song position example words its position and length for a '
      'screen reader', (tester) async {
    final page = StratumTrackHorizontalComponent;
    await openScenario<StratumTrackHorizontal>(
      tester,
      '${page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: [page],
    );

    final song = tester
        .widgetList<StratumTrackHorizontal>(find.byType(StratumTrackHorizontal))
        .singleWhere((track) => track.maximum == 51);

    expect(song.semanticValueText?.call(1), '1 second of 51 seconds');
  });

  testWidgets("each track's Playground passes its key step, screen reader "
      'text, and handle choice', (tester) async {
    for (final MapEntry(key: page, value: open) in _tracks.entries) {
      for (final range in ['false', 'true']) {
        final passed = await open(tester, {
          'range': range,
          'keyStep': '5.0',
          'semanticValueText': 'Minutes and seconds',
          'showHandleOnlyInUse': 'true',
        });

        expect(passed, (
          5,
          true,
          '1 minute 5 seconds',
        ), reason: '$page, range $range');
      }
    }
  });

  for (final MapEntry(key: page, value: open) in _pages.entries) {
    testWidgets('$page: the value knob reaches a value of a scale past 100', (
      tester,
    ) async {
      final shown = await open(tester, {
        'minimum': '200.0',
        'maximum': '500.0',
        'value': '350.0',
      });

      expect(shown, (200, 500, 350, null, null));
    });

    testWidgets('$page: the start and end knobs reach values past 100', (
      tester,
    ) async {
      final shown = await open(tester, {
        'maximum': '500.0',
        'range': 'true',
        'startValue': '150.0',
        'endValue': '450.0',
      });

      expect(shown, (0, 500, null, 150, 450));
    });

    testWidgets('$page: a minimum with no room above it shows 0 to 100', (
      tester,
    ) async {
      final shown = await open(tester, {'minimum': _huge});

      expect((shown.$1, shown.$2), (0, 100));
    });

    for (final knobs in [
      {'minimum': '-$_largest', 'maximum': _largest},
      {'maximum': _largest, 'value': _largest, 'step': '0.000001'},
      {'minimum': '-$_largest', 'value': '-$_largest'},
      {'maximum': _huge, 'range': 'true', 'endValue': _largest},
      {'value': '-$_huge', 'step': _largest},
    ]) {
      testWidgets('$page: no red screen at ${knobs.keys.join(', ')} '
          '${knobs.values.join(' ')}', (tester) async {
        await open(tester, knobs);
      });
    }
    if (page.startsWith('Track')) {
      testWidgets('$page: no red screen at a key step of 0 with a hidden '
          'handle', (tester) async {
        await open(tester, {'keyStep': '0.0', 'showHandleOnlyInUse': 'true'});
      });
    }
  }
}
