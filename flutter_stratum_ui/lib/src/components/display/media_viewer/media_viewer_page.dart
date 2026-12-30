import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_look.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_announcement.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_audio_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_between_bars.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_load_wait.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_slipped_clicks.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_spinner.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_geometry.dart'
    show stripPictureBox;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// What a screen reader reads [item] as at the one-based [position] of [count]:
/// its label, else the text of [positionLabelBuilder], else the built-in
/// phrase.
String mediaViewerItemName(
  StratumLabels labels,
  MediaViewerItem item, {
  required int position,
  required int count,
  String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder,
}) =>
    item.semanticLabel ??
    positionLabelBuilder?.call(position, count, item) ??
    switch ((item.isFile, item.isVideo)) {
      (true, _) => labels.mediaFilePhrase(position, count),
      (_, true) => labels.mediaVideoPhrase(position, count),
      _ => labels.mediaImagePhrase(position, count),
    };

/// One item's page: its picture contained in the window, the failed look
/// when the picture fails, and a video's poster with its badge.
///
/// A file item draws as a file page when [files] is set: it loads its file on
/// demand and shows the preview, else the cannot-preview card. A video or
/// audio file with a cover draws it as a picture instead, with no badge. With
/// no [files] a file item draws its cover, else its file mark.
///
/// A clip that [canPlay] draws as a clip page, with the player's own parts.
///
/// The picture shows the preview alone until it arrives, or the spinner once
/// nothing has stood on the page for [kMediaViewerLoadingDelay], then fades in
/// on the theme's normal motion. A picture flown from the opener stays up
/// instead.
///
/// The page reads as one image node named by the item's label, else
/// [positionLabelBuilder]'s text, else the built-in position phrase. Flies
/// from and to the opener's widget that shares the item's tag, as a shared
/// element; else it fades out with the viewer's close.
class MediaViewerPage extends StatelessWidget {
  const new({
    super.key,
    required this.item,
    required this.position,
    required this.count,
    this.zoom,
    this.handOff,
    this.isDetailed = false,
    this.isScrubbing = false,
    this.wasScrubbed = false,
    this.customActions,
    this.customActionsChanged,
    this.videoBadgeLabel,
    this.positionLabelBuilder,
    this.canPlay = false,
    this.session,
    this.playerLabels,
    this.files,
    this.cannotPreviewLabel,
    this.retryLabel,
    this.fileFailedLabel,
    this.loadFailedLabel,
    this.onTap,
    this.onDoubleTap,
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

  /// The viewer's swipe, which a sideways drag on the picture goes to while
  /// [zoom] is null.
  final MediaViewerHandOff? handOff;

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

  /// The viewer's cache of loaded files; a file item draws as a file page
  /// only when it is set.
  final MediaViewerFileCache? files;

  /// Whether the item is a clip that plays in place, which needs [files].
  final bool canPlay;

  /// The playback of the clip in view; null on every other page.
  final MediaViewerClipSession? session;

  /// Replace words of the player.
  final MediaPlayerLabels? playerLabels;

  /// The cannot-preview card's line; null reads the built-in text.
  final String? cannotPreviewLabel;

  /// The cannot-preview card's Retry text; null reads the built-in text.
  final String? retryLabel;

  /// The card's second line for a file that arrived and could not be opened;
  /// null reads the built-in text.
  final String? fileFailedLabel;

  /// The card's line after a failed load; null reads the built-in text.
  final String? loadFailedLabel;

  /// Runs when the picture is tapped; null makes the picture take no tap.
  /// The picture adds no Tab stop and no button node.
  final VoidCallback? onTap;

  /// Runs when a double tap on the picture zooms it.
  final VoidCallback? onDoubleTap;

  /// Reads the screen-reader actions on the item's node, by name; null offers
  /// none.
  final ValueGetter<Map<CustomSemanticsAction, VoidCallback>>? customActions;

  /// Tells that [customActions] now reads other actions, which rebuilds the
  /// item's node alone and never the page under it.
  final Listenable? customActionsChanged;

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
    final files = this.files;
    if (canPlay && files != null) return _clipPage(context, labels, files);
    final file = item.file;
    final isCoveredClip =
        item.picture != null && file != null && isPlayableFile(file);
    if (item.isFile && files != null && !isCoveredClip) {
      return _filePage(context, labels, files);
    }
    final tag = item.tag;
    return _node(
      isImage: true,
      label: _name(labels),
      child: MediaViewerItemFade(
        opacity: MediaViewerRoute.itemFadeOf(context),
        child: MediaViewerPictureWait(
          picture: item.picture,
          builder: (context, wait) {
            final picture = _picture(
              context,
              theme,
              labels,
              isVideo,
              wait: wait,
              load: wait.load,
            );
            return StackLayout(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  child: _tappable(
                    _zoomed(tag == null ? picture : _shared(picture, tag)),
                    onTap: onTap,
                  ),
                ),
                IgnorePointer(
                  child: _overPicture(theme, labels, isVideo, wait.load),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// What stands over the picture at 1x whatever its zoom: the spinner while it
  /// loads, at the center, and a video's badge there with the spinner below it.
  Widget _overPicture(
    StratumTheme theme,
    StratumLabels labels,
    bool isVideo,
    MediaViewerLoadWait wait,
  ) {
    final spinner = wait.isLate
        ? MediaViewerSpinner(wait: wait, isSpoken: zoom != null)
        : null;
    if (!isVideo) return Center(child: spinner);
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Spacer(),
        ExcludeSemantics(child: _badge(labels)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: theme.space.md),
            child: Align(alignment: Alignment.topCenter, child: spinner),
          ),
        ),
      ],
    );
  }

  /// A file item's page: one named node holding the file's own nodes, with
  /// the paging gestures of a picture at 1×.
  Widget _filePage(
    BuildContext context,
    StratumLabels labels,
    MediaViewerFileCache files,
  ) {
    return _node(
      label: _name(labels),
      child: _tappable(
        MediaViewerFilePage(
          item: item,
          name: _name(labels),
          files: files,
          isScrubbing: isScrubbing,
          zoom: zoom,
          handOff: handOff,
          onDoubleTap: onDoubleTap,
          imageBuilder:
              (context, held, wait, {required onDrawn, required onFailed}) =>
                  _picture(
                    context,
                    StratumTheme.of(context),
                    labels,
                    false,
                    source: HeldImage(held),
                    onDrawn: onDrawn,
                    onFailed: onFailed,
                    load: wait,
                  ),
          standInBuilder: _thumbnail,
          previewBuilder: item.picture == null && item.preview != null
              ? (context, fit, wait) =>
                    _preview(context, fit: fit, load: wait) ??
                    const SizedBox.shrink()
              : null,
          cannotPreviewLabel: cannotPreviewLabel,
          retryLabel: retryLabel,
          fileFailedLabel: fileFailedLabel,
          loadFailedLabel: loadFailedLabel,
        ),
        onTap: onTap,
      ),
    );
  }

  /// The page of a clip that plays, with the item's own picture under it.
  Widget _clipPage(
    BuildContext context,
    StratumLabels labels,
    MediaViewerFileCache files,
  ) {
    final name = _name(labels);
    final picture = item.picture;
    final preview = item.preview;
    final previewImage = preview == null
        ? null
        : _windowSized(context, mediaViewerGuardedImage(context, preview));
    return MediaViewerClipPage(
      item: item,
      name: name,
      session: session,
      files: files,
      poster: picture == null
          ? previewImage
          : mediaViewerGuardedImage(context, picture),
      posterPreview: previewImage,
      labels: playerLabels,
      hasSideButtons: count > 1,
      zoom: zoom,
      customActions: customActions,
      customActionsChanged: customActionsChanged,
      pictureBuilder: (context) => _clipPicture(context, labels),
      onTap: onTap,
      gesturesBuilder: (child, {required zooms, required onTap}) =>
          _tappable(zooms ? _zoomed(child) : _held(child), onTap: onTap),
      cardBuilder: (context, {required isNews}) =>
          _tooLargeCard(context, labels, name, files, isNews: isNews),
    );
  }

  /// A clip's poster or cover, which shows its preview and no spinner while it
  /// loads; a sound with no cover, or one that fails, shows its file mark.
  Widget _clipPicture(BuildContext context, StratumLabels labels) {
    final isAudio = item.clipKind == MediaClipKind.audio;
    final tag = item.tag;
    if (item.picture == null && isAudio) {
      return _mark(size: null);
    }
    return MediaViewerPictureWait(
      picture: item.picture,
      builder: (context, wait) {
        if (item.picture == null) {
          return _preview(context, load: wait.load) ?? const SizedBox.shrink();
        }
        final picture = _picture(
          context,
          StratumTheme.of(context),
          labels,
          !isAudio,
          onFailed: (_) => SharedElementLoadReport(
            load: SharedElementLoad.failed,
            child: isAudio ? _mark(size: null) : const SizedBox.shrink(),
          ),
          load: wait.load,
        );
        return tag == null ? picture : _shared(picture, tag);
      },
    );
  }

  /// The card of a clip over the size limit, which plays nothing.
  Widget _tooLargeCard(
    BuildContext context,
    StratumLabels labels,
    String name,
    MediaViewerFileCache files, {
    required bool isNews,
  }) {
    final line = cannotPreviewLabel ?? labels.mediaViewerCannotPreview;
    return _node(
      label: name,
      child: MediaViewerItemFade(
        opacity: MediaViewerRoute.fadeOf(context),
        child: StackLayout(
          fit: StackFit.expand,
          children: [
            _tappable(
              _held(
                MediaViewerBetweenBars(
                  isInView: session != null,
                  child: MediaViewerCannotPreview(
                    file: item.file!,
                    loadedSize: files.loadedSizeOf(item),
                    openWith: MediaViewerOpenWithButton.of(context, item),
                    cannotPreviewLabel: line,
                  ),
                ),
              ),
              onTap: onTap,
            ),
            if (isNews) MediaViewerAnnouncement(line),
          ],
        ),
      ),
    );
  }

  /// The item's one named node over [child], with its screen-reader actions.
  Widget _node({bool? isImage, required String label, required Widget child}) =>
      ListenableBuilder(
        listenable: customActionsChanged ?? Listenable.merge(const []),
        builder: (context, child) => Semantics(
          container: true,
          image: isImage,
          label: label,
          customSemanticsActions: customActions?.call(),
          child: child,
        ),
        child: child,
      );

  /// Sits above the zoom, whose double tap reads a tap a detector above it
  /// leaves free.
  Widget _tappable(Widget picture, {required VoidCallback? onTap}) {
    if (onTap == null) return picture;
    return MediaViewerSlippedClicks(
      handOff: handOff,
      // A mouse that pans a zoomed item clicks nothing.
      onClick: () {
        if (!(zoom?.isZoomed ?? false)) onTap();
      },
      child: StratumInkWell(
        canRequestFocus: false,
        excludeFromSemantics: true,
        disabledPressAnimation: true,
        enableFeedback: false,
        tapTargetSize: TapTargetSize.shrinkWrap,
        themeMode: ThemeMode.dark,
        // The whole window takes the tap, so a hand would mark nothing.
        mouseCursor: SystemMouseCursors.basic,
        onTap: onTap,
        child: picture,
      ),
    );
  }

  Widget _shared(Widget picture, Object tag) => SharedElement(
    tag: tag,
    pictureSize: item.pictureSize,
    fit: BoxFit.contain,
    borderRadius: BorderRadius.zero,
    child: picture,
  );

  /// Holds [child] at 1x with the paging gestures of a picture.
  Widget _held(Widget child) =>
      MediaViewerZoom(controller: null, handOff: handOff, child: child);

  Widget _zoomed(Widget picture) => MediaViewerZoom(
    controller: zoom,
    handOff: handOff,
    onDoubleTap: onDoubleTap,
    child: picture,
  );

  String _name(StratumLabels labels) => mediaViewerItemName(
    labels,
    item,
    position: position,
    count: count,
    positionLabelBuilder: positionLabelBuilder,
  );

  /// The window picture, with the detail picture over it once the zoom asks.
  /// A file item's ready image draws from [source], its loaded bytes, calls
  /// [onDrawn] each time it builds with a frame to show, and shows [onFailed]
  /// when they do not decode; the strip's thumbnail is the
  /// item's own cover, never a decode of [source]. [wait] hears how the load of
  /// a picture with no [source] goes, and [load] how its stand-in does.
  Widget _picture(
    BuildContext context,
    StratumTheme theme,
    StratumLabels labels,
    bool isVideo, {
    ImageProvider? source,
    VoidCallback? onDrawn,
    WidgetBuilder? onFailed,
    MediaViewerPictureWaitState? wait,
    required MediaViewerLoadWait load,
  }) {
    final unguarded = source ?? item.picture;
    // Only a file item with no cover has no picture.
    if (unguarded == null) return _mark();
    // Every decode of the picture below sits over this one guard.
    final picture = mediaViewerGuardedImage(context, unguarded);
    final previewImage = _preview(context, load: load);
    final tag = item.tag;
    // The flight draws the opener's decode, so the page loads its own once
    // the route has opened; with no decode to fly, or motion reduced, it
    // shows its preview and loads at once.
    final isCarried =
        !isScrubbing &&
        tag != null &&
        !context.reducesMotion &&
        MediaViewerRoute.isCarriedOf(context, tag);
    // A file's page has shown its preview since before the bytes came.
    final heldPreview = source == null ? null : previewImage;
    final windowPicture = isScrubbing
        ? previewImage ?? _thumbnail(context)
        : CoverPicture(
            image: picture,
            fit: BoxFit.contain,
            fadeDuration: loadingFillDuration(context, theme.animation),
            fadeCurve: curveOf(theme.animation.normal),
            placeholderBuilder:
                previewImage == null && !wasScrubbed && wait == null
                ? null
                : (context) {
                    wait?.onLoading(isHeld: () => _isFlown(context));
                    if (previewImage != null) return previewImage;
                    return wasScrubbed
                        ? _thumbnail(
                            context,
                            // A file's spinner stands over its cover.
                            onDrawn: source != null && item.picture != null
                                ? null
                                : load.onStandInDrawn,
                          )
                        : const SizedBox.shrink();
                  },
            // The flight's crossfade into the picture is the only fade at the
            // hand-off, so a carried picture shows at once.
            skipsFirstFade: (context) =>
                isCarried && heldPreview == null && _isFlown(context),
            pictureBuilder: (_, picture) {
              onDrawn?.call();
              wait?.onEnded();
              return SharedElementLoadReport(
                load: SharedElementLoad.loaded,
                child: picture,
              );
            },
            errorBuilder: (context, _, _) {
              wait?.onEnded();
              if (onFailed != null) return onFailed(context);
              return SharedElementLoadReport(
                load: SharedElementLoad.failed,
                child: MediaPlaceholder(
                  icon: isVideo
                      ? PhosphorIconsFill.filmStrip
                      : PhosphorIconsFill.image,
                  showIcon: true,
                  label: isVideo
                      ? labels.videoUnavailableLabel
                      : labels.imageUnavailableLabel,
                ),
              );
            },
          );
    final shown = isCarried
        ? ValueListenableBuilder<bool>(
            valueListenable: MediaViewerRoute.isOpenedOf(context),
            builder: (_, isOpened, _) => isOpened
                ? windowPicture
                : heldPreview ?? const SizedBox.shrink(),
          )
        : windowPicture;
    return SharedElementLook(
      borderRadius: BorderRadius.zero,
      fit: BoxFit.contain,
      child: StackLayout(
        fit: StackFit.expand,
        children: [shown, if (isDetailed) _detail(context, picture)],
      ),
    );
  }

  /// Whether the page around [context] shows the picture a flight brought from
  /// the opener, which stays up until the page's own has arrived.
  static bool _isFlown(BuildContext context) =>
      context.mounted &&
      (context
              .findAncestorStateOfType<SharedElementState>()
              ?.isCarryingPicture ??
          false);

  /// The item's preview, by default where its picture will show; null for none.
  /// One as wide as its place and too tall for it shows its top.
  Widget? _preview(
    BuildContext context, {
    BoxFit fit = BoxFit.contain,
    required MediaViewerLoadWait load,
  }) {
    final preview = item.preview;
    if (preview == null) return null;
    return Image(
      image: _windowSized(context, mediaViewerGuardedImage(context, preview)),
      fit: fit,
      alignment: fit == BoxFit.fitWidth
          ? Alignment.topCenter
          : Alignment.center,
      excludeFromSemantics: true,
      frameBuilder: (_, child, frame, _) {
        if (frame != null) load.onStandInDrawn();
        return child;
      },
      errorBuilder: (_, _, _) {
        load.onStandInFailed();
        return const SizedBox.shrink();
      },
    );
  }

  /// The file's mark, [size] tall, or as tall as its place with null.
  Widget _mark({double? size = mediaViewerPageMarkSize}) {
    final file = item.file;
    if (file == null) return const SizedBox.shrink();
    if (size != null) {
      return Center(
        child: MediaViewerFileMark(file: file, size: size),
      );
    }
    return FittedBox(
      child: MediaViewerFileMark(file: file, size: mediaViewerCoverSize),
    );
  }

  /// The picture as its strip thumbnail decodes it, the same provider, so
  /// the decode the thumbnail made is the one drawn; a file item with no cover
  /// shows its mark, since its bytes never decode as a thumbnail.
  Widget _thumbnail(BuildContext context, {VoidCallback? onDrawn}) {
    final picture = item.picture;
    if (picture == null) {
      onDrawn?.call();
      return _mark();
    }
    return Image(
      image: GuardedImage.around(
        mediaViewerGuardedImage(context, picture),
        resize: (inner) => CoverResizeImage(
          inner,
          box: stripPictureBox(StratumTheme.of(context).space.xl6),
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        ),
      ),
      fit: BoxFit.contain,
      frameBuilder: (_, child, frame, _) {
        if (frame != null) onDrawn?.call();
        return child;
      },
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }

  /// The picture decoded at up to the highest zoom's size, capped to
  /// the pixel budget, drawn only once it has a frame, over the same box
  /// as the window-size one.
  Widget _detail(BuildContext context, ImageProvider picture) {
    return Image(
      image: mediaViewerDetailImage(context, picture),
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
    return GuardedImage.around(
      image,
      resize: (inner) => ResizeImage(
        inner,
        width: window.width.ceil(),
        height: window.height.ceil(),
        policy: ResizeImagePolicy.fit,
      ),
    );
  }

  Widget _badge(StratumLabels labels) => StratumBadge(
    label: videoBadgeLabel ?? labels.videoKindLabel,
    color: StratumBadgeColor.white,
  );
}
