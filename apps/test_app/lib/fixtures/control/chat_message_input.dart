import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The thread the composer writes to, which names its field.
const chatMessageInputFixtureThread = 'Support';

/// The words before the sent count and the last text the echo line shows.
const chatMessageInputFixtureSentPrefix = 'Sent:';

/// Fixture for the chat message input: one composer and a line that echoes how
/// many messages the app received and the last one, `Sent: 0`, then
/// `Sent: 1 hello`.
///
/// The field reads as `Message Support`. Enter on a hardware keyboard sends,
/// and Shift with Enter adds a line.
class ChatMessageInputFixture extends StatefulWidget {
  const ChatMessageInputFixture({super.key});

  @override
  State<ChatMessageInputFixture> createState() =>
      _ChatMessageInputFixtureState();
}

class _ChatMessageInputFixtureState extends State<ChatMessageInputFixture> {
  final List<String> _sent = [];

  @override
  Widget build(BuildContext context) {
    final last = _sent.isEmpty ? '' : ' ${_sent.last}';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 360,
            child: StratumChatMessageInput(
              thread: chatMessageInputFixtureThread,
              onSend: (text) => setState(() => _sent.add(text)),
            ),
          ),
          // The browser's ARIA snapshot joins adjacent text nodes into one
          // line, so the echo line carries its own identifier.
          Semantics(
            container: true,
            identifier: 'control.chat_message_input.sent',
            child: Text(
              '$chatMessageInputFixtureSentPrefix ${_sent.length}$last',
            ),
          ),
        ],
      ),
    );
  }
}
