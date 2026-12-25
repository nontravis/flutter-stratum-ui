import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StratumMenuItemBadge', () {
    test('shows a text as given and a count up to its max', () {
      expect(const StratumMenuItemBadge.text('New').shownText, 'New');
      expect(const StratumMenuItemBadge.count(99).shownText, '99');
      expect(const StratumMenuItemBadge.count(100).shownText, '99+');
      expect(const StratumMenuItemBadge.count(10, max: 9).shownText, '9+');
      expect(const StratumMenuItemBadge.count(0).shownText, '0');
      expect(const StratumMenuItemBadge.count(-1).shownText, '-1');
    });

    test('refuses an empty text and a max of zero or below', () {
      expect(() => StratumMenuItemBadge.text(''), throwsAssertionError);
      expect(() => StratumMenuItemBadge.count(1, max: 0), throwsAssertionError);
      expect(
        () => StratumMenuItemBadge.count(1, max: -1),
        throwsAssertionError,
      );
    });
  });
}
