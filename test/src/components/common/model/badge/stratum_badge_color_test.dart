import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumBadgeColor.fromSeed', () {
    for (final seed in <Object>['user-42', 42, 'เอกชัย']) {
      test('returns the same hue for the same seed $seed', () {
        expect(
          StratumBadgeColor.fromSeed(seed),
          StratumBadgeColor.fromSeed(seed),
        );
      });
    }

    test('gives an int id and its string form the same hue', () {
      expect(StratumBadgeColor.fromSeed(42), StratumBadgeColor.fromSeed('42'));
    });

    // Expected values come from an independent FNV-1a 32-bit computation
    // over the UTF-8 bytes, modulo the 18 hues from brand to rose.
    test('keeps the hue each known seed has always had', () {
      const expected = <Object, StratumBadgeColor>{
        'user-42': StratumBadgeColor.lime,
        42: StratumBadgeColor.cyan,
        'เอกชัย': StratumBadgeColor.violet,
        'a': StratumBadgeColor.pink,
        'user-7': StratumBadgeColor.teal,
      };

      for (final entry in expected.entries) {
        expect(
          StratumBadgeColor.fromSeed(entry.key),
          entry.value,
          reason: 'seed ${entry.key}',
        );
      }
    });

    test('never picks gray, black, or white', () {
      for (var i = 0; i < 1000; i++) {
        expect(
          StratumBadgeColor.fromSeed('seed-$i'),
          isNot(
            anyOf(
              StratumBadgeColor.gray,
              StratumBadgeColor.black,
              StratumBadgeColor.white,
            ),
          ),
          reason: 'seed seed-$i',
        );
      }
    });

    test('spreads 1000 seeds across at least 15 hues', () {
      final hues = {
        for (var i = 0; i < 1000; i++) StratumBadgeColor.fromSeed('seed-$i'),
      };

      expect(hues.length, greaterThanOrEqualTo(15));
    });
  });
}
