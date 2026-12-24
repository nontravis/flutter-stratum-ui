import 'dart:async';

import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPage, ModalPages;
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/stratum_popover_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart'
    show MenuSheetScope;
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The side of the drawn button.
const double menuMoreButtonSide = 24;

/// Pushes the page [build] makes on [pages], handing it a `leave` that leaves
/// that page as the Back button does, through the route's pop guards.
///
/// A `leave` does nothing once the page is no longer the shown one, so it
/// never leaves the page below or one pushed above it.
///
/// Internal: no barrel exports this file.
Future<void> pushPopOnce(
  ModalPages pages,
  ModalPage Function(VoidCallback leave) build,
) {
  late final ModalPage page;
  page = build(() => pages.leave(page));
  return pages.push<void>(page);
}

/// A three-dot icon button that opens [popover] beside itself, or as a page in
/// a sheet.
///
/// The drawn button is [menuMoreButtonSide] square; its tap area grows past it
/// to the platform minimum through the icon button's tap surface. Enter, Space,
/// and a tap open the popover and Esc closes it with focus back on the button.
/// Outside a menu row Down Arrow opens it as well; with [inMenuRow] Down Arrow
/// stays with the list around it, and the button takes no Tab stop: on an
/// action row the arrow key toward the end of the text reaches it, and on a
/// group heading Up and Down Arrow do.
///
/// With [isInSheet] the button opens [popover] as a page of the menu sheet it
/// sits in, titled [pageTitle], and the content's popover close pops that page.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class MenuMoreButton extends StatefulWidget {
  const new({
    super.key,
    required this.popover,
    required this.semanticLabel,
    this.inMenuRow = false,
    this.pageTitle,
    this.isInSheet = false,
    this.controller,
    this.focusNode,
  });

  /// What the popover shows.
  final Widget popover;

  /// The button's screen-reader name; names the popover's region too.
  final String semanticLabel;

  /// Whether the button sits on a menu row or group heading, whose list owns
  /// Down Arrow and the Tab order.
  final bool inMenuRow;

  /// The title of the page [popover] opens as in a sheet, the label of the row
  /// or group heading; null takes [semanticLabel].
  final String? pageTitle;

  /// Whether the button sits in a menu sheet, where [popover] opens as a page
  /// of that sheet, never beside the button.
  final bool isInSheet;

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

  /// The content an open page shows, kept current as the parent menu
  /// rebuilds with other content, as the anchored popover is.
  late final ValueNotifier<Widget> _pageContent = ValueNotifier(widget.popover);

  /// Whether the page this button pushed is still in the stack.
  bool _isPageOpen = false;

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
    if (_isPageOpen && !identical(oldWidget.popover, widget.popover)) {
      // The page sits in another subtree that this build may not mark dirty,
      // so it takes the content once this frame's build is over.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pageContent.value = widget.popover;
      });
    }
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
    _pageContent.dispose();
    _ownedController?.dispose();
    _ownedNode?.dispose();
    super.dispose();
  }

  /// Runs [dispose] once this frame has built the children that drop the
  /// object, which would still listen to it now.
  static void _retire(VoidCallback dispose) {
    WidgetsBinding.instance.addPostFrameCallback((_) => dispose());
  }

  /// Focuses a button in a menu row as a press opens its popover, which gives
  /// focus back to what held it: a press moves no focus by itself, and the
  /// popover looks for its trigger among Tab stops, which this button is not.
  void _focusOnPress() {
    if (widget.inMenuRow) _takeFocus();
  }

  void _takeFocus() {
    _node.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  /// Pushes the popover content on [pages], with focus on the button first so
  /// a pop gives it back there.
  void _openPage(ModalPages pages) {
    _takeFocus();
    _pageContent.value = widget.popover;
    _isPageOpen = true;
    final padding = MenuSheetScope.maybeOf(context)?.bodyPadding;
    unawaited(
      pushPopOnce(
        pages,
        (leave) => ModalPage(
          title: widget.pageTitle ?? widget.semanticLabel,
          body: ContainerLayout(
            style: padding == null ? null : WidgetStyle(padding: padding),
            child: StratumPopoverScope(
              onClose: leave,
              child: ValueListenableBuilder<Widget>(
                valueListenable: _pageContent,
                builder: (context, content, _) => content,
              ),
            ),
          ),
        ),
      ).whenComplete(() => _isPageOpen = false),
    );
  }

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

  Widget _button({required VoidCallback onPressed}) {
    final theme = StratumTheme.of(context);
    return StratumIconButton(
      icon: PhosphorIconsRegular.dotsThreeVertical,
      semanticLabel: widget.semanticLabel,
      style: StratumButtonStyle.ghost,
      customSize: menuMoreButtonSide,
      customStyle: StratumIconButtonCustomStyle(
        borderRadius: BorderRadius.circular(theme.radius.sm),
        foreground: theme.color.icon.defaults.secondary,
      ),
      focusNode: _node,
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.isInSheet ? ModalPages.maybeOf(context) : null;
    if (pages != null) {
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        child: _button(onPressed: () => _openPage(pages)),
      );
    }
    return StratumPopoverContainer(
      controller: _controller,
      triggerLabel: widget.semanticLabel,
      popover: StratumPopover(content: widget.popover),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: _button(onPressed: _focusOnPress),
      ),
    );
  }
}
