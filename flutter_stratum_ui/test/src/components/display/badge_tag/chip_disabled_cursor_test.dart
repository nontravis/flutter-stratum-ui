import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'In review';

void _noop() {}

Widget _disabled(Widget child) => themedHost(
  StratumDisabled(disabled: true, child: withCursorSentinel(child)),
);

MouseCursor? _cursor(WidgetTester tester) =>
    tester.binding.mouseTracker.debugDeviceActiveCursor(1);

Future<TestGesture> _hoverOver(WidgetTester tester, Finder finder) async {
  final gesture = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await gesture.addPointer(location: tester.getCenter(finder));
  addTearDown(gesture.removePointer);
  await tester.pump();
  return gesture;
}

void main() {
  group('mouse cursor: a disabled chip with no interaction shows the '
      'normal cursor', () {
    final chips = <(String, Widget, Finder)>[
      ('Counter', const StratumCounter(count: 3), find.byType(StratumCounter)),
      (
        'StatusDot',
        const StratumStatusDot.decorative(),
        find.byType(StratumStatusDot),
      ),
      (
        'StatusIndicator',
        const StratumStatusIndicator(label: _label),
        find.byType(StratumStatusIndicator),
      ),
      ('Badge', const StratumBadge(label: _label), find.byType(StratumBadge)),
      ('Tag', const StratumTag(label: _label), find.byType(StratumTag)),
    ];
    for (final (name, chip, finder) in chips) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_disabled(chip));
        await _hoverOver(tester, finder);

        expect(_cursor(tester), SystemMouseCursors.basic);
      });
    }
  });

  group('mouse cursor: a disabled chip with a close button shows the '
      'forbidden cursor over the button only', () {
    final chips = <(String, Widget Function({required bool ownProp}))>[
      (
        'Badge',
        ({required ownProp}) =>
            StratumBadge(label: _label, onRemove: _noop, disabled: ownProp),
      ),
      (
        'Tag',
        ({required ownProp}) =>
            StratumTag(label: _label, onRemove: _noop, disabled: ownProp),
      ),
    ];
    for (final (name, build) in chips) {
      for (final ownProp in [true, false]) {
        testWidgets('$name, ${ownProp ? 'its disabled prop' : 'an ancestor'}', (
          tester,
        ) async {
          final chip = build(ownProp: ownProp);
          await tester.pumpWidget(
            ownProp ? themedHost(withCursorSentinel(chip)) : _disabled(chip),
          );

          final labelCursor = ownProp
              ? sentinelCursor
              : SystemMouseCursors.basic;
          final gesture = await _hoverOver(tester, find.text(_label));
          expect(_cursor(tester), labelCursor);

          await gesture.moveTo(
            tester.getCenter(find.byType(StratumBadgeCloseButton)),
          );
          await tester.pump();
          expect(_cursor(tester), SystemMouseCursors.forbidden);

          await gesture.moveTo(tester.getCenter(find.text(_label)));
          await tester.pump();
          expect(_cursor(tester), labelCursor);
        });
      }
    }
  });
}
