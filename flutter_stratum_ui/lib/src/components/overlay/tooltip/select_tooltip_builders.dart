import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// Builds the select tooltip of an editable field's selection.
///
/// Pass it from `EditableText.contextMenuBuilder`. A touch opens a row above
/// the selection and a secondary click a list below the text line under the
/// pointer; a primary mouse press opens nothing. Inside a Stratum field the
/// menu key and Shift+F10 open a list below the caret's line; a field of the
/// app's own binds neither. It lists the working actions, passes them through
/// the app-wide callback and then [actionsBuilder], and opens nothing when
/// none is left.
Widget selectTooltipForEditableText(
  BuildContext context,
  EditableTextState state, {
  SelectTooltipActionsBuilder? actionsBuilder,
}) => _SelectTooltipOpen(
  target: _EditableTarget(state),
  actionsBuilder: actionsBuilder,
);

/// Builds the select tooltip of a selectable region's selection.
///
/// Pass it from `SelectableRegion.contextMenuBuilder`. A region only copies
/// and selects all, and needs no input scope: it reads the last pointer press
/// of the app.
Widget selectTooltipForSelectableRegion(
  BuildContext context,
  SelectableRegionState state, {
  SelectTooltipActionsBuilder? actionsBuilder,
}) => _SelectTooltipOpen(
  target: _RegionTarget(state),
  actionsBuilder: actionsBuilder,
);

/// The actions of [state] that work now, in the order Cut, Copy, Paste,
/// Select all, whatever the platform.
///
/// Cut, Paste, and Select all report [editCause]: a tap for a row, so the
/// field keeps its touch selection handles as Flutter's own toolbar edit
/// does, and the keyboard for a list, which draws none.
List<StratumSelectTooltipItem> editableWorkingActions(
  EditableTextState state, {
  required SelectionChangedCause editCause,
}) {
  final value = state.textEditingValue;
  final selection = value.selection;
  final widget = state.widget;
  final hasSelection = selection.isValid && !selection.isCollapsed;
  final allSelected =
      selection.start == 0 && selection.end == value.text.length;
  return _items(
    // No action runs with the toolbar cause, under which Flutter hides the
    // toolbar at once and, for Copy, collapses the selection on Android; the
    // tooltip fades itself out and refocuses the field instead.
    onCut: hasSelection && !widget.readOnly && !widget.obscureText
        ? () => _thenShowExtent(state, () => state.cutSelection(editCause))
        : null,
    onCopy: hasSelection && !widget.obscureText
        ? () => state.copySelection(SelectionChangedCause.keyboard)
        : null,
    onPaste:
        !widget.readOnly &&
            state.clipboardStatus.value == ClipboardStatus.pasteable
        ? () => unawaited(_paste(state, editCause))
        : null,
    // Flutter omits its Select all on macOS and on iOS over a selection.
    onSelectAll:
        widget.enableInteractiveSelection &&
            value.text.isNotEmpty &&
            !allSelected &&
            !(widget.readOnly && widget.obscureText)
        ? () => _thenShowExtent(state, () => state.selectAll(editCause))
        : null,
  );
}

/// Runs [edit], then scrolls the caret into view after the field lays out,
/// as Flutter's own toolbar edit does.
void _thenShowExtent(EditableTextState state, VoidCallback edit) {
  edit();
  _showExtent(state);
}

/// Pastes the clipboard text into [state], reporting a failed clipboard
/// read as Flutter's own toolbar paste does.
Future<void> _paste(
  EditableTextState state,
  SelectionChangedCause cause,
) async {
  try {
    await state.pasteText(cause);
    _showExtent(state);
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'flutter_stratum_ui',
        context: ErrorDescription('while pasting from the select tooltip'),
      ),
    );
  }
}

void _showExtent(EditableTextState state) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (state.mounted) {
      state.bringIntoView(state.textEditingValue.selection.extent);
    }
  });
}

/// The actions of [state] that work now: Copy and Select all.
List<StratumSelectTooltipItem> regionWorkingActions(
  SelectableRegionState state,
) {
  final flutters = _flutterPresses(state.contextMenuButtonItems);
  final selectAll = flutters[ContextMenuButtonKind.selectAll];
  return _items(
    onCopy: flutters.containsKey(ContextMenuButtonKind.copy)
        ? () => _copyRegionSelection(state)
        : null,
    // The region reports no all-selected state, and Flutter's own region
    // toolbar lists Select all whenever there is content. On Android and iOS
    // that Select all opens a new toolbar, which the press closes again, as
    // every action closes the toolbar.
    onSelectAll: selectAll == null
        ? null
        : () {
            selectAll();
            state.hideToolbar(false);
          },
  );
}

/// What each of Flutter's own [items] does when pressed, by kind.
Map<ContextMenuButtonKind, VoidCallback> _flutterPresses(
  List<ContextMenuButtonItem> items,
) => {for (final item in items) item.kind: ?item.onPressed};

List<StratumSelectTooltipItem> _items({
  VoidCallback? onCut,
  VoidCallback? onCopy,
  VoidCallback? onPaste,
  VoidCallback? onSelectAll,
}) => [
  if (onCut != null)
    StratumSelectTooltipItem(
      action: StratumSelectTooltipAction.cut,
      onPressed: onCut,
    ),
  if (onCopy != null)
    StratumSelectTooltipItem(
      action: StratumSelectTooltipAction.copy,
      onPressed: onCopy,
    ),
  if (onPaste != null)
    StratumSelectTooltipItem(
      action: StratumSelectTooltipAction.paste,
      onPressed: onPaste,
    ),
  if (onSelectAll != null)
    StratumSelectTooltipItem(
      action: StratumSelectTooltipAction.selectAll,
      onPressed: onSelectAll,
    ),
];

/// Runs the region's own copy action, which keeps the selection; the copy
/// item of the region's menu clears it on Android, and the region exposes
/// no selected text to write to the clipboard.
void _copyRegionSelection(SelectableRegionState state) {
  final target = _regionFocusElement(state);
  assert(
    target != null,
    'The selectable region has no Focus below it to copy through.',
  );
  if (target == null) return;
  assert(
    Actions.maybeFind<CopySelectionTextIntent>(
          target,
          intent: CopySelectionTextIntent.copy,
        ) !=
        null,
    'No enabled action answers the region copy intent.',
  );
  Actions.maybeInvoke(target, CopySelectionTextIntent.copy);
}

/// The region's own `Focus`, the first one below its state, which holds the
/// region's focus node and its actions.
Element? _regionFocusElement(SelectableRegionState state) {
  Element? focus;
  void find(Element element) {
    if (focus != null) return;
    if (element.widget is Focus) {
      focus = element;
      return;
    }
    element.visitChildren(find);
  }

  (state.context as Element).visitChildren(find);
  return focus;
}

/// The text a select tooltip acts on: an editable field or a selectable
/// region.
sealed class _Target {
  const new();

  /// The context of the field or region, under any input scope around it.
  BuildContext get context;

  /// The node that holds the field's focus; null when it has none.
  FocusNode? get focusNode;

  /// The actions that work now; an edit reports [editCause].
  List<StratumSelectTooltipItem> workingActions(
    SelectionChangedCause editCause,
  );

  /// The anchors Flutter gives for this open; read once per open.
  TextSelectionToolbarAnchors readOpenAnchors();

  /// The selection's top-to-bottom line at its center, in global
  /// coordinates, as the selection stands now.
  Rect selectionLine();

  /// The caret's text line, at the caret's x, in global coordinates; null for
  /// a region, which has no caret.
  Rect? caretLine();

  /// The text line under the global point [at], at [at]'s x, in global
  /// coordinates; a zero rect at [at] when no text line lies under it.
  Rect lineAt(Offset at);

  /// The tap region group a tap must miss to count as a tap outside.
  Object get tapRegionGroup;

  /// The field's selection; null for a region, whose focus moves leave its
  /// selection alone.
  TextSelection? get selection;

  set selection(TextSelection? value);

  /// Hides the toolbar of this field or region, keeping its handles; does
  /// nothing when its toolbar is hidden or another one shows.
  void hideToolbar();
}

class _EditableTarget extends _Target {
  const new(this.state);

  final EditableTextState state;

  @override
  BuildContext get context => state.context;

  @override
  FocusNode get focusNode => state.widget.focusNode;

  @override
  List<StratumSelectTooltipItem> workingActions(
    SelectionChangedCause editCause,
  ) => editableWorkingActions(state, editCause: editCause);

  @override
  TextSelectionToolbarAnchors readOpenAnchors() => state.contextMenuAnchors;

  /// Read from the selection, never from `contextMenuAnchors`, which keeps
  /// the field's last secondary-tap point for good.
  @override
  Rect selectionLine() {
    final box = state.renderEditable;
    final heights = state.getGlyphHeights();
    final anchors = TextSelectionToolbarAnchors.fromSelection(
      renderBox: box,
      startGlyphHeight: heights.startGlyphHeight,
      endGlyphHeight: heights.endGlyphHeight,
      selectionEndpoints: box.getEndpointsForSelection(
        state.textEditingValue.selection,
      ),
    );
    return _lineOf(anchors);
  }

  @override
  Rect caretLine() => _editableLine(
    state.renderEditable,
    state.textEditingValue.selection.extent,
  );

  @override
  Rect lineAt(Offset at) {
    final box = state.renderEditable;
    final line = _editableLine(box, box.getPositionForPoint(at));
    return _lineUnder(line, at);
  }

  @override
  Object get tapRegionGroup => EditableText;

  @override
  TextSelection get selection => state.textEditingValue.selection;

  @override
  set selection(TextSelection? value) {
    if (value != null) state.widget.controller.selection = value;
  }

  @override
  void hideToolbar() => state.hideToolbar(false);
}

class _RegionTarget extends _Target {
  const new(this.state);

  final SelectableRegionState state;

  @override
  BuildContext get context => state.context;

  @override
  FocusNode? get focusNode =>
      (_regionFocusElement(state)?.widget as Focus?)?.focusNode;

  /// A region edits nothing, so [editCause] changes nothing.
  @override
  List<StratumSelectTooltipItem> workingActions(
    SelectionChangedCause editCause,
  ) => regionWorkingActions(state);

  /// The region forgets its secondary-tap point on this read.
  @override
  TextSelectionToolbarAnchors readOpenAnchors() => state.contextMenuAnchors;

  /// Read after [readOpenAnchors] consumed the secondary-tap point, so these
  /// anchors follow the selection.
  @override
  Rect selectionLine() => _lineOf(state.contextMenuAnchors);

  @override
  Rect? caretLine() => null;

  @override
  Rect lineAt(Offset at) {
    final paragraph = _paragraphAt(state.context, at);
    if (paragraph == null) return at & Size.zero;
    final local = paragraph.globalToLocal(at);
    final position = paragraph.getPositionForOffset(local);
    final top = paragraph.getOffsetForCaret(position, Rect.zero).dy;
    final height = paragraph.getFullHeightForCaret(position);
    final line = MatrixUtils.transformRect(
      paragraph.getTransformTo(null),
      Rect.fromLTWH(local.dx, top, 0, height),
    );
    return _lineUnder(line, at);
  }

  @override
  Object get tapRegionGroup => SelectableRegion;

  @override
  TextSelection? get selection => null;

  @override
  set selection(TextSelection? value) {}

  @override
  void hideToolbar() => state.hideToolbar(false);
}

/// The global rect of the text line [position] sits on in [box], at the
/// caret's x: the line height centered on the caret, as the caret centers
/// on its line.
Rect _editableLine(RenderEditable box, TextPosition position) {
  final caret = box.getLocalRectForCaret(position);
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Rect.fromCenter(
      center: Offset(caret.left, caret.center.dy),
      width: 0,
      height: box.preferredLineHeight,
    ),
  );
}

/// [line] at [at]'s x when [at] lies within its height, else a zero rect at
/// [at], since no text line lies under the point.
Rect _lineUnder(Rect line, Offset at) {
  if (at.dy < line.top || at.dy > line.bottom) return at & Size.zero;
  return Rect.fromLTRB(at.dx, line.top, at.dx, line.bottom);
}

/// The last laid-out paragraph below [context] whose box holds the global
/// point [at], null when none does.
///
/// It reads the boxes the last layout left, as hit testing during a build
/// would meet render objects that build has not laid out yet.
RenderParagraph? _paragraphAt(BuildContext context, Offset at) {
  RenderParagraph? found;
  void visit(RenderObject child) {
    // A paragraph marked for layout this frame, as a system font change marks
    // every one, asserts on a text read in debug; it is skipped, so the list
    // opens at the pointer. A release read lays its text out again instead.
    if (child is RenderParagraph && child.hasSize && !child.debugNeedsLayout) {
      final box = MatrixUtils.transformRect(
        child.getTransformTo(null),
        Offset.zero & child.size,
      );
      if (box.contains(at)) found = child;
    }
    child.visitChildren(visit);
  }

  context.findRenderObject()?.visitChildren(visit);
  return found;
}

Rect _lineOf(TextSelectionToolbarAnchors anchors) => Rect.fromPoints(
  anchors.primaryAnchor,
  anchors.secondaryAnchor ?? anchors.primaryAnchor,
);

/// The shape one open of the select tooltip takes.
sealed class _Shape {
  const new();
}

/// A row above the selection.
class _RowShape extends _Shape {
  const new();
}

/// A list below [at], in global coordinates.
class _ListShape extends _Shape {
  const new(this.at);

  final Rect at;
}

/// Nothing: a primary mouse press opened the toolbar, or Flutter showed it
/// again with no input since a secondary click opened its list.
class _NoShape extends _Shape {
  const new();
}

/// One open of the select tooltip: decides its shape from the input once,
/// then places and fades it in on every build.
class _SelectTooltipOpen extends StatefulWidget {
  const new({required this.target, required this.actionsBuilder});

  final _Target target;
  final SelectTooltipActionsBuilder? actionsBuilder;

  @override
  State<_SelectTooltipOpen> createState() => _SelectTooltipOpenState();
}

class _SelectTooltipOpenState extends State<_SelectTooltipOpen> {
  /// Turns false when the tooltip closes itself, which fades it out before
  /// the toolbar closes; Flutter's own closes remove it outright.
  final ValueNotifier<bool> _isOpen = ValueNotifier(true);

  /// Whether focus returns to the field once the fade-out ends.
  bool _refocusWhenGone = false;

  /// The actions the last build drew while open.
  List<StratumSelectTooltipItem>? _shownActions;

  late final _Shape _shape;

  /// The field's selection while the list moves focus into itself and back.
  TextSelection? _keptSelection;

  /// The field node [_keepSelection] listens to; null for a row or a region.
  FocusNode? _keepingNode;

  @override
  void initState() {
    super.initState();
    SelectTooltipInputRecord.ensureRecording();
    final target = widget.target;
    _shape = _shapeOf(target);
    _keptSelection = target.selection;
    if (_shape is _ListShape && _keptSelection != null) {
      _keepingNode = target.focusNode?..addListener(_keepSelection);
    }
    // An open that draws nothing closes the toolbar, so Flutter shows it
    // again on the next input.
    if (_shape is _NoShape) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }
  }

  /// The cause an edit from the tooltip reports, by the shape it opened in.
  SelectionChangedCause get _editCause => _shape is _RowShape
      ? SelectionChangedCause.tap
      : SelectionChangedCause.keyboard;

  @override
  void dispose() {
    _keepingNode?.removeListener(_keepSelection);
    _isOpen.dispose();
    super.dispose();
  }

  // WORKAROUND: EditableText re-applies selectAllOnFocus on every notice of
  // its focus node while it holds focus, so focus moving into the list, a
  // descendant of the field's node, or back selects all on desktop; remove
  // when Flutter skips select-all for focus moves inside the field's subtree.
  void _keepSelection() {
    final kept = _keptSelection;
    if (kept != null && widget.target.selection != kept) {
      widget.target.selection = kept;
    }
  }

  /// The shape the app's last input gives, else Flutter's anchors, which
  /// carry no selection end after a secondary click.
  ///
  /// A secondary click opens one list only: its point goes stale once the
  /// text moves, so a later open with no input between draws nothing.
  static _Shape _shapeOf(_Target target) {
    final anchors = target.readOpenAnchors();
    final input = SelectTooltipInputRecord.last;
    final isTaken = SelectTooltipInputRecord.take();
    return switch (input) {
      SelectTooltipTouch() => const _RowShape(),
      SelectTooltipPrimaryMouse() => const _NoShape(),
      SelectTooltipSecondaryClick() when isTaken => const _NoShape(),
      SelectTooltipSecondaryClick(:final position) => _ListShape(
        target.lineAt(position),
      ),
      SelectTooltipKey() => _ListShape(
        target.caretLine() ?? target.lineAt(anchors.primaryAnchor),
      ),
      null when anchors.secondaryAnchor == null => _ListShape(
        target.lineAt(anchors.primaryAnchor),
      ),
      null => const _RowShape(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final shape = _shape;
    if (shape is _NoShape) return const SizedBox.shrink();
    // While it fades out the tooltip keeps the actions it closed with, so an
    // edit its press made neither redraws nor refocuses its rows.
    final actions = _isOpen.value || _shownActions == null
        ? _shownActions = _actions(context)
        : _shownActions!;
    if (actions.isEmpty) return const SizedBox.shrink();
    final overlayContext = Overlay.of(context).context;
    final overlay = overlayContext.findRenderObject()! as RenderBox;
    // Flutter builds the toolbar in the root overlay and carries none of the
    // field's themes there, so the tooltip takes the themes that sit between
    // the field and that overlay, such as a Stratum theme set inside a route.
    final fieldThemes = InheritedTheme.capture(
      from: widget.target.context,
      to: overlayContext,
    );
    return fieldThemes.wrap(
      OverlaySafeArea(
        overlaySize: overlay.size,
        builder: (context, safeArea) => switch (shape) {
          _RowShape() => _row(overlay, safeArea, actions),
          _ListShape(:final at) => _list(overlay, safeArea, at, actions),
          _NoShape() => const SizedBox.shrink(),
        },
      ),
    );
  }

  List<StratumSelectTooltipItem> _actions(BuildContext context) {
    final target = widget.target;
    var actions = target.workingActions(_editCause);
    final appWide =
        StratumComponentDefaults.partsOf<StratumSelectTooltipDefaults>(
          target.context,
          StratumSelectTooltip,
        )?.actionsBuilder;
    if (appWide != null) actions = appWide(context, actions);
    final own = widget.actionsBuilder;
    if (own != null) actions = own(context, actions);
    return actions;
  }

  Widget _row(
    RenderBox overlay,
    Rect safeArea,
    List<StratumSelectTooltipItem> actions,
  ) => _fade(
    _PlacedTooltip(
      trigger: _toOverlay(overlay, widget.target.selectionLine()),
      safeArea: safeArea,
      preferred: StratumOverlaySide.top,
      direction: Directionality.of(widget.target.context),
      gap: simpleTooltipTailHeight,
      alignStart: false,
      builder: (context, placed) => StratumSelectTooltip.items(
        items: [for (final item in actions) _closing(item, _fadeOut)],
        tailSide: _facing(placed.side),
        tailOffset: placed.arrowOffset,
      ),
    ),
  );

  Widget _list(
    RenderBox overlay,
    Rect safeArea,
    Rect at,
    List<StratumSelectTooltipItem> actions,
  ) {
    final items = [
      for (final item in actions) _withShortcut(_closing(item, _dismiss)),
    ];
    return _fade(
      _PlacedTooltip(
        trigger: _toOverlay(overlay, at),
        safeArea: safeArea,
        preferred: StratumOverlaySide.bottom,
        direction: Directionality.of(widget.target.context),
        // The xs3 space clears the row's tail height, so the list and the row
        // sit about the same distance off the text.
        gap: StratumTheme.of(widget.target.context).space.xs3,
        alignStart: true,
        // The field's node parents the shortcut scope, not only the list, so
        // the scope sits on the list's focus path and a key shortcut runs once.
        builder: (context, placed) => Focus(
          parentNode: widget.target.focusNode,
          canRequestFocus: false,
          skipTraversal: true,
          child: StratumShortcutScope(
            shortcuts: [
              for (final item in items)
                if (item.action != StratumSelectTooltipAction.custom)
                  ?item.shortcut,
            ],
            child: StratumSelectTooltip.items(
              items: items,
              layout: StratumSelectTooltipLayout.vertical,
              tailSide: null,
              onDismiss: _dismiss,
            ),
          ),
        ),
      ),
    );
  }

  /// [child] fading in, closing the toolbar on a tap outside the text and
  /// the tooltip, which Flutter misses for a touch on Android and iOS.
  ///
  /// It wraps the placed tooltip, which spans the overlay, so its boxes pass
  /// a touch past the bar's edges on to the buttons' touch targets.
  ///
  /// It closes on the lift, so a scroll started outside hides the row as
  /// Flutter does and shows it again when the scroll ends.
  Widget _fade(Widget child) => TapRegion(
    groupId: widget.target.tapRegionGroup,
    onTapUpOutside: (_) => _close(),
    child: OverlayFade(isOpen: _isOpen, onGone: _onGone, child: child),
  );

  /// Runs [item]'s press and fades the tooltip out after it; a press during
  /// the fade-out runs nothing.
  StratumSelectTooltipItem _closing(
    StratumSelectTooltipItem item,
    VoidCallback close,
  ) => item.copyWith(
    onPressed: () {
      if (!_isOpen.value) return;
      item.onPressed();
      close();
    },
  );

  /// Fades the tooltip out, then closes the toolbar.
  void _fadeOut() => _isOpen.value = false;

  /// Fades the tooltip out, then closes the toolbar and returns focus to the
  /// field with the selection the action left.
  void _dismiss() {
    if (!_isOpen.value) return;
    _refocusWhenGone = true;
    _fadeOut();
  }

  void _onGone() {
    _close();
    if (!_refocusWhenGone) return;
    _keptSelection = widget.target.selection;
    widget.target.focusNode?.requestFocus();
  }

  /// Closes the toolbar this tooltip belongs to, never another field's.
  void _close() => widget.target.hideToolbar();
}

/// [rect], in global coordinates, in the space of [overlay].
Rect _toOverlay(RenderBox overlay, Rect rect) =>
    MatrixUtils.transformRect(overlay.getTransformTo(null)..invert(), rect);

/// The side of the bar the tail points out of, for a bar on [side] of the
/// selection.
StratumOverlaySide _facing(StratumOverlaySide side) => switch (side) {
  StratumOverlaySide.top => StratumOverlaySide.bottom,
  StratumOverlaySide.bottom => StratumOverlaySide.top,
  StratumOverlaySide.start => StratumOverlaySide.end,
  StratumOverlaySide.end => StratumOverlaySide.start,
};

/// [item] with the key shortcut of its built-in action, which runs its
/// press; a custom item keeps its own.
StratumSelectTooltipItem _withShortcut(StratumSelectTooltipItem item) {
  final (id, character) = switch (item.action) {
    StratumSelectTooltipAction.cut => ('selectTooltip.cut', 'X'),
    StratumSelectTooltipAction.copy => ('selectTooltip.copy', 'C'),
    StratumSelectTooltipAction.paste => ('selectTooltip.paste', 'V'),
    StratumSelectTooltipAction.selectAll => ('selectTooltip.selectAll', 'A'),
    StratumSelectTooltipAction.custom => (null, null),
  };
  if (id == null || character == null) return item;
  return item.copyWith(
    shortcut: StratumKeyboardShortcut(
      id: id,
      keys: [const StratumKey.primary(), StratumKey.character(character)],
      onInvoked: item.onPressed,
    ),
  );
}

/// The side and tail offset a placed tooltip was built with.
@immutable
class _Placed {
  const new(this.side, this.arrowOffset);

  new of(OverlayPlacement placement)
    : side = placement.side,
      arrowOffset = placement.arrowOffset;

  final StratumOverlaySide side;
  final double arrowOffset;

  @override
  bool operator ==(Object other) =>
      other is _Placed &&
      other.side == side &&
      other.arrowOffset == arrowOffset;

  @override
  int get hashCode => Object.hash(side, arrowOffset);
}

/// Where a tooltip points and the room around it, in the overlay's space.
@immutable
class _Aim {
  const new({
    required this.trigger,
    required this.safeArea,
    required this.preferred,
    required this.direction,
    required this.gap,
    required this.alignStart,
  });

  final Rect trigger;
  final Rect safeArea;
  final StratumOverlaySide preferred;
  final TextDirection direction;
  final double gap;
  final bool alignStart;

  OverlayPlacement placeFor(Size content) => placeOverlay(
    trigger: trigger,
    content: content,
    safeArea: safeArea,
    preferred: preferred,
    direction: direction,
    gap: gap,
    alignStart: alignStart,
  );

  @override
  bool operator ==(Object other) =>
      other is _Aim &&
      other.trigger == trigger &&
      other.safeArea == safeArea &&
      other.preferred == preferred &&
      other.direction == direction &&
      other.gap == gap &&
      other.alignStart == alignStart;

  @override
  int get hashCode =>
      Object.hash(trigger, safeArea, preferred, direction, gap, alignStart);
}

/// Builds its child with the placement the child's own size results in.
///
/// Layout measures the child under the room of the preferred side, places it,
/// and builds it again only when the side or tail offset differs from the
/// one it was built with.
class _PlacedTooltip extends AbstractLayoutBuilder<_Placed> {
  new({
    required Rect trigger,
    required Rect safeArea,
    required StratumOverlaySide preferred,
    required TextDirection direction,
    required double gap,
    required bool alignStart,
    required this.builder,
  }) : aim = _Aim(
         trigger: trigger,
         safeArea: safeArea,
         preferred: preferred,
         direction: direction,
         gap: gap,
         alignStart: alignStart,
       );

  final _Aim aim;

  @override
  final Widget Function(BuildContext context, _Placed placed) builder;

  @override
  bool updateShouldRebuild(covariant _PlacedTooltip oldWidget) => true;

  @override
  RenderAbstractLayoutBuilderMixin<_Placed, RenderObject> createRenderObject(
    BuildContext context,
  ) => _RenderPlacedTooltip(aim);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPlacedTooltip renderObject,
  ) => renderObject.aim = aim;
}

class _RenderPlacedTooltip extends RenderShiftedBox
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<_Placed, RenderBox> {
  new(this._aim) : _placed = _Placed.of(_aim.placeFor(Size.zero)), super(null);

  _Aim _aim;
  _Placed _placed;

  set aim(_Aim value) {
    if (_aim == value) return;
    _aim = value;
    markNeedsLayout();
  }

  @override
  @protected
  _Placed get layoutInfo => _placed;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performResize() => size = constraints.biggest;

  /// Measures the child at its own height under the width a top or bottom
  /// overlay may take, so the height decides the side, then lays it out
  /// under the room on that side, where a list too tall scrolls its rows.
  @override
  void performLayout() {
    runLayoutCallback();
    final width = BoxConstraints(
      maxWidth: _aim.placeFor(Size.zero).constraints.maxWidth,
    );
    child!.layout(width, parentUsesSize: true);
    final placement = _aim.placeFor(child!.size);
    final placed = _Placed.of(placement);
    final isRebuilt = placed != _placed;
    if (isRebuilt) {
      _placed = placed;
      runLayoutCallback();
    }
    if (isRebuilt || !placement.constraints.isSatisfiedBy(child!.size)) {
      child!.layout(placement.constraints, parentUsesSize: true);
    }
    (child!.parentData! as BoxParentData).offset = placement.origin;
  }
}
