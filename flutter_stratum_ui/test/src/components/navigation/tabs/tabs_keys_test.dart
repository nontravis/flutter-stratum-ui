import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs_keys.dart';
import 'package:flutter_test/flutter_test.dart';

/// Five tabs, the second and the last disabled.
const _enabled = [true, false, true, true, false];

void main() {
  group('the index a key moves the selection to', () {
    for (final (key, current, expected, reason) in [
      (TabKey.next, 0, 2, 'next skips a disabled tab'),
      (TabKey.next, 2, 3, 'next takes the adjacent enabled tab'),
      (TabKey.next, 3, null, 'next stops at the last enabled tab'),
      (TabKey.previous, 2, 0, 'previous skips a disabled tab'),
      (TabKey.previous, 3, 2, 'previous takes the adjacent enabled tab'),
      (TabKey.previous, 0, null, 'previous stops at the first tab'),
      (TabKey.first, 3, 0, 'first jumps to the first enabled tab'),
      (TabKey.first, 0, null, 'first on the first tab moves nothing'),
      (
        TabKey.last,
        0,
        3,
        'last jumps past a disabled end to the last '
            'enabled tab',
      ),
      (TabKey.last, 3, null, 'last on the last enabled tab moves nothing'),
    ]) {
      test('${key.name} from $current: $reason', () {
        expect(nextTabIndex(_enabled, current, key), expected);
      });
    }

    test('first lands on the first enabled tab when the first is disabled', () {
      expect(nextTabIndex(const [false, true, true], 2, TabKey.first), 1);
    });

    test('a bar of one tab moves nowhere', () {
      for (final key in TabKey.values) {
        expect(nextTabIndex(const [true], 0, key), isNull);
      }
    });

    test('a bar with every tab disabled moves nowhere', () {
      for (final key in TabKey.values) {
        expect(nextTabIndex(const [false, false], 0, key), isNull);
      }
    });
  });
}
