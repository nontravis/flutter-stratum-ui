import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

void _noop() {}

void main() {
  test('an empty label asserts in debug builds', () {
    var label = 'Retry';
    label = '';
    expect(
      () => StratumFeedbackAction(label: label, onPressed: _noop),
      throwsAssertionNaming('StratumFeedbackAction.label'),
    );
    expect(
      () => StratumFeedbackLink(label: label, onPressed: _noop),
      throwsAssertionNaming('StratumFeedbackLink.label'),
    );
  });
}
