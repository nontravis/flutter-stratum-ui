import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';

/// Runs [onClick] for a mouse click on [child] that slipped, whose press a drag
/// of the viewer's own took.
///
/// A drag that starts off any control claims its press after 1 or 2 px, so it
/// wins against a zoom around the whole app, and the tap of the page then never
/// hears the click. A control under the press is not concerned: the drags leave
/// it the slack of a tap.
class MediaViewerSlippedClicks extends StatefulWidget {
  const new({
    super.key,
    required this.handOff,
    required this.onClick,
    required this.child,
  });

  /// The viewer's swipe, which knows whose drag took a press.
  final MediaViewerHandOff? handOff;

  /// Runs right after the release was told to every listener.
  final VoidCallback onClick;

  final Widget child;

  @override
  State<MediaViewerSlippedClicks> createState() =>
      _MediaViewerSlippedClicksState();
}

class _MediaViewerSlippedClicksState extends State<MediaViewerSlippedClicks> {
  /// The press followed now; null once it slipped too far for a click.
  PointerDownEvent? _click;

  void _onPointerDown(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    _click = event;
    GestureBinding.instance.pointerRouter.addRoute(event.pointer, _follow);
  }

  void _follow(PointerEvent event) {
    _click = clickAt(event.position, _click);
    if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
    GestureBinding.instance.pointerRouter.removeRoute(event.pointer, _follow);
    final isClick = _click != null && event is PointerUpEvent;
    _click = null;
    if (!mounted || !isClick) return;
    if (widget.handOff?.leavesClick(event.pointer) ?? false) widget.onClick();
  }

  @override
  Widget build(BuildContext context) =>
      Listener(onPointerDown: _onPointerDown, child: widget.child);
}
