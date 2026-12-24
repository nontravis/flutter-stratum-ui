import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show BoxHitTestResult, RenderProxyBox;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar_press_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a scrollbar for the vertical scroll view inside [child], over
/// [child] and between the viewer's chrome, on every platform.
///
/// The bar stays in place and in reach while [child] zooms, and takes a press
/// across its whole box, the platform's tap target wide. A tap on the track
/// scrolls by the room between the chrome, so no drag is needed and no line is
/// passed over. Any other press on the track, off the thumb, goes to [child].
class MediaViewerScrollbar extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.insets,
    required this.overlap,
    this.zoom,
    required this.child,
  });

  /// Scrolls the view inside [child].
  final ScrollController controller;

  /// The room the chrome takes, which the bar keeps clear of.
  final ValueListenable<EdgeInsets> insets;

  /// The length of [child] at 1x that a tap on the track keeps in view.
  final double overlap;

  /// The zoom around [child], which tells the side buttons to stay clear of the
  /// bar and where [child]'s reading column ends; null on a page that is not
  /// in view.
  final MediaViewerZoomController? zoom;

  final Widget child;

  @override
  State<MediaViewerScrollbar> createState() => MediaViewerScrollbarState();
}

/// The state of [MediaViewerScrollbar], which tells its child where the bar is.
class MediaViewerScrollbarState extends State<MediaViewerScrollbar> {
  /// The room the bar's own box fills, which the scroll view does not.
  final GlobalKey _track = GlobalKey();

  /// Where the scroll view stands; null until it first lays out.
  ScrollMetrics? _metrics;

  bool get _overflows {
    final metrics = _metrics;
    return metrics != null && metrics.maxScrollExtent > metrics.minScrollExtent;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tellColumn();
  }

  @override
  void didUpdateWidget(MediaViewerScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoom == widget.zoom) return;
    _dropWidths(oldWidget.zoom);
    _tellColumn();
    _syncSideRoom();
  }

  @override
  void dispose() {
    _dropWidths(widget.zoom);
    super.dispose();
  }

  void _tellColumn() => widget.zoom?.columnWidth.hold(
    this,
    StratumTheme.of(context).layouts.maxWidthRead,
  );

  void _dropWidths(MediaViewerZoomController? zoom) {
    zoom?.sideRoom.drop(this);
    zoom?.columnWidth.drop(this);
  }

  void _syncSideRoom() {
    final room = widget.zoom?.sideRoom;
    if (_overflows) {
      room?.hold(this, TapTargetSize.currentMinimum.width);
    } else {
      room?.drop(this);
    }
  }

  /// How far a tap on the track scrolls: the part of [MediaViewerScrollbar]'s
  /// child seen between the chrome, less the overlap.
  double _pageExtent() {
    final track = _track.currentContext?.size?.height ?? 0;
    final seen = track / (widget.zoom?.scale ?? 1);
    return math.max(seen - widget.overlap, seen / 2);
  }

  /// Whether the bar's box holds the point at [global].
  bool holds(Offset global) {
    final box = _track.currentContext?.findRenderObject() as RenderBox?;
    return box != null &&
        (Offset.zero & box.size).contains(box.globalToLocal(global));
  }

  bool _onMetrics(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    final didOverflow = _overflows;
    _metrics = metrics;
    if (_overflows != didOverflow) {
      setState(() {});
      _syncSideRoom();
    } else {
      _tellBar();
    }
    return false;
  }

  /// Tells the bar where the scroll view stands, in a viewport as long as the
  /// bar's own box, since a scrollbar else hears only a view it wraps.
  void _tellBar() {
    final track = _track.currentContext;
    final metrics = _metrics;
    if (!mounted || track == null || metrics == null) return;
    ScrollMetricsNotification(
      metrics: metrics.copyWith(viewportDimension: track.size?.height),
      context: track,
    ).dispatch(track);
  }

  @override
  Widget build(BuildContext context) => StackLayout(
    fit: StackFit.expand,
    children: [
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) =>
            _onMetrics(notification.metrics, notification.depth),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) =>
              _onMetrics(notification.metrics, notification.depth),
          child: widget.child,
        ),
      ),
      if (_overflows)
        ValueListenableBuilder(
          valueListenable: widget.insets,
          builder: (context, insets, bar) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _tellBar());
            final sides = MediaQuery.viewPaddingOf(context);
            return PositionedDirectional(
              end: Directionality.of(context) == TextDirection.rtl
                  ? sides.left
                  : sides.right,
              top: insets.top,
              bottom: insets.bottom,
              width: TapTargetSize.currentMinimum.width,
              child: _PassThrough(child: bar),
            );
          },
          child: _bar(context),
        ),
    ],
  );

  Widget _bar(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) => true,
        child: ScrollbarPressScope(
          pageExtent: _pageExtent,
          child: StratumScrollbar(
            controller: widget.controller,
            // The other looks bring arrow buttons, smaller than a tap target,
            // and the light colors of a light app.
            look: StratumScrollbarLook.custom,
            customStyle: StratumScrollbarStyle(
              visibility: StratumScrollbarVisibility.always,
              thumbColor: StratumTheme.of(
                context,
                themeMode: ThemeMode.dark,
              ).color.misc.scrollbar,
            ),
            child: SizedBox.expand(key: _track),
          ),
        ),
      );
}

/// Lets what lies under [child] hear each pointer after [child] has.
class _PassThrough extends SingleChildRenderObjectWidget {
  const new({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPassThrough();
}

class _RenderPassThrough extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    super.hitTest(result, position: position);
    return false;
  }
}
