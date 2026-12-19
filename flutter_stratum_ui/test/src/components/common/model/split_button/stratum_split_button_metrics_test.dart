import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumSplitButtonMetrics', () {
    const small = StratumSplitButtonMetrics(
      height: 32.0,
      iconSide: 16.0,
      labelPadding: 4.0,
      spinnerSide: 16.0,
      labelSize: FontSize.s12,
      caretSide: 24.0,
      dividerHeight: 22,
    );
    const medium = StratumSplitButtonMetrics(
      height: 40.0,
      iconSide: 20.0,
      labelPadding: 6.0,
      spinnerSide: 24.0,
      labelSize: FontSize.s14,
      caretSide: 24.0,
      dividerHeight: 24.0,
    );
    const large = StratumSplitButtonMetrics(
      height: 48.0,
      iconSide: 24.0,
      labelPadding: 8.0,
      spinnerSide: 24.0,
      labelSize: FontSize.s16,
      caretSide: 24.0,
      dividerHeight: 32.0,
    );
    const huge = StratumSplitButtonMetrics(
      height: 56.0,
      iconSide: 24.0,
      labelPadding: 8.0,
      spinnerSide: 28.0,
      labelSize: FontSize.s18,
      verticalPadding: 14.0,
      caretSide: 28.0,
      caretPadding: 12.0,
      dividerHeight: 40.0,
    );
    const steps = <WidgetSize, (String, StratumSplitButtonMetrics)>{
      WidgetSize.extraTiny: ('small', small),
      WidgetSize.tiny: ('small', small),
      WidgetSize.small: ('small', small),
      WidgetSize.medium: ('medium', medium),
      WidgetSize.large: ('large', large),
      WidgetSize.huge: ('huge', huge),
      WidgetSize.extraHuge: ('huge', huge),
    };

    for (final size in WidgetSize.values) {
      final (name, step) = steps[size]!;
      test('the ${size.name} size holds the $name Figma lengths', () {
        expect(StratumSplitButtonMetrics.of(size), step);
      });
    }

    test('every step but the huge one leaves its paddings to the design', () {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        final metrics = StratumSplitButtonMetrics.of(size);
        expect(metrics.startPadding, isNull);
        expect(metrics.endPadding, isNull);
        expect(metrics.verticalPadding, isNull);
        expect(metrics.caretPadding, isNull);
      }
    });

    test('the huge step holds the 14 px vertical and 12 px caret padding the '
        'design binds to no token', () {
      final metrics = StratumSplitButtonMetrics.of(WidgetSize.huge);
      expect(metrics.verticalPadding, 14);
      expect(metrics.caretPadding, 12);
      expect(metrics.startPadding, isNull);
      expect(metrics.endPadding, isNull);
    });

    test('copyWith changes only the field it names', () {
      final base = StratumSplitButtonMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(caretSide: 30);
      expect(changed.caretSide, 30);
      expect(changed.height, base.height);
      expect(changed.dividerHeight, base.dividerHeight);
      expect(changed.copyWith(caretSide: base.caretSide), base);
    });
  });
}
