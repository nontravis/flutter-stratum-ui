import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reply_bar.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const String _body = 'Sure, take your time.';

final DateTime _now = DateTime(2026, 12, 12, 10);

StratumChatMessage _message({
  required bool outgoing,
  String? title,
  Widget? above,
  bool full = false,
}) => StratumChatMessage(
  sender: 'Anna',
  title: title,
  above: above,
  text: _body,
  time: _now.subtract(const Duration(minutes: 5)),
  now: _now,
  outgoing: outgoing,
  attachments: full
      ? const [StratumChatAttachment.file(id: 'f0', name: 'Report.pdf')]
      : const [],
  onReplyPressed: full ? () {} : null,
);

Rect _bubble(WidgetTester tester) {
  final element = find
      .ancestor(of: find.text(_body), matching: find.byType(DecoratedBox))
      .evaluate()
      .firstWhere((element) {
        final decoration = (element.widget as DecoratedBox).decoration;
        return decoration is StyleDecoration && decoration.color != null;
      });
  final box = element.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

void main() {
  for (final outgoing in const [false, true]) {
    final side = outgoing ? 'outgoing' : 'incoming';

    testWidgets('$side: the text starts 12 px from the start edge and 8 px '
        'from the top, and ends 8 px above the bottom', (tester) async {
      await tester.pumpWidget(themedHost(_message(outgoing: outgoing)));
      final bubble = _bubble(tester);
      final text = tester.getRect(find.text(_body));
      final space = StratumTheme.of(
        tester.element(find.byType(StratumChatMessage)),
      ).space;
      expect(text.left - bubble.left, space.sm);
      expect(text.left - bubble.left, 12);
      expect(text.top - bubble.top, 8);
      expect(bubble.bottom - text.bottom, 8);
    });

    testWidgets('$side: the title, the quote, the file row, and the actions '
        'share the 12 px start inset of the text', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _message(
            outgoing: outgoing,
            title: 'Order shipped',
            above: StratumChatQuote(
              author: 'Al',
              text: 'Hi',
              outgoing: outgoing,
            ),
            full: true,
          ),
        ),
      );
      final bubble = _bubble(tester);
      final starts = <String, double>{
        'text': tester.getRect(find.text(_body)).left,
        'title': tester.getRect(find.text('Order shipped')).left,
        'quote': tester
            .getRect(
              find.descendant(
                of: find.byType(StratumChatQuote),
                matching: find.byType(IntrinsicHeight),
              ),
            )
            .left,
        'file': tester
            .getRect(find.byIcon(PhosphorIconsRegular.paperclip).first)
            .left,
        'reply': tester.getRect(find.byType(StratumButton).first).left,
      };
      for (final MapEntry(key: part, value: left) in starts.entries) {
        expect(left - bubble.left, 12, reason: part);
      }
    });
  }
}
