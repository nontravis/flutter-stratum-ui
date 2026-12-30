/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_close_look.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ink_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:meta/meta.dart';

/// How far, in logical pixels, a control reaches onto a picture before it lies
/// on it: the rounding noise of a scrolled place stays below it.
const _touchSlack = 0.5;

/// Ties the picture at the top of a [ModalLayout] to what lies on it, and tells
/// its listeners of each reading.
///
/// Its readings count the part of a box that lies on the picture, where those
/// of a media ground call a box past its edge dark.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPictureLink extends MediaGroundPictureLink with ChangeNotifier {
  _PartGrid? _reading;
  bool _isDisposed = false;

  @override
  Future<MediaPixelGrid?> read() async {
    final grid = await super.read();
    final reading = grid == null ? null : _PartGrid(grid);
    if (_isDisposed) return reading;
    _reading = reading;
    notifyListeners();
    return reading;
  }

  /// The mean color of the part of [box] on the picture; null where [box] lies
  /// mostly beside it, and while the picture cannot be read.
  Color? _meanUnder(RenderObject? box) {
    final picture = this.picture;
    final place = _placeOf(box);
    if (picture == null || place == null) return null;
    final isMostlyOn = (Offset.zero & picture.size).contains(place.center);
    if (!isMostlyOn || picture.refusesReading) return null;
    return _reading?.meanUnder(place, picture: picture.size);
  }

  /// Whether a part of [box] lies on the picture, where the last frame put the
  /// two.
  bool _isUnder(RenderObject? box) {
    final picture = this.picture;
    final place = _placeOf(box);
    if (picture == null || place == null) return false;
    final part = place.intersect(Offset.zero & picture.size);
    return part.width > _touchSlack && part.height > _touchSlack;
  }

  /// Where [box] lies, in the picture's own pixels.
  Rect? _placeOf(RenderObject? box) {
    final picture = this.picture;
    if (picture == null || !picture.hasSize) return null;
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    Offset onPicture(Offset spot) =>
        picture.globalToLocal(box.localToGlobal(spot));
    return Rect.fromPoints(
      onPicture(Offset.zero),
      onPicture(box.size.bottomRight(Offset.zero)),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// A reading that looks at the part of a box that lies on the picture.
class _PartGrid extends MediaPixelGrid {
  new(MediaPixelGrid grid)
    : super(width: grid.width, height: grid.height, rgba: grid.rgba);

  @override
  MediaTone toneUnder(Rect box, {required Size picture}) {
    final part = box.intersect(Offset.zero & picture);
    return part.isEmpty
        ? MediaTone.strong
        : super.toneUnder(part, picture: picture);
  }

  /// The mean color of the pixels under the part of [box] on a picture of size
  /// [picture]; null where nothing is drawn.
  Color? meanUnder(Rect box, {required Size picture}) {
    final part = box.intersect(Offset.zero & picture);
    final scale = math.max(width, height) / picture.longestSide;
    final left = (part.left * scale).floor().clamp(0, width - 1);
    final top = (part.top * scale).floor().clamp(0, height - 1);
    final right = (part.right * scale).ceil().clamp(left + 1, width);
    final bottom = (part.bottom * scale).ceil().clamp(top + 1, height);
    var (red, green, blue, alpha) = (0, 0, 0, 0);
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        final offset = (y * width + x) * 4;
        red += rgba[offset];
        green += rgba[offset + 1];
        blue += rgba[offset + 2];
        alpha += rgba[offset + 3];
      }
    }
    // The pixels are premultiplied, so one drawn in part counts in part.
    return alpha == 0
        ? null
        : Color.from(
            alpha: 1,
            red: red / alpha,
            green: green / alpha,
            blue: blue / alpha,
          );
  }
}

/// Keeps the link of the picture at the top of a [ModalLayout] over rebuilds.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPictureHost extends StatefulWidget {
  const new({super.key, required this.builder});

  final Widget Function(ModalPictureLink picture) builder;

  @override
  State<ModalPictureHost> createState() => _ModalPictureHostState();
}

class _ModalPictureHostState extends State<ModalPictureHost> {
  final ModalPictureLink _picture = ModalPictureLink();

  @override
  void dispose() {
    _picture.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_picture);
}

/// Calls [look] after each frame the app draws, and asks for no frame itself.
mixin _LooksAfterFrames<T extends StatefulWidget> on State<T> {
  bool _isFrameAwaited = false;

  /// Whether there is something to look at; false ends the calls.
  bool get isLooking => true;

  /// Compares what the last frame drew with what this State built for it.
  void look();

  void lookAfterFrame() {
    if (_isFrameAwaited || !isLooking) return;
    _isFrameAwaited = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isFrameAwaited = false;
      if (!mounted) return;
      look();
      lookAfterFrame();
    });
  }
}

/// Gives the one control in [child] the look of [picture] while it lies on it,
/// and the look of no ground otherwise.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPictureGround extends StatefulWidget {
  const new({
    super.key,
    required this.picture,
    this.reachesPicture = true,
    required this.child,
  });

  final ModalPictureLink picture;

  /// Whether what the page draws at its top edge can come under [child].
  final bool reachesPicture;
  final Widget child;

  @override
  State<ModalPictureGround> createState() => _ModalPictureGroundState();
}

class _ModalPictureGroundState extends State<ModalPictureGround>
    with _LooksAfterFrames {
  final GlobalKey _faceKey = GlobalKey(debugLabel: 'ModalPictureFace');

  bool _hasPicture = false;
  bool _isOnPicture = false;

  @override
  bool get isLooking => widget.reachesPicture;

  bool get _findsPicture => isLooking && widget.picture.picture != null;

  /// Follows a picture that moves, comes, or goes with no rebuild of the
  /// layout, as when the content scrolls or a page is pushed over it.
  @override
  void look() {
    final hasPicture = _findsPicture;
    final isOnPicture =
        hasPicture &&
        widget.picture._isUnder(_faceKey.currentContext?.findRenderObject());
    if (hasPicture == _hasPicture && isOnPicture == _isOnPicture) return;
    setState(() {
      _hasPicture = hasPicture;
      _isOnPicture = isOnPicture;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Built after the page is laid out, so the first frame knows its picture.
    builder: (context, _) {
      final hasPicture = _findsPicture;
      // Until a frame has placed the control, it counts as on the picture.
      if (hasPicture != _hasPicture) _isOnPicture = hasPicture;
      _hasPicture = hasPicture;
      lookAfterFrame();
      return MediaGroundScope(
        picture: widget.picture,
        isOn: _hasPicture,
        // The scope keeps its reading while the control lies beside the
        // picture, so the look is there as soon as they meet again.
        child: Builder(
          builder: (context) => MediaReach(
            ground: _isOnPicture ? mediaGroundOf(context) : null,
            child: _PictureFaceScope(
              hasPicture: _hasPicture,
              faceKey: _faceKey,
              child: widget.child,
            ),
          ),
        ),
      );
    },
  );
}

/// Tells the control of a [ModalPictureGround] whether a picture can come
/// under it, and takes the box that is compared with the picture.
class _PictureFaceScope extends InheritedWidget {
  const new({
    required this.hasPicture,
    required this.faceKey,
    required super.child,
  });

  final bool hasPicture;
  final GlobalKey faceKey;

  static _PictureFaceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PictureFaceScope>();

  @override
  bool updateShouldNotify(_PictureFaceScope oldWidget) =>
      hasPicture != oldWidget.hasPicture || faceKey != oldWidget.faceKey;
}

/// Declares the color of [picture] to the system bars where it lies under this
/// box, over the color the surface declares; elsewhere it declares nothing.
///
/// A picture that cannot be read, such as one that loads or a playing video,
/// leaves the color of the surface.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPictureBarFill extends StatefulWidget {
  const new({super.key, required this.picture});

  final ModalPictureLink picture;

  @override
  State<ModalPictureBarFill> createState() => _ModalPictureBarFillState();
}

class _ModalPictureBarFillState extends State<ModalPictureBarFill>
    with _LooksAfterFrames {
  Color? _color;

  @override
  void initState() {
    super.initState();
    widget.picture.addListener(look);
    lookAfterFrame();
  }

  @override
  void didUpdateWidget(ModalPictureBarFill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.picture, oldWidget.picture)) return;
    oldWidget.picture.removeListener(look);
    widget.picture.addListener(look);
  }

  @override
  void dispose() {
    widget.picture.removeListener(look);
    super.dispose();
  }

  @override
  void look() {
    final color = widget.picture._meanUnder(context.findRenderObject());
    if (color != _color) setState(() => _color = color);
  }

  @override
  Widget build(BuildContext context) => SystemBarFill(
    color: _color ?? const Color(0x00000000),
    child: const SizedBox.expand(),
  );
}

/// The close button of a centered [ModalLayout].
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalLayoutCloseButton extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    this.ownBorderRadius,
    required this.style,
    required this.onPressed,
    this.customStyle,
  });

  /// The glyph's size, as its design node draws it.
  static const double _glyphSide = 20;

  final String label;

  /// The corners the app set, kept over a picture; null takes full ones there.
  final BorderRadiusGeometry? ownBorderRadius;

  /// The box, resolved for the window size.
  final WidgetStyle style;
  final VoidCallback onPressed;

  /// Gives the glyph's side, padding, and color; [style] holds the rest.
  final StratumModalCloseButtonCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final radius = mediaGroundOf(context) == null
        ? style.borderRadius
        : ownBorderRadius ?? BorderRadius.circular(context.theme.radius.full);
    return MediaRingScope(
      child: ContainerLayout(
        style: style.copyWith(borderRadius: radius),
        interaction: Interaction(
          onTap: onPressed,
          // The face's fill is the hover and press look; the surface's own
          // overlay would darken it a second time.
          disabledPressAnimation: true,
        ),
        semantics: SemanticsProperties(label: label),
        builder: (context, state) => _CloseFace(
          state: state,
          hasOwnFill: style.backgroundColor != null,
          borderRadius: radius,
          customStyle: customStyle,
        ),
      ),
    );
  }
}

/// The fill and the glyph; its own box is what is looked up on the picture.
class _CloseFace extends StatelessWidget {
  const new({
    required this.state,
    required this.hasOwnFill,
    required this.borderRadius,
    required this.customStyle,
  });

  final InteractionState state;
  final bool hasOwnFill;
  final BorderRadiusGeometry? borderRadius;
  final StratumModalCloseButtonCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final close = ModalCloseLook(theme);
    final face = _PictureFaceScope.maybeOf(context);
    final hasPicture = face?.hasPicture ?? false;
    final media = _pictureLookOf(context);
    final isActive = state.hovered || state.pressed;
    final foreground =
        customStyle?.foreground ??
        media?.content ??
        (isActive ? close.active : close.rest);
    return ContainerLayout(
      key: face?.faceKey,
      style: WidgetStyle(
        padding: customStyle?.padding ?? EdgeInsets.all(theme.space.xs2),
        alignment: Alignment.center,
        borderRadius: borderRadius,
        backgroundColor: media == null
            ? _fillOf(close)
            : hasOwnFill
            ? null
            : _pictureFillOf(media),
        animationStyle: hasPicture ? _pictureMotionOf(context) : null,
      ),
      child: _LookFade(
        fades: hasPicture,
        color: foreground,
        builder: (color) => Icon(
          PhosphorIconsRegular.x,
          size: customStyle?.glyphSide ?? ModalLayoutCloseButton._glyphSide,
          color: color,
        ),
      ),
    );
  }

  Color? _fillOf(ModalCloseLook close) => state.pressed
      ? close.pressFill
      : state.hovered
      ? close.hoverFill
      : null;

  Color _pictureFillOf(MediaGroundLook media) => state.pressed
      ? media.pressFill
      : state.hovered
      ? media.hoverFill
      : media.fill;
}

/// The drag handle's pill, on a fill of its own over a picture.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalHandlePill extends StatelessWidget {
  const new({super.key, this.ownColor, required this.style});

  /// The color the app set, which wins over the look of a picture.
  final Color? ownColor;

  /// The pill, resolved for the window size.
  final WidgetStyle style;

  @override
  Widget build(BuildContext context) {
    final face = _PictureFaceScope.maybeOf(context);
    final hasPicture = face?.hasPicture ?? false;
    final media = _pictureLookOf(context);
    final space = context.theme.space;
    return ContainerLayout(
      key: face?.faceKey,
      // One size on the picture and beside it, so the look never moves the
      // edge it depends on.
      style: !hasPicture
          ? const WidgetStyle()
          : WidgetStyle(
              padding: EdgeInsets.symmetric(
                horizontal: space.xs2,
                vertical: space.xs4,
              ),
              borderRadius: BorderRadius.circular(context.theme.radius.full),
              backgroundColor: media?.fill,
              animationStyle: _pictureMotionOf(context),
            ),
      child: _LookFade(
        fades: hasPicture,
        color: media == null
            ? style.backgroundColor
            : ownColor ?? media.content,
        builder: (color) => ContainerLayout(
          style: !hasPicture
              ? style
              : style.copyWith(
                  backgroundColor: color,
                  animationStyle: AnimationStyle.noAnimation,
                ),
        ),
      ),
    );
  }
}

/// Fades [color] while it [fades]; otherwise it reads no ticker mode, whose
/// change would rebuild it.
class _LookFade extends StatelessWidget {
  const new({required this.fades, required this.color, required this.builder});

  final bool fades;
  final Color? color;
  final Widget Function(Color? color) builder;

  @override
  Widget build(BuildContext context) => fades
      ? MediaLookFade<Color?>(
          tween: MediaInkTween(end: color),
          duration: _pictureMotionOf(context).duration ?? Duration.zero,
          builder: (_, faded, _) => builder(faded ?? color),
        )
      : builder(color);
}

/// The look of the picture under [context]'s own box; null with none there.
MediaGroundLook? _pictureLookOf(BuildContext context) {
  final tone = mediaToneOf(context);
  return tone == null
      ? null
      : mediaLookOf(tone, plateOpacity: context.theme.data.opacity.mediaPlate);
}

AnimationStyle _pictureMotionOf(BuildContext context) => skipsLookFade(context)
    ? AnimationStyle.noAnimation
    : context.theme.animation.fast.copyWith(
        curve: Curves.easeInOutSine,
        reverseCurve: Curves.easeInOutSine,
      );
