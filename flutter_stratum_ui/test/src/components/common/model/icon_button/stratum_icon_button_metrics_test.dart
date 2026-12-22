import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumIconButtonMetrics', () {
    final steps = {
      WidgetSize.extraTiny: WidgetSize.tiny,
      WidgetSize.tiny: WidgetSize.tiny,
      WidgetSize.small: WidgetSize.small,
      WidgetSize.medium: WidgetSize.medium,
      WidgetSize.large: WidgetSize.large,
      WidgetSize.huge: WidgetSize.huge,
      WidgetSize.extraHuge: WidgetSize.huge,
    };
    final sides = {
      WidgetSize.tiny: 24.0,
      WidgetSize.small: 32.0,
      WidgetSize.medium: 40.0,
      WidgetSize.large: 48.0,
      WidgetSize.huge: 56.0,
    };
    final glyphSides = {
      WidgetSize.tiny: 16.0,
      WidgetSize.small: 16.0,
      WidgetSize.medium: 20.0,
      WidgetSize.large: 24.0,
      WidgetSize.huge: 28.0,
    };

    for (final MapEntry(key: size, value: step) in steps.entries) {
      test('the ${size.name} step holds the ${step.name} Figma lengths', () {
        final metrics = StratumIconButtonMetrics.of(size);
        expect(metrics.side, sides[step]);
        expect(metrics.glyphSide, glyphSides[step]);
      });
    }

    for (final size in WidgetSize.values) {
      final huge = steps[size] == WidgetSize.huge;
      test(
        huge
            ? 'the ${size.name} step holds the 14 px padding the design binds '
                  'to no token'
            : 'the ${size.name} step leaves its padding to the design',
        () {
          expect(StratumIconButtonMetrics.of(size).padding, huge ? 14 : isNull);
        },
      );
    }

    test('copyWith changes only the field it names', () {
      final base = StratumIconButtonMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(glyphSide: 30);
      expect(changed.glyphSide, 30);
      expect(changed.side, base.side);
      expect(changed.padding, base.padding);
      expect(changed.copyWith(glyphSide: base.glyphSide), base);
    });
  });
}
