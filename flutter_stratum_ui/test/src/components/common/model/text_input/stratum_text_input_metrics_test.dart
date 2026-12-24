import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumTextInputMetrics', () {
    final small = StratumTextInputMetrics(
      height: 32,
      itemGap: 8,
      clearInset: 4,
      textStyle: StratumTextStyle.body.s12.regular,
      horizontalPadding: 8,
      clearSide: 24,
      clearGlyphSize: 16,
      spinnerSize: 16,
      spinnerEndPadding: 2,
      iconSize: 16,
      requiredMarkStyle: StratumTextStyle.body.s12.regular,
      requiredMarkEndPadding: 8,
      leftIconPadding: const EdgeInsetsDirectional.all(8),
      rightIconPadding: const EdgeInsetsDirectional.fromSTEB(6, 8, 8, 8),
      prefixTextStyle: StratumTextStyle.body.s12.regular,
      suffixTextStyle: StratumTextStyle.body.s12.regular,
      affixPadding: 8,
      dividerWidth: 1,
      buttonPadding: 2,
      buttonSize: WidgetSize.small,
      buttonHeight: 28,
      shortcutEndPadding: 8,
      buttonContentPadding: const EdgeInsets.symmetric(
        vertical: 6,
        horizontal: 8,
      ),
    );
    final medium = StratumTextInputMetrics(
      height: 40,
      itemGap: 10,
      clearInset: 4,
      textStyle: StratumTextStyle.body.s14.regular,
      horizontalPadding: 12,
      clearSide: 32,
      clearGlyphSize: 20,
      spinnerSize: 20,
      spinnerEndPadding: 4,
      iconSize: 20,
      requiredMarkStyle: StratumTextStyle.body.s14.regular,
      requiredMarkEndPadding: 12,
      leftIconPadding: const EdgeInsetsDirectional.fromSTEB(10, 10, 6, 10),
      rightIconPadding: const EdgeInsetsDirectional.fromSTEB(6, 10, 10, 10),
      prefixTextStyle: StratumTextStyle.body.s14.regular,
      suffixTextStyle: StratumTextStyle.body.s14.regular,
      affixPadding: 12,
      dividerWidth: 1,
      buttonPadding: 4,
      buttonSize: WidgetSize.small,
      buttonHeight: 32,
      shortcutEndPadding: 8,
    );
    final large = StratumTextInputMetrics(
      height: 48,
      itemGap: 12,
      clearInset: 4,
      textStyle: StratumTextStyle.body.s16.regular,
      horizontalPadding: 16,
      clearSide: 36,
      clearGlyphSize: 24,
      spinnerSize: 20,
      spinnerEndPadding: 8,
      iconSize: 24,
      requiredMarkStyle: StratumTextStyle.body.s14.regular,
      requiredMarkEndPadding: 12,
      leftIconPadding: const EdgeInsetsDirectional.fromSTEB(12, 12, 8, 12),
      rightIconPadding: const EdgeInsetsDirectional.fromSTEB(8, 12, 12, 12),
      prefixTextStyle: StratumTextStyle.body.s14.regular,
      suffixTextStyle: StratumTextStyle.body.s16.regular,
      affixPadding: 16,
      dividerWidth: 1,
      buttonPadding: 4,
      buttonSize: WidgetSize.medium,
      buttonHeight: 40,
      shortcutEndPadding: 12,
    );

    for (final (size, expected) in [
      (WidgetSize.extraTiny, small),
      (WidgetSize.tiny, small),
      (WidgetSize.small, small),
      (WidgetSize.medium, medium),
      (WidgetSize.large, large),
      (WidgetSize.huge, large),
      (WidgetSize.extraHuge, large),
    ]) {
      test('${size.name} takes the nearest drawn step', () {
        expect(StratumTextInputMetrics.of(size), expected);
      });
    }
  });
}
