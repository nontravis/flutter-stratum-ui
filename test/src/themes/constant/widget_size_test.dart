import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('values run from smallest to largest', () {
    expect(WidgetSize.values, [
      WidgetSize.extraTiny,
      WidgetSize.tiny,
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.huge,
      WidgetSize.extraHuge,
    ]);
  });

  group('comparison operators order sizes by value', () {
    test('<', () {
      expect(WidgetSize.small < WidgetSize.medium, isTrue);
      expect(WidgetSize.medium < WidgetSize.medium, isFalse);
      expect(WidgetSize.extraHuge < WidgetSize.tiny, isFalse);
    });

    test('<=', () {
      expect(WidgetSize.small <= WidgetSize.medium, isTrue);
      expect(WidgetSize.medium <= WidgetSize.medium, isTrue);
      expect(WidgetSize.large <= WidgetSize.medium, isFalse);
    });

    test('>', () {
      expect(WidgetSize.extraHuge > WidgetSize.huge, isTrue);
      expect(WidgetSize.medium > WidgetSize.medium, isFalse);
      expect(WidgetSize.tiny > WidgetSize.extraHuge, isFalse);
    });

    test('>=', () {
      expect(WidgetSize.large >= WidgetSize.medium, isTrue);
      expect(WidgetSize.medium >= WidgetSize.medium, isTrue);
      expect(WidgetSize.extraTiny >= WidgetSize.small, isFalse);
    });
  });

  test('each is-getter matches only its own value', () {
    for (final size in WidgetSize.values) {
      expect(size.isExtraTiny, size == WidgetSize.extraTiny);
      expect(size.isTiny, size == WidgetSize.tiny);
      expect(size.isSmall, size == WidgetSize.small);
      expect(size.isMedium, size == WidgetSize.medium);
      expect(size.isLarge, size == WidgetSize.large);
      expect(size.isHuge, size == WidgetSize.huge);
      expect(size.isExtraHuge, size == WidgetSize.extraHuge);
    }
  });
}
