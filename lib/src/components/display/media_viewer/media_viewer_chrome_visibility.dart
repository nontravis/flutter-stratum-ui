import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Whether the viewer's chrome shows, and what keeps it showing.
///
/// The chrome shows at first and, from [start], hides once it has shown for
/// [hideDelay] with nothing holding it: a screen reader, focus on a control,
/// or the pointer over one. [tap] toggles it after the double-tap window
/// passes, unless the zoom reads the tap as part of a double tap and calls
/// [doubleTapped], so a double tap on the item leaves it as it was.
class MediaViewerChromeVisibility extends ChangeNotifier {
  /// Starts shown, with the hide timer not yet running; [start] runs it.
  new();

  /// How long the chrome shows before it hides itself.
  static const Duration hideDelay = Duration(seconds: 3);

  bool _isShown = true;
  bool _isScreenReaderOn = false;
  final Set<Object> _focused = {};
  final Set<Object> _hovered = {};
  final Set<Timer> _tapTimers = {};
  Timer? _hideTimer;
  bool _isStarted = false;
  bool _isDoubleTap = false;

  /// Whether the chrome shows.
  bool get isShown => _isShown;

  bool get _isHeld =>
      _isScreenReaderOn || _focused.isNotEmpty || _hovered.isNotEmpty;

  /// Tells whether the platform's accessible navigation is on; the chrome
  /// then never hides.
  set isScreenReaderOn(bool value) {
    if (_isScreenReaderOn == value) return;
    _isScreenReaderOn = value;
    if (value) {
      show();
    } else {
      _restartHideTimer();
    }
  }

  /// Records that focus sits on, or left, a control of [part]; focus
  /// arriving shows the chrome.
  void setFocused(Object part, bool isFocused) {
    if (isFocused ? _focused.add(part) : _focused.remove(part)) {
      if (isFocused) {
        show();
      } else {
        _restartHideTimer();
      }
    }
  }

  /// Records that the pointer entered, or left, a control of [part].
  void setHovered(Object part, bool isHovered) {
    if (isHovered ? _hovered.add(part) : _hovered.remove(part)) {
      _restartHideTimer();
    }
  }

  /// Runs the hide timer; the viewer calls it once its open transition ends.
  void start() {
    if (_isStarted) return;
    _isStarted = true;
    _restartHideTimer();
  }

  /// Shows the chrome and starts its hide timer.
  void show() {
    if (!_isShown) {
      _isShown = true;
      notifyListeners();
    }
    _restartHideTimer();
  }

  /// Hides the chrome, unless a screen reader runs.
  void hide() {
    _hideTimer?.cancel();
    if (!_isShown || _isScreenReaderOn) return;
    _isShown = false;
    notifyListeners();
  }

  /// Reads a tap on the item: toggles the chrome once the double-tap window
  /// passes, unless the zoom reads it as part of a double tap first.
  void tap() {
    if (_isDoubleTap) return;
    late final Timer timer;
    timer = Timer(kDoubleTapTimeout, () {
      _tapTimers.remove(timer);
      _toggle();
    });
    _tapTimers.add(timer);
  }

  /// Reads the zoom's double tap: drops every pending toggle, and the tap
  /// that finishes the double tap, whichever of the two calls comes first.
  void doubleTapped() {
    for (final timer in _tapTimers) {
      timer.cancel();
    }
    _tapTimers.clear();
    _isDoubleTap = true;
    scheduleMicrotask(() => _isDoubleTap = false);
  }

  void _toggle() {
    if (_isShown) {
      hide();
    } else {
      show();
    }
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    if (!_isStarted || !_isShown || _isHeld) return;
    _hideTimer = Timer(hideDelay, hide);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    for (final timer in _tapTimers) {
      timer.cancel();
    }
    super.dispose();
  }
}

/// Fades its child with [visibility]; a hidden child takes no pointer but
/// stays in the focus and screen-reader trees, so Tab can reach it.
///
/// The fade runs on the theme's normal motion and jumps when motion is
/// reduced.
class MediaViewerChromeFade extends StatelessWidget {
  const new({super.key, required this.visibility, required this.child});

  /// The state that decides whether [child] shows.
  final MediaViewerChromeVisibility visibility;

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
          alwaysIncludeSemantics: true,
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// One control group of the chrome: its place in the Tab order, and the
/// focus and pointer holds it reports to [visibility].
class MediaViewerChromePart extends StatefulWidget {
  const new({
    super.key,
    required this.visibility,
    required this.order,
    required this.child,
  });

  /// The state to report focus and hover to.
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
    widget.visibility
      ..setFocused(this, false)
      ..setHovered(this, false);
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
      child: Focus(
        focusNode: _node,
        child: MouseRegion(
          hitTestBehavior: HitTestBehavior.deferToChild,
          onEnter: (_) => widget.visibility.setHovered(this, true),
          onExit: (_) => widget.visibility.setHovered(this, false),
          child: widget.child,
        ),
      ),
    );
  }
}
