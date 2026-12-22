import 'package:flutter_stratum_ui/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumShortcutGroupMetrics', () {
    final gaps = {
      WidgetSize.extraTiny: 2.0,
      WidgetSize.tiny: 2.0,
      WidgetSize.small: 2.0,
      WidgetSize.medium: 3.0,
      WidgetSize.large: 4.0,
      WidgetSize.huge: 4.0,
      WidgetSize.extraHuge: 4.0,
    };

    for (final MapEntry(key: size, value: gap) in gaps.entries) {
      test('the ${size.name} step holds the Figma gap', () {
        expect(StratumShortcutGroupMetrics.of(size).gap, gap);
      });
    }

    test('copyWith changes the gap', () {
      final base = StratumShortcutGroupMetrics.of(WidgetSize.medium);
      expect(base.copyWith(gap: 9).gap, 9);
      expect(base.copyWith(gap: base.gap), base);
    });
  });
}
