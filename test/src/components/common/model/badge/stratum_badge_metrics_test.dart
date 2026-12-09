import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumBadgeMetrics', () {
    const small = StratumBadgeMetrics(
      height: 16,
      labelPadding: 2,
      ghostIconSpace: 2,
      icon: 16,
    );
    const medium = StratumBadgeMetrics(
      height: 20,
      labelPadding: 4,
      ghostIconSpace: 4,
      icon: 16,
    );
    const large = StratumBadgeMetrics(
      height: 24,
      labelPadding: 4,
      ghostIconSpace: 4,
      icon: 20,
    );
    const huge = StratumBadgeMetrics(
      height: 28,
      labelPadding: 4,
      ghostIconSpace: 4,
      icon: 20,
    );
    for (final MapEntry(key: size, value: step) in {
      WidgetSize.extraTiny: small,
      WidgetSize.tiny: small,
      WidgetSize.small: small,
      WidgetSize.medium: medium,
      WidgetSize.large: large,
      WidgetSize.huge: huge,
      WidgetSize.extraHuge: huge,
    }.entries) {
      test('the ${size.name} size holds its Figma step', () {
        expect(StratumBadgeMetrics.of(size), step);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumBadgeMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(labelPadding: 9);
      expect(changed.labelPadding, 9);
      expect(changed.copyWith(labelPadding: base.labelPadding), base);
    });
  });
}
