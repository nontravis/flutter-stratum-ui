import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a scrollbar for the vertical scroll view inside [child], over
/// [child] and between the viewer's chrome, on every platform.
///
/// The bar stays in place and in reach while [child] zooms. A press on the
/// track scrolls one viewport, so no drag is needed.
class MediaViewerScrollbar extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.insets,
    required this.child,
  });

  /// Scrolls the view inside [child].
  final ScrollController controller;

  /// The room the chrome takes, which the bar keeps clear of.
  final ValueListenable<EdgeInsets> insets;

  final Widget child;

  @override
  State<MediaViewerScrollbar> createState() => _MediaViewerScrollbarState();
}

class _MediaViewerScrollbarState extends State<MediaViewerScrollbar> {
  /// The room the bar's own box fills, which the scroll view does not.
  final GlobalKey _track = GlobalKey();

  /// Where the scroll view stands; null until it first lays out.
  ScrollMetrics? _metrics;

  bool get _overflows {
    final metrics = _metrics;
    return metrics != null && metrics.maxScrollExtent > metrics.minScrollExtent;
  }

  bool _onMetrics(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    final didOverflow = _overflows;
    _metrics = metrics;
    if (_overflows != didOverflow) {
      setState(() {});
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
            return PositionedDirectional(
              end: 0,
              top: insets.top,
              bottom: insets.bottom,
              width: _barTarget,
              child: bar!,
            );
          },
          child: _bar(context),
        ),
    ],
  );

  Widget _bar(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) => true,
        child: StratumScrollbar(
          controller: widget.controller,
          customStyle: StratumScrollbarStyle(
            visibility: StratumScrollbarVisibility.always,
            thumbColor: StratumTheme.of(
              context,
              themeMode: ThemeMode.dark,
            ).color.misc.scrollbar,
          ),
          child: SizedBox.expand(key: _track),
        ),
      );
}

/// The width that takes a press on the bar, the least WCAG 2.2 AA allows.
const double _barTarget = 24;
