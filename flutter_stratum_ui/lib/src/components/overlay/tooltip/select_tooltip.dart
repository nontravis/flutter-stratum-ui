import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'
    show KeyDownEvent, KeyEvent, LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The tail's width where it leaves the bar.
const double _tailWidth = 10;

/// The width of the stroke around the bar.
const double _strokeWidth = 0.5;

/// The share of the default border color the stroke keeps.
const double _strokeAlpha = 0.1;

/// The width of the list's rows.
const double _listWidth = 140;

/// The side of the touch target each row button keeps, whatever the platform.
const double _touchTarget = 48;

/// Draws the edit actions of selected text: a row of buttons beside the
/// selection, or a list below the text line under the pointer.
///
/// Also called: Text Toolbar, Selection Toolbar. Every Stratum text field and
/// selectable text opens it by itself; place it directly only in an own
/// `contextMenuBuilder`. It draws, and opens and places nothing.
///
/// ## Use when
///
/// - The EndUser selects text and needs cut, copy, paste, or select all
///
/// ## Don't use when
///
/// - The actions work on anything but text; use a popup menu instead
/// - A hint names or explains an element; use a simple or rich tooltip instead
///
/// ## Content
///
/// - The default constructor draws a button for each callback that is set, in
///   the order cut, copy, paste, select all; an unset callback draws none
/// - [StratumSelectTooltip.items] draws the items it is given, in order
/// - Without any action it draws nothing
///
/// ## Accessibility
///
/// - The row reads as a group named by [label], holding one button per action
///   named by its label, and takes no Tab stop
/// - Each button keeps a touch target at least as large as the platform's
///   touch minimum, reaching past the bar's top and bottom edges, while the
///   bar keeps its drawn height
/// - Labels grow with the text scale and the bar grows in height, and a row
///   wider than the width it is laid out in moves its extra actions to a next
///   page behind a More button named by [moreLabel]; the list never pages
/// - Moves and resizes nothing itself, so reduced motion changes nothing
class StratumSelectTooltip extends StratumStatefulWidget {
  const new({
    super.key,
    this.tailSide = StratumOverlaySide.bottom,
    this.tailOffset = 0.5,
    this.layout = StratumSelectTooltipLayout.horizontal,
    this.label,
    this.cutLabel,
    this.copyLabel,
    this.pasteLabel,
    this.selectAllLabel,
    this.moreLabel,
    super.themeMode,
    this.onCutPressed,
    this.onCopyPressed,
    this.onPastePressed,
    this.onSelectAllPressed,
    this.onDismiss,
  }) : items = null;

  /// Draws [items] in place of the four tap callbacks.
  const new items({
    super.key,
    required List<StratumSelectTooltipItem> this.items,
    this.tailSide = StratumOverlaySide.bottom,
    this.tailOffset = 0.5,
    this.layout = StratumSelectTooltipLayout.horizontal,
    this.label,
    this.cutLabel,
    this.copyLabel,
    this.pasteLabel,
    this.selectAllLabel,
    this.moreLabel,
    super.themeMode,
    this.onDismiss,
  }) : onCutPressed = null,
       onCopyPressed = null,
       onPastePressed = null,
       onSelectAllPressed = null;

  /// Cuts the selection; Cut shows only while this is set.
  final VoidCallback? onCutPressed;

  /// Copies the selection; Copy shows only while this is set.
  final VoidCallback? onCopyPressed;

  /// Pastes the clipboard text; Paste shows only while this is set.
  final VoidCallback? onPastePressed;

  /// Selects all the text; Select all shows only while this is set.
  final VoidCallback? onSelectAllPressed;

  /// The actions [StratumSelectTooltip.items] draws; null on the default
  /// constructor.
  final List<StratumSelectTooltipItem>? items;

  /// The side of the bar the tail points out of; null draws no tail.
  ///
  /// `start` and `end` follow the text direction.
  final StratumOverlaySide? tailSide;

  /// Where the tail sits along its edge, from 0 to 1.
  ///
  /// Measured from the edge's visual left on the top and bottom, and from its
  /// top on the start and end side; the tail stays clear of the corners.
  final double tailOffset;

  /// Whether the actions draw as a row or a list.
  final StratumSelectTooltipLayout layout;

  /// The name a screen reader reads for the row; null takes the built-in
  /// text actions label.
  final String? label;

  /// The Cut label; null takes the built-in label.
  final String? cutLabel;

  /// The Copy label; null takes the built-in label.
  final String? copyLabel;

  /// The Paste label; null takes the built-in label.
  final String? pasteLabel;

  /// The Select all label; null takes the built-in label.
  final String? selectAllLabel;

  /// The name of the More button; null takes the built-in label.
  final String? moreLabel;

  /// Called when the list closes itself: Escape is pressed on it, or a row
  /// ran its action.
  ///
  /// Null leaves Escape unused and a press closing nothing. The row never
  /// calls it.
  final VoidCallback? onDismiss;

  /// Puts the touch overflow above the disabled wrapper, so every box above
  /// the buttons passes a tap that lands outside the bar.
  @override
  Widget wrapOutside(Widget child) => _TouchOverflow(child: child);

  @override
  State<StratumSelectTooltip> createState() => _StratumSelectTooltipState();
}

class _StratumSelectTooltipState extends State<StratumSelectTooltip> {
  /// The focus scope of the list; made on first use, so a row holds none.
  FocusScopeNode? _listScope;

  /// How many times More was pressed; the row shows the page this counts
  /// round the pages it has.
  int _morePresses = 0;

  @override
  void didUpdateWidget(StratumSelectTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.layout != StratumSelectTooltipLayout.vertical) {
      _listScope?.dispose();
      _listScope = null;
    }
  }

  @override
  void dispose() {
    _listScope?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final actions = _actionsOf(labels);
    if (actions.isEmpty) return const SizedBox.shrink();
    return switch (widget.layout) {
      StratumSelectTooltipLayout.horizontal => _row(context, labels, actions),
      StratumSelectTooltipLayout.vertical => _list(context, labels, actions),
    };
  }

  /// The items to draw, each with the label it reads.
  List<_Action> _actionsOf(StratumLabels labels) {
    final given = widget.items;
    if (given != null) {
      return [
        for (final item in given)
          if (_labelOf(item, labels) case final label?)
            _Action(label, item.onPressed, shortcut: item.shortcut),
      ];
    }
    return [
      ?_callback(
        widget.onCutPressed,
        widget.cutLabel ?? labels.cutLabel,
        _cutShortcut,
      ),
      ?_callback(
        widget.onCopyPressed,
        widget.copyLabel ?? labels.copyLabel,
        _copyShortcut,
      ),
      ?_callback(
        widget.onPastePressed,
        widget.pasteLabel ?? labels.pasteLabel,
        _pasteShortcut,
      ),
      ?_callback(
        widget.onSelectAllPressed,
        widget.selectAllLabel ?? labels.selectAllLabel,
        _selectAllShortcut,
      ),
    ];
  }

  _Action? _callback(
    VoidCallback? onPressed,
    String label,
    StratumKeyboardShortcut Function(VoidCallback onInvoked) shortcut,
  ) => onPressed == null
      ? null
      : _Action(label, onPressed, shortcut: shortcut(onPressed));

  /// The label of [item]: its own when not empty, else its action's built-in
  /// one; null for a custom item with none, which draws nothing.
  String? _labelOf(StratumSelectTooltipItem item, StratumLabels labels) {
    final own = item.label;
    if (own != null && own.isNotEmpty) return own;
    return switch (item.action) {
      StratumSelectTooltipAction.cut => widget.cutLabel ?? labels.cutLabel,
      StratumSelectTooltipAction.copy => widget.copyLabel ?? labels.copyLabel,
      StratumSelectTooltipAction.paste =>
        widget.pasteLabel ?? labels.pasteLabel,
      StratumSelectTooltipAction.selectAll =>
        widget.selectAllLabel ?? labels.selectAllLabel,
      StratumSelectTooltipAction.custom => null,
    };
  }

  Widget _row(
    BuildContext context,
    StratumLabels labels,
    List<_Action> actions,
  ) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    // The buttons draw in the dark mode on the tooltip fill, so the dividers
    // take that mode's divider token too.
    final buttonTheme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    final bar = _bar(
      theme,
      tailSide: widget.tailSide,
      padding: theme.space.xs5,
      child: _RowPager(
        gap: theme.space.xs2,
        dividerWidth: theme.border.md,
        dividerColor: buttonTheme.color.border.defaults.normal,
        page: _morePresses,
        children: [
          for (final action in actions)
            _RowTouchTarget(
              child: StratumButton(
                label: action.label,
                style: StratumButtonStyle.ghost,
                size: WidgetSize.small,
                themeMode: ThemeMode.dark,
                onPressed: action.onPressed,
              ),
            ),
          _RowTouchTarget(
            child: StratumIconButton(
              icon: PhosphorIconsRegular.dotsThree,
              semanticLabel: widget.moreLabel ?? labels.moreLabel,
              tooltip: '',
              style: StratumButtonStyle.ghost,
              size: WidgetSize.small,
              themeMode: ThemeMode.dark,
              onPressed: () => setState(() => _morePresses++),
            ),
          ),
        ],
      ),
    );
    // The row opens from touch and takes no Tab stop. Its ghost buttons draw
    // no backdrop blur: the bar is their surface.
    // The buttons' targets reach past the bar.
    return TapTargetRoom(
      explicitChildNodes: true,
      properties: SemanticsProperties(
        label: widget.label ?? labels.textActionsLabel,
      ),
      child: ExcludeFocus(
        child: ButtonBarScope(
          tapTargetSize: TapTargetSize.shrinkWrap,
          ghostBlurs: false,
          child: bar,
        ),
      ),
    );
  }

  /// The surface both layouts draw: the tooltip fill, the stroke, the shadow,
  /// and the tail on [tailSide], around [child] inset by [padding].
  Widget _bar(
    StratumTheme theme, {
    required StratumOverlaySide? tailSide,
    required double padding,
    required Widget child,
  }) {
    final shape = OverlayBubbleBorder(
      radius: BorderRadius.circular(theme.radius.sm),
      tailWidth: _tailWidth,
      tailHeight: simpleTooltipTailHeight,
      tailSide: tailSide,
      tailOffset: widget.tailOffset,
      side: BorderSide(
        color: theme.color.border.defaults.normal.withValues(
          alpha: _strokeAlpha,
        ),
        width: _strokeWidth,
      ),
    );
    return MediaGroundEnd(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: theme.color.background.control.tooltip,
          shape: shape,
          shadows: theme.shadow.level3,
        ),
        child: ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsetsDirectional.all(padding).add(shape.dimensions),
          ),
          child: child,
        ),
      ),
    );
  }

  /// The list: menu rows on the tooltip surface with no tail. Its rows keep
  /// the small step on every platform, and it never pages; past the height it
  /// is given, its rows scroll.
  Widget _list(
    BuildContext context,
    StratumLabels labels,
    List<_Action> actions,
  ) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final isBuiltIn = widget.items == null;
    final rows = MenuList(
      items: [
        for (final action in actions)
          StratumMenuItem.action(
            label: action.label,
            shortcut: action.shortcut,
            onPressed: action.onPressed,
          ),
      ],
      scopeNode: _listScope ??= FocusScopeNode(debugLabel: 'SelectTooltip'),
      semanticLabel: widget.label ?? labels.textActionsLabel,
      size: WidgetSize.small,
      holdsStep: true,
      isBare: true,
      initialFocusIndex: 0,
      onClose: widget.onDismiss ?? _ignore,
    );
    // The default constructor's own shortcuts run while the list shows; an
    // item's shortcut is declared by a scope above, as its doc says.
    final scoped = isBuiltIn
        ? StratumShortcutScope(
            shortcuts: [for (final action in actions) ?action.shortcut],
            child: rows,
          )
        : rows;
    return GivenThemeMode(
      mode: ThemeMode.dark,
      child: _bar(
        theme,
        tailSide: null,
        padding: theme.space.xs4,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onListKey,
          child: ContainerLayout(
            style: const WidgetStyle(width: _listWidth),
            // Taller than the height it is given, the list scrolls its rows.
            child: SingleChildScrollView(child: scoped),
          ),
        ),
      ),
    );
  }

  KeyEventResult _onListKey(FocusNode node, KeyEvent event) {
    final onDismiss = widget.onDismiss;
    if (onDismiss == null ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    onDismiss();
    return KeyEventResult.handled;
  }

  static void _ignore() {}

  static StratumKeyboardShortcut _cutShortcut(VoidCallback onInvoked) =>
      _shortcutOf('selectTooltip.cut', 'X', onInvoked);

  static StratumKeyboardShortcut _copyShortcut(VoidCallback onInvoked) =>
      _shortcutOf('selectTooltip.copy', 'C', onInvoked);

  static StratumKeyboardShortcut _pasteShortcut(VoidCallback onInvoked) =>
      _shortcutOf('selectTooltip.paste', 'V', onInvoked);

  static StratumKeyboardShortcut _selectAllShortcut(VoidCallback onInvoked) =>
      _shortcutOf('selectTooltip.selectAll', 'A', onInvoked);

  static StratumKeyboardShortcut _shortcutOf(
    String id,
    String character,
    VoidCallback onInvoked,
  ) => StratumKeyboardShortcut(
    id: id,
    keys: [const StratumKey.primary(), StratumKey.character(character)],
    onInvoked: onInvoked,
  );
}

/// One drawn action: the label it reads, the press it runs, and the shortcut
/// the list shows for it.
class _Action {
  const new(this.label, this.onPressed, {this.shortcut});

  final String label;
  final VoidCallback onPressed;
  final StratumKeyboardShortcut? shortcut;
}

/// Lays out its children in a row and shows one page of them: the last child
/// is the More button, and the others are the actions.
///
/// Paints a divider as tall as the row in the middle of each space between
/// two shown children; a divider is paint only, so it takes no tap and adds
/// no semantics node.
///
/// Fills each page with actions in order while they and More stay within the
/// width the parent allows; a row whose actions all fit shows no More. An
/// action is never wider than the row, nor, on a paged row, than the room
/// beside More, so its label wraps and More stays on the bar.
class _RowPager extends MultiChildRenderObjectWidget {
  const new({
    required this.gap,
    required this.dividerWidth,
    required this.dividerColor,
    required this.page,
    required super.children,
  });

  /// The space between neighbouring children, split evenly on both sides of
  /// the divider between them.
  final double gap;

  final double dividerWidth;
  final Color dividerColor;

  /// The page to show; counts past the last page back to the first.
  final int page;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRowPager(
    gap: gap,
    dividerWidth: dividerWidth,
    dividerColor: dividerColor,
    page: page,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRowPager renderObject) {
    renderObject
      ..gap = gap
      ..dividerWidth = dividerWidth
      ..dividerColor = dividerColor
      ..page = page
      ..textDirection = Directionality.of(context);
  }
}

class _PagerParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether the child sits on the page shown.
  bool isShown = false;
}

class _RenderRowPager extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PagerParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PagerParentData> {
  new({
    required double gap,
    required double dividerWidth,
    required Color dividerColor,
    required int page,
    required TextDirection textDirection,
  }) : _gap = gap,
       _dividerWidth = dividerWidth,
       _dividerColor = dividerColor,
       _page = page,
       _textDirection = textDirection;

  double _gap;
  double _dividerWidth;
  Color _dividerColor;

  /// The dividers of the shown page, in this box's space.
  List<Rect> _dividers = const [];

  /// The run between two neighbouring children: the gap and the divider.
  double get _between => _gap + _dividerWidth;
  int _page;
  TextDirection _textDirection;

  /// The press count the shown page counts from, and how many pages the last
  /// layout had; a change of the page count restarts on page one.
  int _base = 0;
  int _pageCount = 1;

  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  set dividerWidth(double value) {
    if (value == _dividerWidth) return;
    _dividerWidth = value;
    markNeedsLayout();
  }

  set dividerColor(Color value) {
    if (value == _dividerColor) return;
    _dividerColor = value;
    markNeedsPaint();
  }

  set page(int value) {
    if (value == _page) return;
    _page = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PagerParentData) {
      child.parentData = _PagerParentData();
    }
  }

  /// The first action of each page of a paged row.
  List<int> _pageStarts(List<Size> sizes, double maxWidth) {
    final actions = sizes.length - 1;
    final moreWidth = sizes.last.width;
    final starts = [0];
    var used = moreWidth;
    var count = 0;
    for (var i = 0; i < actions; i++) {
      final cost = sizes[i].width + _between;
      if (count > 0 && used + cost > maxWidth) {
        starts.add(i);
        used = moreWidth;
        count = 0;
      }
      used += cost;
      count++;
    }
    return starts;
  }

  /// The children's sizes, measured by [measure] under the width each may
  /// take, and the indexes of the ones on the shown page, More last on a
  /// paged row.
  _Shown _shownOf(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final children = <RenderBox>[];
    visitChildren((child) => children.add(child as RenderBox));
    final actions = children.length - 1;
    final every = [for (var i = 0; i < actions; i++) i];
    List<Size> measureAll(double actionWidth) => [
      for (var i = 0; i < actions; i++)
        measure(
          children[i],
          BoxConstraints(
            maxWidth: actionWidth,
            maxHeight: constraints.maxHeight,
          ),
        ),
      measure(children.last, BoxConstraints(maxHeight: constraints.maxHeight)),
    ];
    final maxWidth = constraints.maxWidth;
    final fitting = measureAll(maxWidth);
    if (_widthOf(fitting, every) <= maxWidth) return _Shown(fitting, every, 1);
    final besideMore = math.max(0.0, maxWidth - fitting.last.width - _between);
    final sizes = measureAll(besideMore);
    final starts = _pageStarts(sizes, maxWidth);
    final index = (_page - _base) % starts.length;
    final end = index + 1 < starts.length ? starts[index + 1] : actions;
    return _Shown(sizes, [
      for (var i = starts[index]; i < end; i++) i,
      actions,
    ], starts.length);
  }

  /// The width of the children at [indexes] side by side with the gaps and
  /// dividers between them.
  double _widthOf(List<Size> sizes, List<int> indexes) =>
      indexes.fold<double>(0, (sum, i) => sum + sizes[i].width) +
      _between * math.max(0, indexes.length - 1);

  Size _sizeOf(_Shown shown) => Size(
    _widthOf(shown.sizes, shown.indexes),
    shown.indexes.fold<double>(
      0,
      (height, i) => math.max(height, shown.sizes[i].height),
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final shown = _shownOf(
      constraints,
      (child, constraints) => child.getDryLayout(constraints),
    );
    return constraints.constrain(_sizeOf(shown));
  }

  @override
  void performLayout() {
    Size measure(RenderBox child, BoxConstraints constraints) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    }

    var shown = _shownOf(constraints, measure);
    if (shown.pageCount != _pageCount) {
      _pageCount = shown.pageCount;
      _base = _page;
      shown = _shownOf(constraints, measure);
    }
    final own = constraints.constrain(_sizeOf(shown));
    size = own;
    double leftOf(double start, double width) =>
        _textDirection == TextDirection.ltr ? start : own.width - start - width;
    final dividers = <Rect>[];
    var index = 0;
    var x = 0.0;
    visitChildren((node) {
      final child = node as RenderBox;
      final data = child.parentData! as _PagerParentData
        ..isShown = shown.indexes.contains(index);
      if (data.isShown) {
        if (x > 0) {
          final start = x - _between + _gap / 2;
          dividers.add(
            Rect.fromLTWH(
              leftOf(start, _dividerWidth),
              0,
              _dividerWidth,
              own.height,
            ),
          );
        }
        final width = child.size.width;
        data.offset = Offset(
          leftOf(x, width),
          (own.height - child.size.height) / 2,
        );
        x += width + _between;
      }
      index++;
    });
    _dividers = dividers;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final divider = Paint()..color = _dividerColor;
    for (final rect in _dividers) {
      context.canvas.drawRect(rect.shift(offset), divider);
    }
    visitChildren((node) {
      final child = node as RenderBox;
      final data = child.parentData! as _PagerParentData;
      if (data.isShown) context.paintChild(child, data.offset + offset);
    });
  }

  /// Hit-tests the shown button nearest [position] whose touch target holds
  /// it, so where two targets overlap the nearer button wins.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final targets = <_RenderRowTouchTarget, Matrix4>{};
    visitChildren((node) {
      if (node is _RenderRowTouchTarget && node.isShown) {
        final offset = (node.parentData! as _PagerParentData).offset;
        targets[node] = Matrix4.translationValues(offset.dx, offset.dy, 0);
      }
    });
    return _hitNearest(result, position, targets);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    visitChildren((node) {
      final data = node.parentData! as _PagerParentData;
      if (data.isShown) visitor(node);
    });
  }
}

/// The measured children of a pager and the indexes on the shown page.
class _Shown {
  const new(this.sizes, this.indexes, this.pageCount);

  final List<Size> sizes;
  final List<int> indexes;
  final int pageCount;
}

/// Hit-tests a target of [_touchTarget] around its child, so a tap near the
/// button runs it while the bar keeps the child's drawn size.
class _RowTouchTarget extends SingleChildRenderObjectWidget {
  const new({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRowTouchTarget();
}

class _RenderRowTouchTarget extends RenderShiftedBox implements ReachesPastBox {
  new() : super(null);

  /// The hit area: the drawn size grown to the touch target, centered.
  Rect get touchRect => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: math.max(size.width, _touchTarget),
    height: math.max(size.height, _touchTarget),
  );

  @override
  Rect get semanticBounds => touchRect;

  /// Whether the button sits on the shown page of its row.
  bool get isShown {
    final data = parentData;
    return data is! _PagerParentData || data.isShown;
  }

  /// Reads the button as one node that spans the touch target.
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(constraints) ?? constraints.smallest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = child.size;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (!isShown || child == null || !touchRect.contains(position)) {
      return false;
    }
    // A tap in the target but off the drawn part runs the button as a tap at
    // its center.
    final target = size.contains(position)
        ? position
        : size.center(Offset.zero);
    return result.addWithPaintOffset(
      offset: (child.parentData! as BoxParentData).offset,
      position: target,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}

/// Passes a tap that lands outside the bar, within a button's touch target, to
/// that button.
class _TouchOverflow extends SingleChildRenderObjectWidget {
  const new({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTouchOverflow();
}

class _RenderTouchOverflow extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final targets = <_RenderRowTouchTarget, Matrix4>{};
    void visit(RenderObject node) {
      if (node is _RenderRowTouchTarget) {
        if (node.isShown) targets[node] = node.getTransformTo(this);
        return;
      }
      node.visitChildren(visit);
    }

    final child = this.child;
    if (child != null) visit(child);
    return _hitNearest(result, position, targets);
  }
}

/// Hit-tests the one of [targets], each with its transform into the space
/// of [position], whose touch target holds [position] and whose drawn button
/// lies nearest it; false when none holds it.
bool _hitNearest(
  BoxHitTestResult result,
  Offset position,
  Map<_RenderRowTouchTarget, Matrix4> targets,
) {
  _RenderRowTouchTarget? nearest;
  var nearestDistance = double.infinity;
  for (final MapEntry(key: target, value: transform) in targets.entries) {
    final inverse = Matrix4.tryInvert(transform);
    if (inverse == null) continue;
    final local = MatrixUtils.transformPoint(inverse, position);
    if (!target.touchRect.contains(local)) continue;
    final drawn = Offset.zero & target.size;
    final dx = math.max(
      0.0,
      math.max(drawn.left - local.dx, local.dx - drawn.right),
    );
    final dy = math.max(
      0.0,
      math.max(drawn.top - local.dy, local.dy - drawn.bottom),
    );
    final distance = dx * dx + dy * dy;
    if (distance < nearestDistance) {
      nearest = target;
      nearestDistance = distance;
    }
  }
  final hit = nearest;
  if (hit == null) return false;
  return result.addWithPaintTransform(
    transform: targets[hit],
    position: position,
    hitTest: (result, position) => hit.hitTest(result, position: position),
  );
}
