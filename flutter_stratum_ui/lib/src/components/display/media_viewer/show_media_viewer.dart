import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Opens the full-screen media viewer on [items] at [initialIndex], over the
/// app.
///
/// Enlarges from the opener's `SharedElement` that shares the start item's
/// tag, drawn from the picture that widget already shows, while the black
/// ground and the controls fade in; with no such widget, or with motion
/// reduced, the picture shows in place as they fade. The close shrinks back
/// or fades out. Completes when the viewer closes. While a viewer on the same
/// navigator opens or closes, opens nothing and completes at once. A debug
/// build asserts on an empty [items] or an [initialIndex] outside it; a
/// release build opens nothing for an empty list and opens at the nearest
/// valid index otherwise.
///
/// [useRootNavigator], the default, pushes the route on the root navigator, so
/// it also covers what sits outside a nested navigator, such as a tab bar;
/// false pushes it on the nearest navigator.
///
/// [previewers] show the file kinds the viewer cannot, such as a PDF; with
/// none that can, such a file shows the cannot-preview card.
///
/// [playbackFactory] plays a video or audio clip in place; with none, a video
/// shows its poster, and an audio file its cover or its file mark.
/// [startFirstClip] starts the clip the viewer opens on as it opens; left
/// false, every clip waits for a press of play. [playerLabels] replace words of
/// the players; left null, they read the built-in ones.
///
/// A null label reads the built-in text in the app's language.
Future<void> showMediaViewer(
  BuildContext context, {
  required List<MediaViewerItem> items,
  int initialIndex = 0,
  List<MediaViewerAction> actions = const [],
  List<MediaViewerPreviewer> previewers = const [],
  MediaPlaybackFactory? playbackFactory,
  bool startFirstClip = false,
  MediaPlayerLabels? playerLabels,
  String? semanticLabel,
  String? zoomInLabel,
  String? zoomOutLabel,
  String? nextLabel,
  String? previousLabel,
  String? moreLabel,
  String? videoBadgeLabel,
  String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder,
  String? savedLabel,
  String? copiedLabel,
  String? noAppLabel,
  String Function(String action)? actionFailedLabelBuilder,
  String Function(String action)? actionUnsupportedLabelBuilder,
  String? emptyFileLabel,
  String? tooLongLabel,
  String? cannotPreviewLabel,
  String? openWithLabel,
  String? retryLabel,
  String? fileFailedLabel,
  String? loadFailedLabel,
  String Function(int page, int count)? pdfPageLabelBuilder,
  bool useRootNavigator = true,
}) {
  assert(items.isNotEmpty, 'showMediaViewer needs at least one item.');
  assert(
    initialIndex >= 0 && initialIndex < items.length,
    'showMediaViewer initialIndex $initialIndex lies outside the '
    '${items.length} items.',
  );
  if (items.isEmpty) return Future<void>.value();
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  // Another open would turn the flight the moving viewer already runs, which
  // ends a frame after the route does.
  if (MediaViewerRoute.isAnimatingOn(navigator)) return Future<void>.value();
  final motion = context.theme.animation.normal;
  final duration = motion.duration ?? Duration.zero;
  final carry = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  ).wrap;
  return navigator.push(
    MediaViewerRoute(
      transitionDuration: duration,
      // The close mirrors the open's morph, so it keeps the open's length
      // rather than the theme's shorter reverse.
      reverseTransitionDuration: duration,
      curve: motion.curve ?? Curves.easeInOutSine,
      carry: carry,
      tags: {for (final item in items) ?item.tag},
      builder: (_) => MediaViewer(
        items: items,
        initialIndex: initialIndex,
        actions: actions,
        previewers: previewers,
        playbackFactory: playbackFactory,
        startFirstClip: startFirstClip,
        playerLabels: playerLabels,
        semanticLabel: semanticLabel,
        zoomInLabel: zoomInLabel,
        zoomOutLabel: zoomOutLabel,
        nextLabel: nextLabel,
        previousLabel: previousLabel,
        moreLabel: moreLabel,
        videoBadgeLabel: videoBadgeLabel,
        positionLabelBuilder: positionLabelBuilder,
        savedLabel: savedLabel,
        copiedLabel: copiedLabel,
        noAppLabel: noAppLabel,
        actionFailedLabelBuilder: actionFailedLabelBuilder,
        actionUnsupportedLabelBuilder: actionUnsupportedLabelBuilder,
        emptyFileLabel: emptyFileLabel,
        tooLongLabel: tooLongLabel,
        cannotPreviewLabel: cannotPreviewLabel,
        openWithLabel: openWithLabel,
        retryLabel: retryLabel,
        fileFailedLabel: fileFailedLabel,
        loadFailedLabel: loadFailedLabel,
        pdfPageLabelBuilder: pdfPageLabelBuilder,
      ),
    ),
  );
}
