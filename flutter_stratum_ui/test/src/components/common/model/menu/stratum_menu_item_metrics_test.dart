import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumMenuItemMetrics', () {
    const small = StratumMenuItemMetrics(
      slotSide: 16,
      contentStart: 4,
      leadStep: WidgetSize.tiny,
    );
    const medium = StratumMenuItemMetrics(
      slotSide: 24,
      contentStart: 4,
      leadStep: WidgetSize.medium,
    );
    const large = StratumMenuItemMetrics(
      slotSide: 24,
      leadStep: WidgetSize.medium,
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
        expect(StratumMenuItemMetrics.of(size), step);
      });
    }
  });
}
