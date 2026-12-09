import 'package:flutter_stratum_ui/src/components/common/model/app_store_button/stratum_app_store_button_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumAppStoreButtonMetrics.of', () {
    for (final (size, height) in const [
      (WidgetSize.extraTiny, 40.0),
      (WidgetSize.tiny, 40.0),
      (WidgetSize.small, 40.0),
      (WidgetSize.medium, 40.0),
      (WidgetSize.large, 44.0),
      (WidgetSize.huge, 44.0),
      (WidgetSize.extraHuge, 44.0),
    ]) {
      test('${size.name} draws a ${height.toInt()} px badge', () {
        expect(StratumAppStoreButtonMetrics.of(size).height, height);
      });
    }

    test('a copyWith keeps value equality and changes the height', () {
      final taller = StratumAppStoreButtonMetrics.of(WidgetSize.medium)
          .copyWith(height: 56);
      expect(taller.height, 56);
      expect(
        StratumAppStoreButtonMetrics.of(WidgetSize.medium).copyWith(height: 40),
        StratumAppStoreButtonMetrics.of(WidgetSize.medium),
      );
    });
  });
}
