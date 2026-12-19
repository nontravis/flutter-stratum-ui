import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumTextInputLeftItem', () {
    test('an icon that acts with no name fails to build', () {
      void onPressed() {}
      expect(
        () => StratumTextInputLeftItem.icon(
          icon: const IconData(0xe000),
          onPressed: onPressed,
        ),
        throwsAssertionError,
      );
    });

    test('an icon that acts with an empty name fails to build', () {
      void onPressed() {}
      expect(
        () => StratumTextInputLeftItem.icon(
          icon: const IconData(0xe000),
          semanticLabel: '',
          onPressed: onPressed,
        ),
        throwsAssertionError,
      );
    });

    test('a decorative icon builds with no name', () {
      expect(
        const StratumTextInputLeftItem.icon(icon: IconData(0xe000)),
        isA<StratumTextInputLeftIcon>(),
      );
    });
  });
}
