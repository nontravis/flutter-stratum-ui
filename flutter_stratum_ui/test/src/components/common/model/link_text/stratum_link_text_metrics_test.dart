import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumLinkTextMetrics', () {
    final lengths = {
      WidgetSize.medium: (textSize: FontSize.s14, iconSize: 16.0),
      WidgetSize.small: (textSize: FontSize.s12, iconSize: 12.0),
    };

    for (final MapEntry(key: size, value: expected) in lengths.entries) {
      test('the ${size.name} size holds its Figma text size and icon side', () {
        final metrics = StratumLinkTextMetrics.of(size);
        expect(metrics.textSize, expected.textSize);
        expect(metrics.iconSize, expected.iconSize);
      });
    }

    test('a size the design does not draw takes the nearest drawn size', () {
      expect(
        StratumLinkTextMetrics.of(WidgetSize.extraTiny),
        StratumLinkTextMetrics.of(WidgetSize.small),
      );
      expect(
        StratumLinkTextMetrics.of(WidgetSize.huge),
        StratumLinkTextMetrics.of(WidgetSize.medium),
      );
    });

    test('copyWith changes only the field it names', () {
      final base = StratumLinkTextMetrics.of(WidgetSize.medium);
      final changed = base.copyWith(iconSize: 20);
      expect(changed.iconSize, 20);
      expect(changed.textSize, base.textSize);
    });
  });
}
