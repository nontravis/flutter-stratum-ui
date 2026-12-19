import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reply_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_conversation_host.dart';

final Finder _box = find.byType(StratumFieldFrame);

/// The width of the accent line that opens the reply bar.
const double _accentWidth = 3;

/// The accent line, the first thing the reply bar draws at its start.
final Finder _accent = find.descendant(
  of: find.byType(StratumChatReplyBar),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is ContainerLayout && widget.style?.width == _accentWidth,
  ),
);

/// The radius of the composer box, `radius.md`.
double _radius(WidgetTester tester) =>
    StratumTheme.of(tester.element(_box)).radius.md;

Future<void> _showBar(WidgetTester tester, TextDirection direction) async {
  await tester.pumpWidget(
    conversationHost(
      Align(
        alignment: Alignment.bottomCenter,
        child: StratumChatMessageInput(
          thread: 'Support',
          above: StratumChatReplyBar(
            author: 'Anna',
            text: 'The quoted words',
            onClosed: () {},
          ),
        ),
      ),
      direction: direction,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('the reply bar sits at the composer inset', () {
    for (final direction in TextDirection.values) {
      testWidgets('its content starts and ends the box radius in, '
          '${direction.name}', (tester) async {
        await _showBar(tester, direction);
        final radius = _radius(tester);
        final box = tester.getRect(_box);
        final accent = tester.getRect(_accent);
        final close = tester.getRect(
          find.descendant(
            of: find.byType(StratumChatReplyBar),
            matching: find.byType(StratumIconButton),
          ),
        );

        final ltr = direction == TextDirection.ltr;
        expect(ltr ? accent.left - box.left : box.right - accent.right, radius);
        expect(ltr ? box.right - close.right : close.left - box.left, radius);
      });
    }
  });
}
