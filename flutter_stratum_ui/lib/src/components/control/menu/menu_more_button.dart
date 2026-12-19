import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

/// The side of the drawn button.
const double menuMoreButtonSide = 24;

/// A three-dot icon button that opens [popover] beside itself.
///
/// The drawn button is [menuMoreButtonSide] square; its tap area grows past it
/// to the platform minimum through the icon button's tap surface. Enter, Space,
/// and a tap open the popover and Esc closes it with focus back on the button.
/// Outside a menu row Down Arrow opens it as well; with [inMenuRow] Down Arrow
/// stays with the list around it, and the button takes no Tab stop, so Right
/// Arrow on the row is its one key path.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class MenuMoreButton extends StatefulWidget {
  const new({
    super.key,
    required this.popover,
    required this.semanticLabel,
    this.inMenuRow = false,
    this.controller,
    this.focusNode,
  });

  /// What the popover shows.
  final Widget popover;

  /// The button's screen-reader name; names the popover's region too.
  final String semanticLabel;

  /// Whether the button sits on a menu row, whose list owns Down Arrow and
  /// the Tab order.
  final bool inMenuRow;

  /// Opens and closes the popover from code; null uses one the button owns.
  final StratumOverlayController? controller;

  /// The button's focus node, so a row can move focus to it; null uses one
  /// the button owns.
  final FocusNode? focusNode;

  @override
  State<MenuMoreButton> createState() => _MenuMoreButtonState();
}

class _MenuMoreButtonState extends State<MenuMoreButton> {
  StratumOverlayController? _ownedController;
  FocusNode? _ownedNode;

  StratumOverlayController get _controller =>
      widget.controller ?? (_ownedController ??= StratumOverlayController());

  FocusNode get _node =>
      widget.focusNode ??
      (_ownedNode ??= FocusNode(
        debugLabel: 'MenuMoreButton',
        skipTraversal: widget.inMenuRow,
      ));

  @override
  void didUpdateWidget(MenuMoreButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _ownedController;
    if (widget.controller != null && controller != null) {
      _ownedController = null;
      _retire(controller.dispose);
    }
    final node = _ownedNode;
    final isNodeStale =
        widget.focusNode != null || oldWidget.inMenuRow != widget.inMenuRow;
    if (isNodeStale && node != null) {
      _ownedNode = null;
      _retire(node.dispose);
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    _ownedNode?.dispose();
    super.dispose();
  }

  /// Runs [dispose] once this frame has built the children that drop the
  /// object, which would still listen to it now.
  static void _retire(VoidCallback dispose) {
    WidgetsBinding.instance.addPostFrameCallback((_) => dispose());
  }

  static void _noPress() {}

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final isModified =
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        keyboard.isShiftPressed;
    final isOpenKey =
        !widget.inMenuRow && event.logicalKey == LogicalKeyboardKey.arrowDown;
    if (event is! KeyDownEvent || !isOpenKey || isModified) {
      return KeyEventResult.ignored;
    }
    _controller.open();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => StratumPopoverContainer(
    controller: _controller,
    triggerLabel: widget.semanticLabel,
    popover: StratumPopover(content: widget.popover),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: StratumIconButton(
        icon: PhosphorIconsRegular.dotsThree,
        semanticLabel: widget.semanticLabel,
        style: StratumButtonStyle.ghost,
        customSize: menuMoreButtonSide,
        focusNode: _node,
        onPressed: _noPress,
      ),
    ),
  );
}
