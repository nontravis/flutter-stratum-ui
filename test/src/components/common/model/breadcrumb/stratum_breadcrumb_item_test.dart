import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

void main() {
  test('two items with equal fields are equal', () {
    expect(
      const StratumBreadcrumbItem(label: 'Home'),
      const StratumBreadcrumbItem(label: 'Home'),
    );
  });

  test('items with different labels are not equal', () {
    expect(
      const StratumBreadcrumbItem(label: 'Home'),
      isNot(const StratumBreadcrumbItem(label: 'Shop')),
    );
  });

  test('an empty label asserts in debug, naming the model', () {
    expect(
      () => StratumBreadcrumbItem(label: ''),
      throwsAssertionNaming('StratumBreadcrumbItem.label'),
    );
  });
}
