import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/cursor_probe.dart';
import '../common/fakes/fake_stratum_theme.dart';
import 'message_look_helpers.dart';

const _description = 'The last sync did not finish.';
const _title = 'Nothing found';
const _link = 'Learn more';
const _retry = 'Retry';
const _dismiss = 'Dismiss';
const _back = 'Go back';
const _close = 'close';

void _noop() {}

StratumFeedbackAction _action(String label) =>
    StratumFeedbackAction(label: label, onPressed: _noop);

StratumButton _button(String label) =>
    StratumButton(label: label, onPressed: _noop);

const _feedbackLink = StratumLinkText(text: _link, onPressed: _noop);

/// One public constructor, drawn with every control it owns, the parts those
/// controls are named by, and whether its surface wraps them with room for the
/// ring (a state widget sets its buttons flush with its edge, so its ring
/// reaches past it).
typedef _Case = ({
  Type type,
  bool ringInside,
  Widget Function(WidgetSize? size) build,
  List<String> parts,
});

final Map<String, _Case> _messages = {
  'alert': (
    type: StratumAlert,
    ringInside: true,
    build: (size) => StratumAlert(
      description: _description,
      size: size,
      link: _feedbackLink,
      primaryButton: _button(_retry),
      secondaryButton: _button(_dismiss),
      onClose: _noop,
    ),
    parts: [_link, _retry, _dismiss, _close],
  ),
  'inline alert': (
    type: StratumInlineAlert,
    ringInside: true,
    build: (size) => StratumInlineAlert(
      description: _description,
      size: size,
      link: _feedbackLink,
      primaryButton: _button(_retry),
      secondaryButton: _button(_dismiss),
      onClose: _noop,
    ),
    parts: [_link, _dismiss, _retry, _close],
  ),
  'callout': (
    type: StratumCallout,
    ringInside: true,
    build: (size) => StratumCallout(
      description: _description,
      size: size,
      link: _feedbackLink,
      primaryButton: _button(_retry),
      secondaryButton: _button(_dismiss),
      onClose: _noop,
    ),
    parts: [_link, _retry, _dismiss, _close],
  ),
  'inline callout': (
    type: StratumInlineCallout,
    ringInside: true,
    build: (size) => StratumInlineCallout(
      description: _description,
      size: size,
      link: _feedbackLink,
      primaryButton: _button(_retry),
      secondaryButton: _button(_dismiss),
      onClose: _noop,
    ),
    parts: [_link, _dismiss, _retry, _close],
  ),
};

final StratumStateActions _stateActions = StratumStateActions.buttons(
  primary: _action(_retry),
  secondary: _action(_dismiss),
  tertiary: _action(_back),
);

final Map<String, _Case> _states = {
  'state section': (
    type: StratumStateSection,
    ringInside: false,
    build: (size) => StratumStateSection(
      title: _title,
      description: _description,
      size: size,
      actions: _stateActions,
    ),
    parts: [_retry, _dismiss, _back],
  ),
  'empty state section': (
    type: StratumEmptyStateSection,
    ringInside: false,
    build: (size) => StratumEmptyStateSection(
      title: _title,
      description: _description,
      size: size,
      actions: _stateActions,
    ),
    parts: [_retry, _dismiss, _back],
  ),
};

const List<WidgetSize> _messageSizes = [WidgetSize.medium, WidgetSize.small];

/// The control a [focusedPart] name stands for.
Finder _control(String part) => switch (part) {
  _link => find.byType(StratumLinkText),
  _close => find.byType(StratumModalCloseButton),
  _ => find.widgetWithText(StratumButton, part),
};

/// The color and the bounds of the ring the [control] paints, the last
/// `drawDRRect` under its focus border.
({Color color, Rect bounds}) _ring(WidgetTester tester, Finder control) {
  final border = find
      .descendant(of: control, matching: find.byType(StratumFocusBorder))
      .first;
  late RRect ring;
  late Color color;
  expect(
    tester.renderObject(border),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        ring = arguments.first! as RRect;
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  final origin = tester
      .renderObject<RenderBox>(border)
      .localToGlobal(Offset.zero);
  return (color: color, bounds: ring.outerRect.shift(origin));
}

Future<void> _onMacOs(Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  for (final MapEntry(key: name, value: widget) in {
    ..._messages,
    ..._states,
  }.entries) {
    group(name, () {
      for (final part in widget.parts) {
        testWidgets('keyboard and focus: Tab shows the focus ring of $part', (
          tester,
        ) async {
          await tester.pumpWidget(keyboardHost(widget.build(null)));
          final idle = _ring(tester, _control(part));

          await tabUntil(tester, part);
          await tester.pumpAndSettle();
          final focused = _ring(tester, _control(part));

          expect(focused.color, isNot(isSameColorAs(idle.color)));
          if (widget.ringInside) {
            final bounds = tester.getRect(find.byType(widget.type));
            expect(
              bounds.expandToInclude(focused.bounds),
              bounds,
              reason: 'ring ${focused.bounds} in widget $bounds',
            );
          }
        });
      }
    });
  }

  for (final MapEntry(key: name, value: widget) in _messages.entries) {
    group(name, () {
      for (final size in _messageSizes) {
        testWidgets('target size: the link and the action buttons meet the '
            'platform size: ${size.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(widget.build(size)));

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          handle.dispose();
        });
      }

      testWidgets('mouse cursor: the link shows the click cursor and an '
          'action button the cursor of a plain tap surface on a native '
          'desktop', (tester) async {
        await _onMacOs(() async {
          final plain = await plainInkWellCursor(tester, themedHost);
          await tester.pumpWidget(
            themedHost(withCursorSentinel(widget.build(null))),
          );

          expect(
            await cursorAt(tester, tester.getCenter(_control(_link))),
            SystemMouseCursors.click,
          );
          for (final part in [_retry, _dismiss]) {
            expect(
              await cursorAt(tester, tester.getCenter(_control(part))),
              plain,
              reason: part,
            );
          }
        });
      });
    });
  }
}
