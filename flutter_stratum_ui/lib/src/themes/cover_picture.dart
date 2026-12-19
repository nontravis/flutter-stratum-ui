import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:octo_image/octo_image.dart' show OctoImage;

/// Draws [image] in the box it is laid out in by [fit], decoded at that box's
/// size.
///
/// Under [BoxFit.cover] the decode covers the box on both sides, through
/// [CoverResizeImage]; under any other fit the picture draws inside the box,
/// so it decodes inside it, through a [ResizeImage] on the same size ladder.
/// Keeps the largest box it has laid out for one [image], so a shrink reuses
/// the decode already made, and keeps the picture on screen across a resize
/// while the next decode lands. A picture that failed fetches nothing again
/// on a resize until [image] changes. A box bounded on one side decodes that
/// side, and a box with no bound decodes the provider as it is. A new [image]
/// keeps the picture shown before it until the new one is ready, then
/// crossfades to it; with no picture shown yet, [placeholderBuilder] shows
/// until it arrives. A [decodeBox] fixes the decode at that box, whatever box
/// the picture is laid out in.
class CoverPicture extends StatefulWidget {
  const new({
    super.key,
    required this.image,
    this.placeholderBuilder,
    this.errorBuilder,
    this.pictureBuilder,
    this.fit = BoxFit.cover,
    this.decodeBox,
    this.fadeDuration = Duration.zero,
    this.fadeCurve = Curves.easeInOutSine,
  });

  /// The caller's provider, which fetches and decodes the picture.
  final ImageProvider image;

  /// Builds what shows until the picture arrives; null shows nothing.
  final WidgetBuilder? placeholderBuilder;

  /// Builds what shows when the picture fails; null shows nothing.
  final Widget Function(BuildContext context, Object error, StackTrace? stack)?
  errorBuilder;

  /// Wraps the drawn picture once it shows, never the placeholder or the
  /// failed look; null shows the picture as it is.
  final Widget Function(BuildContext context, Widget picture)? pictureBuilder;

  /// How the picture fills the box; null draws it as an `Image` with no fit
  /// does, and decodes it inside the box.
  final BoxFit? fit;

  /// The box, in logical pixels, the decode covers; null follows the largest
  /// box the picture has been laid out in.
  final Size? decodeBox;

  /// How long a picture arriving after the first frame crossfades over what
  /// shows before it; zero swaps at once.
  final Duration fadeDuration;

  /// The curve of the crossfade.
  final Curve fadeCurve;

  @override
  State<CoverPicture> createState() => _CoverPictureState();
}

class _CoverPictureState extends State<CoverPicture> {
  ImageProvider? _builtFor;
  double _largestWidth = 0;
  double _largestHeight = 0;
  bool _failed = false;

  /// The provider that decodes at what [widget]'s fit draws in a box [width]
  /// by [height] logical pixels; a null side has no bound.
  ///
  /// A fit that draws the picture at its own size, or a box with no bound,
  /// decodes as the caller's provider would. A box bounded on one side takes
  /// the picture's aspect, so every other fit decodes that side. In a box
  /// bounded on both, a fit that stretches the picture over it decodes to
  /// cover both sides, one that fixes a side decodes that side, and one that
  /// draws the picture inside it decodes inside it.
  ImageProvider _decoded(double? width, double? height, double ratio) {
    final fit = widget.fit;
    if (fit == BoxFit.none) return widget.image;
    int? step(double? logical) =>
        logical == null ? null : CoverResizeImage.stepAtLeast(logical * ratio);
    if (width == null || height == null) {
      if (width == null && height == null) return widget.image;
      return ResizeImage(
        widget.image,
        width: step(width),
        height: step(height),
        policy: ResizeImagePolicy.fit,
      );
    }
    if (fit == BoxFit.fitWidth || fit == BoxFit.fitHeight) {
      final isWidth = fit == BoxFit.fitWidth;
      return ResizeImage(
        widget.image,
        width: isWidth ? step(width) : null,
        height: isWidth ? null : step(height),
        policy: ResizeImagePolicy.fit,
      );
    }
    // Fill keeps the cover decode: an exact decode at the box's aspect would
    // change the picture's own aspect, and a loose box sizes itself from it.
    final covering = CoverResizeImage(
      widget.image,
      box: Size(width, height),
      devicePixelRatio: ratio,
    );
    if (fit == BoxFit.cover || fit == BoxFit.fill) return covering;
    return ResizeImage(
      widget.image,
      width: covering.widthPx,
      height: covering.heightPx,
      policy: ResizeImagePolicy.fit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // The state follows the laid-out box, which no widget field holds, so
        // it changes here and not in a setState: the same build reads it.
        final swapped = _builtFor != null && _builtFor != widget.image;
        // A failed picture has nothing to keep: its failed look would stand
        // in for the next picture's placeholder.
        final keepsPrevious = !(swapped && _failed);
        if (swapped) {
          _largestWidth = 0;
          _largestHeight = 0;
          _failed = false;
        }
        _builtFor = widget.image;
        // A side without a bound has no size to draw in, so the picture
        // decodes from the other side alone, or as the caller's provider
        // would.
        final boundedWidth = constraints.hasBoundedWidth;
        final boundedHeight = constraints.hasBoundedHeight;
        // A failed picture keeps the decode it failed at: a larger one would
        // fetch the same failing source again and blink the placeholder.
        if (boundedWidth && !_failed) {
          _largestWidth = math.max(_largestWidth, constraints.maxWidth);
        }
        if (boundedHeight && !_failed) {
          _largestHeight = math.max(_largestHeight, constraints.maxHeight);
        }
        final decodeBox = widget.decodeBox;
        return OctoImage(
          image: decodeBox != null
              ? _decoded(decodeBox.width, decodeBox.height, devicePixelRatio)
              : _decoded(
                  boundedWidth ? _largestWidth : null,
                  boundedHeight ? _largestHeight : null,
                  devicePixelRatio,
                ),
          filterQuality: FilterQuality.medium,
          fit: widget.fit,
          // A new size or a new picture keeps the old one until the next
          // decode lands.
          gaplessPlayback: keepsPrevious,
          fadeInDuration: widget.fadeDuration,
          fadeInCurve: widget.fadeCurve,
          fadeOutDuration: widget.fadeDuration,
          fadeOutCurve: widget.fadeCurve,
          placeholderBuilder: widget.placeholderBuilder,
          imageBuilder: (context, picture) {
            _failed = false;
            return widget.pictureBuilder?.call(context, picture) ?? picture;
          },
          errorBuilder: (context, error, stack) {
            _failed = true;
            return widget.errorBuilder?.call(context, error, stack) ??
                const SizedBox.shrink();
          },
        );
      },
    );
  }
}
