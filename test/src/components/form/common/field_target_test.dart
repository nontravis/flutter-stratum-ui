import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fieldBoxHeight', () {
    test('a height under minFieldHeight lays out at minFieldHeight', () {
      expect(fieldBoxHeight(20, 40), minFieldHeight);
    });

    test('a height at or above minFieldHeight lays out as given', () {
      expect(fieldBoxHeight(24, 40), 24);
      expect(fieldBoxHeight(56, 40), 56);
    });

    test('no custom height lays out at the step height', () {
      expect(fieldBoxHeight(null, 40), 40);
    });
  });

  group('fieldTargetExtent', () {
    for (final platform in TargetPlatform.values) {
      for (final step in [WidgetSize.small, WidgetSize.medium]) {
        test('small steps: ${step.name} on ${platform.name} takes 24', () {
          expect(
            fieldTargetExtent(step: step, platform: platform, boxHeight: 48),
            24,
          );
        });
      }
    }

    for (final (platform, extent) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
      (TargetPlatform.windows, 24.0),
      (TargetPlatform.linux, 24.0),
    ]) {
      test('large: on ${platform.name} the box takes $extent', () {
        expect(
          fieldTargetExtent(
            step: WidgetSize.large,
            platform: platform,
            boxHeight: 48,
          ),
          extent,
        );
      });
    }

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      test('large: on the web the box takes 24 whatever the user agent '
          '(${platform.name})', () {
        expect(
          fieldTargetExtent(
            step: WidgetSize.large,
            platform: platform,
            boxHeight: 48,
            web: true,
          ),
          24,
        );
      });
    }

    test('custom height: a 40 px box at large on Android gives 40', () {
      expect(
        fieldTargetExtent(
          step: WidgetSize.large,
          platform: TargetPlatform.android,
          boxHeight: 40,
        ),
        40,
      );
    });

    test('custom height: a box shorter than 24 at small gives its height', () {
      expect(
        fieldTargetExtent(
          step: WidgetSize.small,
          platform: TargetPlatform.android,
          boxHeight: 20,
        ),
        20,
      );
    });
  });
}
