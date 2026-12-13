import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final DateTime _now = DateTime(2026, 12, 13, 10);

const StratumChatUser _me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser _anna = StratumChatUser(id: 'anna', name: 'Anna');

const String _sendFailed = 'Message not sent. Retry';

StratumChatMessageData _message(
  int number, {
  StratumChatUser author = _anna,
  StratumChatSendStatus? status,
  List<StratumChatAttachment> attachments = const [],
  bool streaming = false,
  String? text,
}) => StratumChatMessageData(
  id: 'm$number',
  author: author,
  time: _now.subtract(Duration(minutes: 600 - number)),
  text: text ?? 'Text $number',
  status: status,
  attachments: attachments,
  streaming: streaming,
);

Widget _view(
  List<StratumChatMessageData> messages, {
  StratumChatFirstLoad firstLoad = StratumChatFirstLoad.done,
  bool withRetry = true,
}) => MediaQuery(
  data: const MediaQueryData(),
  child: themedHost(
    Overlay.wrap(
      child: SizedBox(
        width: 400,
        height: 700,
        child: StratumChatView(
          messages: messages,
          currentUser: _me,
          thread: 'Support',
          now: _now,
          firstLoad: firstLoad,
          onRetryPressed: withRetry ? (_) {} : null,
        ),
      ),
    ),
  ),
);

/// What a screen reader is told to announce until the test ends, with the
/// assertiveness each announcement asked for.
List<({String message, int? assertiveness})> _announcements(
  WidgetTester tester,
) {
  final announced = <({String message, int? assertiveness})>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        final data = map['data'] as Map;
        announced.add((
          message: data['message'] as String,
          assertiveness: data['assertiveness'] as int?,
        ));
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

/// Pumps [view] and lets its motion end; a skeleton or a spinner loops, so the
/// pump runs a fixed time instead of settling.
Future<void> _show(WidgetTester tester, Widget view) async {
  await tester.pumpWidget(view);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// The labels the message that reads [text] gives, in reading order: its own
/// node, then each child node.
List<String> _readout(WidgetTester tester, String text) {
  final message = find.ancestor(
    of: find.text(text),
    matching: find.byType(StratumChatMessage),
  );
  final node = tester.getSemantics(
    find
        .descendant(
          of: message,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.container &&
                widget.explicitChildNodes,
          ),
        )
        .first,
  );
  final labels = <String>[];
  void visit(SemanticsNode node) {
    final label = node.getSemanticsData().label;
    if (label.isNotEmpty) labels.add(label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  visit(node);
  return labels;
}

void main() {
  group('StratumChatView announces an incoming message', () {
    testWidgets(
      'screen reader: a message from another person is announced politely as '
      'sender and text',
      (tester) async {
        final announced = _announcements(tester);
        await _show(tester, _view([_message(1)]));
        expect(announced, isEmpty);

        await _show(tester, _view([_message(1), _message(2)]));

        expect(announced.map((entry) => entry.message), ['Anna: Text 2']);
        expect(
          announced.single.assertiveness ?? Assertiveness.polite.index,
          Assertiveness.polite.index,
        );
      },
    );

    testWidgets("screen reader: the reader's own message is not announced", (
      tester,
    ) async {
      final announced = _announcements(tester);
      await _show(tester, _view([_message(1)]));

      await _show(tester, _view([_message(1), _message(2, author: _me)]));

      expect(announced, isEmpty);
    });

    testWidgets(
      'screen reader: each message of a batch is announced once, in order',
      (tester) async {
        final announced = _announcements(tester);
        await _show(tester, _view([_message(1)]));

        await _show(
          tester,
          _view([
            _message(1),
            _message(2),
            _message(3, author: _me),
            _message(4),
          ]),
        );

        expect(announced.map((entry) => entry.message), [
          'Anna: Text 2',
          'Anna: Text 4',
        ]);
      },
    );

    testWidgets(
      'screen reader: the first load and older messages announce nothing',
      (tester) async {
        final announced = _announcements(tester);
        await _show(tester, _view([], firstLoad: StratumChatFirstLoad.loading));

        await _show(tester, _view([_message(5), _message(6)]));
        await _show(
          tester,
          _view([_message(3), _message(4), _message(5), _message(6)]),
        );

        expect(announced, isEmpty);
      },
    );

    testWidgets('screen reader: a message that was streaming is announced once '
        'it is whole, '
        'and not while it streams', (tester) async {
      final announced = _announcements(tester);
      await _show(tester, _view([_message(1)]));

      await _show(
        tester,
        _view([_message(1), _message(2, streaming: true, text: 'Hel')]),
      );
      expect(announced, isEmpty);

      await _show(
        tester,
        _view([_message(1), _message(2, text: 'Hello there')]),
      );

      expect(announced.map((entry) => entry.message), ['Anna: Hello there']);
    });

    testWidgets('screen reader: a list that goes from empty to many '
        'announces nothing, as a load is no arrival', (tester) async {
      final announced = _announcements(tester);
      await _show(tester, _view([]));

      await _show(tester, _view([_message(1), _message(2), _message(3)]));

      expect(announced, isEmpty);
    });

    testWidgets('screen reader: the first message another person sends into '
        'an empty conversation is announced', (tester) async {
      final announced = _announcements(tester);
      await _show(tester, _view([]));

      await _show(tester, _view([_message(1)]));

      expect(announced.map((entry) => entry.message), ['Anna: Text 1']);
    });

    testWidgets('screen reader: a first load that ends with one message '
        'announces nothing', (tester) async {
      final announced = _announcements(tester);
      await _show(tester, _view([], firstLoad: StratumChatFirstLoad.loading));

      await _show(tester, _view([_message(1)]));

      expect(announced, isEmpty);
    });

    testWidgets(
      'screen reader: an announcement leaves the focus where it was',
      (tester) async {
        _announcements(tester);
        await _show(tester, _view([_message(1)]));
        final focused = FocusManager.instance.primaryFocus;

        await _show(tester, _view([_message(1), _message(2)]));

        expect(FocusManager.instance.primaryFocus, focused);
      },
    );
  });

  group('StratumChatView reads a message as one item', () {
    testWidgets(
      'screen reader: a message reads as its sender and text, then its '
      'attachments, time, and status',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _show(
          tester,
          _view([
            _message(
              1,
              author: _me,
              status: StratumChatSendStatus.sent,
              attachments: const [
                StratumChatAttachmentFile(id: 'f', name: 'Report.pdf'),
              ],
            ),
          ]),
        );

        expect(_readout(tester, 'Text 1'), [
          'Me: Text 1',
          'Report.pdf, document',
          '9 hr ago',
          'Sent',
        ]);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a message with no attachment and no status leaves those '
      'parts out',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _show(tester, _view([_message(1)]));

        expect(_readout(tester, 'Text 1'), ['Anna: Text 1', '9 hr ago']);
        handle.dispose();
      },
    );
  });

  group('StratumChatView announces a failed send', () {
    final long = [
      for (var i = 0; i < 60; i++)
        _message(
          i,
          author: _me,
          status: i == 0 ? StratumChatSendStatus.sending : null,
        ),
    ];

    List<StratumChatMessageData> failFirst() => [
      long.first.copyWith(status: StratumChatSendStatus.failed),
      ...long.skip(1),
    ];

    testWidgets(
      'screen reader: a message outside the built range that turns failed is '
      'announced at once, assertively, once',
      (tester) async {
        final announced = _announcements(tester);
        await _show(tester, _view(long));
        expect(find.text('Text 0'), findsNothing);
        final focused = FocusManager.instance.primaryFocus;

        await _show(tester, _view(failFirst()));

        expect(announced.map((entry) => entry.message), [_sendFailed]);
        expect(announced.single.assertiveness, Assertiveness.assertive.index);
        expect(FocusManager.instance.primaryFocus, focused);
      },
    );

    testWidgets('screen reader: a failed message inside the built range is '
        'announced once, '
        'not twice', (tester) async {
      final announced = _announcements(tester);
      final sending = _message(
        2,
        author: _me,
        status: StratumChatSendStatus.sending,
      );
      await _show(tester, _view([_message(1), sending]));
      expect(find.text('Text 2'), findsOneWidget);

      await _show(
        tester,
        _view([
          _message(1),
          sending.copyWith(status: StratumChatSendStatus.failed),
        ]),
      );

      expect(announced.map((entry) => entry.message), [_sendFailed]);
    });

    testWidgets(
      'screen reader: a message that starts failed, and one that stays failed, '
      'announce nothing',
      (tester) async {
        final announced = _announcements(tester);
        final failed = _message(
          2,
          author: _me,
          status: StratumChatSendStatus.failed,
        );
        await _show(tester, _view([_message(1), failed]));
        await _show(tester, _view([_message(1), failed, _message(3)]));

        expect(announced.map((entry) => entry.message), ['Anna: Text 3']);
      },
    );

    testWidgets('screen reader: with no Retry or discard to offer the plain '
        'failed word is '
        'announced', (tester) async {
      final announced = _announcements(tester);
      await _show(tester, _view(long, withRetry: false));

      await _show(tester, _view(failFirst(), withRetry: false));

      expect(announced.map((entry) => entry.message), ['Failed']);
    });
  });
}
