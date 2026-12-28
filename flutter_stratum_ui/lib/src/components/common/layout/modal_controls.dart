/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
library;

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
import 'package:meta/meta.dart';

/// Keeps the link of the picture at the top of a [ModalLayout] over rebuilds.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPictureHost extends StatefulWidget {
  const new({super.key, required this.builder});

  final Widget Function(MediaGroundPictureLink picture) builder;

  @override
  State<ModalPictureHost> createState() => _ModalPictureHostState();
}

class _ModalPictureHostState extends State<ModalPictureHost> {
  final MediaGroundPictureLink _picture = MediaGroundPictureLink();

  @override
  Widget build(BuildContext context) => widget.builder(_picture);
}

/// Gives the one control in [child] the look of [picture] while the shown page
/// has one there, and the look of no ground otherwise.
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

  final MediaGroundPictureLink picture;

  /// Whether [child] lies on what the page draws at its top edge.
  final bool reachesPicture;
  final Widget child;

  @override
  State<ModalPictureGround> createState() => _ModalPictureGroundState();
}

class _ModalPictureGroundState extends State<ModalPictureGround> {
  bool _isOn = false;
  bool _isFrameWatched = false;

  bool get _liesOnPicture =>
      widget.reachesPicture && widget.picture.picture != null;

  /// Follows a picture that comes or goes with no rebuild of the layout, as
  /// when a page is pushed over it.
  void _watchNextFrame() {
    if (_isFrameWatched || !widget.reachesPicture) return;
    _isFrameWatched = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isFrameWatched = false;
      if (!mounted) return;
      if (_liesOnPicture != _isOn) setState(() {});
      _watchNextFrame();
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Built after the page is laid out, so the first frame knows its picture.
    builder: (context, _) {
      _isOn = _liesOnPicture;
      _watchNextFrame();
      return MediaGroundScope(
        picture: widget.picture,
        isOn: _isOn,
        child: widget.child,
      );
    },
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
    required this.style,
    this.ownBorderRadius,
    this.customStyle,
    required this.onPressed,
  });

  /// The glyph's size, as its design node draws it.
  static const double _glyphSide = 20;

  final String label;

  /// The box, resolved for the window size.
  final WidgetStyle style;

  /// The corners the app set, kept over a picture; null takes full ones there.
  final BorderRadiusGeometry? ownBorderRadius;

  /// Gives the glyph's side, padding, and color; [style] holds the rest.
  final StratumModalCloseButtonCustomStyle? customStyle;
  final VoidCallback onPressed;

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
    final media = _pictureLookOf(context);
    final isActive = state.hovered || state.pressed;
    final foreground =
        customStyle?.foreground ??
        media?.content ??
        (isActive ? close.active : close.rest);
    return ContainerLayout(
      style: WidgetStyle(
        padding: customStyle?.padding ?? EdgeInsets.all(theme.space.xs2),
        alignment: Alignment.center,
        borderRadius: borderRadius,
        backgroundColor: media == null
            ? _fillOf(close)
            : hasOwnFill
            ? null
            : _pictureFillOf(media),
        animationStyle: media == null ? null : _pictureMotionOf(context),
      ),
      child: _LookFade(
        isOnPicture: media != null,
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
  const new({super.key, required this.style, this.ownColor});

  /// The pill, resolved for the window size.
  final WidgetStyle style;

  /// The color the app set, which wins over the look of a picture.
  final Color? ownColor;

  @override
  Widget build(BuildContext context) {
    final media = _pictureLookOf(context);
    final space = context.theme.space;
    return ContainerLayout(
      style: media == null
          ? const WidgetStyle()
          : WidgetStyle(
              padding: EdgeInsets.symmetric(
                horizontal: space.xs2,
                vertical: space.xs4,
              ),
              borderRadius: BorderRadius.circular(context.theme.radius.full),
              backgroundColor: media.fill,
              animationStyle: _pictureMotionOf(context),
            ),
      child: _LookFade(
        isOnPicture: media != null,
        color: media == null
            ? style.backgroundColor
            : ownColor ?? media.content,
        builder: (color) => ContainerLayout(
          style: media == null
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

/// Fades [color] while [isOnPicture]; off one it reads no ticker mode, whose
/// change would rebuild it.
class _LookFade extends StatelessWidget {
  const new({
    required this.isOnPicture,
    required this.color,
    required this.builder,
  });

  final bool isOnPicture;
  final Color? color;
  final Widget Function(Color? color) builder;

  @override
  Widget build(BuildContext context) => isOnPicture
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
