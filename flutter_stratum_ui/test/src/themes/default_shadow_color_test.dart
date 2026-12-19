import 'package:flutter/painting.dart' show Color;
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../components/common/fakes/fake_stratum_theme.dart';

/// Black at [percent] percent opacity.
Color _black(int percent) => Color.fromRGBO(0, 0, 0, percent / 100);

void main() {
  for (final (name, data, primary, secondary)
      in <(String, StratumThemeData, int, int)>[
        ('light', defaultThemeSet.light, 15, 8),
        ('dark', defaultThemeSet.dark!, 45, 30),
      ]) {
    test('the default $name theme draws shadows in black at $primary and '
        '$secondary percent', () {
      expect(data.color.shadow.primary, _black(primary));
      expect(data.color.shadow.secondary, _black(secondary));
    });

    test('the default $name theme gives shadow level 3 those colors', () {
      final colors = [for (final layer in data.shadow.level3) layer.color];

      expect(colors, [data.color.shadow.secondary, data.color.shadow.primary]);
    });
  }
}
