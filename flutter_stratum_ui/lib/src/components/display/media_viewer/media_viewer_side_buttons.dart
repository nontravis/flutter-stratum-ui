import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_key_focus.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart'
    show mediaViewerScrollbarLook;
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Whether the side buttons show: while a mouse or trackpad moves and for 3 s
/// after, while one rests or presses on a button, while focus that keys moved
/// is on one, and while a screen reader runs. A touch or a stylus hides them.
class MediaViewerSideButtonsVisibility extends ChangeNotifier
    implements ValueListenable<bool> {
  /// Starts hidden.
  new();

  // MARK: - Properties

  static const Duration _rest = Duration(seconds: 3);

  bool _isShown = false;
  bool _isScreenReaderOn = false;
  bool _isKeyFocused = false;
  bool _isDisposed = false;
  final Set<Object> _holds = {};
  Timer? _timer;

  /// Runs when a mouse starts or stops holding the buttons, so the owner can
  /// hold what else must stay while it does.
  VoidCallback? onHoldChanged;

  /// Whether a mouse rests or presses on a button.
  bool get isHeld => _holds.isNotEmpty;

  /// Whether the side buttons show.
  @override
  bool get value => _isShown;

  // MARK: - Public Methods

  set isScreenReaderOn(bool value) {
    _isScreenReaderOn = value;
    _update();
  }

  /// Whether focus that keys moved is on a button.
  set isKeyFocused(bool value) {
    _isKeyFocused = value;
    _update();
  }

  /// Reads a hover or a press of a pointer of [kind] over the viewer.
  void pointerUsed(PointerDeviceKind kind) {
    if (_isMouse(kind)) {
      _restart();
    } else {
      pointerLeft();
    }
  }

  /// Forgets the pointer, as when the mouse leaves the viewer.
  void pointerLeft() {
    _timer?.cancel();
    _timer = null;
    final wasHeld = isHeld;
    _holds.clear();
    if (wasHeld) onHoldChanged?.call();
    _update();
  }

  /// Keeps the buttons shown for [reason], a mouse on or pressing a button.
  void hold(Object reason, PointerDeviceKind kind) {
    if (!_isMouse(kind) || !_holds.add(reason)) return;
    onHoldChanged?.call();
    _update();
  }

  /// Ends the hold of [reason], and starts the rest again.
  void release(Object reason) {
    if (!_holds.remove(reason)) return;
    onHoldChanged?.call();
    _restart();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }

  // MARK: - Private Methods

  static bool _isMouse(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.mouse || kind == PointerDeviceKind.trackpad;

  void _restart() {
    if (_isDisposed) return;
    _timer?.cancel();
    _timer = Timer(_rest, () {
      _timer = null;
      _update();
    });
    _update();
  }

  void _update() {
    if (_isDisposed) return;
    final isShown =
        _isScreenReaderOn ||
        _isKeyFocused ||
        _holds.isNotEmpty ||
        _timer != null;
    if (isShown == _isShown) return;
    _isShown = isShown;
    notifyListeners();
  }
}

/// The previous and next buttons at the viewer's start and end sides, each
/// absent where the item has no neighbor that way.
///
/// Each button stands on a dark round ground, so it reads over a white picture
/// or page and over words. The ground is lighter than the chrome's bands, which
/// hold text. Both buttons keep one inset on every item,
/// clear of the viewer's scrollbar. Focus on a button that goes moves to the
/// other one, never to nothing. Both fade with [visibility]; a hidden button
/// takes no pointer, keeps its place in the focus and screen-reader trees, and
/// still takes a press from assistive technology.
class MediaViewerSideButtons extends StatefulWidget {
  const new({
    super.key,
    required this.visibility,
    required this.index,
    required this.count,
    this.previousLabel,
    this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  /// Whether the buttons show, told of the mouse and the focus on them.
  final MediaViewerSideButtonsVisibility visibility;

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// How many items the viewer holds.
  final int count;

  /// Called when the previous button is pressed.
  final VoidCallback onPrevious;

  /// Called when the next button is pressed.
  final VoidCallback onNext;

  /// The previous button's name; null reads the built-in label.
  final String? previousLabel;

  /// The next button's name; null reads the built-in label.
  final String? nextLabel;

  /// The height and width of the largest platform's target of a button.
  static const double targetSize = 48;

  /// How far a button's target reaches in from its side of the viewer.
  static double reachOf(BuildContext context) =>
      _insetOf(context) + (_targetSize + targetSize) / 2;

  // One inset for every item, so a button never moves as the item changes.
  static double _insetOf(BuildContext context) => math.max(
    StratumTheme.of(context).space.pageSpaceHalf,
    StratumScrollbarMetrics.of(mediaViewerScrollbarLook).barThickness,
  );

  @override
  State<MediaViewerSideButtons> createState() => _MediaViewerSideButtonsState();
}

class _MediaViewerSideButtonsState extends State<MediaViewerSideButtons> {
  late bool _hasPrevious = _hasPreviousNow;
  late bool _hasNext = _hasNextNow;
  final _previousFocus = FocusNode();
  final _nextFocus = FocusNode();
  final _group = FocusNode(canRequestFocus: false, skipTraversal: true);
  late final _keyFocus = MediaKeyFocus(_group);

  /// Whether focus is on its way from a button that goes to the other one.
  bool _isHandingOn = false;

  bool get _hasPreviousNow => widget.index.value > 0;

  bool get _hasNextNow => widget.index.value < widget.count - 1;

  @override
  void initState() {
    super.initState();
    widget.index.addListener(_onIndex);
    _keyFocus.addListener(_onKeyFocus);
  }

  @override
  void didUpdateWidget(MediaViewerSideButtons oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.index.removeListener(_onIndex);
    widget.index.addListener(_onIndex);
    _hasPrevious = _hasPreviousNow;
    _hasNext = _hasNextNow;
    _releaseGone();
  }

  @override
  void dispose() {
    widget.index.removeListener(_onIndex);
    _keyFocus.dispose();
    _group.dispose();
    widget.visibility
      ..isKeyFocused = false
      ..pointerLeft();
    _previousFocus.dispose();
    _nextFocus.dispose();
    super.dispose();
  }

  void _onIndex() {
    final hasPrevious = _hasPreviousNow;
    final hasNext = _hasNextNow;
    if (hasPrevious == _hasPrevious && hasNext == _hasNext) return;
    final heir = switch ((hasPrevious, hasNext)) {
      (false, _) when _previousFocus.hasPrimaryFocus => _nextFocus,
      (_, false) when _nextFocus.hasPrimaryFocus => _previousFocus,
      _ => null,
    };
    _isHandingOn = heir != null;
    setState(() {
      _hasPrevious = hasPrevious;
      _hasNext = hasNext;
    });
    _releaseGone();
    if (heir == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      heir.requestFocus();
      _isHandingOn = false;
    });
  }

  void _onKeyFocus() {
    if (_isHandingOn && !_keyFocus.isOn) return;
    widget.visibility.isKeyFocused = _keyFocus.isOn;
  }

  /// A button that goes tells no exit of the mouse on it.
  void _releaseGone() {
    if (!_hasPrevious) widget.visibility.release(_Side.previous);
    if (!_hasNext) widget.visibility.release(_Side.next);
  }

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final inset = MediaViewerSideButtons._insetOf(context);
    // The ink well pads a button to the platform's tap target; the padding
    // comes out of the inset so the drawn box sits on it.
    final extra =
        (math.max(_targetSize, TapTargetSize.currentMinimum.width) -
            _targetSize) /
        2;
    final gap = math.max(0.0, inset - extra);
    final buttons = StackLayout(
      fit: StackFit.expand,
      children: [
        if (_hasPrevious)
          _side(
            side: _Side.previous,
            focusNode: _previousFocus,
            alignment: AlignmentDirectional.centerStart,
            gap: gap,
            icon: PhosphorIconsRegular.caretLeft,
            label: widget.previousLabel ?? labels.previousLabel,
            onPressed: widget.onPrevious,
          ),
        if (_hasNext)
          _side(
            side: _Side.next,
            focusNode: _nextFocus,
            alignment: AlignmentDirectional.centerEnd,
            gap: gap,
            icon: PhosphorIconsRegular.caretRight,
            label: widget.nextLabel ?? labels.nextLabel,
            onPressed: widget.onNext,
          ),
      ],
    );
    return MediaViewerFade(
      isShown: widget.visibility,
      // Switch access may run with accessible navigation off.
      blocksActions: false,
      child: Focus(focusNode: _group, includeSemantics: false, child: buttons),
    );
  }

  /// A button at [alignment], its icon mirrored under right-to-left text.
  Widget _side({
    required _Side side,
    required FocusNode focusNode,
    required AlignmentDirectional alignment,
    required double gap,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final theme = StratumTheme.of(context);
    final visibility = widget.visibility;
    return Align(
      key: ValueKey(side),
      alignment: alignment,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: gap),
        child: MouseRegion(
          onEnter: (event) => visibility.hold(side, event.kind),
          // A touch ends the hold of a mouse that stays on the button.
          onHover: (event) => visibility.hold(side, event.kind),
          onExit: (_) => visibility.release(side),
          child: Listener(
            onPointerDown: (event) =>
                visibility.hold((side, event.pointer), event.kind),
            onPointerUp: (event) => visibility.release((side, event.pointer)),
            onPointerCancel: (event) =>
                visibility.release((side, event.pointer)),
            child: StratumIconButton(
              focusNode: focusNode,
              icon: icon,
              semanticLabel: label,
              style: StratumButtonStyle.ghost,
              customSize: _targetSize,
              themeMode: ThemeMode.dark,
              onPressed: onPressed,
              customStyle: StratumIconButtonCustomStyle(
                background: theme.transparent.black.p50,
                borderRadius: BorderRadius.circular(theme.radius.full),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Side { previous, next }

const double _targetSize = 44;
