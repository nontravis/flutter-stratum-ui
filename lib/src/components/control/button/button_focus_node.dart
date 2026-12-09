/// @docImport 'package:flutter_stratum_ui/src/components/control/button/button.dart';
library;

import 'package:material_ui/material_ui.dart' hide Badge;

/// The focus node the tap surface of a button below it takes, in place of one
/// of its own.
///
/// Package-internal: [StratumButton] reads the nearest scope, so a widget that
/// swaps between [StratumButton] and another tap surface keeps one node, and
/// with it the focus, across the swap.
class ButtonFocusNode extends InheritedWidget {
  const new({super.key, required this.focusNode, required super.child});

  /// The node the button's tap surface takes.
  final FocusNode focusNode;

  /// The node of the nearest scope above [context], or null when none stands.
  static FocusNode? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ButtonFocusNode>()?.focusNode;

  @override
  bool updateShouldNotify(ButtonFocusNode oldWidget) =>
      focusNode != oldWidget.focusNode;
}
