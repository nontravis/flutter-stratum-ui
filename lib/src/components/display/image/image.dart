import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// Shows a picture from any image source in a box of one of the 11 Figma
/// ratios, cropped to cover the box.
///
/// The box fills the parent's width and takes the height [ratio] gives, or
/// with an unbounded width, such as in a row, the parent's height and the
/// width [ratio] gives for it; [portrait] swaps the ratio's two sides, and a
/// square box stays square. The picture decodes at the box's size in device
/// pixels, so a large photo in a small box stays cheap in a list. Pass any
/// [ImageProvider]: an asset, a network address, bytes in memory, or a
/// caching source the app picks.
///
/// ## Use when
///
/// - A card, message, or gallery shows a photo whose file varies per entry
///
/// ## Don't use when
///
/// - The slot holds a playable clip or a QR code; use [StratumVideo] or the
///   planned MockQrCode instead
/// - The picture is a person's profile photo; use [StratumCircleAvatar] or
///   [StratumSquaredAvatar] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as one image node; give alt text that says what
///   the picture shows
/// - While the box shows its empty or failed look, reads the visible label
///   after [semanticLabel] in the same node, whole at any text scale
/// - Beside a [placeholder], names the node [semanticLabel] with no look label
///   after it; the placeholder adds no node, focus stop, or tap
/// - Adds no image node for [StratumImage.decorative] or an empty
///   [semanticLabel]
/// - Keeps the box at the same size whether the picture loads, shows, is
///   missing, or fails
class StratumImage extends StratumStatelessWidget {
  const new({
    super.key,
    required this.image,
    required String this.semanticLabel,
    this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    this.label,
    this.showIcon = true,
    this.placeholder,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    super.loading,
    this.onRemove,
    this.removeLabel,
    this.customStyle,
    super.themeMode,
  });

  /// Places a picture that adds nothing a screen reader needs, such as one
  /// beside text that already says what it shows; screen readers skip it.
  const new decorative({
    super.key,
    required this.image,
    this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    this.label,
    this.showIcon = true,
    this.placeholder,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    super.loading,
    this.onRemove,
    this.removeLabel,
    this.customStyle,
    super.themeMode,
  }) : semanticLabel = null;

  /// The picture to show; null shows the empty look or the [placeholder], or
  /// the loading look while [loading].
  final ImageProvider? image;

  /// What the picture shows, in words, read by a screen reader as the
  /// image's name; null for a [StratumImage.decorative] one, and empty
  /// reads as decorative too, as an empty HTML `alt` does.
  final String? semanticLabel;

  bool get _isDecorative => semanticLabel?.isEmpty ?? true;

  /// The base64 ThumbHash of the picture; its blurred preview shows while
  /// the picture loads.
  final String? thumbHash;

  /// The Figma ratio of the box.
  final StratumMediaRatio ratio;

  /// True swaps the ratio's width and height.
  final bool portrait;

  /// The text under the placeholder icon while no picture shows; null shows
  /// no text until the picture fails. Shows nothing beside a [placeholder].
  final String? label;

  /// Whether the placeholder icon shows; nothing beside a [placeholder].
  final bool showIcon;

  /// Stands in for the empty and failed looks, and for the spinner look when no
  /// ThumbHash preview decodes; null keeps them. It takes no semantics, focus,
  /// or pointer.
  final Widget? placeholder;

  /// What shows while the picture loads.
  final StratumMediaLoadingLook loadingLook;

  /// Runs when the close button is pressed; null shows no close button.
  final VoidCallback? onRemove;

  /// The close button's name; null or empty reads the built-in label.
  final String? removeLabel;

  /// This picture's own surface, radius, and spacing, over the theme's.
  final StratumMediaStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final frame = MediaFrame(
      ratio: ratio,
      portrait: portrait,
      picture: image,
      thumbHash: thumbHash,
      loadingLook: loadingLook,
      loading: loading,
      emptyLook: _look(label),
      failedLook: _look(
        label == null || label!.isEmpty
            ? builtInLabelsOf(context).imageUnavailableLabel
            : label,
      ),
      placeholder: placeholder,
      closeButton: _closeButton(context),
      closeButtonSide: customStyle?.closeButton?.side ?? MediaCloseButton.side,
      customStyle: customStyle,
      themeMode: themeMode,
    );
    if (_isDecorative) return frame;
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: frame,
    );
  }

  Widget? _closeButton(BuildContext context) => switch (onRemove) {
    final remove? => MediaCloseButton(
      onRemove: remove,
      customStyle: customStyle?.closeButton,
      themeMode: themeMode,
      label: switch (removeLabel) {
        final name? when name.isNotEmpty => name,
        _ => builtInLabelsOf(context).removePhotoLabel,
      },
    ),
    null => null,
  };

  Widget _look(String? text) {
    final look = MediaPlaceholder(
      icon: StratumIcons.imageFill,
      showIcon: showIcon,
      label: text,
      customStyle: customStyle,
      themeMode: themeMode,
    );
    return _isDecorative ? ExcludeSemantics(child: look) : look;
  }
}
