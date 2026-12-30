import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_look.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/clipped_media_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media/edge_mirrored_blur.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _none = SizedBox.shrink();

/// The least inset of a close button whose tap target outgrows its drawn
/// side: wide enough that the whole target lies inside the box at the 48 px
/// Android minimum.
const double _touchCloseInset = 12;

/// The box that Image and Video share: a Figma ratio, a rounded surface, and
/// the picture cropped to cover it.
///
/// The box fills the parent's width and takes the height its ratio gives, or
/// with an unbounded width the parent's height and the width its ratio gives
/// for it. Under a [ClippedMediaScope] its corners are square unless
/// [customStyle] sets a radius. It keeps that shape whether the picture loads,
/// shows, is missing, or fails. The picture decodes at the box's size in device
/// pixels, never at the file's full size. A picture arriving after the first
/// frame crossfades over its placeholder, at once under reduced motion. While
/// the picture loads, or while [loading] holds with no picture, the box shows
/// the [loadingLook]; inside a skeleton mode the whole box is one skeleton
/// shape.
/// While [loading] holds over a shown picture, the picture alone is blurred
/// and no spinner shows; over a failed picture the spinner centers on the
/// failed look, or on the [placeholder].
/// With a [child], the spinner draws above it, so the child stays under the
/// busy mark but over the picture and its preview.
/// The loading look, the spinner, and the shown picture sit under
/// [ExcludeSemantics]: the widget that wraps this frame names the picture. The
/// empty and failed looks read their own text into that node, whole even when
/// the box clips it. A [placeholder] stands in for the empty and failed looks,
/// and for the spinner look when no ThumbHash preview decodes; it takes no
/// semantics, focus, or pointer.
/// The [closeButton] takes the media ground look of the picture under it,
/// whatever ground the app lays around the box: the strong look while a given
/// picture loads or once it failed, and over a [child]; no look with neither
/// a picture nor a child.
class MediaFrame extends StatefulWidget {
  const new({
    super.key,
    required this.ratio,
    required this.portrait,
    this.picture,
    this.thumbHash,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    this.emptyLook,
    this.failedLook,
    this.placeholder,
    this.child,
    this.closeButton,
    this.closeButtonSide,
    this.loading = false,
    this.themeMode,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
  });

  /// The Figma ratio of the box.
  final StratumMediaRatio ratio;

  /// Whether the box swaps the ratio's width and height.
  final bool portrait;

  /// The picture to show; null shows [placeholder], else [emptyLook], or the
  /// loading look while [loading].
  final ImageProvider? picture;

  /// The base64 ThumbHash of the picture, for its blurred preview while the
  /// spinner look loads; one that does not decode shows the [placeholder], else
  /// the plain surface.
  final String? thumbHash;

  /// What shows while the picture loads.
  final StratumMediaLoadingLook loadingLook;

  /// Whether the app is busy with the picture.
  final bool loading;

  /// Shows in place of a picture when [picture] is null and no [placeholder]
  /// is set.
  final Widget? emptyLook;

  /// Shows in place of a picture that failed to load when no [placeholder] is
  /// set.
  final Widget? failedLook;

  /// Stands in for the empty and failed looks, and for the spinner look when no
  /// ThumbHash preview decodes; null keeps them. It takes no semantics, focus,
  /// or pointer.
  final Widget? placeholder;

  /// Draws over the picture and its preview, under the spinner and
  /// [closeButton], as its own semantics node.
  final Widget? child;

  /// Draws last, inset from the top-end corner by the [metrics] inset, or 12 px
  /// when that is smaller and the platform's tap target outgrows
  /// [closeButtonSide].
  final Widget? closeButton;

  /// The drawn side of [closeButton] when it grows its layout to the
  /// platform's minimum tap target; the frame moves it toward the corner by
  /// that growth, so the drawn part keeps its inset. Null leaves the button
  /// where its own size puts it.
  final double? closeButtonSide;

  /// The close button's inset; null draws the medium step.
  final StratumMediaMetrics? metrics;

  /// The lengths of the spinner every loading phase draws; null draws the
  /// spinner's large step.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// This box's own surface, radius, and spacing, over [metrics] and the
  /// theme's.
  final StratumMediaStyle? customStyle;

  /// The theme mode of the surface and the radius; null follows the app's.
  final ThemeMode? themeMode;

  @override
  State<MediaFrame> createState() => _MediaFrameState();
}

class _MediaFrameState extends State<MediaFrame> {
  final _ground = MediaGroundPictureLink();

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final custom = widget.customStyle;
    final stepInset =
        (widget.metrics ?? StratumMediaMetrics.of(WidgetSize.medium))
            .closeInset;
    final closeInset =
        custom?.closeInset ??
        (_tapTargetGrowth > 0
            ? math.max(stepInset, _touchCloseInset)
            : stepInset);
    final preview = ThumbHashImage.tryParse(widget.thumbHash);
    final spinnerAboveChild = widget.child != null;
    final skeleton = SkeletonModeScope.isActive(context);
    final borderRadius =
        custom?.borderRadius ??
        (ClippedMediaScope.isOn(context)
            ? BorderRadius.zero
            : BorderRadius.circular(theme.radius.md));
    final surface =
        custom?.background ?? theme.color.background.defaults.surfaceLight;
    final box = StackLayout(
      ratio: widget.ratio.aspectOf(portrait: widget.portrait),
      style: WidgetStyle(
        // An opaque fill ends an app's ground for the child, and hides under
        // the same fill of the picture part; a see-through one would add to it.
        backgroundColor: surface.a >= 1 ? surface : null,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
      ),
      fit: StackFit.expand,
      children: [
        // Inside the clip, so no cut corner is read as a dark part.
        MediaGroundPicture(
          link: _ground,
          child: ContainerLayout(
            style: WidgetStyle(backgroundColor: surface),
            child: skeleton
                ? MediaGroundHold(
                    child: SkeletonShape(
                      radius: 0,
                      themeMode: widget.themeMode,
                    ),
                  )
                : _picture(context, theme, preview, spinnerAboveChild),
          ),
        ),
        if (widget.child case final child?)
          // A host's own order stops here: the group below orders only the
          // close button (0) and the child's controls (1).
          FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            // Its own node, so a child's role or label never merges into the
            // node that names the box.
            child: Semantics(
              container: true,
              child: ClippedMediaScope(
                isClipped: false,
                child: SizedBox.expand(child: child),
              ),
            ),
          ),
        if (spinnerAboveChild && !skeleton)
          _spinnerAboveChild(context, theme, preview),
      ],
    );
    // The button sits outside the box's clip, so the part of its tap target
    // that passes the rounded edge keeps its semantics bounds. The stack is
    // always here, so a remove action arriving later keeps the box's state,
    // and it passes the parent's constraints through to the box unchanged.
    final inset = closeInset - _tapTargetGrowth;
    return SharedElementLook(
      borderRadius: borderRadius,
      fit: BoxFit.cover,
      showsPicture: widget.picture != null && !skeleton,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            box,
            if (widget.closeButton case final button?)
              PositionedDirectional(
                top: inset,
                end: inset,
                child: FocusTraversalOrder(
                  order: const NumericFocusOrder(0),
                  // Built once the picture is laid out, so the button's first
                  // frame knows of a placeholder there.
                  child: LayoutBuilder(
                    // Around the button alone: a child's own buttons keep
                    // their look.
                    builder: (_, _) => MediaGroundScope(
                      picture: widget.child == null ? _ground : null,
                      isOn: widget.picture != null || widget.child != null,
                      child: button,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// How far the platform's minimum tap target extends the close button
  /// past its drawn side, on each side.
  double get _tapTargetGrowth {
    final side = widget.closeButtonSide;
    if (side == null) return 0;
    return math.max(0, TapTargetSize.currentMinimum.shortestSide - side) / 2;
  }

  /// The host's [MediaFrame.placeholder] hidden from the screen reader, which
  /// the box's own node already names, and out of the focus order and the
  /// pointer's reach; null when none is given.
  Widget? get _standIn {
    final stand = widget.placeholder;
    return stand == null
        ? null
        : IgnorePointer(
            child: ExcludeFocus(child: ExcludeSemantics(child: stand)),
          );
  }

  /// The picture and the looks that stand in for it; the spinner is left to
  /// [_spinnerAboveChild] when [spinnerAbove] holds.
  Widget _picture(
    BuildContext context,
    StratumTheme theme,
    ImageProvider? preview,
    bool spinnerAbove,
  ) {
    final provider = widget.picture;
    if (provider == null) {
      return widget.loading
          ? ExcludeSemantics(child: _loadingLook(preview, spinnerAbove))
          : _standIn ?? widget.emptyLook ?? const SizedBox.shrink();
    }
    return CoverPicture(
      image: provider,
      fadeDuration: loadingFillDuration(context, theme.animation),
      fadeCurve: _fadeCurve(theme),
      placeholderBuilder: (_) => MediaGroundHold(
        child: ExcludeSemantics(child: _loadingLook(preview, spinnerAbove)),
      ),
      errorBuilder: (_, _, _) => MediaGroundHold(
        child: SharedElementLoadReport(
          load: SharedElementLoad.failed,
          child: _failed(spinnerAbove),
        ),
      ),
      // A flight's crossfade into the picture is the only fade at the
      // hand-off, so the picture a flight carries shows at once.
      skipsFirstFade: SharedElementLook.isCarriedAt,
      pictureBuilder: (_, picture) => SharedElementLoadReport(
        load: SharedElementLoad.loaded,
        child: ExcludeSemantics(
          child: widget.loading
              ? EdgeMirroredBlur(filter: theme.blur.level4, child: picture)
              : picture,
        ),
      ),
    );
  }

  /// The spinner for the phases that show one, over the child, by the rules
  /// [_spinsWhileWaiting] and [_spinsOverFailure] give. It follows the
  /// picture's phase through a second, unseen picture on the same provider,
  /// which the image cache decodes once, built only when some phase shows the
  /// spinner. It takes no tap: the child under it keeps every pointer.
  Widget _spinnerAboveChild(
    BuildContext context,
    StratumTheme theme,
    ImageProvider? preview,
  ) {
    final spinsWhileWaiting = _spinsWhileWaiting(preview);
    final waiting = spinsWhileWaiting ? _spinner() : _none;
    final provider = widget.picture;
    if (provider != null && !spinsWhileWaiting && !_spinsOverFailure) {
      return _none;
    }
    return IgnorePointer(
      child: ExcludeSemantics(
        child: provider == null
            ? (widget.loading ? waiting : _none)
            : _PictureProbe(
                image: provider,
                loading: waiting,
                failed: _spinsOverFailure ? _spinner() : _none,
                duration: loadingFillDuration(context, theme.animation),
                curve: _fadeCurve(theme),
              ),
      ),
    );
  }

  /// Whether the spinner shows while the picture is awaited: the spinner look,
  /// and no ThumbHash preview or placeholder in its place.
  bool _spinsWhileWaiting(ImageProvider? preview) =>
      widget.loadingLook == StratumMediaLoadingLook.spinner &&
      preview == null &&
      widget.placeholder == null;

  /// Whether the spinner shows over a failed picture.
  bool get _spinsOverFailure => widget.loading;

  /// The curve of the theme's normal motion; a level built with no curve
  /// takes easeInOutSine.
  Curve _fadeCurve(StratumTheme theme) =>
      theme.animation.normal.curve ?? Curves.easeInOutSine;

  /// The placeholder, else the failed look, with the spinner centered over it
  /// while [MediaFrame.loading].
  Widget _failed(bool spinnerAbove) {
    final look = _standIn ?? widget.failedLook ?? const SizedBox.shrink();
    if (!_spinsOverFailure || spinnerAbove) return look;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        look,
        ExcludeSemantics(child: _spinner()),
      ],
    );
  }

  /// The skeleton shimmer, or the spinner look. The shape's own corners stay
  /// square: the frame's clip rounds them.
  Widget _loadingLook(ImageProvider? preview, bool spinnerAbove) =>
      switch (widget.loadingLook) {
        StratumMediaLoadingLook.skeleton => SkeletonShape(
          radius: 0,
          themeMode: widget.themeMode,
        ),
        StratumMediaLoadingLook.spinner => _spinnerLook(preview, spinnerAbove),
      };

  Widget _spinner() => Center(
    child: StratumSpinnerIndeterminate(
      size: WidgetSize.large,
      colored: false,
      metrics: widget.spinnerMetrics,
      themeMode: widget.themeMode,
    ),
  );

  /// The blurred ThumbHash preview, else the placeholder, else the spinner
  /// over the plain surface.
  Widget _spinnerLook(ImageProvider? preview, bool spinnerAbove) {
    final waiting = _standIn ?? (spinnerAbove ? _none : _spinner());
    if (preview == null) return waiting;
    return Image(
      image: preview,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => waiting,
    );
  }
}

/// Follows the phase of [image] through a second, unseen picture: [loading]
/// shows until it arrives and fades out over [duration] then, and [failed]
/// shows when it fails.
class _PictureProbe extends StatefulWidget {
  const new({
    required this.image,
    required this.loading,
    required this.failed,
    required this.duration,
    required this.curve,
  });

  final ImageProvider image;
  final Widget loading;
  final Widget failed;
  final Duration duration;
  final Curve curve;

  @override
  State<_PictureProbe> createState() => _PictureProbeState();
}

class _PictureProbeState extends State<_PictureProbe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leaving;
  late final CurvedAnimation _curved;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _leaving = AnimationController(vsync: this, duration: widget.duration);
    _curved = CurvedAnimation(parent: _leaving, curve: widget.curve);
    _opacity = Tween<double>(begin: 1, end: 0).animate(_curved);
  }

  @override
  void didUpdateWidget(_PictureProbe oldWidget) {
    super.didUpdateWidget(oldWidget);
    _leaving.duration = widget.duration;
    _curved.curve = widget.curve;
  }

  @override
  void dispose() {
    _curved.dispose();
    _leaving.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CoverPicture(
    image: widget.image,
    fadeDuration: widget.duration,
    fadeCurve: widget.curve,
    placeholderBuilder: (_) => _OnMount(
      onMount: _leaving.reset,
      child: FadeTransition(opacity: _opacity, child: widget.loading),
    ),
    errorBuilder: (_, _, _) => widget.failed,
    pictureBuilder: (_, _) => _OnMount(onMount: _leaving.forward, child: _none),
  );
}

/// Calls [onMount] once, when it first mounts.
class _OnMount extends StatefulWidget {
  const new({required this.onMount, required this.child});

  final VoidCallback onMount;
  final Widget child;

  @override
  State<_OnMount> createState() => _OnMountState();
}

class _OnMountState extends State<_OnMount> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
