import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

/// A media scrubber: the control a Developer builds around a bare track. It
/// holds the position, writes the time beside the track, and draws its ticks.
class _Scrubber extends StatefulWidget {
  const new({required this.log, this.disabled = false});

  final List<String> log;
  final bool disabled;

  @override
  State<_Scrubber> createState() => _ScrubberState();
}

class _ScrubberState extends State<_Scrubber> {
  double _position = 25;

  static String _time(double seconds) =>
      '0:${seconds.round().toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 280,
            child: StratumTrackHorizontal(
              value: _position,
              maximum: 51,
              step: 1,
              valueText: _time,
              semanticLabel: 'Playback position',
              disabled: widget.disabled,
              onChanged: (value) {
                widget.log.add('change');
                setState(() => _position = value);
              },
              onChangeEnd: (value) => widget.log.add('end'),
            ),
          ),
          Text(_time(_position)),
        ],
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var tick = 0; tick < 5; tick++)
            const SizedBox(
              width: 56,
              height: 6,
              child: Align(
                child: SizedBox(
                  width: 1,
                  height: 6,
                  child: ColoredBox(color: Colors.black),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// [child] under the region a track needs, and under a [Localizations], without
/// which the semantics tree is not sorted.
Widget _host(Widget child) => themedHost(
  Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: HitOnlyRegion(child: Center(child: child)),
  ),
);

/// The public forms of a track, each built with every prop it hands on set
/// away from its default. Each callback writes its name and values to `log`.
final Map<String, Widget Function(List<String> log)> _forms = {
  'a horizontal track': (log) => StratumTrackHorizontal(
    value: 50,
    step: 1,
    colored: false,
    valueText: _pounds,
    showTooltip: true,
    semanticLabel: 'Weight',
    size: WidgetSize.large,
    themeMode: ThemeMode.dark,
    onChanged: (value) => log.add('change $value'),
    onChangeEnd: (value) => log.add('end $value'),
  ),
  'a horizontal range': (log) => StratumTrackHorizontal.range(
    startValue: 20,
    endValue: 50,
    step: 1,
    colored: false,
    valueText: _pounds,
    minimumName: 'From',
    maximumName: 'To',
    showTooltip: true,
    semanticLabel: 'Weight',
    size: WidgetSize.large,
    themeMode: ThemeMode.dark,
    onChanged: (values) => log.add('change ${values.start} ${values.end}'),
    onChangeEnd: (values) => log.add('end ${values.start} ${values.end}'),
  ),
  'a vertical track': (log) => StratumTrackVertical(
    value: 50,
    step: 1,
    colored: false,
    valueText: _pounds,
    showTooltip: true,
    semanticLabel: 'Weight',
    size: WidgetSize.large,
    themeMode: ThemeMode.dark,
    onChanged: (value) => log.add('change $value'),
    onChangeEnd: (value) => log.add('end $value'),
  ),
  'a vertical range': (log) => StratumTrackVertical.range(
    startValue: 20,
    endValue: 50,
    step: 1,
    colored: false,
    valueText: _pounds,
    minimumName: 'From',
    maximumName: 'To',
    showTooltip: true,
    semanticLabel: 'Weight',
    size: WidgetSize.large,
    themeMode: ThemeMode.dark,
    onChanged: (values) => log.add('change ${values.start} ${values.end}'),
    onChangeEnd: (values) => log.add('end ${values.start} ${values.end}'),
  ),
};

String _pounds(double value) => '${value.round()} lbs';

/// The fades above [finder] that are not fully opaque.
Iterable<AnimatedOpacity> _fadesAbove(WidgetTester tester, Finder finder) =>
    tester
        .widgetList<AnimatedOpacity>(
          find.ancestor(of: finder, matching: find.byType(AnimatedOpacity)),
        )
        .where((fade) => fade.opacity < 1);

void main() {
  group('a bare track in a control', () {
    testWidgets(
      'a control gets drag, tap, keys, and screen reader from the track alone',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final log = <String>[];
        await tester.pumpWidget(_host(_Scrubber(log: log)));

        await tester.drag(find.byKey(_endHandle), const Offset(40, 0));
        await tester.pumpAndSettle();
        expect(log, containsAll(['change', 'end']), reason: 'drag');

        log.clear();
        final rail = tester.getRect(find.byKey(_rail));
        await tester.tapAt(Offset(rail.left + 30, rail.center.dy));
        await tester.pumpAndSettle();
        expect(log, ['change', 'end'], reason: 'tap');

        log.clear();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(log, ['change', 'end'], reason: 'key');

        log.clear();
        tester.semantics.performAction(
          find.semantics.byLabel('Playback position'),
          SemanticsAction.increase,
        );
        await tester.pumpAndSettle();
        expect(log, ['change', 'end'], reason: 'screen reader');
        semantics.dispose();
      },
    );

    testWidgets('the track draws no text of its own', (tester) async {
      await tester.pumpWidget(_host(const _Scrubber(log: [])));

      expect(find.byType(RichText), findsOneWidget);
      expect(find.text('0:25'), findsOneWidget);
    });

    testWidgets('a vertical range reports both ends as either handle moves', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var values = const RangeValues(20, 80);
      final changes = <RangeValues>[];
      final ends = <RangeValues>[];
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => StratumTrackVertical.range(
              startValue: values.start,
              endValue: values.end,
              step: 1,
              semanticLabel: 'Clip',
              minimumName: 'From',
              maximumName: 'To',
              onChanged: (next) {
                changes.add(next);
                setState(() => values = next);
              },
              onChangeEnd: ends.add,
            ),
          ),
        ),
      );
      expect(find.semantics.byLabel('Clip From'), findsOne);
      expect(find.semantics.byLabel('Clip To'), findsOne);

      await tester.drag(find.byKey(_endHandle), const Offset(0, -26));
      await tester.pumpAndSettle();
      final afterEnd = values;
      expect(afterEnd.start, 20);
      expect(afterEnd.end, greaterThan(80));
      expect(changes.last, afterEnd);
      expect(ends, [afterEnd]);

      await tester.drag(find.byKey(_startHandle), const Offset(0, -26));
      await tester.pumpAndSettle();
      expect(values.start, greaterThan(20));
      expect(values.end, afterEnd.end);
      expect(changes.last, values);
      expect(ends, [afterEnd, values]);
      semantics.dispose();
    });

    for (final MapEntry(key: form, value: build) in _forms.entries) {
      testWidgets('$form hands every prop and both callbacks on', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final log = <String>[];
        // The dark colors alone: its font is one the test host does not load.
        final dark = fakeTheme.copyWith(
          color: defaultThemeSet.dark?.color ?? fakeTheme.color,
        );
        final isRange = form.endsWith('range');
        final isVertical = form.startsWith('a vertical');
        await tester.pumpWidget(
          _host(
            StratumThemeApplication(
              themes: StratumThemeSet(light: fakeTheme, dark: dark),
              themeMode: ThemeMode.light,
              child: build(log),
            ),
          ),
        );

        final track = tester.widget<SliderTrack>(find.byType(SliderTrack));
        expect(track.look, SliderTrackLook.of(dark.color, colored: false));
        expect(
          track.look,
          isNot(SliderTrackLook.of(fakeTheme.color, colored: false)),
        );
        expect(
          track.lengths,
          sliderTrackLengths(StratumSliderMetrics.of(WidgetSize.large)),
        );
        expect(track.themeMode, ThemeMode.dark);
        final names = isRange ? ['Weight From', 'Weight To'] : ['Weight'];
        final texts = isRange ? ['20 lbs', '50 lbs'] : ['50 lbs'];
        for (var i = 0; i < names.length; i++) {
          final node = find.semantics.byLabel(names[i]).evaluate().single;
          expect(node.getSemanticsData().value, texts[i]);
        }

        await tester.drag(
          find.byKey(_endHandle),
          isVertical ? const Offset(0, -40) : const Offset(40, 0),
        );
        await tester.pumpAndSettle();
        expect(log.first, startsWith('change '));
        expect(log.last, startsWith('end '));
        expect(log.where((entry) => entry.startsWith('end ')), hasLength(1));

        // The app holds the values, so the key starts from 50 again.
        log.clear();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        final moved = isRange ? '20.0 51.0' : '51.0';
        expect(log, ['change $moved', 'end $moved']);
        expect(find.text('50 lbs'), findsOneWidget, reason: 'tooltip');
        semantics.dispose();
      });
    }

    testWidgets('a track with no change callback only shows, in both forms', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumTrackHorizontal(value: 50, semanticLabel: 'Volume'),
              SizedBox(height: 60),
              StratumTrackHorizontal.range(
                startValue: 20,
                endValue: 80,
                semanticLabel: 'Price',
              ),
            ],
          ),
        ),
      );

      for (final name in ['Volume', 'Price Minimum', 'Price Maximum']) {
        final data = find.semantics
            .byLabel(name)
            .evaluate()
            .single
            .getSemanticsData();
        expect(data.hasAction(SemanticsAction.increase), isFalse, reason: name);
        expect(data.hasAction(SemanticsAction.decrease), isFalse, reason: name);
      }
      semantics.dispose();
    });

    final refused = <String, (Widget, String)>{
      'a horizontal track with no name': (
        const StratumTrackHorizontal(value: 1),
        'StratumTrackHorizontal.semanticLabel',
      ),
      'a horizontal range with no name': (
        const StratumTrackHorizontal.range(startValue: 1, endValue: 2),
        'StratumTrackHorizontal.semanticLabel',
      ),
      'a vertical track with no name': (
        const StratumTrackVertical(value: 1),
        'StratumTrackVertical.semanticLabel',
      ),
      'a vertical range with no name': (
        const StratumTrackVertical.range(startValue: 1, endValue: 2),
        'StratumTrackVertical.semanticLabel',
      ),
      'a horizontal track with an unusable scale': (
        const StratumTrackHorizontal(
          value: 1,
          maximum: 0,
          semanticLabel: 'Volume',
        ),
        'StratumTrackHorizontal.minimum',
      ),
      'a horizontal range with an unusable scale': (
        const StratumTrackHorizontal.range(
          startValue: 1,
          endValue: 2,
          step: 0,
          semanticLabel: 'Price',
        ),
        'StratumTrackHorizontal.step',
      ),
      'a vertical track with an unusable scale': (
        const StratumTrackVertical(value: 1, step: 0, semanticLabel: 'Volume'),
        'StratumTrackVertical.step',
      ),
      'a vertical range with an unusable scale': (
        const StratumTrackVertical.range(
          startValue: 1,
          endValue: 2,
          maximum: 0,
          semanticLabel: 'Price',
        ),
        'StratumTrackVertical.minimum',
      ),
      'a horizontal reversed range': (
        const StratumTrackHorizontal.range(
          startValue: 80,
          endValue: 20,
          semanticLabel: 'Price',
        ),
        'StratumTrackHorizontal.startValue',
      ),
      'a vertical reversed range': (
        const StratumTrackVertical.range(
          startValue: 80,
          endValue: 20,
          semanticLabel: 'Price',
        ),
        'StratumTrackVertical.startValue',
      ),
    };
    for (final MapEntry(key: what, value: (track, prop)) in refused.entries) {
      testWidgets('$what stops a debug build', (tester) async {
        await tester.pumpWidget(_host(track));

        expect(tester.takeException(), isAssertionNaming(prop));
      });
    }

    testWidgets('a custom size sets length and thickness on each axis', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumTrackHorizontal(
            value: 50,
            semanticLabel: 'Volume',
            customWidth: 200,
            customHeight: 3,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_rail)), const Size(200, 3));
      expect(tester.getSize(find.byKey(_endHandle)), const Size(12, 12));

      // A height of 200 would fit the large step: only the width may pick it.
      await tester.pumpWidget(
        _host(
          const StratumTrackVertical(
            value: 50,
            semanticLabel: 'Volume',
            customWidth: 3,
            customHeight: 200,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_rail)), const Size(3, 200));
      expect(tester.getSize(find.byKey(_endHandle)), const Size(12, 12));
    });

    testWidgets('a disabled track fades once inside the control', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const _Scrubber(log: [], disabled: true)));
      await tester.pumpAndSettle();

      expect(find.byType(SliderTrack), findsOneWidget);
      expect(_fadesAbove(tester, find.byKey(_rail)), hasLength(1));
      expect(_fadesAbove(tester, find.text('0:25')), isEmpty);
    });
  });
}
