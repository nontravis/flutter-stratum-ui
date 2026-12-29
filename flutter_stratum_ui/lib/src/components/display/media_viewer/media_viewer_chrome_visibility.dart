import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapSlop, kDoubleTapTimeout;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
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
/// The chrome shows at first and stays until a tap hides it; no timer hides
/// it. [tap] toggles it when the double-tap window, counted from the tap's
/// press, ends, unless the zoom reads the tap as part of a double tap and
/// calls [doubleTapped], so a double tap on the item leaves it as it was.
class MediaViewerChromeVisibility extends ChangeNotifier {
  /// Starts shown.
  new();

  /// Runs when a tap hides the chrome while focus sits on one of its
  /// controls, so the owner can move focus off the hidden control.
  VoidCallback? onHiddenWhileFocused;

  bool _isShown = true;
  bool _isScreenReaderOn = false;
  final Set<Object> _focused = {};
  final Set<_Press> _open = {};
  final Map<int, _Press> _down = {};
  final Set<Timer> _atRelease = {};
  _Press? _released;
  int? _holdingPointer;
  int _heldTaps = 0;
  bool _isDoubleTap = false;

  /// Whether the chrome shows.
  bool get isShown => _isShown;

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

  /// Records that focus sits on, or left, a control of [part]; focus
  /// arriving shows the chrome.
  void setFocused(Object part, bool isFocused) {
    if (isFocused ? _focused.add(part) : _focused.remove(part)) {
      if (isFocused) show();
    }
  }

  /// Shows the chrome.
  void show() {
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
    if (!_isShown) {
      show();
      return;
    }
    hide();
    if (!_isShown && isFocused) onHiddenWhileFocused?.call();
  }

  @override
  void dispose() {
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
    this.onEnd,
    required this.child,
  });

  /// The state that decides whether [child] shows.
  final MediaViewerChromeVisibility visibility;

  /// Runs as a fade in or out ends, during the build when motion is reduced.
  final VoidCallback? onEnd;

  /// The chrome to fade.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = StratumTheme.of(context).animation.normal;
    final duration = context.reducesMotion ? Duration.zero : durationOf(level);
    return ListenableBuilder(
      listenable: visibility,
      builder: (context, child) => IgnorePointer(
        ignoring: !visibility.isShown,
        child: AnimatedOpacity(
          opacity: visibility.isShown ? 1 : 0,
          duration: duration,
          curve: curveOf(level),
          onEnd: onEnd,
          alwaysIncludeSemantics: true,
          child: child,
        ),
      ),
      child: child,
    );
  }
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
  FocusNode? _lastPrimary;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onPrimaryFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onPrimaryFocus);
    _node.dispose();
    widget.visibility.setFocused(this, false);
    super.dispose();
  }

  /// Reports focus on a control of this part, and shows the chrome at every
  /// move of focus onto one, even between two controls of this part.
  void _onPrimaryFocus() {
    final isInside = _node.hasFocus;
    final primary = isInside ? FocusManager.instance.primaryFocus : null;
    widget.visibility.setFocused(this, isInside);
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
