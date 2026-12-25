import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumSliderMetrics', () {
    test('each size takes its drawn step', () {
      const steps = {
        WidgetSize.extraTiny: WidgetSize.small,
        WidgetSize.tiny: WidgetSize.small,
        WidgetSize.small: WidgetSize.small,
        WidgetSize.medium: WidgetSize.medium,
        WidgetSize.large: WidgetSize.large,
        WidgetSize.huge: WidgetSize.large,
        WidgetSize.extraHuge: WidgetSize.large,
      };

      for (final size in WidgetSize.values) {
        final step = steps[size]!;
        expect(StratumSliderMetrics.of(size).step, step, reason: '$size');
        expect(
          StratumSliderMetrics.of(size),
          StratumSliderMetrics.of(step),
          reason: '$size',
        );
        expect(
          StratumSliderMetrics.thicknessOf(size),
          StratumSliderMetrics.of(step).thickness,
          reason: '$size',
        );
      }
      expect(StratumSliderMetrics.steps, const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]);
    });

    test('each step carries the lengths of the design', () {
      final boldSmall = StratumTextStyle.body.s12.semiBold;
      final boldLarge = StratumTextStyle.body.s14.semiBold;
      final plainSmall = StratumTextStyle.body.s12.regular;
      final plainLarge = StratumTextStyle.body.s14.regular;

      for (final (
            step,
            thickness,
            handle,
            rangeHandle,
            ringWidth,
            rangeRingWidth,
            rangeCorner,
            sideInset,
            label,
            boundary,
          )
          in [
            (
              WidgetSize.small,
              2.0,
              12.0,
              8.0,
              2.0,
              3.0,
              2.0,
              6.0,
              boldSmall,
              plainSmall,
            ),
            (
              WidgetSize.medium,
              4.0,
              16.0,
              10.0,
              3.0,
              3.0,
              4.0,
              8.0,
              boldLarge,
              plainLarge,
            ),
            (
              WidgetSize.large,
              8.0,
              20.0,
              12.0,
              3.0,
              3.0,
              4.0,
              8.0,
              boldLarge,
              plainLarge,
            ),
          ]) {
        expect(
          StratumSliderMetrics.of(step),
          StratumSliderMetrics(
            thickness: thickness,
            trackLength: 280,
            railRadius: 4,
            handle: handle,
            handleRadius: 99,
            rangeHandle: rangeHandle,
            ringWidth: ringWidth,
            rangeRingWidth: rangeRingWidth,
            rangeCornerRadius: rangeCorner,
            marksGap: 6,
            marksInset: 4,
            sideTrackBottomInset: sideInset,
            sideLabelGap: 16,
            rowLabelGap: 24,
            helperInset: 6,
            verticalMarksGap: 7,
            labelStyle: label,
            boundaryLabelStyle: boundary,
            helperStyle: plainSmall,
            markStyle: plainSmall,
            step: step,
          ),
          reason: '$step',
        );
      }
    });
  });
}
