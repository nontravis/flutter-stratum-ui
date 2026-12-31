import 'dart:async';
import 'dart:collection' show Queue;
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show ValueListenable, internal, listEquals;
import 'package:flutter/gestures.dart'
    show
        GestureBinding,
        HitTestResult,
        PointerDeviceKind,
        PointerEnterEvent,
        PointerExitEvent,
        PointerRemovedEvent;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart'
    show
        HardwareKeyboard,
        KeyDownEvent,
        KeyEvent,
        KeyRepeatEvent,
        KeyUpEvent,
        LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPage, ModalPages;
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart'
    show ScrollAxisMediaConsumed, scrollAxisMediaPadding;
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_tap_group.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart'
    show focusBorderOutsideReach;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart'
    show MenuMoreButton, pushPopOnce;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart'
    show MenuSheetScope;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_surface.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The narrowest a menu whose rows draw at [step] is when the Developer sets
/// no width: the widths Figma draws at large, medium, and small; the undrawn
/// sizes take the nearest.
///
/// Internal: no barrel exports this file.
double menuMinWidth(WidgetSize step) => switch (step) {
  WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => 160,
  WidgetSize.medium => 180,
  WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => 200,
};

/// The idle time after which typed letters start a new prefix.
///
/// A full second leaves a slower typist time to finish a prefix, while a
/// deliberate pause still starts a fresh one.
const Duration menuTypeAheadReset = Duration(seconds: 1);

/// How long the pointer stays on a row before focus moves to it and its submenu
/// opens; a pointer that leaves sooner only passed over.
const Duration menuHoverRest = Duration(milliseconds: 200);

/// The arrow key that points toward the end of the text under [context].
LogicalKeyboardKey _arrowTowardEnd(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? LogicalKeyboardKey.arrowLeft
    : LogicalKeyboardKey.arrowRight;

/// The arrow key that points toward the start of the text under [context].
LogicalKeyboardKey _arrowTowardStart(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? LogicalKeyboardKey.arrowRight
    : LogicalKeyboardKey.arrowLeft;

/// Whether a modifier key is down, so an arrow key means something else.
bool get _isModified {
  final keyboard = HardwareKeyboard.instance;
  return keyboard.isControlPressed ||
      keyboard.isAltPressed ||
      keyboard.isMetaPressed ||
      keyboard.isShiftPressed;
}

/// The modifier keys; one pressed alone is no key press of a menu.
final Set<LogicalKeyboardKey> _modifiers = LogicalKeyboardKey.expandSynonyms({
  LogicalKeyboardKey.shift,
  LogicalKeyboardKey.control,
  LogicalKeyboardKey.alt,
  LogicalKeyboardKey.meta,
});

/// The rows of an open menu on their floating surface, held in one focus
/// scope.
///
/// The surface hugs its rows between [menuMinWidth] and the window edge, then
/// scrolls them inside the Stratum scrollbar once the overlay's height
/// binds; [customWidth] fixes its width instead. On iOS and Android the rows
/// and the padding take the large step at least, so a row keeps its touch
/// height.
///
/// Requesting focus on [scopeNode] lands on the first row that takes focus; a
/// disabled row takes none, so it is passed over. Arrow keys, Home, and End
/// move focus over the rows that take it, wrapping at either end; a typed
/// letter jumps to the next enabled row whose label starts with the letters
/// typed within [menuTypeAheadReset]; a pointer that rests on a row for
/// [menuHoverRest] after it moved there moves focus to it, unless the row's own
/// popover is open, or focus went into its submenu while the pointer was on the
/// row. A key pressed anywhere ends every rest, and the next one starts as the
/// pointer moves; a modifier alone ends none. On a row with a more button, the
/// arrow key toward the end of the text moves focus to the button and the one
/// toward the start moves it back; when the row has a submenu too, the arrow
/// toward the end on the button opens it. On a split row every key that reaches
/// the row lands on its control; the arrow keys that point from one side to the
/// other move focus between them, and a pointer that rests on a side moves
/// focus to that side. A group heading with a submenu is a row for every key
/// and for the pointer. Up and Down Arrow also stop on the more button of a
/// heading with no submenu, whose arrow toward the start leaves the list as a
/// row's does; focus goes there on opening only in a list with no row and no
/// text field that takes it.
///
/// A list [isInSheet] is one Tab stop of its sheet: Tab or Shift+Tab on a row
/// moves focus to the sheet's next or previous stop, and a Tab back into the
/// list lands on the row that last held focus, else the first row that takes
/// it, scrolled into view, on its control when the row is split; a text field
/// of the list counts as a row there. Its rows and fields take no Tab stop of
/// their own; its [scopeNode] is the stop, so it must not skip traversal, and
/// the list takes none while no row, field, or heading's more button takes
/// focus; focus then moves on to the sheet's next stop, and back into the list
/// once one takes it.
///
/// A [isLazy] list builds only the rows near the viewport and measures none,
/// so a long list opens at once; it takes its width from the constraints it is
/// given, never from its rows, and a key that moves focus to a row not built
/// yet scrolls to it first.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class MenuList extends StatefulWidget {
  const new({
    super.key,
    required this.items,
    required this.scopeNode,
    required this.semanticLabel,
    @internal this.initialFocusIndex,
    @internal this.isLazy = false,
    @internal this.fitsWidestRow = false,
    @internal this.busyLabel,
    @internal this.isBare = false,
    @internal this.isInSheet = false,
    @internal this.holdsStep = false,
    @internal this.listPadding = EdgeInsets.zero,
    required this.size,
    this.customWidth,
    this.customHeight,
    required this.onClose,
    this.onLeave,
  });

  /// The rows to draw, top to bottom.
  final List<StratumMenuItem> items;

  /// The size the menu is set to, before the touch step lifts it.
  final WidgetSize size;

  /// The focus scope of the list, owned by the menu that opens it.
  final FocusScopeNode scopeNode;

  /// What a screen reader reads as the menu's name: the label of the trigger
  /// that opens it, or of the submenu row.
  final String semanticLabel;

  /// A fixed width for the surface; null hugs the rows from [menuMinWidth].
  final double? customWidth;

  /// The tallest the surface grows before its rows scroll; null grows with
  /// the rows up to the overlay's height.
  final double? customHeight;

  /// Closes the menu; an action row's press runs it after the row's action.
  final VoidCallback onClose;

  /// Called when the arrow key toward the start of the text is pressed on a
  /// row, so a submenu can close itself; null leaves the key unused.
  final VoidCallback? onLeave;

  /// The index of the row that takes focus once the list is laid out, scrolled
  /// to the middle of the viewport; null leaves focus to the menu that opens
  /// the list.
  final int? initialFocusIndex;

  /// Whether the list builds its rows on demand and takes its width from its
  /// constraints.
  final bool isLazy;

  /// Whether a lazy list is as wide as its widest row, at least [menuMinWidth],
  /// where it otherwise takes the width its constraints give; [customWidth]
  /// still wins. A row that is not measured leaves the list at the minimum.
  final bool fitsWidestRow;

  /// What a screen reader reads for a run of loading rows; null takes the
  /// built-in loading label.
  final String? busyLabel;

  /// Whether the rows draw with no surface of their own, no fill, border,
  /// radius, shadow, padding, or minimum width, and stretch to the parent's
  /// width, as inside a sheet that draws its own surface. [customWidth] and
  /// [fitsWidestRow] apply to no bare list.
  final bool isBare;

  /// Whether the list shows in a modal layout's sheet, where a submenu row
  /// opens its submenu as a page of that sheet, never beside the row.
  ///
  /// A Developer's anchored menu inside their own modal layout keeps it false
  /// and its overlay submenu.
  final bool isInSheet;

  /// Whether the rows keep [size] on a touch platform, where the list would
  /// otherwise lift it to the large step; for a list whose design draws small
  /// rows on every platform.
  final bool holdsStep;

  /// The padding a list in a sheet holds inside its scroll view, which the
  /// sheet hands it in place of padding its body, so the rows at the edges
  /// keep their outside focus ring.
  final EdgeInsets listPadding;

  @override
  State<MenuList> createState() => _MenuListState();

  /// Whether a press of [item] closes the menu: an action row does, unless it
  /// opens a submenu, and so does a radio row. A checkbox or toggle row keeps
  /// it open to be flipped again. For a split row this is a press of its
  /// control; a press of its text always closes.
  static bool _closesOnPress(StratumMenuItem item) => switch (item) {
    StratumMenuItemAction(:final submenu) => submenu == null,
    StratumMenuItemRadio() => true,
    _ => false,
  };
}

class _MenuListState extends State<MenuList> {
  final List<FocusNode> _rowNodes = [];

  /// The row that last held focus, or whose more button or text side did; a Tab
  /// back into a list in a sheet lands on it.
  FocusNode? _lastHeld;

  /// The node of the more button of the row that holds [_rowNodes]' node, made
  /// when the row first draws the button and living as long as the row's node.
  final Map<FocusNode, FocusNode> _moreNodes = {};

  /// The node of the text side of the split row whose control holds
  /// [_rowNodes]' node, made when the row first splits and living as long as
  /// the row's node.
  final Map<FocusNode, FocusNode> _contentNodes = {};

  /// Opens the popover of the more button of the row that holds [_rowNodes]'
  /// node; it lives as [_moreNodes]' node does.
  final Map<FocusNode, StratumOverlayController> _morePopovers = {};
  final StringBuffer _typed = StringBuffer();
  final ScrollController _scrollController = ScrollController();
  Timer? _typedTimer;

  /// Each mouse and pen, by device; each rests on its own.
  final Map<int, _Pointer> _pointers = {};

  /// The mark of each row that takes focus, by [_rowNodes]' node. A row that
  /// stops taking focus loses its mark and gets a new one as it takes focus
  /// again, so a pointer still over it has not moved onto it.
  final Map<FocusNode, Object> _marks = {};

  /// The node of the row, or of the side of a split row, the pointer's rest
  /// focused, which draws no focus ring until a key moves focus; null once a
  /// key has.
  FocusNode? _hoverFocused;

  @override
  void initState() {
    super.initState();
    _syncRowNodes(const [], widget.items);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_trackPointer);
    HardwareKeyboard.instance.addHandler(_endRestsOnKey);
    if (widget.isInSheet) FocusManager.instance.addListener(_trackLastHeld);
    final initial = widget.initialFocusIndex;
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusStop(initial, alignment: _middle);
      });
    }
  }

  @override
  void didUpdateWidget(MenuList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final primary = FocusManager.instance.primaryFocus;
    final hadFocus = isFocusWithin(primary, widget.scopeNode);
    final held = _rowHolding(primary);
    final wasSplit = _isSplitAt(held, oldWidget.items);
    _syncRowNodes(oldWidget.items, widget.items);
    final resplit = wasSplit == _isSplitAt(held, widget.items) ? null : held;
    final isRefilled = _isWaitingForStop && _hasStop;
    final handedTo = isRefilled ? _handedTo : null;
    if (isRefilled) {
      _isWaitingForStop = false;
      _handedTo = null;
    }
    if (!hadFocus && !isRefilled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _recoverFocus(handedTo: handedTo, resplit: resplit);
    });
  }

  /// Whether the row of [items] that holds [rowNode] is split; false for a row
  /// that is not there.
  bool _isSplitAt(FocusNode? rowNode, List<StratumMenuItem> items) {
    final index = rowNode == null ? -1 : _rowNodes.indexOf(rowNode);
    return index >= 0 &&
        index < items.length &&
        MenuItemRow.isSplit(items[index]);
  }

  /// Gives focus back to a row when it fell to the scope itself: the focused
  /// row left the items, or rows first arrived in a list that had none to
  /// focus. The picked row takes it, else the first row that takes focus; a
  /// list with none in a sheet hands it on to the sheet's next stop, and takes
  /// it back from there once a row takes focus again, while focus still sits
  /// on [handedTo], the stop it was handed to.
  ///
  /// [resplit] is the focused row when it became split or whole. Its focused
  /// surface left the tree with the old look, so its control takes focus.
  void _recoverFocus({FocusNode? handedTo, FocusNode? resplit}) {
    final primary = FocusManager.instance.primaryFocus;
    final isLost = primary == null || identical(primary, widget.scopeNode);
    final isHandedOn = handedTo != null && identical(primary, handedTo);
    if (!isLost && !isHandedOn) return;
    final resplitIndex = resplit == null ? -1 : _rowNodes.indexOf(resplit);
    if (_focusable.contains(resplitIndex)) {
      if (identical(_rowHolding(_hoverFocused), resplit)) {
        setState(() => _hoverFocused = resplit);
      }
      _focusStop(resplitIndex);
      return;
    }
    final initial = widget.initialFocusIndex;
    if (initial != null && _focusable.contains(initial)) {
      _focusStop(initial, alignment: _middle);
    } else if (widget.isInSheet || _hasOnlyHeadingButtons) {
      _focusEntry();
    } else {
      _focusFirstRow();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_trackLastHeld);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_trackPointer);
    HardwareKeyboard.instance.removeHandler(_endRestsOnKey);
    _typedTimer?.cancel();
    for (final pointer in _pointers.values) {
      pointer.stop();
    }
    _scrollController.dispose();
    _rowNodes.forEach(_disposeRowNode);
    super.dispose();
  }

  /// How many times a row that is not built yet is scrolled toward, before
  /// the list gives up on it.
  static const int _maxRevealAttempts = 6;

  /// The alignment of a row scrolled to the middle of the viewport.
  static const double _middle = 0.5;

  /// Moves focus to the row at [index], or to the more button of the group
  /// heading there. A lazy list first scrolls until the row is built, then
  /// brings it into view: to [alignment] of the viewport when set, else by the
  /// least scroll in the direction of [isForward].
  void _focusStop(int index, {double? alignment, bool isForward = true}) {
    if (index < 0 || index >= _rowNodes.length) {
      _focusFirstRow();
      return;
    }
    final node = _stopNodeOf(index);
    if (!identical(node, _hoverFocused)) _focusMovedByKey();
    if (!widget.isLazy) {
      node.requestFocus();
      final rowContext = node.context;
      if (rowContext != null && rowContext.mounted) {
        _bringIntoView(rowContext, alignment: alignment);
      }
      return;
    }
    final context = node.context;
    if (context != null && context.mounted) {
      _revealAttempts = 0;
      node.requestFocus();
      _bringIntoView(context, alignment: alignment);
      return;
    }
    _scrollToward(index, alignment: alignment, isForward: isForward);
  }

  /// Scrolls the row at [rowContext] to [alignment] of the viewport when set,
  /// else by the least scroll that shows the row with its outside focus ring.
  void _bringIntoView(BuildContext rowContext, {double? alignment}) {
    if (alignment != null) {
      Scrollable.ensureVisible(
        rowContext,
        alignment: alignment,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
      return;
    }
    final row = rowContext.findRenderObject();
    if (row is! RenderBox) return;
    final reach = focusBorderOutsideReach(rowContext);
    row.showOnScreen(rect: (Offset.zero & row.size).inflate(reach));
  }

  int _revealAttempts = 0;

  /// Moves focus to the first row that takes it, for a row that is gone or
  /// cannot be reached.
  void _focusFirstRow() {
    _revealAttempts = 0;
    focusFirstInAfterFrame(widget.scopeNode, isActive: () => mounted);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Scrolls to where the row at [index] is estimated to sit, and tries
  /// [_focusStop] again once the frame has built the rows there.
  void _scrollToward(int index, {double? alignment, required bool isForward}) {
    if (_revealAttempts >= _maxRevealAttempts ||
        !_scrollController.hasClients) {
      _revealAttempts = 0;
      _focusFirstRow();
      return;
    }
    _revealAttempts++;
    final position = _scrollController.position;
    final target = _extents == null
        ? index /
              widget.items.length *
              (position.maxScrollExtent + position.viewportDimension)
        : _offsetOf(index) + _extents![index] / 2;
    position.jumpTo(
      (target - position.viewportDimension / 2).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) {
          _focusStop(index, alignment: alignment, isForward: isForward);
        }
      })
      ..ensureVisualUpdate();
  }

  void _disposeRowNode(FocusNode node) {
    _moreNodes.remove(node)?.dispose();
    _contentNodes.remove(node)?.dispose();
    _morePopovers.remove(node)?.dispose();
    _marks.remove(node);
    node.dispose();
  }

  FocusNode _moreNodeOf(FocusNode rowNode) => _moreNodes.putIfAbsent(
    rowNode,
    () => FocusNode(debugLabel: 'MenuList more button', skipTraversal: true),
  );

  FocusNode _contentNodeOf(FocusNode rowNode) => _contentNodes.putIfAbsent(
    rowNode,
    () => FocusNode(debugLabel: 'MenuList row text', skipTraversal: true),
  );

  /// Whether the more button of the row that holds [rowNode] shows its popover.
  bool _isPopoverOpen(FocusNode rowNode) =>
      _morePopovers[rowNode]?.isOpen ?? false;

  /// The node that takes focus for the row at [index]: the more button of a
  /// group heading that takes none itself, else the row.
  FocusNode _stopNodeOf(int index) {
    final node = _rowNodes[index];
    return _hasHeadingButton(widget.items[index]) ? _moreNodeOf(node) : node;
  }

  /// Whether [item] is a group heading whose more button takes focus in its
  /// place: it has the button's popover and name, and no submenu.
  static bool _hasHeadingButton(StratumMenuItem item) =>
      item is StratumMenuItemGroupHeading &&
      item.submenu == null &&
      item.morePopover != null &&
      item.moreButtonLabel != null;

  /// Whether [next] is the row [previous] was, by kind and label, so the node
  /// at its position, and with it the row's element, still belongs to it
  /// when the row starts or stops loading or takes or loses focus.
  static bool _sameRow(StratumMenuItem previous, StratumMenuItem next) =>
      previous.runtimeType == next.runtimeType &&
      _labelOf(previous) == _labelOf(next);

  /// Keeps one node per item. A row keeps the node of the first unclaimed row
  /// of the same kind and label it was, wherever that row moved; else the node
  /// at its position when the row there is still the same kind and label; else
  /// it gets a new node. The nodes left over are disposed once this frame has
  /// built the new rows, which no longer hold them.
  void _syncRowNodes(
    List<StratumMenuItem> previous,
    List<StratumMenuItem> next,
  ) {
    final old = List<FocusNode>.of(_rowNodes);
    final claimed = List<bool>.filled(old.length, false);
    final nodes = List<FocusNode?>.filled(next.length, null);
    final unclaimed = <(Type, String), Queue<int>>{};
    for (var i = 0; i < previous.length && i < old.length; i++) {
      unclaimed
          .putIfAbsent((
            previous[i].runtimeType,
            _labelOf(previous[i]),
          ), Queue.new)
          .add(i);
    }
    for (var i = 0; i < next.length; i++) {
      final queue = unclaimed[(next[i].runtimeType, _labelOf(next[i]))];
      if (queue == null || queue.isEmpty) continue;
      final from = queue.removeFirst();
      claimed[from] = true;
      nodes[i] = old[from];
    }
    for (var i = 0; i < next.length; i++) {
      final isSame =
          nodes[i] == null &&
          i < previous.length &&
          i < old.length &&
          !claimed[i] &&
          _sameRow(previous[i], next[i]);
      if (isSame) {
        claimed[i] = true;
        nodes[i] = old[i];
      }
    }
    _rowNodes
      ..clear()
      ..addAll(
        nodes.map((node) => node ?? FocusNode(debugLabel: 'MenuList row')),
      );
    final retired = [
      for (var i = 0; i < old.length; i++)
        if (!claimed[i]) old[i],
    ];
    if (retired.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      retired.forEach(_disposeRowNode);
    });
  }

  /// The row [node] belongs to: its own node, or that of its more button or its
  /// text side; null when [node] is none of these.
  FocusNode? _rowHolding(FocusNode? node) {
    if (node == null) return null;
    for (final row in _rowNodes) {
      if (identical(row, node) ||
          identical(_moreNodes[row], node) ||
          identical(_contentNodes[row], node)) {
        return row;
      }
    }
    return null;
  }

  /// Whether primary focus was in the list at the last change.
  bool _isFocusInside = false;

  /// Whether the list handed focus on to the sheet's next stop because no row
  /// or field took it, and takes it back once one does.
  bool _isWaitingForStop = false;

  /// The stop the list handed focus on to while [_isWaitingForStop]; null until
  /// focus settles there.
  FocusNode? _handedTo;

  /// Remembers the node in the list that holds primary focus, a row, whose more
  /// button and text side count as it, or a text field. A Tab that enters the
  /// list sends focus on to the row that last held it.
  void _trackLastHeld() {
    final primary = FocusManager.instance.primaryFocus;
    final wasInside = _isFocusInside;
    _isFocusInside = isFocusWithin(primary, widget.scopeNode);
    if (_isWaitingForStop && _handedTo == null && !_isFocusInside) {
      _handedTo = primary;
    }
    if (primary == null ||
        identical(primary, widget.scopeNode) ||
        !_isFocusInside) {
      return;
    }
    if (!wasInside && _isTabHeld && _returnsToHeldRow(primary)) return;
    _lastHeld = _rowHolding(primary) ?? primary;
  }

  bool get _isTabHeld => HardwareKeyboard.instance.logicalKeysPressed.contains(
    LogicalKeyboardKey.tab,
  );

  /// Scrolls to the row that last held focus once a Tab has entered the list on
  /// [entered], and moves focus there when it entered on another one or on the
  /// text side of that row; whether the list has such a row. The scope gives
  /// focus back with no scroll, and to an earlier row once the held one left
  /// the tree. A held row that no longer takes focus is forgotten.
  bool _returnsToHeldRow(FocusNode entered) {
    final held = _lastHeld;
    final index = held == null ? -1 : _rowNodes.indexOf(held);
    if (index < 0) return false;
    if (!_stops.contains(index)) {
      _lastHeld = null;
      return false;
    }
    if (!identical(_rowHolding(entered), held) ||
        identical(_contentNodes[held], entered)) {
      _focusStop(index);
    } else if (entered.context case final context? when context.mounted) {
      _bringIntoView(context);
    }
    return true;
  }

  /// Moves focus off the scope itself once it takes it, as a Tab into the list
  /// of a sheet reaches the scope first, and so does a page that focuses its
  /// first stop.
  ///
  /// An anchored list does so only to open on a heading's more button. Its
  /// scope also takes focus when a text field gives it up, and a row picked
  /// then would scroll the list away from where the EndUser is.
  void _focusStopWhenScopeFocused(bool hasFocus) {
    if (!hasFocus || !widget.scopeNode.hasPrimaryFocus) return;
    if (widget.isInSheet || _hasOnlyHeadingButtons) _focusEntry();
  }

  /// Moves focus from the scope itself to the node that last held it, a row, a
  /// group heading's more button, or a text field, else the first row that
  /// takes it, else the text field, else the first heading's more button, else
  /// on to the sheet's next stop, since the scope draws nothing. A row not
  /// built yet is scrolled to.
  void _focusEntry() {
    final held = _lastHeld;
    if (held != null &&
        !_rowNodes.contains(held) &&
        (held.context?.mounted ?? false) &&
        isFocusWithin(held, widget.scopeNode)) {
      held.requestFocus();
      return;
    }
    final rows = _focusable;
    final stops = _stops;
    final heldRow = held == null ? -1 : _rowNodes.indexOf(held);
    if (stops.contains(heldRow)) {
      _focusStop(heldRow);
    } else if (rows.isNotEmpty) {
      _focusStop(rows.first);
    } else if (_textFieldNode() case final field?) {
      field.requestFocus();
    } else if (stops.isNotEmpty) {
      _focusStop(stops.first);
    } else {
      _isWaitingForStop = true;
      _handedTo = null;
      _leaveList(isForward: true);
    }
  }

  /// The focus node of the list's text field, or null with none built.
  FocusNode? _textFieldNode() {
    FocusNode? found;
    void visit(Element element) {
      if (found != null) return;
      final field = element.widget;
      if (field is EditableText) {
        found = field.focusNode;
        return;
      }
      element.visitChildren(visit);
    }

    widget.scopeNode.context?.visitChildElements(visit);
    return found;
  }

  /// Moves focus on from the list to the sheet's next stop, or the previous
  /// one when not [isForward], so the rows count as one stop.
  void _leaveList({required bool isForward}) {
    final sheet = widget.scopeNode.enclosingScope;
    if (sheet == null) return;
    isForward ? sheet.nextFocus() : sheet.previousFocus();
  }

  /// The indexes of the rows that take focus, top to bottom.
  List<int> get _focusable => [
    for (var i = 0; i < widget.items.length; i++)
      if (MenuItemRow.takesFocus(widget.items[i], context)) i,
  ];

  /// The indexes Up and Down Arrow stop at, top to bottom: the rows that take
  /// focus and the group headings whose more button does.
  List<int> get _stops => [
    for (var i = 0; i < widget.items.length; i++)
      if (_isStop(widget.items[i])) i,
  ];

  /// Whether Up and Down Arrow stop at [item].
  bool _isStop(StratumMenuItem item) =>
      _hasHeadingButton(item) || MenuItemRow.takesFocus(item, context);

  bool get _hasTextField =>
      widget.items.any((item) => item is StratumMenuItemTextField);

  /// Whether nothing in the list takes focus but the more buttons of its group
  /// headings.
  bool get _hasOnlyHeadingButtons =>
      _focusable.isEmpty && _stops.isNotEmpty && !_hasTextField;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final step = widget.holdsStep ? widget.size : menuStepFor(widget.size);
    if (widget.isInSheet) widget.scopeNode.skipTraversal = !_hasStop;
    final isFixedWidth = !widget.isBare && widget.customWidth != null;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: _hasReadableRow ? SemanticsRole.menu : null,
      label: _hasReadableRow ? widget.semanticLabel : null,
      child: _inFieldTapRegion(_surface(theme, step, isFixedWidth)),
    );
  }

  /// [list] as part of its text field's tap region: on desktop and web a press
  /// outside that region takes focus off the field, and a press on a heading,
  /// a divider, or the padding would leave focus on nothing.
  ///
  /// The region is as large as the list, since those parts draw nothing a
  /// press can hit.
  Widget _inFieldTapRegion(Widget list) => TapRegion(
    groupId: EditableText,
    behavior: HitTestBehavior.translucent,
    child: list,
  );

  /// Whether the list has a node that takes focus: a row, a text field, or a
  /// group heading's more button.
  bool get _hasStop => _hasTextField || widget.items.any(_isStop);

  /// Whether a screen reader finds a row in the list: a divider is drawn only,
  /// a slot with no press and no name has nothing to read, and a menu with no
  /// row to read fails the framework's menu check.
  bool get _hasReadableRow => widget.items.any(
    (item) => switch (item) {
      StratumMenuItemDivider() => false,
      StratumMenuItemSlot(:final onPressed, :final semanticLabel) =>
        onPressed != null || semanticLabel != null,
      _ => true,
    },
  );

  Widget _surface(StratumTheme theme, WidgetSize step, bool isFixedWidth) {
    if (widget.isLazy) return _lazySurface(theme, step);
    if (widget.isInSheet) return _sheetSurface(step);
    if (widget.isBare) return _bareSurface(step);
    return ContainerLayout(
      scroll: const Scroll(),
      style: menuSurfaceStyle(
        context,
        theme,
        step,
        width: widget.customWidth,
        maxHeight: widget.customHeight,
        minWidth: isFixedWidth ? null : menuMinWidth(step),
      ),
      child: _scoped(
        ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          crossAxisIntrinsic: !isFixedWidth,
          children: _rows(context, step),
        ),
      ),
    );
  }

  /// The rows with no surface, stretched to the parent's width.
  Widget _bareSurface(WidgetSize step) => _scoped(
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _rows(context, step),
    ),
  );

  /// The rows of a built list in a sheet, scrolled inside the padding the sheet
  /// hands the list, in a scroll view that is no Tab stop, so the list stays
  /// the sheet's one stop on web and desktop, as for a lazy list.
  Widget _sheetSurface(WidgetSize step) => _scoped(
    ScrollAxisMediaConsumed(
      axis: Axis.vertical,
      child: CustomScrollViewLayout(
        controller: _scrollController,
        shrinkWrap: true,
        focusable: false,
        semanticChildCount: widget.items.length,
        slivers: [
          SliverPadding(
            padding: menuSheetListInsets(
              context,
              widget.listPadding,
            ).add(scrollAxisMediaPadding(context, Axis.vertical)),
            sliver: SliverToBoxAdapter(
              child: ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _rows(context, step),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// [rows] in the list's focus scope with its key handling; a list in a sheet
  /// also takes none of its nodes as a Tab stop and leaves on Tab from any of
  /// them.
  Widget _scoped(Widget rows) {
    final keyed = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      descendantsAreTraversable: !widget.isInSheet,
      onKeyEvent: _onKeyEvent,
      child: rows,
    );
    return FocusScope(
      node: widget.scopeNode,
      onFocusChange: _focusStopWhenScopeFocused,
      child: widget.isInSheet
          ? Actions(
              actions: {
                NextFocusIntent: _LeaveListAction(this, isForward: true),
                PreviousFocusIntent: _LeaveListAction(this, isForward: false),
              },
              child: keyed,
            )
          : keyed,
    );
  }

  /// The surface of a lazy list: rows built on demand inside the box, which
  /// takes its width from the constraints, so no row is measured by layout.
  Widget _lazySurface(StratumTheme theme, WidgetSize step) {
    _builtList = null;
    final isBare = widget.isBare;
    final customWidth = isBare ? null : widget.customWidth;
    final fitWidth = widget.fitsWidestRow && !isBare
        ? _fitWidthOf(theme, step)
        : null;
    final listPadding = widget.isInSheet
        ? menuSheetListInsets(context, widget.listPadding)
        : widget.listPadding;
    final style = isBare
        ? (listPadding == EdgeInsets.zero
              ? null
              : WidgetStyle(padding: listPadding))
        : menuSurfaceStyle(
            context,
            theme,
            step,
            width: customWidth ?? fitWidth,
            maxHeight: widget.customHeight,
          );
    final padding = isBare
        ? widget.listPadding.top
        : menuSurfacePadding(theme, step);
    final inset = isBare ? listPadding.horizontal : _surfaceInset(theme, step);
    return _scoped(
      LayoutBuilder(
        builder: (context, constraints) {
          _extentPadding = padding;
          final width = customWidth ?? fitWidth;
          final isMeasuredAgain = _refreshExtents(
            context,
            step,
            (width == null
                    ? constraints.maxWidth
                    : math.min(width, constraints.maxWidth)) -
                inset,
          );
          final built = _builtList;
          if (built != null && !isMeasuredAgain) return built;
          final extents = _extents;
          return _builtList = ListViewLayout.builder(
            controller: _scrollController,
            shrinkWrap: true,
            focusable: false,
            itemExtentBuilder: extents == null
                ? null
                : (index, dimensions) => extents[index],
            itemCount: widget.items.length,
            itemBuilder: (context, index) =>
                _row(context, widget.items[index], index, step),
            style: style,
          );
        },
      ),
    );
  }

  /// The list the last build of the lazy surface made, which the surface hands
  /// back while only its height changes, so a placement that lays the list out
  /// under two heights in one frame rebuilds no row. Cleared by each build of
  /// this list.
  Widget? _builtList;

  /// What [_fitWidth] was measured from, as [_extentKeys] is for the heights.
  List<Object>? _fitKeys;
  TextScaler? _fitScaler;
  WidgetSize? _fitStep;
  double? _fitInset;
  double _fitWidth = 0;

  /// What the surface's padding and border take from a row's width.
  double _surfaceInset(StratumTheme theme, WidgetSize step) =>
      menuSurfaceInsets(context, theme, step).horizontal + 2 * theme.border.sm;

  /// The width of the whole surface for a list that fits its widest row: that
  /// row's width and the surface's padding and border, at least
  /// [menuMinWidth]. Each row is measured by its text, never laid out, and only
  /// when what it is measured from differs from the last measure.
  double _fitWidthOf(StratumTheme theme, WidgetSize step) {
    final scaler = MediaQuery.textScalerOf(context);
    final rows = [
      for (final item in widget.items)
        MenuItemRow(item: item, size: step, isInMenu: true),
    ];
    final keys = [
      if (rows.isNotEmpty) rows.first.measureThemeKey(context),
      for (final row in rows) row.measureKey(context),
    ];
    final inset = _surfaceInset(theme, step);
    if (_fitStep == step &&
        _fitInset == inset &&
        _fitScaler == scaler &&
        listEquals(_fitKeys, keys)) {
      return _fitWidth;
    }
    _fitKeys = keys;
    _fitStep = step;
    _fitInset = inset;
    _fitScaler = scaler;
    var widest = 0.0;
    for (final row in rows) {
      final width = row.measureWidth(context);
      if (width == null) {
        widest = 0;
        break;
      }
      widest = math.max(widest, width);
    }
    return _fitWidth = math.max(menuMinWidth(step), widest + inset);
  }

  /// The height of each row, or null when a row has a part that is not
  /// measured; the list then lays its rows out one after another. A list that
  /// knows its row heights scrolls to any row at once, where one that measures
  /// each row builds every row before it.
  List<double>? _extents;

  /// The distance from the start of the list to the top of the row at [index]:
  /// the list's padding and the heights of the rows before it. Only for a list
  /// with [_extents].
  double _offsetOf(int index) {
    final extents = _extents!;
    var offset = _extentPadding;
    for (var i = 0; i < index; i++) {
      offset += extents[i];
    }
    return offset;
  }

  /// The padding of the list's box, which scrolls with the rows.
  double _extentPadding = 0;

  /// What [_extents] was measured from: what each row's measure reads, and
  /// the width, size step, and text scale.
  List<Object>? _extentKeys;
  double? _extentWidth;
  WidgetSize? _extentStep;
  TextScaler? _extentScaler;

  /// Measures the rows again only when what they are measured from differs
  /// from the last measure, so the rows' builder only ever reads the result;
  /// returns whether it measured again.
  bool _refreshExtents(BuildContext context, WidgetSize step, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    final rows = [
      for (final item in widget.items)
        MenuItemRow(item: item, size: step, isInMenu: true),
    ];
    final keys = [
      if (rows.isNotEmpty) rows.first.measureThemeKey(context),
      for (final row in rows) row.measureKey(context),
    ];
    if (_extentWidth == width &&
        _extentStep == step &&
        _extentScaler == scaler &&
        listEquals(_extentKeys, keys)) {
      return false;
    }
    _extentKeys = keys;
    _extentWidth = width;
    _extentStep = step;
    _extentScaler = scaler;
    if (rows.isEmpty) {
      _extents = const [];
      return true;
    }
    final labelHeight = rows.first.labelLineHeight(context);
    final extents = <double>[];
    for (final row in rows) {
      final extent = row.measureHeight(
        context,
        width,
        labelHeight: labelHeight,
      );
      if (extent == null) {
        _extents = null;
        return true;
      }
      extents.add(extent);
    }
    _extents = extents;
    return true;
  }

  /// The rows top to bottom, all direct children, so a row keeps its element
  /// while a neighbor starts or stops loading.
  List<Widget> _rows(BuildContext context, WidgetSize step) => [
    for (var i = 0; i < widget.items.length; i++)
      _row(context, widget.items[i], i, step),
  ];

  /// Wraps a loading row so a screen reader hears each run of loading rows as
  /// one busy node, read as a loading spinner as a skeleton is: the first row
  /// of the run carries the loading label, and every loading row hides its own
  /// reading.
  Widget _row(
    BuildContext context,
    StratumMenuItem item,
    int index,
    WidgetSize step,
  ) {
    final isLoading = MenuItemRow.isLoading(item);
    final startsRun =
        isLoading &&
        (index == 0 || !MenuItemRow.isLoading(widget.items[index - 1]));
    return Semantics(
      key: ObjectKey(_rowNodes[index]),
      container: startsRun,
      role: startsRun ? SemanticsRole.loadingSpinner : null,
      label: startsRun
          ? widget.busyLabel ?? builtInLabelsOf(context).loadingLabel
          : null,
      excludeSemantics: isLoading,
      child: _rowBody(item, index, step),
    );
  }

  /// Closes the menu this list belongs to, then the sheet it shows in, which
  /// a list in a page's content leaves open otherwise.
  void _closeMenu() {
    widget.onClose();
    MenuSheetScope.maybeOf(context)?.close();
  }

  Widget _rowBody(StratumMenuItem item, int index, WidgetSize step) {
    final takesFocus = MenuItemRow.takesFocus(item, context);
    final rowNode = _rowNodes[index];
    if (takesFocus) {
      _marks.putIfAbsent(rowNode, Object.new);
    } else {
      _marks.remove(rowNode);
    }
    final more = switch (item) {
      StratumMenuItemAction(
        :final label,
        morePopover: final popover?,
        moreButtonLabel: final buttonLabel?,
      )
          when takesFocus =>
        _moreButton(index, popover, buttonLabel, pageTitle: label),
      StratumMenuItemGroupHeading(
        :final label,
        morePopover: final popover?,
        moreButtonLabel: final buttonLabel?,
      ) =>
        _moreButton(index, popover, buttonLabel, pageTitle: label),
      _ => null,
    };
    final submenu = switch (item) {
      StratumMenuItemAction(:final submenu) ||
      StratumMenuItemGroupHeading(:final submenu) when takesFocus => submenu,
      _ => null,
    };
    final isSelection = _isSelection(item);
    final row = isSelection
        ? _selectionRow(item, rowNode, step, takesFocus: takesFocus)
        : submenu == null
        ? MenuItemRow(
            item: item,
            size: step,
            onPressed: MenuList._closesOnPress(item) ? _closeMenu : null,
            focusNode: takesFocus ? rowNode : null,
            drawsFocusRing: !identical(rowNode, _hoverFocused),
            moreButton: more,
            isInMenu: true,
          )
        : _SubmenuRow(
            item: item,
            label: _labelOf(item),
            submenu: submenu,
            size: step,
            rowNode: rowNode,
            moreButton: more,
            moreNode: more == null ? null : _moreNodeOf(rowNode),
            drawsFocusRing: !identical(rowNode, _hoverFocused),
            onSubmenuFocusChange: (hasFocus) =>
                _onSubmenuFocusChanged(rowNode, hasFocus),
            onClose: widget.onClose,
            isInSheet: widget.isInSheet,
            isLazy: widget.isLazy,
            listPadding: widget.listPadding,
          );
    final tracked = MouseRegion(
      hitTestBehavior: HitTestBehavior.deferToChild,
      onEnter: (event) => _onRowEntered(rowNode, event),
      onExit: (event) => _onRowLeft(rowNode, event),
      child: row,
    );
    final onKeyEvent = more != null && takesFocus
        ? _onMoreRowKeyEvent
        : isSelection
        ? _onSelectionRowKeyEvent
        : item is StratumMenuItemTextField
        ? _onFieldKeyEvent
        : null;
    // A submenu row always sits in the Focus, so its open submenu stays when
    // the row gains or loses its more button. So does a selection row, split or
    // whole.
    if (onKeyEvent == null && submenu == null) return tracked;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) =>
          onKeyEvent?.call(index, event) ?? KeyEventResult.ignored,
      child: tracked,
    );
  }

  /// Whether [item] is a checkbox, radio, or toggle row, the kinds that can be
  /// split.
  static bool _isSelection(StratumMenuItem item) =>
      item is StratumMenuItemCheckbox ||
      item is StratumMenuItemRadio ||
      item is StratumMenuItemToggle;

  /// The checkbox, radio, or toggle row for [item].
  Widget _selectionRow(
    StratumMenuItem item,
    FocusNode rowNode,
    WidgetSize step, {
    required bool takesFocus,
  }) {
    final isSplit = MenuItemRow.isSplit(item);
    final contentNode = isSplit && takesFocus ? _contentNodeOf(rowNode) : null;
    return MenuItemRow(
      item: item,
      size: step,
      onPressed: MenuList._closesOnPress(item) ? _closeMenu : null,
      onContentPressed: isSplit ? _closeMenu : null,
      focusNode: takesFocus ? rowNode : null,
      contentFocusNode: contentNode,
      drawsFocusRing: !identical(rowNode, _hoverFocused),
      drawsContentFocusRing:
          contentNode == null || !identical(contentNode, _hoverFocused),
      isInMenu: true,
    );
  }

  /// The more button of the row at [index], which opens [popover], in a sheet
  /// as a page titled [pageTitle].
  ///
  /// Its key keeps the button, and with it the open popover, when the row gains
  /// or loses its submenu and builds as another widget.
  Widget _moreButton(
    int index,
    Widget popover,
    String semanticLabel, {
    required String pageTitle,
  }) => MenuMoreButton(
    key: GlobalObjectKey(_rowNodes[index]),
    popover: popover,
    semanticLabel: semanticLabel,
    inMenuRow: true,
    pageTitle: pageTitle,
    isInSheet: widget.isInSheet,
    controller: _morePopovers.putIfAbsent(
      _rowNodes[index],
      StratumOverlayController.new,
    ),
    focusNode: _moreNodeOf(_rowNodes[index]),
  );

  /// Moves focus between the row at [index] and its more button on the arrow
  /// keys toward the end and the start of the text.
  KeyEventResult _onMoreRowKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent || _isModified) return KeyEventResult.ignored;
    final rowNode = _rowNodes[index];
    final moreNode = _moreNodeOf(rowNode);
    final primary = FocusManager.instance.primaryFocus;
    if (identical(primary, rowNode) &&
        event.logicalKey == _arrowTowardEnd(context)) {
      _focusMovedByKey();
      moreNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (identical(primary, moreNode) &&
        event.logicalKey == _arrowTowardStart(context)) {
      _focusMovedByKey();
      rowNode.requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Moves focus between the two sides of the split row at [index] on the arrow
  /// key that points at the other side: a toggle's text lies toward the start
  /// of the text direction, any other row's toward the end.
  ///
  /// The arrow that points away stays unused here, so it still leaves a submenu
  /// or a page.
  KeyEventResult _onSelectionRowKeyEvent(int index, KeyEvent event) {
    final item = widget.items[index];
    if (!MenuItemRow.isSplit(item) || event is! KeyDownEvent || _isModified) {
      return KeyEventResult.ignored;
    }
    final towardStart = _arrowTowardStart(context);
    final towardEnd = _arrowTowardEnd(context);
    final (towardText, towardControl) = item is StratumMenuItemToggle
        ? (towardStart, towardEnd)
        : (towardEnd, towardStart);
    final rowNode = _rowNodes[index];
    final contentNode = _contentNodeOf(rowNode);
    final primary = FocusManager.instance.primaryFocus;
    if (identical(primary, rowNode) && event.logicalKey == towardText) {
      _focusMovedByKey();
      contentNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (identical(primary, contentNode) && event.logicalKey == towardControl) {
      _focusMovedByKey();
      rowNode.requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Moves focus from the text field at [index] to the row or heading's more
  /// button above or below on Up or Down Arrow, which a single-line field has
  /// no use for; Home and End stay with its caret.
  KeyEventResult _onFieldKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final isDown = event.logicalKey == LogicalKeyboardKey.arrowDown;
    if (!isDown && event.logicalKey != LogicalKeyboardKey.arrowUp) {
      return KeyEventResult.ignored;
    }
    final stops = _stops;
    if (stops.isEmpty) return KeyEventResult.ignored;
    final below = stops.where((stop) => stop > index);
    final above = stops.where((stop) => stop < index);
    final target = isDown
        ? (below.isEmpty ? stops.first : below.first)
        : (above.isEmpty ? stops.last : above.last);
    _focusMovedByKey();
    _focusStop(target, isForward: isDown);
    return KeyEventResult.handled;
  }

  /// Notes that the pointer of [event] is on the row that holds [rowNode].
  void _onRowEntered(FocusNode rowNode, PointerEnterEvent event) {
    final pointer = _pointers.putIfAbsent(event.device, _Pointer.new)
      ..row = rowNode
      ..isKeptInSubmenu = false;
    // The framework finds what came under a still pointer after a frame, and
    // what the pointer moved onto as its event arrives.
    final isStill =
        SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.postFrameCallbacks;
    if (isStill) pointer.last ??= event;
  }

  void _onRowLeft(FocusNode rowNode, PointerExitEvent event) {
    final pointer = _pointers[event.device];
    if (identical(pointer?.row, rowNode)) pointer?.row = null;
  }

  /// Follows each mouse and pen, once the rows it entered and left have
  /// reported it; a finger rests on nothing.
  void _trackPointer(PointerEvent event) {
    if (event.kind != PointerDeviceKind.mouse &&
        event.kind != PointerDeviceKind.stylus) {
      return;
    }
    if (event is PointerRemovedEvent) {
      _pointers.remove(event.device)?.stop();
      return;
    }
    final pointer = _pointers.putIfAbsent(event.device, _Pointer.new);
    final hasMoved = event.position != pointer.last?.position;
    pointer.last = event;
    if (!hasMoved) return;
    if (event.down) {
      // A drag scrolls the list as this event arrives, before the next layout.
      pointer.moveOnceLaidOut(() => _onPointerMoved(pointer));
    } else {
      _onPointerMoved(pointer);
    }
  }

  /// Starts a rest on the spot [pointer] moved onto, in place of the rest on
  /// the spot it left.
  void _onPointerMoved(_Pointer pointer) {
    final spot = _spotUnder(pointer);
    if (spot == pointer.spot) return;
    pointer.leaveSpot();
    if (spot != null) pointer.restOn(spot, onEnd: () => _endRest(pointer));
  }

  /// Ends every rest on a key press, so focus stays where the key puts it. A
  /// pointer that is on no spot rests again once it moves.
  bool _endRestsOnKey(KeyEvent event) {
    final isModifierAlone = _modifiers.contains(event.logicalKey);
    if (event is! KeyUpEvent && !isModifierAlone) {
      for (final pointer in _pointers.values) {
        pointer.stop();
      }
    }
    return false;
  }

  /// Moves focus to the row, or the side of a split row, [pointer] rested on
  /// and opens the submenu of the row, going by what is true now: the rows,
  /// focus, and what lies under the pointer can all differ from what they were
  /// as the rest began.
  ///
  /// The more button is part of its row, but a rest that began on it, or ends
  /// on it, opens no submenu.
  void _endRest(_Pointer pointer) {
    // A click on the row can have asked for focus in the submenu just before.
    FocusManager.instance.applyFocusChangesIfNeeded();
    final spot = pointer.spot;
    final now = _spotUnder(pointer);
    if (spot == null ||
        now == null ||
        !identical(_focusNodeOf(spot), _focusNodeOf(now)) ||
        _isPopoverOpen(spot.row) ||
        pointer.isKeptInSubmenu) {
      pointer.leaveSpot();
      return;
    }
    final node = _focusNodeOf(spot)..requestFocus();
    setState(() => _hoverFocused = node);
    if (_isMoreButton(spot) || _isMoreButton(now)) return;
    _submenuRowOf(spot.row)?.openBeside();
  }

  bool _isMoreButton(_RowSpot spot) =>
      identical(spot.node, _moreNodes[spot.row]);

  /// The node a rest on [spot] focuses: the row for its more button.
  FocusNode _focusNodeOf(_RowSpot spot) =>
      _isMoreButton(spot) ? spot.row : spot.node;

  /// Keeps focus in the submenu of the row that holds [rowNode], which focus
  /// went into with [hasFocus] and left without it, for each pointer on the row
  /// until that pointer leaves the row.
  void _onSubmenuFocusChanged(FocusNode rowNode, bool hasFocus) {
    for (final pointer in _pointers.values) {
      if (identical(pointer.row, rowNode)) pointer.isKeptInSubmenu = hasFocus;
    }
  }

  /// The submenu row built for [rowNode] now; null for a row with no submenu.
  _SubmenuRowState? _submenuRowOf(FocusNode rowNode) {
    final state = rowNode.context?.findAncestorStateOfType<_SubmenuRowState>();
    // A plain row of a submenu finds the row that opened that submenu.
    return identical(state?.widget.rowNode, rowNode) ? state : null;
  }

  /// The part of a row that lies under [pointer] now, with nothing on top; null
  /// on none, or on a row that takes no focus.
  _RowSpot? _spotUnder(_Pointer pointer) {
    final row = pointer.row;
    final mark = _marks[row];
    final last = pointer.last;
    if (row == null || mark == null || last == null) return null;
    final hit = HitTestResult();
    GestureBinding.instance.hitTestInView(hit, last.position, last.viewId);
    final targets = {for (final entry in hit.path) entry.target};
    for (final node in [?_moreNodes[row], ?_contentNodes[row], row]) {
      if (targets.contains(_surfaceOf(node))) return _RowSpot(row, node, mark);
    }
    return null;
  }

  /// The surface that holds [node]; null once the row dropped the node, as a
  /// blocked row does.
  RenderObject? _surfaceOf(FocusNode node) {
    final context = node.parent == null ? null : node.context;
    if (context == null || !context.mounted) return null;
    return context.findRenderObject();
  }

  /// Lets the focused row draw its ring again, once a key moves focus.
  void _focusMovedByKey() {
    if (_hoverFocused != null) setState(() => _hoverFocused = null);
  }

  /// The position in [stops] of the row holding primary focus, or whose more
  /// button or text side does; -1 when focus sits elsewhere in the menu, a text
  /// field for one.
  int _positionOfFocused(List<int> stops) {
    final held = _rowHolding(FocusManager.instance.primaryFocus);
    return held == null ? -1 : stops.indexOf(_rowNodes.indexOf(held));
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final stops = _stops;
    final at = _positionOfFocused(stops);
    if (at < 0) return KeyEventResult.ignored;
    final focused = stops[at];
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab) _focusMovedByKey();
    final onLeave = widget.onLeave;
    if (onLeave != null && key == _arrowTowardStart(context)) {
      onLeave();
      return KeyEventResult.handled;
    }
    final isSideArrow =
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight;
    // The framework would move focus from the button to a row beside it.
    if (isSideArrow && _hasHeadingButton(widget.items[focused])) {
      return KeyEventResult.handled;
    }
    final rows = _focusable;
    final target = switch (key) {
      LogicalKeyboardKey.arrowDown => stops[(at + 1) % stops.length],
      LogicalKeyboardKey.arrowUp => stops[(at - 1) % stops.length],
      LogicalKeyboardKey.home => rows.firstOrNull ?? focused,
      LogicalKeyboardKey.end => rows.lastOrNull ?? focused,
      _ => null,
    };
    if (target != null) {
      _focusStop(target, isForward: target > focused);
      return KeyEventResult.handled;
    }
    return event is KeyDownEvent
        ? _typeAhead(event.character, rows, focused)
        : KeyEventResult.ignored;
  }

  /// Adds [character] to the typed letters and moves focus to the next
  /// enabled row, from the stop at index [focused] on, whose label starts with
  /// them. The same letter typed again cycles through the rows that start with
  /// it. Space is never typed: it always presses the focused row.
  KeyEventResult _typeAhead(String? character, List<int> rows, int focused) {
    if (character == null || character.runes.length != 1) {
      return KeyEventResult.ignored;
    }
    final rune = character.runes.first;
    final isPrintable = rune >= 0x20 && rune != 0x7f;
    if (!isPrintable || character == ' ') {
      return KeyEventResult.ignored;
    }
    _typed.write(character.toLowerCase());
    _typedTimer?.cancel();
    _typedTimer = Timer(menuTypeAheadReset, _typed.clear);
    final typed = _typed.toString();
    final isRepeat = typed.split('').every((letter) => letter == typed[0]);
    final prefix = isRepeat ? typed[0] : typed;
    final from = isRepeat ? focused + 1 : focused;
    final ahead = rows.where((row) => row >= from);
    final behind = rows.where((row) => row < from);
    for (final index in ahead.followedBy(behind)) {
      final label = _labelOf(widget.items[index]);
      if (label.toLowerCase().startsWith(prefix)) {
        _focusStop(index, isForward: index > focused);
        break;
      }
    }
    return KeyEventResult.handled;
  }

  static String _labelOf(StratumMenuItem item) => switch (item) {
    StratumMenuItemAction(:final label) ||
    StratumMenuItemCheckbox(:final label) ||
    StratumMenuItemRadio(:final label) ||
    StratumMenuItemToggle(:final label) ||
    StratumMenuItemGroupHeading(:final label) => label,
    StratumMenuItemSlot(:final semanticLabel) => semanticLabel ?? '',
    _ => '',
  };
}

/// Tab or Shift+Tab on a node of a list in a sheet, a row, its more button, or
/// a text field, which leaves the list for the sheet's next or previous stop.
class _LeaveListAction extends Action<Intent> {
  new(this._list, {required this.isForward});

  final _MenuListState _list;
  final bool isForward;

  @override
  bool isEnabled(Intent intent) =>
      isFocusWithin(FocusManager.instance.primaryFocus, _list.widget.scopeNode);

  @override
  Object? invoke(Intent intent) {
    _list._leaveList(isForward: isForward);
    return null;
  }
}

/// Runs [hitTest] now, or after the scheduled frame when there is one: until
/// then a scrolled list waits for its layout, and a hit test asserts on it.
void _whenLaidOut(VoidCallback hitTest) {
  if (SchedulerBinding.instance.hasScheduledFrame) {
    SchedulerBinding.instance.addPostFrameCallback((_) => hitTest());
  } else {
    hitTest();
  }
}

/// The part of a row a pointer is on: the row, the text side of a split one, or
/// the more button.
@immutable
class _RowSpot {
  const new(this.row, this.node, this.mark);

  /// The focus node of the row.
  final FocusNode row;

  /// The focus node of the part.
  final FocusNode node;

  /// The mark the row had as the pointer moved onto it.
  final Object mark;

  @override
  bool operator ==(Object other) =>
      other is _RowSpot &&
      identical(other.node, node) &&
      identical(other.mark, mark);

  @override
  int get hashCode => Object.hash(node, mark);
}

/// A mouse or pen, and its rest on a row of a list.
class _Pointer {
  /// The last event of the pointer, which tells where it is; null until the
  /// list has met it.
  PointerEvent? last;

  /// The node of the row the pointer is on, moving or still.
  FocusNode? row;

  /// Whether focus is in the submenu of [row] and went there while the pointer
  /// was on the row, so its rests there leave focus in the submenu.
  bool isKeptInSubmenu = false;

  /// The spot the pointer moved onto and rests on. Null off the rows, on a row
  /// that came under the still pointer, and after a key press; the pointer's
  /// next move then finds its spot.
  _RowSpot? spot;

  /// The last move that waits for a layout; null once [stop] dropped it.
  Object? _waitingMove;

  /// Null once the pointer left [spot], also for a rest that ended but still
  /// waits for a layout.
  Timer? _rest;

  /// Rests on [spot]; runs [onEnd] once the pointer has stayed for
  /// [menuHoverRest], with the tree laid out.
  void restOn(_RowSpot spot, {required VoidCallback onEnd}) {
    this.spot = spot;
    late final Timer rest;
    rest = Timer(
      menuHoverRest,
      () => _whenLaidOut(() {
        if (identical(_rest, rest)) onEnd();
      }),
    );
    _rest = rest;
  }

  /// Runs [onMoved] with the tree laid out, unless [stop] or a later move comes
  /// first.
  void moveOnceLaidOut(VoidCallback onMoved) {
    final move = _waitingMove = Object();
    _whenLaidOut(() {
      if (identical(_waitingMove, move)) onMoved();
    });
  }

  void leaveSpot() {
    spot = null;
    _rest?.cancel();
    _rest = null;
  }

  /// Ends the rest and drops a move that still waits, so only the next move
  /// starts a rest.
  void stop() {
    _waitingMove = null;
    leaveSpot();
  }
}

/// A submenu row, an action row or a group heading, and the submenu it opens
/// beside itself.
///
/// The submenu is an overlay of its own, so the parent menu stays drawn and
/// Esc closes the topmost menu first. It opens once the pointer rests on the
/// row, on a tap or press of the row, or on the arrow key toward the end of the
/// text; the arrow key toward the start of the text and Esc close it with focus
/// back on the row. It stays open only while focus sits on the row or inside
/// it.
///
/// On a row with a more button, the arrow key toward the end of the text goes
/// to the button first and opens the submenu from there, with the same keys
/// back. The button's popover and the submenu never show together, and while
/// the popover is open the pointer opens no submenu. A pointer that rests on
/// the button opens no submenu either, and leaves an open one open.
///
/// In a sheet the submenu opens as a page of the sheet instead, titled with the
/// row's label, and a hover opens nothing; the arrow key toward the start of
/// the text, Esc, and Back leave the page with focus back on the row.
class _SubmenuRow extends StatefulWidget {
  const new({
    required this.item,
    required this.label,
    required this.submenu,
    required this.size,
    required this.rowNode,
    required this.moreButton,
    required this.moreNode,
    required this.drawsFocusRing,
    required this.onSubmenuFocusChange,
    required this.onClose,
    required this.isInSheet,
    required this.isLazy,
    required this.listPadding,
  });

  final StratumMenuItem item;

  /// The label of [item], which names the submenu and titles its page.
  final String label;
  final List<StratumMenuItem> submenu;
  final WidgetSize size;

  /// The focus node of the row, which the parent menu moves focus along.
  final FocusNode rowNode;

  /// The more button the row draws before its caret; null draws none.
  final Widget? moreButton;

  /// The focus node of [moreButton]; null with no button.
  final FocusNode? moreNode;

  /// Whether the row draws its focus ring; false while the pointer's rest
  /// focused it.
  final bool drawsFocusRing;

  /// Called with true as focus goes into the submenu beside the row, and with
  /// false as it leaves.
  final ValueChanged<bool> onSubmenuFocusChange;

  /// Closes the whole menu chain; a press in the submenu runs it.
  final VoidCallback onClose;

  /// Whether the submenu opens as a page of the sheet the list shows in.
  final bool isInSheet;

  /// Whether the list is lazy; a page's list is too.
  final bool isLazy;

  /// The parent list's padding rule, which a page's list follows.
  final EdgeInsets listPadding;

  @override
  State<_SubmenuRow> createState() => _SubmenuRowState();
}

class _SubmenuRowState extends State<_SubmenuRow> {
  final StratumOverlayController _controller = StratumOverlayController();
  final FocusScopeNode _submenuNode = FocusScopeNode(
    debugLabel: 'MenuList submenu',
    skipTraversal: true,
  );
  bool _wasOpen = false;

  /// Whether focus was in the submenu at the last report.
  bool _hadSubmenuFocus = false;

  /// The submenu rows an open page shows, kept current as the parent menu
  /// rebuilds with changed rows, as the anchored submenu is.
  late final ValueNotifier<List<StratumMenuItem>> _pageItems = ValueNotifier(
    widget.submenu,
  );

  /// Whether the page this row pushed is still in the stack.
  bool _isPageOpen = false;

  /// The page stack the row pushes its submenu on, set by each build: null
  /// outside a sheet, where the submenu opens as an overlay.
  ModalPages? _pages;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _submenuNode.addListener(_onSubmenuFocusChanged);
  }

  @override
  void didUpdateWidget(_SubmenuRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isPageOpen || listEquals(oldWidget.submenu, widget.submenu)) return;
    // The page sits in another subtree that this build may not mark dirty, so
    // it takes the rows once this frame's build is over.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pageItems.value = widget.submenu;
    });
  }

  @override
  void dispose() {
    _reportSubmenuFocus(false);
    _pageItems.dispose();
    FocusManager.instance.removeListener(_closeWhenFocusLeaves);
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _submenuNode.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final isOpen = _controller.isOpen;
    if (isOpen == _wasOpen) return;
    _wasOpen = isOpen;
    if (isOpen) {
      FocusManager.instance.addListener(_closeWhenFocusLeaves);
      return;
    }
    FocusManager.instance.removeListener(_closeWhenFocusLeaves);
    if (_isInSubmenu(FocusManager.instance.primaryFocus)) {
      widget.rowNode.requestFocus();
    }
  }

  /// Reports only focus that went in or left: the node also notifies as focus
  /// falls to it from a row of the submenu that was blocked or left.
  void _onSubmenuFocusChanged() => _reportSubmenuFocus(_submenuNode.hasFocus);

  void _reportSubmenuFocus(bool hasFocus) {
    if (hasFocus == _hadSubmenuFocus) return;
    _hadSubmenuFocus = hasFocus;
    widget.onSubmenuFocusChange(hasFocus);
  }

  bool _isInSubmenu(FocusNode? node) => isFocusWithin(node, _submenuNode);

  /// Closes the submenu once focus has moved to anything but the row or the
  /// submenu, as when the pointer rests on another row.
  void _closeWhenFocusLeaves() {
    final primary = FocusManager.instance.primaryFocus;
    final isInside =
        primary == null ||
        identical(primary, widget.rowNode) ||
        _isInSubmenu(primary);
    if (!isInside) _controller.close();
  }

  /// Opens the submenu beside the row with focus left on the row, which takes
  /// it first; does nothing in a sheet, where a hover opens no page.
  void openBeside() {
    if (_pages != null) return;
    FocusManager.instance.applyFocusChangesIfNeeded();
    _controller.open();
  }

  /// Opens the submenu and moves focus to its first enabled row once it has
  /// been laid out. Focus goes to the row first, as the submenu closes while
  /// focus is on the more button, and a page gives it back there on a pop.
  void _openAndEnter() {
    widget.rowNode.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
    final pages = _pages;
    if (pages != null) {
      _openPage(pages);
      return;
    }
    _controller.open();
    focusFirstInAfterFrame(
      _submenuNode,
      isActive: () => mounted && _controller.isOpen,
    );
  }

  /// Pushes the submenu on [pages].
  void _openPage(ModalPages pages) {
    _pageItems.value = widget.submenu;
    _isPageOpen = true;
    unawaited(
      pushPopOnce(
        pages,
        (leave) => ModalPage(
          title: widget.label,
          scrollBody: false,
          body: _SubmenuPage(
            items: _pageItems,
            size: widget.size,
            label: widget.label,
            isLazy: widget.isLazy,
            listPadding: widget.listPadding,
            onClose: widget.onClose,
            onLeave: leave,
          ),
        ),
      ).whenComplete(() => _isPageOpen = false),
    );
  }

  void _closeAll() {
    _controller.close();
    widget.onClose();
  }

  /// Opens the submenu on the arrow key toward the end of the text, from the
  /// more button when the row has one, else from the row; the parent menu moves
  /// focus between the two.
  ///
  /// Focus on any other node below the row sits in the open popover, whose
  /// content keeps its arrow keys.
  KeyEventResult _onRowKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _isModified) return KeyEventResult.ignored;
    final opener = widget.moreNode ?? widget.rowNode;
    if (!identical(FocusManager.instance.primaryFocus, opener) ||
        event.logicalKey != _arrowTowardEnd(context)) {
      return KeyEventResult.ignored;
    }
    _openAndEnter();
    return KeyEventResult.handled;
  }

  Widget _buildSubmenu(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) => PopoverTapGroup.join(
    context,
    ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => ExcludeFocus(
        excluding: !_controller.isOpen,
        child: MenuList(
          items: widget.submenu,
          size: widget.size,
          scopeNode: _submenuNode,
          semanticLabel: widget.label,
          onClose: _closeAll,
          onLeave: _controller.close,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    _pages = widget.isInSheet ? ModalPages.maybeOf(context) : null;
    final row = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onRowKey,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => MenuItemRow(
          item: widget.item,
          size: widget.size,
          onPressed: _openAndEnter,
          focusNode: widget.rowNode,
          drawsFocusRing: widget.drawsFocusRing,
          moreButton: widget.moreButton,
          isInMenu: true,
          isExpanded: _controller.isOpen,
        ),
      ),
    );
    if (_pages != null) return row;
    return AnchoredOverlay(
      controller: _controller,
      kind: OverlayKind.menu,
      side: StratumOverlaySide.end,
      overlayBuilder: _buildSubmenu,
      child: row,
    );
  }
}

/// The page a submenu row in a sheet pushes: the submenu's rows in a bare
/// list, in a focus scope that lives as long as the page.
///
/// A submenu row on it pushes a further page, and a pick closes the whole
/// sheet.
class _SubmenuPage extends StatefulWidget {
  const new({
    required this.items,
    required this.size,
    required this.label,
    required this.isLazy,
    required this.listPadding,
    required this.onClose,
    required this.onLeave,
  });

  final ValueListenable<List<StratumMenuItem>> items;
  final WidgetSize size;
  final String label;
  final bool isLazy;
  final EdgeInsets listPadding;
  final VoidCallback onClose;
  final VoidCallback onLeave;

  @override
  State<_SubmenuPage> createState() => _SubmenuPageState();
}

class _SubmenuPageState extends State<_SubmenuPage> {
  final FocusScopeNode _scopeNode = FocusScopeNode(
    debugLabel: 'MenuList submenu page',
  );

  @override
  void dispose() {
    _scopeNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<List<StratumMenuItem>>(
        valueListenable: widget.items,
        builder: (context, items, _) => MenuList(
          items: items,
          size: widget.size,
          scopeNode: _scopeNode,
          semanticLabel: widget.label,
          isBare: true,
          isInSheet: true,
          isLazy: widget.isLazy,
          listPadding: widget.listPadding,
          onClose: widget.onClose,
          onLeave: widget.onLeave,
        ),
      );
}
