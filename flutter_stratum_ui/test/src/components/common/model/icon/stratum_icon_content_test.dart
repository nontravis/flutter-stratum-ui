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
    test('an empty emoji throws an AssertionError mentioning that field', () {
      expect(() => StratumIconContent.emoji(''), _assertMentioning('emoji'));
    });

    test('an empty square avatar code fails its assert', () {
      expect(
        () => StratumIconContent.squareAvatar(initials: ''),
        _assertMentioning('squareAvatar'),
      );
    });

    test('an empty circle avatar code fails its assert', () {
      expect(
        () => StratumIconContent.circleAvatar(initials: ''),
        _assertMentioning('circleAvatar'),
      );
    });
  });
}
