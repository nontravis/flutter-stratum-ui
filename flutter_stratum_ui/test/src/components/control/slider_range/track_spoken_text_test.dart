import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// [child] under the app's key shortcuts, so Tab moves the focus.
Widget _keyed(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: child),
  ),
);

Widget _host(Widget child) => themedHost(
  Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: HitOnlyRegion(child: Center(child: _keyed(child))),
  ),
);

String _time(double seconds) => '0:${seconds.round()}';

String _seconds(double seconds) => '${seconds.round()} seconds of 100';

/// The unit [_worded] speaks, as an app's current language gives it.
String _unit = 'seconds';

String _worded(double value) => '${value.round()} $_unit';

SemanticsData _node(String label) =>
    find.semantics.byLabel(label).evaluate().single.getSemanticsData();

void main() {
  group('the spoken text of a bare track', () {
    testWidgets('the spoken text and the tooltip can differ', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumTrackHorizontal(
            value: 20,
            step: 1,
            valueText: _time,
            semanticValueText: _seconds,
            showTooltip: true,
            semanticLabel: 'Position',
            onChanged: (_) {},
          ),
        ),
      );

      final data = _node('Position');
      expect(data.value, '20 seconds of 100');
      expect(data.increasedValue, '21 seconds of 100');
      expect(data.decreasedValue, '19 seconds of 100');

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<StratumSimpleTooltip>(find.byType(StratumSimpleTooltip))
            .text,
        '0:20',
      );
      semantics.dispose();
    });

    testWidgets('every form of a bare track hands the spoken text on', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumTrackHorizontal.range(
                startValue: 10,
                endValue: 30,
                semanticValueText: _seconds,
                semanticLabel: 'Clip',
              ),
              SizedBox(
                height: 120,
                child: StratumTrackVertical(
                  value: 40,
                  semanticValueText: _seconds,
                  semanticLabel: 'Bass',
                ),
              ),
              SizedBox(
                height: 120,
                child: StratumTrackVertical.range(
                  startValue: 50,
                  endValue: 70,
                  semanticValueText: _seconds,
                  semanticLabel: 'Fade',
                ),
              ),
            ],
          ),
        ),
      );

      expect(_node('Clip Maximum').value, '30 seconds of 100');
      expect(_node('Bass').value, '40 seconds of 100');
      expect(_node('Fade Minimum').value, '50 seconds of 100');
      semantics.dispose();
    });

    testWidgets('a glide asks for each spoken text once', (tester) async {
      final semantics = tester.ensureSemantics();
      final asked = <double>[];
      String spoken(double value) {
        asked.add(value);
        return _seconds(value);
      }

      Widget track(double value) => _host(
        StratumTrackHorizontal(
          value: value,
          step: 1,
          semanticValueText: spoken,
          semanticLabel: 'Position',
          onChanged: (_) {},
        ),
      );
      await tester.pumpWidget(track(20));
      asked.clear();

      await tester.pumpWidget(track(60));
      final frames = await tester.pumpAndSettle(
        const Duration(milliseconds: 16),
      );

      expect(frames, greaterThan(1));
      expect(asked, unorderedEquals([59, 60, 61]));
      expect(_node('Position').value, '60 seconds of 100');
      semantics.dispose();
    });

    testWidgets('a new language asks for the spoken text again', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var language = 'en';
      const track = StratumTrackHorizontal(
        value: 20,
        semanticValueText: _worded,
        semanticLabel: 'Position',
      );
      Widget app() => _host(
        Builder(
          builder: (context) => Localizations.override(
            context: context,
            locale: Locale(language),
            child: track,
          ),
        ),
      );
      _unit = 'seconds';
      await tester.pumpWidget(app());
      expect(_node('Position').value, '20 seconds');

      _unit = 'วินาที';
      language = 'th';
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(_node('Position').value, '20 วินาที');
      semantics.dispose();
    });

    testWidgets('with no spoken text the screen reader reads the value text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumTrackHorizontal(
            value: 20,
            valueText: _time,
            semanticLabel: 'Position',
          ),
        ),
      );

      expect(_node('Position').value, '0:20');
      semantics.dispose();
    });

    testWidgets('an empty spoken text falls back to the value text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumTrackHorizontal(
            value: 20,
            valueText: _time,
            semanticValueText: (_) => '',
            semanticLabel: 'Position',
          ),
        ),
      );

      expect(_node('Position').value, '0:20');
      semantics.dispose();
    });
  });
}
