/// @docImport 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/video/video.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_loading_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a picture from any image source in a box of one of the 11 Figma
/// ratios, cropped to cover the box.
///
/// The box fills the parent's width and takes the height [ratio] gives, or
/// with an unbounded width, such as in a row, the parent's height and the
/// width [ratio] gives for it; [portrait] swaps the ratio's two sides, and a
/// square box stays square. The picture decodes at the box's size in device
/// pixels, so a large photo in a small box stays cheap in a list. Pass any
/// [ImageProvider]: an asset, bytes in memory, or another source. A picture
/// from a web address goes through `StratumNetworkImage`, which keeps it on
/// the device.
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
/// - While the box shows its empty look, reads [label] after [semanticLabel]
///   in the same node, whether or not [showLabel] draws it; the failed look
///   draws and reads its text, whole at any text scale
/// - Beside a [placeholder], names the node [semanticLabel] with no look label
///   after it; the placeholder adds no node, focus stop, or tap
/// - Adds no image node for [StratumImage.decorative]; an empty
///   [semanticLabel] stops a debug build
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
    this.showLabel = true,
    this.showIcon = true,
    this.placeholder,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    this.removeLabel,
    super.loading,
    super.themeMode,
    this.onRemove,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
  }) : _isDecorative = false,
       assert(
         semanticLabel != '',
         'StratumImage.semanticLabel must not be empty; use '
         'StratumImage.decorative for a picture screen readers skip.',
       ),
       assert(
         label != '',
         'StratumImage.label must not be empty; pass null for the built-in '
         'unavailable text.',
       ),
       assert(
         removeLabel != '',
         'StratumImage.removeLabel must not be empty; pass null for the '
         'built-in remove label.',
       );

  /// Places a picture that adds nothing a screen reader needs, such as one
  /// beside text that already says what it shows; screen readers skip it.
  const new decorative({
    super.key,
    required this.image,
    this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    this.label,
    this.showLabel = true,
    this.showIcon = true,
    this.placeholder,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    this.removeLabel,
    super.loading,
    super.themeMode,
    this.onRemove,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
  }) : semanticLabel = null,
       _isDecorative = true,
       assert(
         label != '',
         'StratumImage.decorative.label must not be empty; pass null for the '
         'built-in unavailable text.',
       ),
       assert(
         removeLabel != '',
         'StratumImage.decorative.removeLabel must not be empty; pass null '
         'for the built-in remove label.',
       );

  /// The picture to show; null shows the empty look or the [placeholder], or
  /// the loading look while [loading].
  final ImageProvider? image;

  /// What the picture shows, in words, read by a screen reader as the
  /// image's name; always null for a [StratumImage.decorative] one. An empty
  /// text stops a debug build.
  final String? semanticLabel;

  /// True for the decorative form, which adds no image node.
  final bool _isDecorative;

  /// The base64 ThumbHash of the picture; its blurred preview shows while
  /// the picture loads.
  final String? thumbHash;

  /// The Figma ratio of the box.
  final StratumMediaRatio ratio;

  /// True swaps the ratio's width and height.
  final bool portrait;

  /// The text under the placeholder icon while no picture shows; null shows
  /// no text until the picture fails, then the built-in unavailable text. An
  /// empty text stops a debug build. Shows nothing beside a [placeholder].
  final String? label;

  /// Whether the empty look draws [label]; false still reads it, except on
  /// [StratumImage.decorative], which adds no node. The failed look always
  /// draws its text, so a failure never shows the icon alone.
  final bool showLabel;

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

  /// The close button's name; null reads the built-in label. An empty text
  /// stops a debug build.
  final String? removeLabel;

  /// The placeholder icon size and gap and the close button inset this
  /// picture draws; null draws the medium step.
  final StratumMediaMetrics? metrics;

  /// The lengths of the loading spinner; null draws the spinner's large
  /// step.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// This picture's own surface, radius, and spacing, over [metrics] and the
  /// theme's.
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
      emptyLook: _look(label, shown: showLabel),
      failedLook: _look(
        label ?? builtInLabelsOf(context).imageUnavailableLabel,
        shown: true,
      ),
      placeholder: placeholder,
      closeButton: _closeButton(context),
      closeButtonSide: customStyle?.closeButton?.side ?? MediaCloseButton.side,
      metrics: metrics,
      spinnerMetrics: spinnerMetrics,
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
      label: removeLabel ?? builtInLabelsOf(context).removePhotoLabel,
    ),
    null => null,
  };

  Widget _look(String? text, {required bool shown}) {
    final look = MediaPlaceholder(
      icon: PhosphorIconsFill.image,
      showIcon: showIcon,
      label: text,
      showLabel: shown,
      metrics: metrics,
      customStyle: customStyle,
      themeMode: themeMode,
    );
    return _isDecorative ? ExcludeSemantics(child: look) : look;
  }
}
