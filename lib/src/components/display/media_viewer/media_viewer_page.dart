import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_geometry.dart'
    show stripPictureBox;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most pixels the zoom detail decodes, about 64 MB as RGBA.
const int _detailPixelBudget = 16 * 1000 * 1000;

/// One item's page: its picture contained in the window, the failed look
/// when the picture fails, and a video's poster with its badge.
///
/// The picture shows the preview until it arrives, then crossfades to it on
/// the theme's normal motion. The page reads as one image node named by the
/// item's label, else [positionLabelBuilder]'s text, else the built-in
/// position phrase. Enlarges from and shrinks to the opener's widget that
/// shares the item's hero tag, unless motion is reduced; else it fades out
/// with the viewer's close.
class MediaViewerPage extends StatelessWidget {
  const new({
    super.key,
    required this.item,
    required this.position,
    required this.count,
    this.zoom,
    this.isDetailed = false,
    this.isScrubbing = false,
    this.wasScrubbed = false,
    this.customActions,
    this.videoBadgeLabel,
    this.positionLabelBuilder,
    this.onTap,
    this.onDoubleTap,
    this.onWheelStep,
  });

  /// The item to draw.
  final MediaViewerItem item;

  /// The one-based place of [item] among the viewer's items.
  final int position;

  /// How many items the viewer holds.
  final int count;

  /// Zooms and pans the picture; null shows it fixed at 1×, in the same
  /// widgets, so the picture stays mounted when the page becomes current.
  final MediaViewerZoomController? zoom;

  /// Whether to draw the picture at full detail, up to what the highest zoom
  /// shows, over the window-size decode; the window-size picture stays until
  /// the detailed one is ready.
  final bool isDetailed;

  /// Whether the strip is being scrubbed past this page: it draws the
  /// preview, else its thumbnail's decode, and loads no full picture until
  /// the strip rests.
  final bool isScrubbing;

  /// Whether the strip scrubbed to this page: until its full picture
  /// arrives it keeps the thumbnail's decode, and crossfades from it.
  final bool wasScrubbed;

  /// Runs when the picture is tapped; null makes the picture take no tap.
  /// The picture adds no Tab stop and no button node.
  final VoidCallback? onTap;

  /// Runs when a double tap on the picture zooms it.
  final VoidCallback? onDoubleTap;

  /// Runs once per wheel burst over the picture at 1×, with 1 for the next
  /// item and -1 for the previous one.
  final ValueChanged<int>? onWheelStep;

  /// The screen-reader actions on the item's node, by name; null offers none.
  final Map<CustomSemanticsAction, VoidCallback>? customActions;

  /// The video badge's text; null reads the built-in label.
  final String? videoBadgeLabel;

  /// Words the position of [item]; null reads the built-in phrase.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final isVideo = item.isVideo;
    final tag = item.heroTag;
    final opener = tag == null
        ? null
        : MediaViewerRoute.openerPictureOf(context, tag);
    final picture = _picture(context, theme, labels, isVideo, opener);
    final curve = curveOf(theme.animation.normal);
    return Semantics(
      container: true,
      image: true,
      label: _name(labels, isVideo),
      customSemanticsActions: customActions,
      child: ExcludeSemantics(
        child: MediaViewerItemFade(
          opacity: MediaViewerRoute.itemFadeOf(context),
          child: StackLayout(
            fit: StackFit.expand,
            children: [
              _tappable(
                _zoomed(
                  tag == null
                      ? picture
                      : HeroMode(
                          enabled: !context.reducesMotion,
                          child: Hero(
                            tag: tag,
                            curve: curve,
                            reverseCurve: curve,
                            flightShuttleBuilder: _shuttle,
                            child: picture,
                          ),
                        ),
                ),
              ),
              if (isVideo) _badge(labels),
            ],
          ),
        ),
      ),
    );
  }

  /// Flies the opening picture laid out once at the window's size and scaled
  /// to the flight, so it decodes once rather than at each size it passes;
  /// the close flies the opener's own widget, as Flutter does.
  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final destination = (toHeroContext.widget as Hero).child;
    if (direction == HeroFlightDirection.pop) return destination;
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox.fromSize(
        size: MediaQuery.sizeOf(toHeroContext),
        child: destination,
      ),
    );
  }

  /// Sits above the zoom, whose double tap reads a tap a detector above it
  /// leaves free.
  Widget _tappable(Widget picture) {
    final onTap = this.onTap;
    if (onTap == null) return picture;
    return StratumInkWell(
      canRequestFocus: false,
      excludeFromSemantics: true,
      disabledPressAnimation: true,
      enableFeedback: false,
      tapTargetSize: TapTargetSize.shrinkWrap,
      themeMode: ThemeMode.dark,
      onTap: onTap,
      child: picture,
    );
  }

  Widget _zoomed(Widget picture) => MediaViewerZoom(
    controller: zoom,
    onDoubleTap: onDoubleTap,
    onWheelStep: onWheelStep,
    child: picture,
  );

  String _name(StratumLabels labels, bool isVideo) =>
      item.semanticLabel ??
      positionLabelBuilder?.call(position, count, item) ??
      (isVideo
          ? labels.mediaVideoPhrase(position, count)
          : labels.mediaImagePhrase(position, count));

  /// The window picture, drawn from [opener], the picture the opener's
  /// widget already shows, while the route opens, and loaded only after.
  Widget _picture(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
    bool isVideo,
    ui.Image? opener,
  ) {
    final openerPicture = opener == null
        ? null
        : RawImage(
            image: opener,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          );
    final preview = item.preview;
    final previewImage = preview == null
        ? null
        : Image(
            image: _windowSized(context, preview),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          );
    final windowPicture = isScrubbing
        ? previewImage ?? _thumbnailPicture(context, theme)
        : CoverPicture(
            image: item.picture,
            fit: BoxFit.contain,
            fadeDuration: loadingFillDuration(context, theme.animation),
            fadeCurve: curveOf(theme.animation.normal),
            placeholderBuilder:
                openerPicture == null && preview == null && !wasScrubbed
                ? null
                : (_) =>
                      openerPicture ??
                      previewImage ??
                      _thumbnailPicture(context, theme),
            errorBuilder: (_, _, _) => MediaPlaceholder(
              icon: isVideo
                  ? PhosphorIconsFill.filmStrip
                  : PhosphorIconsFill.image,
              showIcon: true,
              label: isVideo
                  ? labels.videoUnavailableLabel
                  : labels.imageUnavailableLabel,
            ),
          );
    final shown = openerPicture == null
        ? windowPicture
        : ValueListenableBuilder<bool>(
            valueListenable: MediaViewerRoute.isOpenedOf(context),
            builder: (_, isOpened, _) =>
                isOpened ? windowPicture : openerPicture,
          );
    return StackLayout(
      fit: StackFit.expand,
      children: [shown, if (isDetailed) _detail(context)],
    );
  }

  /// The picture as its strip thumbnail decodes it, the same provider, so
  /// the decode the thumbnail made is the one drawn.
  Widget _thumbnailPicture(BuildContext context, StratumTheme theme) => Image(
    image: CoverResizeImage(
      item.picture,
      box: stripPictureBox(theme.space.xl6),
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    ),
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );

  /// The picture decoded at up to the highest zoom's size, capped to
  /// [_detailPixelBudget], drawn only once it has a frame, over the same box
  /// as the window-size one.
  Widget _detail(BuildContext context) {
    final zoomed =
        MediaQuery.sizeOf(context) *
        MediaQuery.devicePixelRatioOf(context) *
        MediaViewerZoomController.maxScale;
    final fit = math.min(
      1.0,
      math.sqrt(_detailPixelBudget / (zoomed.width * zoomed.height)),
    );
    final box = zoomed * fit;
    return Image(
      image: ResizeImage(
        item.picture,
        width: fit < 1 ? box.width.floor() : box.width.ceil(),
        height: fit < 1 ? box.height.floor() : box.height.ceil(),
        policy: ResizeImagePolicy.fit,
      ),
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      frameBuilder: (_, child, frame, _) =>
          frame == null ? const SizedBox.shrink() : child,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }

  /// Decodes [image] at most at the window's size, the most a page draws.
  ImageProvider _windowSized(BuildContext context, ImageProvider image) {
    final window =
        MediaQuery.sizeOf(context) * MediaQuery.devicePixelRatioOf(context);
    return ResizeImage(
      image,
      width: window.width.ceil(),
      height: window.height.ceil(),
      policy: ResizeImagePolicy.fit,
    );
  }

  /// The "Video" badge centered on the poster, passing every tap through.
  Widget _badge(StratumLabels labels) {
    return Align(
      alignment: Alignment.center,
      child: IgnorePointer(
        child: StratumBadge(
          label: videoBadgeLabel ?? labels.videoKindLabel,
          color: StratumBadgeColor.white,
        ),
      ),
    );
  }
}
