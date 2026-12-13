import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a user with an empty name asserts', () {
    expect(() => StratumChatUser(id: 'ghost', name: ''), throwsAssertionError);
  });

  test('a user with a name builds', () {
    expect(const StratumChatUser(id: 'anna', name: 'Anna').name, 'Anna');
  });
}
