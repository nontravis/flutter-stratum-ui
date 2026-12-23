import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Centers [child] between the viewer's bars, shown or hidden, and scrolls one
/// that does not fit there over the whole window.
///
/// The bars' room is scroll padding, as on a text page, so every part scrolls
/// clear of them, however little they leave free. A control that takes focus
/// scrolls out from under them on its own.
class MediaViewerBetweenBars extends StatefulWidget {
  const new({super.key, required this.isInView, required this.child});

  /// Whether the page is the item in view; another one keeps the room it had,
  /// so a neighbor's caption never moves it.
  final bool isInView;

  final Widget child;

  @override
  State<MediaViewerBetweenBars> createState() => _MediaViewerBetweenBarsState();
}

class _MediaViewerBetweenBarsState extends State<MediaViewerBetweenBars> {
  final _scroll = ScrollController();

  /// Stands in for the chrome of a page shown outside a viewer.
  final _noChrome = MediaViewerChromeExtents();

  /// The room the bars take, as of the last time the page was in view.
  EdgeInsets? _room;

  /// The padding the page scrolls clear of now.
  EdgeInsets _padding = EdgeInsets.zero;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_showFocused);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_showFocused);
    _scroll.dispose();
    _noChrome.dispose();
    super.dispose();
  }

  /// Scrolls the control that took focus clear of the bars, since the focus
  /// itself scrolls it no further than into the window.
  void _showFocused() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted || !_scroll.hasClients) return;
    final owner = focused
        .findAncestorStateOfType<_MediaViewerBetweenBarsState>();
    if (!identical(owner, this)) return;
    final box = focused.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final viewport = RenderAbstractViewport.of(box);
    final atTop = viewport.getOffsetToReveal(box, 0).offset - _padding.top;
    final atBottom =
        viewport.getOffsetToReveal(box, 1).offset + _padding.bottom;
    final position = _scroll.position;
    final target = clampDouble(
      clampDouble(
        position.pixels,
        math.min(atTop, atBottom),
        math.max(atTop, atBottom),
      ),
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target != position.pixels) position.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final insets = MediaQuery.viewPaddingOf(context);
    return ValueListenableBuilder(
      valueListenable: viewer?.chromeExtents ?? _noChrome,
      builder: (context, extents, child) {
        if (widget.isInView || _room == null) _room = extents;
        final room = _room!;
        _padding = EdgeInsets.fromLTRB(
          insets.left,
          room.top,
          insets.right,
          math.max(room.bottom, insets.bottom),
        );
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            controller: _scroll,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(padding: _padding, child: child),
            ),
          ),
        );
      },
      child: Center(child: widget.child),
    );
  }
}
