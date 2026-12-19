import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of the demo menu in logical px.
const double _menuWidth = 200;

/// One row of [ChatMessageMenu].
class ChatMenuItem {
  const ChatMenuItem({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// A demo menu for a message of the Chat view Playground: the view draws none,
/// so the story draws this one where the long press or the right click lands.
///
/// Fills the box it sits in, so a tap outside the menu, or Esc, closes it
/// through [onClose]; a press of an item closes it first, then runs the item.
class ChatMessageMenu extends StatelessWidget {
  const ChatMessageMenu({
    super.key,
    required this.position,
    required this.items,
    required this.onClose,
  });

  /// Where the menu's top start corner goes, in the box's own coordinates.
  final Offset position;
  final List<ChatMenuItem> items;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
    child: FocusScope(
      autofocus: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onClose,
        onSecondaryTap: onClose,
        child: CustomSingleChildLayout(
          delegate: _MenuLayout(position),
          child: _menu(),
        ),
      ),
    ),
  );

  Widget _menu() => StratumBasePopover(
    customWidth: _menuWidth,
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          StratumButton(
            label: item.label,
            style: StratumButtonStyle.ghost,
            onPressed: () {
              onClose();
              item.onPressed();
            },
          ),
      ],
    ),
  );
}

/// Puts the menu at [position], pulled back inside the box when it would
/// reach past an edge.
class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.position);

  final Offset position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    _fit(position.dx, size.width - childSize.width),
    _fit(position.dy, size.height - childSize.height),
  );

  double _fit(double at, double room) =>
      at.clamp(0.0, math.max(0.0, room)).toDouble();

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      oldDelegate.position != position;
}
