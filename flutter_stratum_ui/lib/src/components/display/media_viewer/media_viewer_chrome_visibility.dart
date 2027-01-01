import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show kDoubleTapSlop, kDoubleTapTimeout, kTouchSlop;
import 'package:flutter/rendering.dart' show BoxHitTestResult, RenderProxyBox;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/control/media_player/media_key_focus.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style_scope.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One press of the item, and the toggles that wait for its double-tap
/// window to end.
final class _Press {
  new(this.position);

  final Offset position;

  /// Runs out the window; null once it has.
  Timer? window;

  /// Toggles that wait for the window to end.
  int waiting = 0;

  bool get isOpen => window != null;
}

/// Whether the viewer's chrome shows, and what keeps it from hiding.
///
/// The chrome shows at first, unless made hidden. A tap toggles it; no timer
/// hides it but the one of a playing video's controls, while it [follow]s them.
/// [tap] toggles it when the double-tap window, counted from the tap's
/// press, ends, unless the zoom reads the tap as part of a double tap and
/// calls [doubleTapped], so a double tap on the item leaves it as it was.
class MediaViewerChromeVisibility extends ChangeNotifier
    implements ValueListenable<bool> {
  new({bool isShown = true}) : _isShown = isShown;

  /// Runs when the chrome hides while focus sits on one of its controls, so
  /// the owner can move focus off the hidden control.
  VoidCallback? onHiddenWhileFocused;

  bool _isShown;
  bool _isScreenReaderOn = false;
  final Set<Object> _focused = {};

  /// The parts whose focus keys moved there.
  final Set<Object> _keyFocused = {};
  final Set<_Press> _open = {};
  final Map<int, _Press> _down = {};
  final Set<Timer> _atRelease = {};
  _Press? _released;
  int? _holdingPointer;
  int _heldTaps = 0;
  bool _isDoubleTap = false;

  /// The controls the chrome goes with; null while no video plays.
  VideoControlsVisibility? _controls;

  /// Whether the chrome shows.
  bool get isShown => _isShown;

  /// [isShown], for what shows with the chrome.
  @override
  bool get value => _isShown;

  /// Whether focus sits on a control of the chrome.
  bool get isFocused => _focused.isNotEmpty;

  /// Whether the platform's accessible navigation is on; the chrome then
  /// never hides.
  bool get isScreenReaderOn => _isScreenReaderOn;

  set isScreenReaderOn(bool value) {
    if (_isScreenReaderOn == value) return;
    _isScreenReaderOn = value;
    if (value) show();
  }

  /// Ties the chrome to the [controls] of a video that plays, so the two show
  /// and hide as one, and focus that keys moved to the chrome keeps both; null
  /// lets go, and leaves the chrome as it is.
  void follow(VideoControlsVisibility? controls) {
    final old = _controls;
    if (identical(old, controls)) return;
    if (old != null) {
      old
        ..removeListener(_mirror)
        ..hold(this, isOn: false);
    }
    _controls = controls;
    if (controls == null) return;
    controls.addListener(_mirror);
    _holdForFocus();
    _mirror();
  }

  /// Records that focus sits on, or left, a control of [part], and whether keys
  /// moved it there; focus arriving shows the chrome.
  void setFocused(Object part, bool isFocused, {required bool isByKeys}) {
    if (isByKeys ? _keyFocused.add(part) : _keyFocused.remove(part)) {
      _holdForFocus();
    }
    if (isFocused ? _focused.add(part) : _focused.remove(part)) {
      if (isFocused) show();
    }
  }

  /// Shows the chrome, and the controls it follows.
  void show() {
    _controls?.noteUse();
    if (_isShown) return;
    _isShown = true;
    notifyListeners();
  }

  /// Hides the chrome, unless a screen reader runs.
  void hide() {
    if (!_isShown || _isScreenReaderOn) return;
    _isShown = false;
    notifyListeners();
  }

  /// Reads a tap on an item with double-tap zoom, right after the release of
  /// its pointer: toggles the chrome when the double-tap window of that press
  /// ends, or at release when the press outlasted it, unless the zoom reads
  /// the tap as part of a double tap.
  void tap() {
    if (_isDoubleTap) return;
    final press = _released;
    if (press == null || !press.isOpen) {
      _toggleAtRelease();
      return;
    }
    press.waiting++;
  }

  /// Reads a press of [pointer] on the item at [position], and starts its
  /// double-tap window. A press within the double-tap slop of a tap that waits
  /// for its window holds that tap's toggle until the press ends, since it
  /// may finish a double tap.
  void pointerDown(int pointer, Offset position) {
    // The controls' rest never ends between a tap and its toggle.
    if (_isShown) _controls?.noteUse();
    final press = _Press(position);
    press.window = Timer(kDoubleTapTimeout, () => _endWindow(press));
    _open.add(press);
    _down[pointer] = press;
    if (_holdingPointer != null) return;
    final near = [
      for (final other in _open)
        if (other != press &&
            other.waiting > 0 &&
            (other.position - position).distance <= kDoubleTapSlop)
          other,
    ];
    if (near.isEmpty) return;
    for (final other in near) {
      _heldTaps += other.waiting;
      other.waiting = 0;
    }
    _holdingPointer = pointer;
  }

  /// Reads a move of the press of [pointer] to [position]: one past the slop of
  /// a tap brings a playing video's controls back, as it starts no toggle.
  void pointerMoved(int pointer, Offset position) {
    final press = _down[pointer];
    if (press == null) return;
    if ((position - press.position).distance > kTouchSlop) _controls?.noteUse();
  }

  /// Reads the end of a press of [pointer]: a held toggle runs at release,
  /// unless the press made a double tap.
  void pointerReleased(int pointer) {
    _released = _down.remove(pointer);
    if (pointer != _holdingPointer) return;
    _holdingPointer = null;
    final held = _heldTaps;
    _heldTaps = 0;
    for (var i = 0; i < held; i++) {
      _toggleAtRelease();
    }
  }

  /// Reads the zoom's double tap: drops every pending toggle, and the tap
  /// that finishes the double tap, whichever of the two calls comes first.
  void doubleTapped() {
    for (final press in _open) {
      press.waiting = 0;
    }
    _cancelAtRelease();
    _heldTaps = 0;
    _isDoubleTap = true;
    scheduleMicrotask(() => _isDoubleTap = false);
  }

  void _endWindow(_Press press) {
    press.window = null;
    _open.remove(press);
    final waiting = press.waiting;
    press.waiting = 0;
    for (var i = 0; i < waiting; i++) {
      _toggle();
    }
  }

  /// Toggles right after the release's own events, which may still bring the
  /// zoom's double tap.
  void _toggleAtRelease() {
    late final Timer timer;
    timer = Timer(Duration.zero, () {
      _atRelease.remove(timer);
      _toggle();
    });
    _atRelease.add(timer);
  }

  void _cancelAtRelease() {
    for (final timer in _atRelease) {
      timer.cancel();
    }
    _atRelease.clear();
  }

  void _toggle() {
    final controls = _controls;
    if (controls != null) return controls.toggle();
    _isShown ? _hideFromFocus() : show();
  }

  void _hideFromFocus() {
    hide();
    if (!_isShown && isFocused) onHiddenWhileFocused?.call();
  }

  /// Takes the state of the controls it follows.
  void _mirror() {
    final isShown = _controls!.isShown;
    if (isShown == _isShown) return;
    isShown ? show() : _hideFromFocus();
  }

  /// Keeps the controls while the focus that keys moved is on the chrome. Focus
  /// that a tap or a click left behind does not count.
  void _holdForFocus() => _controls?.hold(this, isOn: _keyFocused.isNotEmpty);

  @override
  void dispose() {
    follow(null);
    for (final press in _open) {
      press.window?.cancel();
    }
    _cancelAtRelease();
    super.dispose();
  }
}

/// Fades its child with [visibility]; a hidden child takes no pointer but
/// stays in the focus and screen-reader trees, so Tab can reach it.
///
/// The fade runs on the theme's normal motion and jumps when motion is
/// reduced.
class MediaViewerChromeFade extends StatelessWidget {
  const new({
    super.key,
    required this.visibility,
    required this.child,
    this.onEnd,
  });

  /// The state that decides whether [child] shows.
  final MediaViewerChromeVisibility visibility;

  /// Runs as a fade in or out ends, during the build when motion is reduced.
  final VoidCallback? onEnd;

  /// The chrome to fade.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaViewerFade(isShown: visibility, onEnd: onEnd, child: child);
}

/// Fades its child with [isShown]; a hidden child takes no pointer but stays
/// in the focus and screen-reader trees, where it takes a semantic action only
/// with [blocksActions] off.
///
/// The fade runs on the theme's normal motion and jumps when motion is
/// reduced.
class MediaViewerFade extends StatelessWidget {
  const new({
    super.key,
    required this.isShown,
    this.blocksActions = true,
    required this.child,
    this.onEnd,
  });

  /// Whether a hidden [child] refuses semantic actions as it does pointers.
  final bool blocksActions;

  /// Whether [child] shows.
  final ValueListenable<bool> isShown;

  /// Runs as a fade in or out ends, during the build when motion is reduced.
  final VoidCallback? onEnd;

  /// What to fade.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = StratumTheme.of(context).animation.normal;
    final duration = context.reducesMotion ? Duration.zero : durationOf(level);
    return ValueListenableBuilder(
      valueListenable: isShown,
      builder: (context, isShown, child) {
        final faded = AnimatedOpacity(
          opacity: isShown ? 1 : 0,
          duration: duration,
          curve: curveOf(level),
          onEnd: onEnd,
          alwaysIncludeSemantics: true,
          child: child,
        );
        return blocksActions
            ? IgnorePointer(ignoring: !isShown, child: faded)
            : _IgnoreHitTest(isIgnoring: !isShown, child: faded);
      },
      child: child,
    );
  }
}

/// [IgnorePointer] for the hit test alone, which blocks no semantic action.
class _IgnoreHitTest extends SingleChildRenderObjectWidget {
  const new({required this.isIgnoring, super.child});

  final bool isIgnoring;

  @override
  _RenderIgnoreHitTest createRenderObject(BuildContext context) =>
      _RenderIgnoreHitTest(isIgnoring: isIgnoring);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIgnoreHitTest renderObject,
  ) => renderObject.isIgnoring = isIgnoring;
}

class _RenderIgnoreHitTest extends RenderProxyBox {
  new({required this.isIgnoring});

  bool isIgnoring;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !isIgnoring && super.hitTest(result, position: position);
}

/// Slides its child 24 px off its edge with [visibility], on the same
/// motion as [MediaViewerChromeFade]; a hidden child keeps its place in the
/// focus and screen-reader trees.
class MediaViewerChromeSlide extends StatelessWidget {
  const new({
    super.key,
    required this.visibility,
    required this.isTop,
    required this.child,
  });

  /// The state that decides whether [child] sits in place.
  final MediaViewerChromeVisibility visibility;

  /// Whether [child] slides up (the top group) or down (the bottom group).
  final bool isTop;

  /// The chrome group to slide.
  final Widget child;

  static const double _distance = 24;

  @override
  Widget build(BuildContext context) {
    final level = StratumTheme.of(context).animation.normal;
    final duration = context.reducesMotion ? Duration.zero : durationOf(level);
    final direction = isTop ? -1.0 : 1.0;
    return ListenableBuilder(
      listenable: visibility,
      builder: (context, child) => TweenAnimationBuilder<double>(
        tween: Tween(end: visibility.isShown ? 0 : direction * _distance),
        duration: duration,
        curve: curveOf(level),
        builder: (context, dy, child) => Transform.translate(
          offset: Offset(0, dy),
          child: RepaintBoundary(child: child),
        ),
        child: child,
      ),
      child: child,
    );
  }
}

/// Hides the system status bar on Android and iOS while [visibility] hides
/// the chrome; the app's own bar mode returns when the chrome shows or the
/// viewer closes.
class MediaViewerStatusBar extends StatelessWidget {
  const new({super.key, required this.visibility, required this.child});

  /// The state that decides whether the status bar shows.
  final MediaViewerChromeVisibility visibility;

  /// The viewer under the scope.
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: visibility,
    builder: (context, child) => SystemStyleScope(
      style: SystemStyle(
        barMode: visibility.isShown ? null : SystemBarMode.bottomOnly,
      ),
      child: child!,
    ),
    child: child,
  );
}

/// One control group of the chrome: its place in the Tab order, and the
/// focus it reports to [visibility].
class MediaViewerChromePart extends StatefulWidget {
  const new({
    super.key,
    required this.visibility,
    required this.order,
    required this.child,
  });

  /// The state to report focus to.
  final MediaViewerChromeVisibility visibility;

  /// The place in the Tab order; a lower number comes first.
  final double order;

  /// The controls of this part.
  final Widget child;

  @override
  State<MediaViewerChromePart> createState() => _MediaViewerChromePartState();
}

class _MediaViewerChromePartState extends State<MediaViewerChromePart> {
  final _node = FocusNode(canRequestFocus: false, skipTraversal: true);
  late final _keyFocus = MediaKeyFocus(_node);
  FocusNode? _lastPrimary;

  @override
  void initState() {
    super.initState();
    _keyFocus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _keyFocus.dispose();
    _node.dispose();
    widget.visibility.setFocused(this, false, isByKeys: false);
    super.dispose();
  }

  /// Reports focus on a control of this part, and shows the chrome at every
  /// move of focus onto one, even between two controls of this part.
  void _onFocus() {
    final isInside = _node.hasFocus;
    final primary = isInside ? FocusManager.instance.primaryFocus : null;
    widget.visibility.setFocused(this, isInside, isByKeys: _keyFocus.isOn);
    if (primary != null && primary != _lastPrimary) widget.visibility.show();
    _lastPrimary = primary;
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalOrder(
      order: NumericFocusOrder(widget.order),
      child: Focus(focusNode: _node, child: widget.child),
    );
  }
}
