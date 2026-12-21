import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

void _press() {}

Widget _widget({bool disabled = false}) => StratumLargeShortcut(
  keyboardKey: const StratumKey.command(),
  disabled: disabled,
  onPressed: _press,
);

Finder get _subject => find.byType(StratumLargeShortcut);

void main() {
  testWidgets('mouse cursor: a mouse on the cap shows the enabled tap '
      'cursor, the forbidden cursor while disabled', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
    expect(
      await cursorAt(tester, tester.getCenter(_subject)),
      enabledTapCursor,
    );

    await tester.pumpWidget(
      themedHost(withCursorSentinel(_widget(disabled: true))),
    );
    await tester.pumpAndSettle();
    expect(
      await cursorAt(tester, tester.getCenter(_subject)),
      SystemMouseCursors.forbidden,
    );
  });
}
