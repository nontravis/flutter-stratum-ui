import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumBrandButtonMetrics', () {
    final steps = {
      WidgetSize.extraTiny: WidgetSize.medium,
      WidgetSize.tiny: WidgetSize.medium,
      WidgetSize.small: WidgetSize.medium,
      WidgetSize.medium: WidgetSize.medium,
      WidgetSize.large: WidgetSize.large,
      WidgetSize.huge: WidgetSize.large,
      WidgetSize.extraHuge: WidgetSize.large,
    };
    final heights = {WidgetSize.medium: 40.0, WidgetSize.large: 48.0};

    for (final size in WidgetSize.values) {
      final step = steps[size]!;
      test('the ${size.name} size holds the ${step.name} Figma lengths', () {
        final metrics = StratumBrandButtonMetrics.of(size);
        expect(metrics.height, heights[step]);
        expect(metrics.markSide, 24);
        expect(metrics.gap, 6);
        expect(metrics.padding, isNull);
      });
    }

    test('a copy retunes one length and keeps the others', () {
      final metrics = StratumBrandButtonMetrics.of(WidgetSize.large)
          .copyWith(gap: 12);
      expect(metrics.gap, 12);
      expect(metrics.height, 48);
    });
  });

  group('StratumBrandButtonCustomStyle', () {
    test('an unset field reads null and a set field keeps its value', () {
      const style = StratumBrandButtonCustomStyle(markSide: 20);
      expect(style.markSide, 20);
      expect(style.height, isNull);
      expect(style.background, isNull);
    });
  });
}
