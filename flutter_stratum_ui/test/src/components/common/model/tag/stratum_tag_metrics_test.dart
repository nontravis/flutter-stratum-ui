import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumTagMetrics', () {
    const small = StratumTagMetrics(
      height: 16,
      innerGap: 0,
      labelPaddingStart: 4,
      labelPaddingEnd: 0,
      iconPaddingStart: 4,
      icon: 16,
      avatar: 16,
      closeBox: 16,
      closePaddingStart: 0,
      closePaddingEnd: 0,
    );
    const medium = StratumTagMetrics(
      height: 24,
      innerGap: 0,
      labelPaddingStart: 4,
      labelPaddingEnd: 4,
      iconPaddingStart: 0,
      icon: 16,
      avatar: 16,
      closeBox: 20,
      closePaddingStart: 0,
      closePaddingEnd: 4,
    );
    const large = StratumTagMetrics(
      height: 32,
      innerGap: -4,
      labelPaddingStart: 8,
      labelPaddingEnd: 4,
      iconPaddingStart: 4,
      icon: 24,
      avatar: 24,
      closeBox: 24,
      closePaddingStart: 4,
      closePaddingEnd: 4,
    );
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
        expect(StratumTagMetrics.of(size), step);
      });
    }

    test('copyWith changes only the field it names', () {
      final base = StratumTagMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(closeBox: 20.5);
      expect(changed.closeBox, 20.5);
      expect(changed.copyWith(closeBox: base.closeBox), base);
    });
  });
}
