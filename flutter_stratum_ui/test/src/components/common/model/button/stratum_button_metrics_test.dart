import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumButtonMetrics', () {
    final steps = {
      WidgetSize.extraTiny: WidgetSize.small,
      WidgetSize.tiny: WidgetSize.tiny,
      WidgetSize.small: WidgetSize.small,
      WidgetSize.medium: WidgetSize.medium,
      WidgetSize.large: WidgetSize.large,
      WidgetSize.huge: WidgetSize.huge,
      WidgetSize.extraHuge: WidgetSize.huge,
    };
    final heights = {
      WidgetSize.tiny: 24.0,
      WidgetSize.small: 32.0,
      WidgetSize.medium: 40.0,
      WidgetSize.large: 48.0,
      WidgetSize.huge: 56.0,
    };
    final iconSides = {
      WidgetSize.tiny: 16.0,
      WidgetSize.small: 16.0,
      WidgetSize.medium: 20.0,
      WidgetSize.large: 24.0,
      WidgetSize.huge: 24.0,
    };
    final labelPaddings = {
      WidgetSize.tiny: 4.0,
      WidgetSize.small: 4.0,
      WidgetSize.medium: 6.0,
      WidgetSize.large: 8.0,
      WidgetSize.huge: 8.0,
    };
    final spinnerSides = {
      WidgetSize.tiny: 16.0,
      WidgetSize.small: 16.0,
      WidgetSize.medium: 24.0,
      WidgetSize.large: 24.0,
      WidgetSize.huge: 28.0,
    };
    final labelSizes = {
      WidgetSize.tiny: FontSize.s12,
      WidgetSize.small: FontSize.s12,
      WidgetSize.medium: FontSize.s14,
      WidgetSize.large: FontSize.s16,
      WidgetSize.huge: FontSize.s18,
    };

    for (final size in WidgetSize.values) {
      final step = steps[size]!;
      test('the ${size.name} size holds the ${step.name} Figma lengths', () {
        final metrics = StratumButtonMetrics.of(size);
        expect(metrics.height, heights[step]);
        expect(metrics.iconSide, iconSides[step]);
        expect(metrics.labelPadding, labelPaddings[step]);
        expect(metrics.spinnerSide, spinnerSides[step]);
        expect(metrics.labelSize, labelSizes[step]);
      });

      final huge = step == WidgetSize.huge;
      test(
        huge
            ? 'the ${size.name} size holds the 14 px vertical padding the '
                  'design binds to no token'
            : 'the ${size.name} size leaves its padding to the design',
        () {
          final metrics = StratumButtonMetrics.of(size);
          expect(metrics.verticalPadding, huge ? 14 : isNull);
          expect(metrics.horizontalPadding, isNull);
        },
      );
    }

    test('copyWith changes only the field it names', () {
      final base = StratumButtonMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(iconSide: 30);
      expect(changed.iconSide, 30);
      expect(changed.height, base.height);
      expect(changed.labelPadding, base.labelPadding);
      expect(changed.copyWith(iconSide: base.iconSide), base);
    });
  });
}
