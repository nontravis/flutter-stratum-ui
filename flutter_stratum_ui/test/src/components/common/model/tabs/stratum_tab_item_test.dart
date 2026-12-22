import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

void main() {
  test('two items with equal fields are equal', () {
    expect(
      const StratumTabItem(label: 'Overview'),
      const StratumTabItem(label: 'Overview'),
    );
  });

  test('items with different labels are not equal', () {
    expect(
      const StratumTabItem(label: 'Overview'),
      isNot(const StratumTabItem(label: 'Activity')),
    );
  });

  test('an empty label asserts in debug, naming the model', () {
    expect(
      () => StratumTabItem(label: ''),
      throwsAssertionNaming('StratumTabItem.label'),
    );
  });
}
