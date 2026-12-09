import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumVerticalButtonMetrics', () {
    const small = StratumVerticalButtonMetrics(
      height: 48.0,
      iconSide: 16.0,
      gap: 2.0,
      labelSize: FontSize.s12,
    );
    const medium = StratumVerticalButtonMetrics(
      height: 56.0,
      iconSide: 20.0,
      gap: 0.0,
      labelSize: FontSize.s14,
    );
    const large = StratumVerticalButtonMetrics(
      height: 68.0,
      iconSide: 24.0,
      gap: -2.0,
      labelSize: FontSize.s14,
    );
    const steps = <WidgetSize, (String, StratumVerticalButtonMetrics)>{
      WidgetSize.extraTiny: ('small', small),
      WidgetSize.tiny: ('small', small),
      WidgetSize.small: ('small', small),
      WidgetSize.medium: ('medium', medium),
      WidgetSize.large: ('large', large),
      WidgetSize.huge: ('large', large),
      WidgetSize.extraHuge: ('large', large),
    };

    for (final size in WidgetSize.values) {
      final (name, step) = steps[size]!;
      test('the ${size.name} size holds the $name Figma lengths', () {
        expect(StratumVerticalButtonMetrics.of(size), step);
      });
    }

    test('no step names a padding, so the design binds the theme tokens', () {
      for (final size in WidgetSize.values) {
        final metrics = StratumVerticalButtonMetrics.of(size);
        expect(metrics.topPadding, isNull);
        expect(metrics.bottomPadding, isNull);
        expect(metrics.horizontalPadding, isNull);
      }
    });

    test('copyWith changes only the field it names', () {
      final base = StratumVerticalButtonMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(iconSide: 30);
      expect(changed.iconSide, 30);
      expect(changed.height, base.height);
      expect(changed.gap, base.gap);
      expect(changed.copyWith(iconSide: base.iconSide), base);
    });
  });
}
