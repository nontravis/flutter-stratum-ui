import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumStatusIndicatorMetrics', () {
    const small = StratumStatusIndicatorMetrics(height: 16);
    const medium = StratumStatusIndicatorMetrics(height: 24);
    const large = StratumStatusIndicatorMetrics(height: 32);
    for (final MapEntry(key: size, value: step) in {
      WidgetSize.extraTiny: small,
      WidgetSize.tiny: small,
      WidgetSize.small: small,
      WidgetSize.medium: medium,
      WidgetSize.large: large,
      WidgetSize.huge: large,
      WidgetSize.extraHuge: large,
    }.entries) {
      test('the ${size.name} size holds its Figma step', () {
        expect(StratumStatusIndicatorMetrics.of(size), step);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumStatusIndicatorMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(height: 9);
      expect(changed.height, 9);
      expect(changed.copyWith(height: base.height), base);
    });
  });
}
