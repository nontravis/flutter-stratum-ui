import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Opens the full-screen media viewer on [items] at [initialIndex], over the
/// app.
///
/// Enlarges from the opener's widget that shares the start item's hero tag,
/// else fades in; both become a fade when motion is reduced. Completes when
/// the viewer closes. A debug build asserts on an empty [items] or an
/// [initialIndex] outside it; a release build opens nothing for an empty list
/// and opens at the nearest valid index otherwise.
///
/// [useRootNavigator], the default, pushes the route on the root navigator, so
/// it also covers what sits outside a nested navigator, such as a tab bar;
/// false pushes it on the nearest navigator.
///
/// A null label reads the built-in text in the app's language.
Future<void> showMediaViewer(
  BuildContext context, {
  required List<MediaViewerItem> items,
  int initialIndex = 0,
  List<MediaViewerAction> actions = const [],
  String? semanticLabel,
  String? zoomInLabel,
  String? zoomOutLabel,
  String? nextLabel,
  String? previousLabel,
  String? videoBadgeLabel,
  String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder,
  bool useRootNavigator = true,
}) {
  assert(items.isNotEmpty, 'showMediaViewer needs at least one item.');
  assert(
    initialIndex >= 0 && initialIndex < items.length,
    'showMediaViewer initialIndex $initialIndex lies outside the '
    '${items.length} items.',
  );
  if (items.isEmpty) return Future<void>.value();
  final motion = context.theme.animation.normal;
  final duration = motion.duration ?? Duration.zero;
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final carry = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  ).wrap;
  return navigator.push(
    MediaViewerRoute(
      transitionDuration: duration,
      reverseTransitionDuration: motion.reverseDuration ?? duration,
      curve: motion.curve ?? Curves.easeInOutSine,
      carry: carry,
      builder: (_) => MediaViewer(
        items: items,
        initialIndex: initialIndex,
        actions: actions,
        semanticLabel: semanticLabel,
        zoomInLabel: zoomInLabel,
        zoomOutLabel: zoomOutLabel,
        nextLabel: nextLabel,
        previousLabel: previousLabel,
        videoBadgeLabel: videoBadgeLabel,
        positionLabelBuilder: positionLabelBuilder,
      ),
    ),
  );
}
