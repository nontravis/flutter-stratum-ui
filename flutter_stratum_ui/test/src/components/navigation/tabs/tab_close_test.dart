import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the index reported after a tab closes', () {
    // `x` marks an enabled tab and `-` a disabled one.
    for (final (closed, selected, tabs, expected, reason) in [
      (
        1,
        1,
        'xxx',
        1,
        'the selected middle tab gives its slot to the next tab',
      ),
      (2, 2, 'xxx', 1, 'the selected last tab gives way to the previous tab'),
      (0, 0, 'x', null, 'the only tab leaves nothing to select'),
      (0, 0, 'xxx', 0, 'the selected first tab gives its slot to the next tab'),
      (
        0,
        2,
        'xxx',
        1,
        'a tab before the selected one shifts the selection down',
      ),
      (1, 2, 'xxxx', 1, 'a tab just before the selected one shifts it down'),
      (2, 0, 'xxx', null, 'a tab after the selected one moves nothing'),
      (
        0,
        0,
        'x-',
        null,
        'a closed first tab with only a disabled neighbor '
            'leaves nothing to select',
      ),
      (
        1,
        1,
        '-x-',
        null,
        'a closed middle tab with only disabled neighbors '
            'leaves nothing to select',
      ),
      (
        1,
        1,
        'xx-',
        0,
        'a disabled next tab gives way to the enabled '
            'previous one',
      ),
      (
        1,
        1,
        'xx-x',
        2,
        'a disabled next tab is skipped for the enabled one '
            'beyond it',
      ),
      (
        0,
        0,
        'x-x',
        1,
        'a disabled neighbor after the closed first tab is '
            'skipped',
      ),
      (2, 2, 'x-x', 0, 'the previous side skips a disabled tab too'),
    ]) {
      test('closing tab $closed of $tabs with $selected selected: $reason', () {
        expect(
          selectedIndexAfterClose(
            closed: closed,
            selected: selected,
            enabled: [for (final tab in tabs.split('')) tab == 'x'],
          ),
          expected,
        );
      });
    }
  });
}
