import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestEntry,
        BoxHitTestResult,
        RenderMouseRegion,
        RenderObject,
        RenderProxyBox;
import 'package:flutter/semantics.dart' show SemanticsConfiguration;
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Tells whether a mouse press on [child] stands on something that wants the
/// click, for the drags above it.
///
/// A mouse drag claims its press after 1 or 2 px, while a tap may slip 18 px.
/// So a drag that starts on a control waits out the slack of a tap, and the
/// control gets the click itself; one that starts anywhere else claims early,
/// and wins against any other drag.
///
/// What wants the click is what offers a screen reader a tap or a value to
/// change, what shows the click pointer, and a link in a text. A control that
/// does none of these loses a click that slips.
@internal
class ClickWatch extends SingleChildRenderObjectWidget {
  const new({super.key, required this.onPress, required super.child});

  /// Runs as a mouse button comes down, before every listener above this widget
  /// hears it; a button other than the primary one clicks no control.
  final void Function({required bool isOnControl}) onPress;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderClickWatch(onPress);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderClickWatch).onPress = onPress;
}

/// Holds [under], the entries the child added, the deepest first.
final class _WatchEntry extends BoxHitTestEntry {
  new(super.target, super.localPosition, this.under);

  final Iterable<HitTestEntry> under;
}

class _RenderClickWatch extends RenderProxyBox {
  new(this.onPress);

  void Function({required bool isOnControl}) onPress;

  /// In the path also where the child takes nothing, so each press is told.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final start = result.path.length;
    final isHit = hitTestChildren(result, position: position);
    final count = result.path.length - start;
    final under = result.path.skip(start).take(count);
    result.add(_WatchEntry(this, position, under));
    return isHit;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is! PointerDownEvent || entry is! _WatchEntry) return;
    if (event.kind != PointerDeviceKind.mouse) return;
    final isPrimary = event.buttons & kPrimaryButton != 0;
    onPress(
      isOnControl:
          isPrimary && entry.under.any((under) => _wantsClick(under.target)),
    );
  }

  bool _wantsClick(HitTestTarget target) => switch (target) {
    TextSpan(:final recognizer) => recognizer != null,
    RenderMouseRegion(:final cursor) when _isClickPointer(cursor) => true,
    RenderObject() => _offersClick(target),
    _ => false,
  };

  /// A native app draws the arrow over a control, whose cursor still says that
  /// it takes a click.
  static bool _isClickPointer(MouseCursor cursor) =>
      cursor == SystemMouseCursors.click ||
      cursor == WidgetStateMouseCursor.clickable ||
      cursor == WidgetStateMouseCursor.adaptiveClickable;

  /// Whether [target] offers a screen reader what a click does.
  bool _offersClick(RenderObject target) {
    final config = SemanticsConfiguration();
    target.describeSemanticsConfiguration(config);
    return config.onTap != null ||
        config.onIncrease != null ||
        config.onDecrease != null;
  }
}

/// A pan and a pinch that leave a mouse press on a control the slack of a tap.
///
/// Flutter's own claims a mouse after 2 px, whatever settings it gets.
@internal
class ClickScaleGestureRecognizer extends ScaleGestureRecognizer {
  new({super.debugOwner, super.supportedDevices});

  /// Whether the press that comes down now stands on a control; null for never.
  ValueGetter<bool>? isOnControl;

  /// The press that may still be a control's click.
  PointerDownEvent? _click;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    final isMouse = event.kind == PointerDeviceKind.mouse;
    _click = isMouse && (isOnControl?.call() ?? false) ? event : null;
  }

  @override
  void handleEvent(PointerEvent event) {
    _click = clickAt(event.position, _click);
    super.handleEvent(event);
  }

  @override
  void resolve(GestureDisposition disposition) {
    if (_click != null && disposition == GestureDisposition.accepted) return;
    super.resolve(disposition);
  }
}

/// The [press] of a mouse while its release at the global [position] is still a
/// click, else null; a mouse that comes back is no click again.
@internal
PointerDownEvent? clickAt(Offset position, PointerDownEvent? press) =>
    press != null && (position - press.position).distance <= kTouchSlop
    ? press
    : null;
