import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumCounterMetrics', () {
    const small = StratumCounterMetrics(height: 16);
    const medium = StratumCounterMetrics(height: 20);
    const large = StratumCounterMetrics(height: 24);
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
        expect(StratumCounterMetrics.of(size), step);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumCounterMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(height: 9);
      expect(changed.height, 9);
      expect(changed.copyWith(height: base.height), base);
    });
  });
}
