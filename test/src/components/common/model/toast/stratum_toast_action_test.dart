import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_action.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

void _noop() {}

void main() {
  test('StratumToastAction has value equality and copyWith', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes them one instance and the check reads `==`, not identity.
    StratumToastAction make(String label) =>
        StratumToastAction(label: label, onPressed: _noop);
    final a = make('Undo');
    final b = make('Undo');
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = a.copyWith(label: 'Redo');
    expect(c.label, 'Redo');
    expect(c.onPressed, _noop);
  });

  test('an empty label asserts in debug builds', () {
    var label = 'Undo';
    label = '';
    expect(
      () => StratumToastAction(label: label, onPressed: _noop),
      throwsAssertionNaming('StratumToastAction.label'),
    );
  });
}
