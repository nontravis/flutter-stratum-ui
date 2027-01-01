import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's own route with no motion, so a bare viewer in [builder] stands
/// as one that `showMediaViewer` opens.
Route<void> viewerRoute(WidgetBuilder builder) => MediaViewerRoute(
  builder: builder,
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
  curve: Curves.linear,
  carry: (child) => child,
);
