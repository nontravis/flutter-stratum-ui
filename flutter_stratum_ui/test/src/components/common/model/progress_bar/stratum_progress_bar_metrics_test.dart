import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumProgressBarMetrics', () {
    for (final MapEntry(key: size, value: thickness) in {
      WidgetSize.extraTiny: 2.0,
      WidgetSize.tiny: 2.0,
      WidgetSize.small: 2.0,
      WidgetSize.medium: 8.0,
      WidgetSize.large: 24.0,
      WidgetSize.huge: 24.0,
      WidgetSize.extraHuge: 24.0,
    }.entries) {
      test('the ${size.name} step holds its Figma thickness', () {
        expect(StratumProgressBarMetrics.of(size).thickness, thickness);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumProgressBarMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(thickness: 12);
      expect(changed.thickness, 12);
      expect(changed.copyWith(thickness: base.thickness), base);
    });
  });
}
