import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show
        RenderMetaData,
        RenderSemanticsGestureHandler,
        SemanticsAnnotationsMixin;
import 'package:flutter/widgets.dart' show TextSpan, VoidCallback;
import 'package:meta/meta.dart';

/// Marks a tap handler that a screen reader is not told of, as the `metaData`
/// of a `MetaData` around it, so a [SlippedPress] finds it too.
@internal
class TapTarget {
  const new(this.onTap);

  final VoidCallback onTap;
}

/// A mouse press that a drag may take from the control under it.
///
/// A drag claims a mouse after 1 or 2 px, while a tap may slip 18 px, so the
/// drag wins every click that slips. The gesture that took the press gives such
/// a click back as the drag ends, and stays free to claim early, so it still
/// wins against any other drag.
///
/// A control is what offers its tap to a screen reader, whatever widget draws
/// it, a link in a text, or a [TapTarget].
@internal
class SlippedPress {
  new _(this._press);

  /// Follows the press of [event]; null for anything but a mouse's primary
  /// button, whose drags alone claim before a tap gives up.
  static SlippedPress? of(PointerEvent event) =>
      event is PointerDownEvent &&
          event.kind == PointerDeviceKind.mouse &&
          event.buttons & kPrimaryButton != 0
      ? SlippedPress._(event)
      : null;

  final PointerDownEvent _press;
  late Offset _place = _press.position;
  double _farthest = 0;
  double _path = 0;
  VoidCallback? _control;

  /// Whether the press may still be a click.
  bool get isClick => _farthest <= kTouchSlop;

  /// What the control under the press does on a tap, for a press that slipped
  /// and stayed a click; null when there is nothing to give back. Some drags
  /// count the way a mouse went, so a wobble over the press is a slip as well.
  VoidCallback? get click =>
      isClick && _path > kPrecisePointerHitSlop ? _control : null;

  /// Notes that the mouse is at the global [position].
  void moveTo(Offset position) {
    _path += (position - _place).distance;
    _place = position;
    final distance = (position - _press.position).distance;
    if (distance > _farthest) _farthest = distance;
  }

  /// Notes that a drag took the press, before it moves anything.
  void take() {
    final result = HitTestResult();
    GestureBinding.instance.hitTestInView(
      result,
      _press.position,
      _press.viewId,
    );
    for (final HitTestEntry(:target) in result.path) {
      _control = _tapOf(target);
      if (_control != null) return;
    }
  }

  static VoidCallback? _tapOf(HitTestTarget target) => switch (target) {
    RenderSemanticsGestureHandler(:final onTap) => onTap,
    SemanticsAnnotationsMixin(:final properties) => properties.onTap,
    RenderMetaData(metaData: TapTarget(:final onTap)) => onTap,
    TextSpan(recognizer: TapGestureRecognizer(:final onTap)) => onTap,
    _ => null,
  };
}
