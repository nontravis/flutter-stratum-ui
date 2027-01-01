import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_back_guard.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_tap_group.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/point_menu_controller.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

/// The space between a trigger and its open menu; a menu opened at a point
/// leaves none, as it starts at the point.
const double _kMenuGap = 4;

/// Opens a floating list of [items] beside [child] on a tap, a click, Enter,
/// Space, or Down Arrow, and names [child] for a screen reader.
///
/// ## Accessibility
///
/// - [triggerLabel] is the trigger's screen-reader name, and the trigger reads
///   as expanded while the menu is open
/// - Opening moves focus to the first enabled row, passing over a disabled
///   first row
/// - Esc, an outside tap, or a route pop closes the menu with no change and
///   returns focus to the trigger; in the anchored menu Tab also closes it
///   with no change and moves focus to the next stop after the trigger, and
///   Shift+Tab returns it to the trigger
/// - While [disabled] is true a press leaves the menu closed
///
/// Below the tablet window size the rows open in a modal layout instead of
/// beside the trigger; [menuStyle] picks which. A menu with a submenu or
/// more-button row opens there too, its nested rows as pages of the same
/// sheet. In the sheet Tab and Shift+Tab never close the menu: the rows are one
/// Tab stop, so Tab moves focus on to the sheet's next stop and Shift+Tab to
/// the previous one, and a Tab back into the rows lands on the row that last
/// held focus.
class StratumPopupMenu extends StratumStatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.triggerLabel,
    required this.items,
    this.controller,
    this.menuStyle,
    this.sheetTitle,
    this.useRootNavigator = true,
    @internal this.initialFocusIndex,
    @internal this.matchesTriggerWidth = false,
    @internal this.fitsWidestRow = false,
    @internal this.listLabel,
    @internal this.busyLabel,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
  }) : assert(
         controller is! StratumPointMenuController,
         'A StratumPointMenuController opens StratumPopupMenu.atPoint.',
       ),
       _isAtPoint = false;

  /// Opens a menu of [items] at a window point, with no trigger of its own.
  ///
  /// Place it anywhere in the tree, where it takes no room, and call
  /// [StratumPointMenuController.openAt] on [controller] from a gesture
  /// callback such as a long press or a right click. The menu is placed and
  /// flipped above the point to fit the window as a trigger-anchored menu is,
  /// with its start corner at the point: top left in a left-to-right layout,
  /// top right in a right-to-left one.
  ///
  /// ## Accessibility
  ///
  /// - [label] is the menu's screen-reader name, as no trigger names it
  /// - Opening moves focus to the first enabled row; Esc, an outside tap, Tab,
  ///   Shift+Tab, or a route change closes the menu with no change and returns
  ///   focus to the widget that held it before the menu opened
  const new atPoint({
    super.key,
    required String label,
    required this.items,
    required StratumPointMenuController this.controller,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
  }) : child = const SizedBox.shrink(),
       triggerLabel = label,
       menuStyle = null,
       sheetTitle = null,
       useRootNavigator = true,
       initialFocusIndex = null,
       matchesTriggerWidth = false,
       fitsWidestRow = false,
       listLabel = null,
       busyLabel = null,
       _isAtPoint = true;

  /// The control that opens the menu.
  final Widget child;

  /// The trigger's screen-reader name.
  final String triggerLabel;

  /// The name the open list reads; null takes [triggerLabel].
  final String? listLabel;

  /// What a screen reader reads for a run of loading rows; null takes the
  /// built-in loading label.
  final String? busyLabel;

  /// The rows of the menu, top to bottom.
  final List<StratumMenuItem> items;

  /// Opens and closes the menu from code; null uses one the widget owns.
  ///
  /// Never a [StratumPointMenuController]; that opens
  /// [StratumPopupMenu.atPoint].
  final StratumOverlayController? controller;

  /// How the rows sit in a modal layout below the tablet window size: null
  /// takes the modal layout's default, a bottom sheet on a phone;
  /// [StratumMenuStyle.floating] sits 8 px in from the screen edges, at
  /// most 400 wide with those margins, centred. A tablet or wider window
  /// ignores it.
  final StratumMenuStyle? menuStyle;

  /// The title the sheet shows above the rows below the tablet window size;
  /// null shows none. A tablet or wider window shows no sheet, so no title.
  final String? sheetTitle;

  /// Whether the sheet opens on the root navigator, the default, or on the
  /// nearest one when false.
  final bool useRootNavigator;

  /// The index in [items] of the row that takes focus on opening, scrolled to
  /// the middle of the list; null takes the first row that takes focus.
  final int? initialFocusIndex;

  /// Whether the list is as wide as [child] and builds only the rows near its
  /// viewport, so a long list opens at once; false hugs the rows.
  final bool matchesTriggerWidth;

  /// Whether the list builds only the rows near its viewport and is as wide
  /// as its widest row, at least the menu minimum, so a long list opens at
  /// once; false hugs the rows by laying every one out. Ignored with
  /// [matchesTriggerWidth].
  final bool fitsWidestRow;

  final bool _isAtPoint;

  @override
  State<StratumPopupMenu> createState() => _StratumPopupMenuState();
}

class _StratumPopupMenuState extends State<StratumPopupMenu> {
  StratumOverlayController? _ownedController;
  final TriggerClaim _claim = TriggerClaim();
  final FocusNode _triggerNode = FocusNode(
    debugLabel: 'StratumPopupMenu trigger',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusScopeNode _menuNode = FocusScopeNode(
    debugLabel: 'StratumPopupMenu menu',
    skipTraversal: true,
  );
  final Object _tapGroup = Object();
  FocusNode? _returnFocus;
  late final OverlayBackGuard _backGuard = OverlayBackGuard(
    controller: _controller,
    onBack: _close,
  );
  bool _isDisabledAbove = false;
  bool _wasOpen = false;
  bool _isListeningForKeys = false;

  /// The open menu's sheet, null while its rows show beside the trigger;
  /// decided once per opening, so a resize while open changes nothing. It
  /// stays set from the push until the route completes.
  _MenuSheet? _sheet;

  /// How many times the menu has opened, so each opening draws a fresh list
  /// that takes its initial focus again, even over a list still fading out.
  int _openCount = 0;

  /// The activation key pressed while focus sat in the trigger, whose release
  /// toggles the menu; null while none is down.
  PhysicalKeyboardKey? _activationKey;

  StratumOverlayController get _controller =>
      widget.controller ?? (_ownedController ??= StratumOverlayController());

  @override
  void initState() {
    super.initState();
    _wasOpen = _controller.isOpen;
    _backGuard.isBlocking = _wasOpen;
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _backGuard.attach(context);
    _isDisabledAbove = StratumDisabledScope.of(context);
    _closeWhenDisabled();
  }

  /// Whether the menu takes no input: its own `disabled`, or a disabled
  /// component above it.
  bool get _isDisabled => widget.disabled || _isDisabledAbove;

  void _closeWhenDisabled() {
    if (!_isDisabled || !_controller.isOpen) return;
    // The build may be running, so the menu closes after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isDisabled) _controller.close();
    });
  }

  @override
  void didUpdateWidget(StratumPopupMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final old = oldWidget.controller ?? _ownedController;
      old?.removeListener(_onControllerChanged);
      _controller.addListener(_onControllerChanged);
      _backGuard.controller = _controller;
      // A build may be running, so a menu already open opens after it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onControllerChanged();
      });
    }
    _closeWhenDisabled();
    _rebuildSheetAfterFrame();
  }

  /// The sheet's rows build again once this frame's build is over, as the
  /// route sits in another subtree that this build may not mark dirty.
  void _rebuildSheetAfterFrame() {
    final sheet = _sheet;
    if (sheet == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => sheet.rebuild());
  }

  @override
  void dispose() {
    if (_isListeningForKeys) {
      FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    }
    _controller.removeListener(_onControllerChanged);
    _backGuard.dispose();
    _ownedController?.dispose();
    _claim.dispose();
    _triggerNode.dispose();
    _closeSheetAfterFrame();
    _menuNode.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final isOpen = _controller.isOpen;
    _backGuard.isBlocking = isOpen;
    if (isOpen == _wasOpen) return;
    _wasOpen = isOpen;
    if (isOpen) {
      _openCount++;
      // The point moves with each opening, so the overlay builds again.
      if (widget._isAtPoint) setState(() {});
      _returnFocus = widget._isAtPoint
          ? _focusedOutsideMenu()
          : _focusedInTrigger();
      _openSheetWhenNarrow();
      _moveFocusIn();
    } else {
      _sheet?.close();
      _restoreFocus();
      _returnFocus = null;
    }
  }

  /// Shows the rows in a sheet when the window is narrower than a tablet;
  /// otherwise, or for a menu opened at a point, the overlay shows them
  /// anchored.
  void _openSheetWhenNarrow() {
    final isAnchored = showsMenuAnchored(
      context.windowSize,
      isAtPoint: widget._isAtPoint,
    );
    if (isAnchored) return;
    final sheet = _MenuSheet();
    final shown = showMenuSheet(
      context,
      style: modalStyleFor(widget.menuStyle),
      title: widget.sheetTitle,
      useRootNavigator: widget.useRootNavigator,
      semanticsLabel: widget.listLabel ?? widget.triggerLabel,
      themeMode: widget.themeMode,
      builder: (_, listPadding) => _MenuSheetRows(
        sheet: sheet,
        listPadding: listPadding,
        builder: _buildSheetRows,
      ),
    );
    _sheet = sheet;
    _watchRoute(sheet);
    unawaited(
      shown.whenComplete(() {
        if (!identical(_sheet, sheet)) return;
        // The focus check of the closing reads this sheet's scope.
        if (mounted) _controller.close();
        _sheet = null;
      }),
    );
  }

  /// Learns the route just pushed, and disposes the sheet at the route's end
  /// when its rows never built to do it.
  void _watchRoute(_MenuSheet sheet) {
    // The route the push made is the top one; popUntil stops there at once.
    ModalRoute<Object?>? pushed;
    Navigator.of(context, rootNavigator: widget.useRootNavigator).popUntil((
      route,
    ) {
      if (route is ModalRoute<Object?>) pushed = route;
      return true;
    });
    final route = pushed;
    sheet.route = route;
    if (route == null) return;
    unawaited(
      route.completed.whenComplete(() {
        if (!sheet.hasRows) sheet.dispose();
      }),
    );
  }

  /// Closes the sheet once this frame is over, for a menu leaving the tree.
  void _closeSheetAfterFrame() {
    final sheet = _sheet;
    if (sheet == null) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => sheet.close())
      ..ensureVisualUpdate();
  }

  bool get _isLazy => widget.matchesTriggerWidth || widget.fitsWidestRow;

  /// The sheet's list.
  Widget _buildSheetRows(_MenuSheet sheet, EdgeInsets listPadding) => MenuList(
    items: widget.items,
    size: sheet.size,
    scopeNode: sheet.node,
    semanticLabel: widget.listLabel ?? widget.triggerLabel,
    busyLabel: widget.busyLabel,
    onClose: _close,
    initialFocusIndex: widget.initialFocusIndex,
    isLazy: _isLazy,
    isBare: true,
    isInSheet: true,
    listPadding: listPadding,
  );

  /// The focused node when it sits in the trigger, outside the menu.
  FocusNode? _focusedInTrigger() {
    final primary = FocusManager.instance.primaryFocus;
    final isInTrigger =
        primary != null &&
        primary.ancestors.contains(_triggerNode) &&
        !_isInMenu(primary);
    return isInTrigger ? primary : null;
  }

  /// The focused node when it sits outside the menu, since a menu with no
  /// trigger takes focus back to whatever held it.
  FocusNode? _focusedOutsideMenu() {
    final primary = FocusManager.instance.primaryFocus;
    return _isInMenu(primary) ? null : primary;
  }

  /// The focus scope of the open menu: the sheet's, else the overlay's.
  FocusScopeNode get _scopeNode => _sheet?.node ?? _menuNode;

  bool _isInMenu(FocusNode? node) =>
      _sheet?.holds(node) ?? isFocusWithin(node, _menuNode);

  /// The node focus returns to: the one that held it before the menu took it,
  /// else the trigger's first focusable node.
  FocusNode? get _focusTarget {
    final left = _returnFocus;
    if (left != null && left.context != null) return left;
    return firstFocusableOutside(_triggerNode, _scopeNode);
  }

  /// Puts focus back on the trigger when it sits in the menu about to go,
  /// whichever way the menu closed.
  void _restoreFocus() {
    if (_isInMenu(FocusManager.instance.primaryFocus)) {
      _focusTarget?.requestFocus();
    }
  }

  /// Moves focus to the menu's first enabled row once the menu has been laid
  /// out.
  void _moveFocusIn() {
    // The list moves focus to its own initial row.
    if (widget.initialFocusIndex != null) return;
    focusFirstInAfterFrame(
      _scopeNode,
      isActive: () => mounted && _controller.isOpen,
    );
  }

  void _toggleByPointer(PointerDeviceKind _) => _toggle();

  /// Opens or closes the menu. It ends the Enter or Space press it overlaps,
  /// so that key's release toggles nothing a second time.
  void _toggle() {
    _activationKey = null;
    if (_isDisabled) return;
    _controller.isOpen ? _controller.close() : _controller.open();
  }

  /// Follows keys only while focus sits in the trigger or its menu, since a
  /// tap surface below handles Enter and Space itself, before a handler on the
  /// trigger's own focus node could see them.
  void _onFocusChange(bool hasFocus) {
    if (hasFocus == _isListeningForKeys) return;
    _isListeningForKeys = hasFocus;
    _activationKey = null;
    if (hasFocus) {
      FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    } else {
      FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    }
  }

  /// Toggles on the release of Enter or Space pressed in the trigger, as the
  /// trigger's own control completes its press. A chord with a modifier arms
  /// nothing. Every key passes on.
  KeyEventResult _onKey(KeyEvent event) {
    if (event.physicalKey == _activationKey) {
      if (event is KeyUpEvent) {
        _activationKey = null;
        if (!event.synthesized) _toggle();
      }
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final isActivation =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space;
    final isPressInTrigger =
        event is KeyDownEvent &&
        !event.synthesized &&
        isActivation &&
        !_isChord &&
        !_isInMenu(FocusManager.instance.primaryFocus);
    if (isPressInTrigger) _activationKey = event.physicalKey;
    return KeyEventResult.ignored;
  }

  static bool get _isChord {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  /// Opens the menu on Down Arrow from the trigger, and closes it on Tab,
  /// moving focus on from the trigger; Shift+Tab closes it and returns focus
  /// to the trigger.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final isOpen = _controller.isOpen;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
        !isOpen &&
        !_isChord &&
        !_isInMenu(FocusManager.instance.primaryFocus)) {
      _toggle();
      return KeyEventResult.handled;
    }
    return isOpen ? _leaveByTab(event) : KeyEventResult.ignored;
  }

  /// Closes the open anchored menu on Tab with no change: Tab moves focus on
  /// from the trigger, Shift+Tab returns it to the trigger.
  KeyEventResult _leaveByTab(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final isPlainTab =
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.tab &&
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed;
    if (!isPlainTab) return KeyEventResult.ignored;
    keyboard.isShiftPressed || widget._isAtPoint
        ? _controller.close()
        : _leaveForward();
    return KeyEventResult.handled;
  }

  /// Closes the menu and moves focus on from the trigger to the element after
  /// it.
  void _leaveForward() {
    final target = _focusTarget;
    _controller.close();
    if (target != null) moveFocusAfterFrame(target, isForward: true);
  }

  void _close() => _controller.close();

  void _onTapOutside(PointerDownEvent event) => _controller.close();

  Widget _buildMenu(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    // A menu opened from inside a popover counts as inside it, so a tap in
    // the menu leaves the popover open.
    final outer = PopoverTapGroup.of(context);
    final menu = PopoverTapGroup.join(
      context,
      TapRegion(
        groupId: _tapGroup,
        behavior: HitTestBehavior.translucent,
        onTapOutside: _onTapOutside,
        child: PopoverTapGroup(
          groups: [...outer, _tapGroup],
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => ExcludeFocus(
              excluding: !_controller.isOpen,
              child: MenuList(
                key: ValueKey(_openCount),
                items: widget.items,
                size: widget.resolveDefaultSize(context),
                scopeNode: _menuNode,
                semanticLabel: widget.listLabel ?? widget.triggerLabel,
                busyLabel: widget.busyLabel,
                onClose: _close,
                customWidth: widget.customWidth,
                customHeight: widget.customHeight,
                initialFocusIndex: widget.initialFocusIndex,
                isLazy: widget.matchesTriggerWidth || widget.fitsWidestRow,
                fitsWidestRow:
                    widget.fitsWidestRow && !widget.matchesTriggerWidth,
              ),
            ),
          ),
        ),
      ),
    );
    return TriggerSemanticsScope.none(child: menu);
  }

  Widget _buildTrigger(BuildContext context, Widget? child) {
    final isExpanded = _controller.isOpen;
    final onTap = _isDisabled ? null : _toggle;
    return TriggerSemanticsScope(
      label: widget.triggerLabel,
      description: null,
      isExpanded: isExpanded,
      onTap: onTap,
      onPointerTap: _toggleByPointer,
      claim: _claim,
      isTooltip: false,
      child: TriggerSemantics(
        isActive: true,
        label: widget.triggerLabel,
        description: null,
        isExpanded: isExpanded,
        onTap: onTap,
        claim: _claim,
        isDisabled: _isDisabled,
        child: child,
      ),
    );
  }

  Offset? get _point {
    final controller = widget.controller;
    return controller is StratumPointMenuController ? controller.point : null;
  }

  Widget _buildTriggerSurface() => TapRegion(
    groupId: _tapGroup,
    // A tap in the gesture arena, so a control nested in the trigger that
    // claims the press keeps it and never toggles the menu.
    child: MouseRegion(
      hitTestBehavior: HitTestBehavior.translucent,
      cursor: WidgetStateMouseCursor.adaptiveClickable,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: _toggle,
        child: ListenableBuilder(
          listenable: _controller,
          builder: _buildTrigger,
          child: PressSurface(child: widget.child),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _triggerNode,
      onFocusChange: _onFocusChange,
      onKeyEvent: _onKeyEvent,
      child: AnchoredOverlay(
        controller: _controller,
        kind: OverlayKind.menu,
        side: StratumOverlaySide.bottom,
        gap: widget._isAtPoint ? 0 : _kMenuGap,
        matchTriggerWidth: widget.matchesTriggerWidth,
        overlayBuilder: _buildMenu,
        isShownElsewhere: () => _sheet != null,
        anchorPoint: widget._isAtPoint ? _point : null,
        child: widget._isAtPoint ? widget.child : _buildTriggerSurface(),
      ),
    );
  }
}

/// One opening's sheet: the focus scope and rebuild signal its rows read, and
/// the route that shows them, which live until the route's rows are gone.
class _MenuSheet {
  new();

  /// The size the rows take in a sheet, whatever the menu's own.
  final WidgetSize size = WidgetSize.large;
  final FocusScopeNode node = FocusScopeNode(
    debugLabel: 'StratumPopupMenu sheet',
  );
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  /// The route showing the rows, known from the push.
  ModalRoute<Object?>? route;

  bool _isDisposed = false;

  /// Whether rows took the scope and signal, and so dispose them.
  bool hasRows = false;

  /// Builds the rows again from the menu's current items.
  void rebuild() {
    if (!_isDisposed) _revision.value++;
  }

  /// Whether [node] sits in the sheet: in its rows' scope, or in a page pushed
  /// over them.
  bool holds(FocusNode? node) {
    if (isFocusWithin(node, this.node)) return true;
    final context = node?.context;
    final subtree = route?.subtreeContext;
    if (context == null || subtree == null || !context.mounted) return false;
    // An ancestor walk, never `ModalRoute.of`, which would make the element
    // that holds focus depend on the route.
    var isInside = false;
    context.visitAncestorElements((ancestor) {
      isInside = identical(ancestor, subtree);
      return !isInside;
    });
    return isInside;
  }

  /// Pops the route.
  void close() {
    final shown = route;
    final navigator = shown?.navigator;
    if (shown == null || navigator == null || !shown.isActive) return;
    shown.isCurrent ? navigator.pop() : navigator.removeRoute(shown);
  }

  void dispose() {
    _isDisposed = true;
    node.dispose();
    _revision.dispose();
  }
}

/// The rows of a menu sheet. It owns the sheet's disposal, so the focus scope
/// and the rebuild signal outlive every frame the route can still build.
class _MenuSheetRows extends StatefulWidget {
  const new({
    required this.sheet,
    required this.listPadding,
    required this.builder,
  });

  final _MenuSheet sheet;
  final EdgeInsets listPadding;
  final Widget Function(_MenuSheet sheet, EdgeInsets listPadding) builder;

  @override
  State<_MenuSheetRows> createState() => _MenuSheetRowsState();
}

class _MenuSheetRowsState extends State<_MenuSheetRows> {
  @override
  void initState() {
    super.initState();
    widget.sheet.hasRows = true;
  }

  @override
  void dispose() {
    widget.sheet.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: widget.sheet._revision,
    builder: (context, _, _) =>
        widget.builder(widget.sheet, widget.listPadding),
  );
}
