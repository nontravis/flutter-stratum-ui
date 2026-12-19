import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _assertMentioning(String field) => throwsA(
  isA<AssertionError>().having(
    (error) => error.message,
    'message',
    contains(field),
  ),
);

void main() {
  group('StratumIconContent', () {
    test('an empty emoji or initials throws an AssertionError mentioning that '
        'field', () {
      expect(() => StratumIconContent.emoji(''), _assertMentioning('emoji'));
      expect(
        () => StratumIconContent.avatar(initials: ''),
        _assertMentioning('initials'),
      );
    });
  });
}
