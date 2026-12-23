/// @docImport 'package:flutter_stratum_ui/src/components/control/rating/rating.dart';
library;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/rating/rating_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How many symbols the slider draws, and the highest score.
const int _kSymbolCount = 5;

/// The collecting row of [StratumRating]: five symbols and [trailing] that a
/// screen reader reads as one slider.
///
/// The row is one Tab stop. The arrow keys raise and lower the score by one
/// without wrapping, and Space does nothing. One tap recognizer and one
/// horizontal drag recognizer cover the five symbol boxes, never [trailing]:
/// a tap picks the box under the pointer, and a drag fills up to the box under
/// it and picks that score on lift. Hover and press show on one box alone.
/// Internal: no barrel exports this file.
@internal
class RatingSlider extends StatefulWidget {
  const new({
    super.key,
    required this.score,
    required this.symbolSize,
    required this.symbolGap,
    required this.labelGap,
    this.trailing,
    required this.semanticLabel,
    required this.itemName,
    required this.symbolBuilder,
    required this.onChanged,
  });

  /// The position of the last selected symbol, 1 to 5; 0 selects none.
  final int score;

  /// The box of each symbol.
  final Size symbolSize;

  /// The space between two symbols.
  final double symbolGap;

  /// The space between the symbols and [trailing].
  final double labelGap;

  /// The widget after the symbols, such as the number; null draws none.
  final Widget? trailing;

  /// The name of the slider.
  final String semanticLabel;

  /// The name a screen reader reads for the symbol at an index.
  final String Function(int index) itemName;

  /// Draws each symbol, selected for every position up to [score].
  final RatingSymbolBuilder symbolBuilder;

  /// Called with the 1-based score a tap, a drag lift, an arrow key, or a
  /// screen reader's increase or decrease picks, never with the score already
  /// selected.
  final ValueChanged<int> onChanged;

  @override
  State<RatingSlider> createState() => _RatingSliderState();
}

class _RatingSliderState extends State<RatingSlider> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'RatingSlider');
  late final Listenable _ringChanges = Listenable.merge([
    _focusNode,
    FocusVisibility.instance,
  ]);

  int? _hovered;
  int? _pressed;

  /// The score under the pointer while a drag runs; null outside a drag.
  int? _dragScore;

  /// The pointer that started the live press or drag; a second pointer's
  /// events leave the looks and the pick of the first alone.
  int? _activePointer;

  /// A row that turns disabled drops its hover, press, and drag looks: the
  /// pointer block hides the exit and the release that would clear them.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (StratumDisabledScope.of(context)) {
      _hovered = null;
      _pressed = null;
      _dragScore = null;
      _activePointer = null;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// The position, 0 to 4, of the symbol box nearest [dx] from the left edge
  /// of the five boxes: a point in a gap belongs to the box on the side of the
  /// gap's middle it lies on, in both text directions; mirrored under
  /// right-to-left text.
  int _boxAt(double dx) {
    final pitch = widget.symbolSize.width + widget.symbolGap;
    final index = ((dx + widget.symbolGap / 2) / pitch).floor().clamp(
      0,
      _kSymbolCount - 1,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return rtl ? _kSymbolCount - 1 - index : index;
  }

  void _setHovered(int? index) {
    if (index != _hovered) setState(() => _hovered = index);
  }

  void _setPressed(int? index) {
    if (index != _pressed) setState(() => _pressed = index);
  }

  void _select(int score) {
    if (score != widget.score) widget.onChanged(score);
  }

  void _step(int delta) {
    final next = widget.score + delta;
    if (next >= 1 && next <= _kSymbolCount) _select(next);
  }

  void _setDragScore(int? score) {
    if (score != _dragScore) setState(() => _dragScore = score);
  }

  void _handleDragStart(DragStartDetails details) =>
      _setDragScore(_boxAt(details.localPosition.dx) + 1);

  /// Moves the fill and the press look to the box under the pointer; hover
  /// stops firing while a button is down, so a stale one is dropped.
  void _handleDragUpdate(DragUpdateDetails details) {
    final box = _boxAt(details.localPosition.dx);
    _setDragScore(box + 1);
    _setPressed(box);
    _setHovered(null);
  }

  /// Picks the dragged score on lift. A cancelled pointer clears
  /// [_dragScore] first, since the recognizer still reports it as an end.
  void _handleDragEnd(DragEndDetails details) {
    final picked = _dragScore;
    if (picked == null) return;
    _focusNode.requestFocus();
    _setDragScore(null);
    _select(picked);
  }

  /// Starts a press for the primary mouse button, a touch, or a stylus: the
  /// presses the tap and drag recognizers take.
  void _handlePointerDown(PointerDownEvent event) {
    if (_activePointer != null || event.buttons != kPrimaryButton) return;
    _activePointer = event.pointer;
    _setPressed(_boxAt(event.localPosition.dx));
  }

  /// Ends the press; a lifted mouse sits over a box with no hover event to
  /// say so, since hover stops while a button is down. A press still held when
  /// the row leaves the tree ends here too.
  void _handlePointerUp(PointerUpEvent event) {
    if (!mounted || event.pointer != _activePointer) return;
    _activePointer = null;
    _setPressed(null);
    if (event.kind == PointerDeviceKind.mouse) {
      _setHovered(_boxAt(event.localPosition.dx));
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (!mounted || event.pointer != _activePointer) return;
    _activePointer = null;
    _setPressed(null);
    _setDragScore(null);
  }

  void _handleTapUp(TapUpDetails details) {
    _focusNode.requestFocus();
    _select(_boxAt(details.localPosition.dx) + 1);
  }

  /// Steps the score by an arrow key and takes the key, also at an end, so
  /// the app's directional focus move never leaves the slider.
  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final plain =
        !keyboard.isShiftPressed &&
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed;
    final delta = _arrowDelta(event.logicalKey);
    if (!plain || delta == null) return KeyEventResult.ignored;
    _step(delta);
    return KeyEventResult.handled;
  }

  int? _arrowDelta(LogicalKeyboardKey key) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (key == LogicalKeyboardKey.arrowUp) return 1;
    if (key == LogicalKeyboardKey.arrowDown) return -1;
    if (key == LogicalKeyboardKey.arrowRight) return rtl ? -1 : 1;
    if (key == LogicalKeyboardKey.arrowLeft) return rtl ? 1 : -1;
    return null;
  }

  /// The box that carries the focus border: the selected one, else the first.
  int get _ringIndex => widget.score > 0 ? widget.score - 1 : 0;

  Widget _symbol(int index, {required bool ringShown}) => StratumFocusBorder(
    state: ringShown && index == _ringIndex
        ? FullWidgetState.focused
        : FullWidgetState.normal,
    child: SizedBox.fromSize(
      size: widget.symbolSize,
      child: widget.symbolBuilder(
        index,
        index < (_dragScore ?? widget.score),
        InteractionState(
          hovered: index == _hovered,
          pressed: index == _pressed,
        ),
        _dragScore != null,
      ),
    ),
  );

  Widget _boxes({required bool disabled}) {
    final boxes = ListenableBuilder(
      listenable: _ringChanges,
      builder: (context, _) {
        final ringShown =
            !disabled &&
            _focusNode.hasPrimaryFocus &&
            FocusVisibility.instance.showsRing(FocusType.focusedVisible);
        return RowLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: widget.symbolGap,
          children: [
            for (var index = 0; index < _kSymbolCount; index++)
              _symbol(index, ringShown: ringShown),
          ],
        );
      },
    );
    return MouseRegion(
      cursor: disabled
          ? SystemMouseCursors.forbidden
          : WidgetStateMouseCursor.adaptiveClickable.resolve(
              const <WidgetState>{},
            ),
      onEnter: disabled
          ? null
          : (event) => _setHovered(_boxAt(event.localPosition.dx)),
      onHover: disabled
          ? null
          : (event) => _setHovered(_boxAt(event.localPosition.dx)),
      onExit: disabled ? null : (_) => _setHovered(null),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: disabled ? null : _handlePointerDown,
        onPointerUp: disabled ? null : _handlePointerUp,
        onPointerCancel: disabled ? null : _handlePointerCancel,
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  TapGestureRecognizer.new,
                  (recognizer) =>
                      recognizer.onTapUp = disabled ? null : _handleTapUp,
                ),
            HorizontalDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  HorizontalDragGestureRecognizer
                >(HorizontalDragGestureRecognizer.new, (recognizer) {
                  recognizer
                    ..onStart = disabled ? null : _handleDragStart
                    ..onUpdate = disabled ? null : _handleDragUpdate
                    ..onEnd = disabled ? null : _handleDragEnd
                    ..onCancel = disabled ? null : () => _setDragScore(null);
                }),
          },
          child: boxes,
        ),
      ),
    );
  }

  /// [RatingSlider.trailing] in a loose flexible slot: with a bounded width it
  /// takes what the symbols leave, so a long or scaled label wraps instead of
  /// overflowing; with none the loose fit leaves it its own size and the row
  /// hugs it.
  Widget? _trailing() {
    final trailing = widget.trailing;
    return trailing == null ? null : Flexible(child: trailing);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = StratumDisabledScope.of(context);
    final score = widget.score;
    final row = RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: widget.labelGap,
      children: [
        _boxes(disabled: disabled),
        ?_trailing(),
      ],
    );
    return ListenableBuilder(
      listenable: _focusNode,
      builder: (context, child) => Semantics(
        container: true,
        slider: true,
        enabled: !disabled,
        focusable: !disabled,
        focused: disabled ? null : _focusNode.hasPrimaryFocus,
        onFocus: disabled || defaultTargetPlatform == TargetPlatform.iOS
            ? null
            : _focusNode.requestFocus,
        label: widget.semanticLabel,
        value: score > 0 ? widget.itemName(score - 1) : '',
        // Flutter needs `increasedValue` empty exactly when `value` is, so the
        // first increase at score 0 announces no next name.
        increasedValue: score > 0 && score < _kSymbolCount
            ? widget.itemName(score)
            : null,
        decreasedValue: score > 1 ? widget.itemName(score - 2) : null,
        onIncrease: disabled || score >= _kSymbolCount ? null : () => _step(1),
        onDecrease: disabled || score <= 1 ? null : () => _step(-1),
        excludeSemantics: true,
        child: child,
      ),
      child: Focus(
        focusNode: _focusNode,
        includeSemantics: false,
        onKeyEvent: _handleKey,
        child: row,
      ),
    );
  }
}
