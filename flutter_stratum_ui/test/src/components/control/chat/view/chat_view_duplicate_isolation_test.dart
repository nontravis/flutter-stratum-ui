import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../common/fakes/fake_stratum_theme.dart';
import '../chat_conversation_host.dart';

StratumChatMessageData _message(int number) => message(number);

void main() {
  group('StratumChatView after a later list repeats an id', () {
    testWidgets('names the id and leaves the tree whole to unmount', (
      tester,
    ) async {
      await tester.pumpWidget(
        conversationHost(conversationView([_message(1), _message(2)])),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        conversationHost(
          conversationView([_message(1), _message(2), _message(1)]),
        ),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('"m1"'),
        ),
      );
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('a later test in the same isolate still takes a tap', (
      tester,
    ) async {
      final calls = <bool?>[];
      await tester.pumpWidget(
        themedHost(
          StratumCheckbox(
            value: false,
            semanticLabel: 'Select',
            onChanged: calls.add,
          ),
        ),
      );

      await tester.tap(find.byType(StratumCheckbox));

      expect(calls, [true]);
    });
  });
}
