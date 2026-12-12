import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_test/flutter_test.dart';

void _noop() {}

void main() {
  test('a link is external unless it says otherwise', () {
    expect(
      const StratumFeedbackLink(label: 'Learn more', onPressed: _noop),
      isA<StratumFeedbackLink>()
          .having((link) => link.isExternal, 'isExternal', isTrue)
          .having((link) => link.externalLabel, 'externalLabel', isNull),
    );
    expect(
      const StratumFeedbackLink(
        label: 'Learn more',
        onPressed: _noop,
        isExternal: false,
      ).isExternal,
      isFalse,
    );
  });
}
