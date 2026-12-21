import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

Widget _host(Widget child) =>
    themedHost(Align(alignment: AlignmentDirectional.topStart, child: child));

void _noop() {}

void main() {
  testWidgets('mouse cursor: a mouse on Retry or discard shows the enabled '
      'tap cursor, and the checks show none of their own', (tester) async {
    await tester.pumpWidget(
      _host(
        withCursorSentinel(
          const StratumChatStatus(
            status: StratumChatSendStatus.failed,
            onRetryPressed: _noop,
            onDiscardPressed: _noop,
          ),
        ),
      ),
    );
    expect(
      await cursorAt(tester, tester.getCenter(find.text('Retry'))),
      enabledTapCursor,
    );
    expect(
      await cursorAt(tester, tester.getCenter(find.byType(StratumIconButton))),
      enabledTapCursor,
    );

    await tester.pumpWidget(
      _host(
        withCursorSentinel(
          const StratumChatStatus(status: StratumChatSendStatus.read),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      await cursorAt(
        tester,
        tester.getCenter(find.byIcon(PhosphorIconsRegular.checks)),
      ),
      sentinelCursor,
    );
  });
}
