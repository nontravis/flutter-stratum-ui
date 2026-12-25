import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _endHandle = Key('slider_track.handle.end');

/// No text at [empty], as an app that draws one value as a word of its own
/// does.
String Function(double value) _textWithout(double empty) =>
    (value) => value == empty ? '' : '${value.round()} points';

void main() {
  for (final (empty, value, spoken, raised, lowered) in const [
    (0.0, 0.0, '0', '10 points', null),
    (0.0, 10.0, '10 points', '20 points', '0'),
    (0.0, 20.0, '20 points', '30 points', '10 points'),
    (20.0, 10.0, '10 points', '20', '0 points'),
  ]) {
    testWidgets('an empty value text at ${empty.round()} leaves the reader the '
        'number, with the handle at ${value.round()}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          HitOnlyRegion(
            child: Center(
              child: StratumTrackHorizontal(
                semanticLabel: 'Volume',
                value: value,
                step: 10,
                valueText: _textWithout(empty),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.semantics.find(find.byKey(_endHandle)),
        matchesSemantics(
          label: 'Volume',
          value: spoken,
          increasedValue: raised,
          decreasedValue: lowered ?? '',
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: lowered != null,
        ),
      );
      semantics.dispose();
    });
  }
}
