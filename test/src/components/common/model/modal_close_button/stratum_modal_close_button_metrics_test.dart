import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumModalCloseButtonMetrics', () {
    final steps = {
      WidgetSize.extraTiny: WidgetSize.small,
      WidgetSize.tiny: WidgetSize.small,
      WidgetSize.small: WidgetSize.small,
      WidgetSize.medium: WidgetSize.medium,
      WidgetSize.large: WidgetSize.medium,
      WidgetSize.huge: WidgetSize.medium,
      WidgetSize.extraHuge: WidgetSize.medium,
    };
    final sides = {WidgetSize.small: 28.0, WidgetSize.medium: 36.0};
    final glyphSides = {WidgetSize.small: 16.0, WidgetSize.medium: 20.0};
    final paddings = {WidgetSize.small: 6.0, WidgetSize.medium: 8.0};

    for (final MapEntry(key: size, value: step) in steps.entries) {
      test('the ${size.name} size holds the ${step.name} Figma lengths', () {
        final metrics = StratumModalCloseButtonMetrics.of(size);
        expect(metrics.side, sides[step]);
        expect(metrics.glyphSide, glyphSides[step]);
        expect(metrics.padding, paddings[step]);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumModalCloseButtonMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(glyphSide: 30);
      expect(changed.glyphSide, 30);
      expect(changed.side, base.side);
      expect(changed.padding, base.padding);
      expect(changed.copyWith(glyphSide: base.glyphSide), base);
    });
  });
}
