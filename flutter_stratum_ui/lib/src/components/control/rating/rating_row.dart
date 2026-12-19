/// @docImport 'package:flutter_stratum_ui/src/components/control/rating/emoji_rating.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';

/// The smallest height of a symbol box, in logical px, that takes input.
const double _kMinCollectSide = 24.0;

/// How many symbols a row draws.
const int _kSymbolCount = 5;

/// The score a row draws: [score] kept from 0 to 5, so 7 shows as 5.
int clampRatingScore(int score) => score.clamp(0, 5);

/// Fails a debug assertion that names the [score] when it is outside 0 to 5
/// for a row of [owner].
void assertRatingScoreInRange({required String owner, required int score}) {
  assert(
    score >= 0 && score <= 5,
    '$owner.score must be from 0 to 5, but it is $score.',
  );
}

/// Whether a row with symbols drawn in a [box] takes input: it has a change
/// callback and a box 24 px or more high.
///
/// `disabled` takes no part: a disabled row still collects as far as its
/// layout goes, and the component base refuses its input.
bool ratingCollects({required bool hasOnChanged, required Size box}) =>
    hasOnChanged && box.height >= _kMinCollectSide;

/// The name [itemLabels] gives the symbol at [index], or null when it gives
/// none: a null list, or a list too short for [index] in a release build, which
/// skips the length assertion.
String? ratingItemLabel(List<String>? itemLabels, int index) =>
    itemLabels != null && index < itemLabels.length ? itemLabels[index] : null;

/// Fails a debug assertion that names the [box] when a row of [owner] has a
/// change callback and a symbol box under 24 px high, where it only shows.
void assertRatingSideCollects({
  required String owner,
  required bool hasOnChanged,
  required Size box,
}) {
  assert(
    !hasOnChanged || box.height >= _kMinCollectSide,
    '$owner.onChanged needs a symbol box at least $_kMinCollectSide px high, '
    'but the row draws ${box.width} x ${box.height} px; use a larger size, or '
    'a customSize of $_kMinCollectSide or more.',
  );
}

/// Fails a debug assertion that names `semanticLabel` when a row of [owner]
/// that [collects] has none or an empty one, since the slider or radio group a
/// screen reader announces needs a name.
void assertRatingGroupNamed({
  required String owner,
  required bool collects,
  required String? semanticLabel,
}) {
  assert(
    !collects || (semanticLabel != null && semanticLabel.isNotEmpty),
    '$owner.semanticLabel must name the control of a row that collects, '
    'such as "Rate this place", but it is '
    '${semanticLabel == null ? 'null' : 'empty'}.',
  );
}

/// Draws the symbol at `index`, `selected` as its row's selection says, in the
/// look of `state`; `dragging` is true while a drag moves the fill.
///
/// Internal: no barrel exports this file.
@internal
typedef RatingSymbolBuilder = Widget Function(
  int index,
  bool selected,
  InteractionState state,
  bool dragging,
);

/// Which symbols of a [RatingRow] draw selected for its score.
///
/// Internal: no barrel exports this file.
@internal
enum RatingSelection {
  /// Every symbol up to the score, as a row of stars fills.
  upTo,

  /// The symbol at the score alone, as a row of faces marks its pick.
  only,
}

/// Five symbols in a row that hugs its content, with [trailing] after
/// them: the layout [StratumRating] and [StratumEmojiRating] draw.
///
/// [symbolBuilder] draws the symbol at an index, selected as [selection]
/// says for [score], in the hovered or pressed look its [InteractionState]
/// gives. While [collects] each symbol is a radio of one radio group and
/// selecting one calls [onChanged] with its position; otherwise the symbols
/// only show. Internal: no barrel exports this file.
@internal
class RatingRow extends StatefulWidget {
  const new({
    super.key,
    required this.score,
    this.selection = RatingSelection.upTo,
    required this.symbolBuilder,
    required this.symbolSize,
    required this.symbolGap,
    required this.labelGap,
    this.trailing,
    required this.collects,
    this.semanticLabel,
    this.itemName,
    this.onChanged,
  });

  /// The position of the last selected symbol, 1 to 5; 0 selects none.
  final int score;

  /// Which symbols draw selected for [score].
  final RatingSelection selection;

  /// Draws each symbol; `selected` is as [selection] says.
  final RatingSymbolBuilder symbolBuilder;

  /// The box of each symbol.
  final Size symbolSize;

  /// The space between two symbols.
  final double symbolGap;

  /// The space between the symbols and [trailing].
  final double labelGap;

  /// The widget after the symbols, such as the number; null draws none.
  final Widget? trailing;

  /// Whether the row takes input; false keeps its symbols out of focus, so
  /// Tab passes over it.
  final bool collects;

  /// The name of the radio group; read only while [collects].
  final String? semanticLabel;

  /// The name a screen reader reads for the symbol at an index; read only
  /// while [collects].
  final String Function(int index)? itemName;

  /// Called with the 1-based position of the symbol a tap, Space, or an
  /// arrow key selects, never with the position already selected; read only
  /// while [collects].
  final ValueChanged<int>? onChanged;

  @override
  State<RatingRow> createState() => _RatingRowState();
}

class _RatingRowState extends State<RatingRow> {
  /// The symbol an arrow key was pressed on, until the focus change that
  /// press asks for has landed.
  int? _arrowFrom;

  /// The symbol that holds focus, null while focus is outside the row.
  int? _focused;

  /// The focus node of each symbol, made on first use.
  final List<FocusNode> _nodes = [];

  FocusNode _nodeAt(int index) {
    while (_nodes.length <= index) {
      _nodes.add(FocusNode(debugLabel: 'RatingRow symbol ${_nodes.length}'));
    }
    return _nodes[index];
  }

  /// A row that stops collecting drops its radios, whose focus listeners go
  /// before the focus manager reports the loss, so no focus change clears
  /// [_focused]: a later tap would then pull focus into the row.
  @override
  void didUpdateWidget(RatingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.collects) _focused = null;
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Notes an arrow key down on the symbol at [index] and leaves the key to
  /// the group, which moves the focus.
  ///
  /// The note lasts until the focus change the group requests has landed:
  /// the group asks for it after this handler, and the focus manager applies
  /// it in a microtask queued by that ask, so a microtask queued from a
  /// microtask runs after it. A note no symbol took, as when the row turns
  /// disabled in between, ends there and never selects a later focus.
  KeyEventResult _handleKey(int index, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    final isArrow =
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight;
    final plain =
        !keyboard.isShiftPressed &&
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed;
    if (isArrow && plain) {
      _arrowFrom = index;
      scheduleMicrotask(() => scheduleMicrotask(() => _arrowFrom = null));
    }
    return KeyEventResult.ignored;
  }

  /// Selects the symbol at [index] when focus reached it by an arrow key
  /// from another symbol of this row; any other way focus arrives, such as
  /// Tab, Home, End, or a call to `requestFocus`, only focuses it.
  void _handleFocus(int index, bool focused) {
    if (!focused) {
      if (_focused == index) _focused = null;
      return;
    }
    _focused = index;
    final from = _arrowFrom;
    _arrowFrom = null;
    if (from == null || from == index) return;
    _select(index);
  }

  void _select(int index) {
    if (index + 1 != widget.score) widget.onChanged?.call(index + 1);
  }

  /// Selects the symbol a tap landed on and, while focus is inside the row,
  /// moves it there first, so the next arrow key starts from the selection
  /// and a focus move of the change callback wins, as it does after an arrow.
  /// A tap with focus elsewhere takes none, and moves no ring: the focus the
  /// tap moves is no arrow, so it selects nothing more.
  void _tap(int index) {
    final held = _focused;
    if (held != null && held != index) _nodeAt(index).requestFocus();
    _select(index);
  }

  bool _selectedAt(int index) => switch (widget.selection) {
    RatingSelection.upTo => index < widget.score,
    RatingSelection.only => index + 1 == widget.score,
  };

  Widget _symbol(int index) => SizedBox.fromSize(
    size: widget.symbolSize,
    child: widget.symbolBuilder(
      index,
      _selectedAt(index),
      const InteractionState(),
      false,
    ),
  );

  Widget _radio(int index) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (_, event) => _handleKey(index, event),
    child: _RatingRadio(
      index: index,
      checked: index + 1 == widget.score,
      name: widget.itemName!(index),
      size: widget.symbolSize,
      selected: _selectedAt(index),
      symbolBuilder: widget.symbolBuilder,
      focusNode: _nodeAt(index),
      onSelect: () => _tap(index),
      onFocusChange: (focused) => _handleFocus(index, focused),
    ),
  );

  /// [RatingRow.trailing] in a loose flexible slot: with a bounded width it
  /// takes what the symbols leave, so a long or scaled label wraps instead of
  /// overflowing; with none the loose fit leaves it its own size and the row
  /// hugs it. Unlike a `LayoutBuilder`, the flex answers intrinsic sizes.
  Widget? _trailing() {
    final trailing = widget.trailing;
    return trailing == null ? null : Flexible(child: trailing);
  }

  @override
  Widget build(BuildContext context) {
    final collects = widget.collects;
    final symbols = RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: widget.symbolGap,
      focusGroup: collects
          ? FocusGroup(
              role: SemanticsRole.radioGroup,
              loop: true,
              label: widget.semanticLabel,
              entryIndex: widget.score > 0 ? widget.score - 1 : 0,
            )
          : null,
      children: [
        for (var index = 0; index < _kSymbolCount; index++)
          if (collects) _radio(index) else _symbol(index),
      ],
    );
    return ExcludeFocus(
      excluding: !collects,
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: widget.labelGap,
        children: [symbols, ?_trailing()],
      ),
    );
  }
}

/// One symbol of a collecting row: a tap surface that reads as a radio of
/// the row's group and draws its own hovered and pressed look.
class _RatingRadio extends StatefulWidget {
  const new({
    required this.index,
    required this.checked,
    required this.name,
    required this.size,
    required this.selected,
    required this.symbolBuilder,
    required this.focusNode,
    required this.onSelect,
    required this.onFocusChange,
  });

  final int index;

  /// Whether this is the one selected radio of the group.
  final bool checked;

  /// What a screen reader reads for this radio.
  final String name;

  /// The box of this symbol.
  final Size size;

  /// Whether the symbol draws selected, as the row's selection says.
  final bool selected;

  final RatingSymbolBuilder symbolBuilder;

  /// The focus node of this symbol's tap surface, so the row can focus it.
  final FocusNode focusNode;

  final VoidCallback onSelect;
  final ValueChanged<bool> onFocusChange;

  @override
  State<_RatingRadio> createState() => _RatingRadioState();
}

class _RatingRadioState extends State<_RatingRadio> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return StratumInkWell(
      focusNode: widget.focusNode,
      focusType: FocusType.focusedVisible,
      tapTargetSize: TapTargetSize.shrinkWrap,
      disabledPressAnimation: true,
      semantics: SemanticsProperties(
        checked: widget.checked,
        inMutuallyExclusiveGroup: true,
        label: widget.name,
      ),
      onTap: widget.onSelect,
      onHover: (hovered) => setState(() => _hovered = hovered),
      onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
      onFocusChange: widget.onFocusChange,
      child: SizedBox.fromSize(
        size: widget.size,
        child: widget.symbolBuilder(
          widget.index,
          widget.selected,
          InteractionState(hovered: _hovered, pressed: _pressed),
          false,
        ),
      ),
    );
  }
}
