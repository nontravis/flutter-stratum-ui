import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/picture_header.dart';
import 'package:octo_image/octo_image.dart' show OctoImage;

/// Draws [image] in the box it is laid out in by [fit], decoded at that box's
/// size.
///
/// The decode goes through a [GuardedImage] over the resize, so a picture that
/// declares more than [kMaxDecodedPictureBytes] shows [errorBuilder]'s look.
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
/// dissolves it away to the new one; with no picture shown yet,
/// [placeholderBuilder] shows until it arrives, and the picture then fades in
/// over it unless [skipsFirstFade] holds. A [decodeBox] fixes the decode at
/// that box, whatever box the picture is laid out in.
class CoverPicture extends StatefulWidget {
  const new({
    super.key,
    required this.image,
    this.placeholderBuilder,
    this.errorBuilder,
    this.pictureBuilder,
    this.skipsFirstFade,
    this.fit = BoxFit.cover,
    this.decodeBox,
    this.fadeDuration = Duration.zero,
    this.fadeCurve = Curves.easeInOutSine,
  });

  /// The caller's provider, which fetches and decodes the picture.
  final ImageProvider image;

  /// Builds what shows until the picture arrives and stays fully opaque under
  /// it while it fades in, so a picture with transparent pixels shows the
  /// placeholder through them until the fade ends; null shows nothing.
  final WidgetBuilder? placeholderBuilder;

  /// Builds what shows when the picture fails; null shows nothing.
  final Widget Function(BuildContext context, Object error, StackTrace? stack)?
  errorBuilder;

  /// Wraps the drawn picture once it shows, never the placeholder or the
  /// failed look; null shows the picture as it is.
  final Widget Function(BuildContext context, Widget picture)? pictureBuilder;

  /// Asked, with a context under this widget, when the first picture arrives
  /// after [placeholderBuilder] showed; true shows it at once instead of
  /// fading it in over the placeholder, and null fades it in.
  final bool Function(BuildContext context)? skipsFirstFade;

  /// How the picture fills the box; null draws it as an `Image` with no fit
  /// does, and decodes it inside the box.
  final BoxFit? fit;

  /// The box, in logical pixels, the decode covers; null follows the largest
  /// box the picture has been laid out in.
  final Size? decodeBox;

  /// How long a picture arriving after the first frame takes to replace what
  /// shows before it; zero swaps at once.
  ///
  /// A picture replacing another shows where the old one did not reach at
  /// once, as with a fit that does not fill the box.
  final Duration fadeDuration;

  /// The curve of [fadeDuration].
  final Curve fadeCurve;

  @override
  State<CoverPicture> createState() => _CoverPictureState();
}

class _CoverPictureState extends State<CoverPicture> {
  ImageProvider? _builtFor;
  double _largestWidth = 0;
  double _largestHeight = 0;
  bool _failed = false;

  /// Whether a picture or the failed look has drawn since the last swap that
  /// kept nothing of what showed before it.
  bool _hasShown = false;

  /// The decode the placeholder gives way to, the one that loads first.
  ImageProvider? _firstLoad;

  /// Ties the placeholder's layers before and after the first picture lands,
  /// so the placeholder keeps its state while the picture fades in over it.
  GlobalKey _layersKey = GlobalKey();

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
    ImageProvider guarded([ImageProvider Function(ImageProvider)? resize]) =>
        GuardedImage.around(widget.image, resize: resize);
    if (fit == BoxFit.none) return guarded();
    int? step(double? logical) =>
        logical == null ? null : CoverResizeImage.stepAtLeast(logical * ratio);
    ImageProvider fitted(int? width, int? height) => guarded(
      (image) => ResizeImage(
        image,
        width: width,
        height: height,
        policy: ResizeImagePolicy.fit,
      ),
    );
    if (width == null || height == null) {
      if (width == null && height == null) return guarded();
      return fitted(step(width), step(height));
    }
    if (fit == BoxFit.fitWidth) return fitted(step(width), null);
    if (fit == BoxFit.fitHeight) return fitted(null, step(height));
    // Fill keeps the cover decode: an exact decode at the box's aspect would
    // change the picture's own aspect, and a loose box sizes itself from it.
    CoverResizeImage covering(ImageProvider image) => CoverResizeImage(
      image,
      box: Size(width, height),
      devicePixelRatio: ratio,
    );
    if (fit == BoxFit.cover || fit == BoxFit.fill) return guarded(covering);
    final covered = covering(widget.image);
    return fitted(covered.widthPx, covered.heightPx);
  }

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    // An equal rebuild lays the builder out again, which marks it for paint.
    // Between the two boundaries lies nothing drawn, so neither the picture nor
    // the surface under it is recorded anew.
    return RepaintBoundary(
      child: LayoutBuilder(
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
            if (!keepsPrevious) {
              _hasShown = false;
              _layersKey = GlobalKey();
            }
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
          final decoded = decodeBox != null
              ? _decoded(decodeBox.width, decodeBox.height, devicePixelRatio)
              : _decoded(
                  boundedWidth ? _largestWidth : null,
                  boundedHeight ? _largestHeight : null,
                  devicePixelRatio,
                );
          if (!_hasShown) {
            _firstLoad = decoded;
          } else if (decoded != _firstLoad) {
            // A decode that comes back after another has shown replaces it.
            _firstLoad = null;
          }
          final isFirstLoad = decoded == _firstLoad;
          final layersKey = _layersKey;
          final placeholder = widget.placeholderBuilder;
          final fadeDuration = widget.fadeDuration;
          final fadeCurve = widget.fadeCurve;
          // The layer that stays opaque never fades in: a picture replacing
          // another dissolves the old one away on top of it, and the first
          // picture fades in over the placeholder in [_FadeInOver].
          return RepaintBoundary(
            child: OctoImage(
              image: decoded,
              filterQuality: FilterQuality.medium,
              fit: widget.fit,
              // A new size or a new picture keeps the old one until the next
              // decode lands.
              gaplessPlayback: keepsPrevious,
              fadeInDuration: Duration.zero,
              fadeOutDuration: isFirstLoad ? Duration.zero : fadeDuration,
              fadeOutCurve: fadeCurve,
              placeholderBuilder: placeholder == null
                  ? null
                  : (context) => _FadeInOver(
                      key: layersKey,
                      placeholder: placeholder,
                      skipsFade: widget.skipsFirstFade,
                      duration: fadeDuration,
                      curve: fadeCurve,
                    ),
              imageBuilder: (context, picture) {
                _failed = false;
                _hasShown = true;
                final shown =
                    widget.pictureBuilder?.call(context, picture) ?? picture;
                if (placeholder == null || !isFirstLoad) return shown;
                return _FadeInOver(
                  key: layersKey,
                  placeholder: placeholder,
                  picture: shown,
                  skipsFade: widget.skipsFirstFade,
                  duration: fadeDuration,
                  curve: fadeCurve,
                );
              },
              errorBuilder: (context, error, stack) {
                _failed = true;
                _hasShown = true;
                return widget.errorBuilder?.call(context, error, stack) ??
                    const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }
}

/// The layers of a first picture that loads after its placeholder showed:
/// the placeholder stays fully opaque while the picture fades in over it,
/// then leaves.
///
/// A picture handed in the first build, one that loaded at once, draws alone
/// with no fade.
class _FadeInOver extends StatefulWidget {
  const new({
    super.key,
    required this.placeholder,
    required this.duration,
    required this.curve,
    this.skipsFade,
    this.picture,
  });

  final WidgetBuilder placeholder;

  /// What fades in; null while the picture still loads.
  final Widget? picture;

  /// Whether the picture shows at once when it arrives; asked then.
  final bool Function(BuildContext context)? skipsFade;
  final Duration duration;
  final Curve curve;

  @override
  State<_FadeInOver> createState() => _FadeInOverState();
}

class _FadeInOverState extends State<_FadeInOver>
    with SingleTickerProviderStateMixin {
  static const _placeholderKey = ValueKey<String>('placeholder');
  static const _pictureKey = ValueKey<String>('picture');

  late final AnimationController _controller;
  late final CurvedAnimation _opacity;
  late final bool _arrivesLate;
  late bool _holdsPlaceholder;

  @override
  void initState() {
    super.initState();
    _arrivesLate = widget.picture == null;
    _holdsPlaceholder = _arrivesLate;
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_dropPlaceholderWhenDone);
    _opacity = CurvedAnimation(parent: _controller, curve: widget.curve);
  }

  @override
  void didUpdateWidget(_FadeInOver oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    _opacity.curve = widget.curve;
    final arrived = oldWidget.picture == null && widget.picture != null;
    if (!_arrivesLate || !arrived) return;
    if (widget.duration == Duration.zero ||
        (widget.skipsFade?.call(context) ?? false)) {
      _holdsPlaceholder = false;
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _dropPlaceholderWhenDone(AnimationStatus status) {
    if (status == AnimationStatus.completed && _holdsPlaceholder) {
      setState(() => _holdsPlaceholder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final picture = widget.picture;
    if (!_arrivesLate) return picture ?? const SizedBox.shrink();
    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.center,
      children: [
        if (_holdsPlaceholder)
          KeyedSubtree(
            key: _placeholderKey,
            child: widget.placeholder(context),
          ),
        if (picture != null)
          KeyedSubtree(
            key: _pictureKey,
            child: FadeTransition(opacity: _opacity, child: picture),
          ),
      ],
    );
  }
}
