import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumDropdownOption', () {
    test('an option holds its value and label and leaves the rest unset', () {
      const option = StratumDropdownOption(value: 'de', label: 'Germany');

      expect(option.value, 'de');
      expect(option.label, 'Germany');
      expect(option.description, isNull);
      expect(option.icon, isNull);
      expect(option.disabled, isFalse);
    });

    test('an option with no label does not build', () {
      StratumDropdownOption<int> option(String label) =>
          StratumDropdownOption(value: 1, label: label);

      expect(() => option(''), throwsAssertionError);
      expect(option('One').label, 'One');
    });

    test('options with the same fields are equal and copy with one change', () {
      const icon = IconData(0xe000);
      const option = StratumDropdownOption(
        value: 1,
        label: 'One',
        description: 'The first',
        icon: icon,
        disabled: true,
      );

      expect(
        option,
        const StratumDropdownOption(
          value: 1,
          label: 'One',
          description: 'The first',
          icon: icon,
          disabled: true,
        ),
      );
      expect(option.copyWith(label: 'Uno'), isNot(option));
      expect(option.copyWith(label: 'Uno').value, 1);
    });
  });

  group('StratumDropdownMetrics', () {
    for (final (size, height) in [
      (WidgetSize.large, 48.0),
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 32.0),
    ]) {
      test('${size.name} draws a $height px box', () {
        expect(StratumDropdownMetrics.of(size).height, height);
      });
    }

    test('an undrawn size takes the nearest drawn step', () {
      expect(
        StratumDropdownMetrics.of(WidgetSize.tiny),
        StratumDropdownMetrics.of(WidgetSize.small),
      );
      expect(
        StratumDropdownMetrics.of(WidgetSize.huge),
        StratumDropdownMetrics.of(WidgetSize.large),
      );
    });
  });
}
