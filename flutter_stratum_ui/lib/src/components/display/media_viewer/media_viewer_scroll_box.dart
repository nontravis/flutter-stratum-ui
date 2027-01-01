import 'package:flutter/gestures.dart'
    show GestureBinding, PointerScrollEvent, PointerSignalEvent;
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart'
    show MediaViewerSwipeArea;
import 'package:material_ui/material_ui.dart' hide Badge;

/// Grows with its [child] up to the height its parent allows, then scrolls.
///
/// Once it scrolls, a wheel that moves mostly up or down stays with it, so a
/// burst that reaches its end never pages the viewer; a viewer in a page that
/// scrolls hands that burst to the page.
///
/// Pads nothing for the window's safe-area insets: the band around it already
/// places them.
class MediaViewerScrollBox extends StatefulWidget {
  const new({super.key, required this.child});

  /// The content that scrolls once taller than the room.
  final Widget child;

  @override
  State<MediaViewerScrollBox> createState() => _MediaViewerScrollBoxState();
}

class _MediaViewerScrollBoxState extends State<MediaViewerScrollBox> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Takes a vertical wheel event the list itself leaves, at its end, so the
  /// viewer never reads it as a page step.
  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scroll.hasClients) return;
    // A page around the viewer scrolls on by it.
    if (!(MediaViewerSwipeArea.of(context)?.standsAlone ?? true)) return;
    final position = _scroll.position;
    final delta = event.scrollDelta;
    if (position.maxScrollExtent <= position.minScrollExtent ||
        delta.dy.abs() <= delta.dx.abs()) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (event) => event.respond(allowPlatformDefault: false),
    );
  }

  /// Runs below the list, whose own scroll would else take the vertical part of
  /// a swipe that pages.
  void _onSideways(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final swipe = MediaViewerSwipeArea.of(context);
    if (swipe != null && swipe.isSideways(event)) swipe.claim(event);
  }

  @override
  Widget build(BuildContext context) {
    // The scroll stays here, so its overscroll never pulls the viewer's item.
    return NotificationListener<ScrollNotification>(
      onNotification: (_) => true,
      child: Listener(
        onPointerSignal: _onWheel,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: ListViewLayout.builder(
            controller: _scroll,
            shrinkWrap: true,
            // The child then repaints with the list, so a paint that depends on
            // the scroll follows it within the same frame.
            addRepaintBoundaries: false,
            itemCount: 1,
            itemBuilder: (_, _) => Listener(
              behavior: HitTestBehavior.opaque,
              onPointerSignal: _onSideways,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
