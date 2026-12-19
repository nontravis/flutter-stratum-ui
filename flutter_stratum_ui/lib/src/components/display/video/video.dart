/// @docImport 'package:flutter_stratum_ui/src/components/display/image/image.dart';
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

/// Holds a clip's poster in a box of one of the 11 Figma ratios, cropped to
/// cover the box, with a placeholder while the clip has no poster.
///
/// The box fills the parent's width and takes the height [ratio] gives, or
/// with an unbounded width, such as in a row, the parent's height and the
/// width [ratio] gives for it; [portrait] swaps the ratio's two sides, and a
/// square box stays square. It plays nothing on its own: a player goes in
/// [child]. With no [poster] the FilmStrip icon shows alone; once the poster
/// fails, the icon shows above [label], else the built-in text.
///
/// ## Use when
///
/// - A card, message, or gallery shows a clip whose file varies per entry
/// - A player screen needs the clip's picture area
///
/// ## Don't use when
///
/// - The slot holds a still picture or a QR code; use [StratumImage] or the
///   planned MockQrCode instead
///
/// ## Accessibility
///
/// - Reads the kind word, then [semanticLabel], as one image node; with a
///   [child] it reads one group instead, so a screen reader and Tab reach the
///   player's own controls after the name
/// - While the poster fails, reads the visible label after the name in the
///   same node, whole at any text scale
/// - Give a name that says what the clip shows, and provide captions for its
///   speech
/// - Keeps the box at the same size whether the poster loads, shows, is
///   missing, or fails
class StratumVideo extends StratumStatelessWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.poster,
    this.thumbHash,
    this.ratio = StratumMediaRatio.square,
    this.portrait = false,
    this.showIcon = true,
    this.label,
    this.kindLabel,
    this.loadingLook = StratumMediaLoadingLook.spinner,
    this.removeLabel,
    this.child,
    super.loading,
    super.themeMode,
    this.onRemove,
    this.customStyle,
    this.metrics,
    this.spinnerMetrics,
  }) : assert(
         semanticLabel != '',
         'StratumVideo.semanticLabel must not be empty; name what the clip '
         'shows.',
       ),
       assert(
         label != '',
         'StratumVideo.label must not be empty; pass null for the built-in '
         'unavailable text.',
       ),
       assert(
         kindLabel != '',
         'StratumVideo.kindLabel must not be empty; pass null for the '
         'built-in kind word.',
       ),
       assert(
         removeLabel != '',
         'StratumVideo.removeLabel must not be empty; pass null for the '
         'built-in remove label.',
       );

  /// What the clip shows, in words, read by a screen reader as the video's
  /// name after the kind word; an empty text stops a debug build.
  final String semanticLabel;

  /// The clip's poster; null shows the placeholder.
  final ImageProvider? poster;

  /// The base64 ThumbHash of the poster; its blurred preview shows while the
  /// poster loads.
  final String? thumbHash;

  /// The Figma ratio of the box.
  final StratumMediaRatio ratio;

  /// True swaps the ratio's width and height.
  final bool portrait;

  /// Whether the FilmStrip icon shows.
  final bool showIcon;

  /// The text under the icon once the poster fails; null reads the built-in
  /// string, and an empty text stops a debug build. No text shows while the
  /// clip has no poster.
  final String? label;

  /// The word read before the name; null reads the built-in word. An empty
  /// text stops a debug build.
  final String? kindLabel;

  /// What shows while the poster loads.
  final StratumMediaLoadingLook loadingLook;

  /// Runs when the close button is pressed; null shows no close button.
  final VoidCallback? onRemove;

  /// The close button's name; null reads the built-in label. An empty text
  /// stops a debug build.
  final String? removeLabel;

  /// Draws over the poster and its preview, under the spinner and the close
  /// button, such as a player; its own controls stay reachable by a screen
  /// reader and Tab.
  ///
  /// It fills the box: position content inside it, never pass a
  /// [Positioned] as the child.
  ///
  /// The video orders its focus itself: the close button first, then the
  /// child's controls, whatever order an ancestor gives.
  final Widget? child;

  /// The placeholder icon size and gap and the close button inset this video
  /// draws; null draws the medium step.
  final StratumMediaMetrics? metrics;

  /// The lengths of the loading spinner; null draws the spinner's large
  /// step.
  final StratumSpinnerMetrics? spinnerMetrics;

  /// This video's own surface, radius, and spacing, over [metrics] and the
  /// theme's.
  final StratumMediaStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final failedText = label ?? builtInLabelsOf(context).videoUnavailableLabel;
    final kind = _kindWord(context);
    final name = '$kind, $semanticLabel';
    return Semantics(
      container: true,
      image: child == null,
      label: name,
      child: MediaFrame(
        ratio: ratio,
        portrait: portrait,
        picture: poster,
        thumbHash: thumbHash,
        loadingLook: loadingLook,
        loading: loading,
        emptyLook: _look(null),
        failedLook: _look(failedText),
        closeButton: _closeButton(context),
        closeButtonSide:
            customStyle?.closeButton?.side ?? MediaCloseButton.side,
        metrics: metrics,
        spinnerMetrics: spinnerMetrics,
        customStyle: customStyle,
        themeMode: themeMode,
        child: child,
      ),
    );
  }

  Widget? _closeButton(BuildContext context) => switch (onRemove) {
    final remove? => MediaCloseButton(
      onRemove: remove,
      customStyle: customStyle?.closeButton,
      themeMode: themeMode,
      label: removeLabel ?? builtInLabelsOf(context).removeVideoLabel,
    ),
    null => null,
  };

  String _kindWord(BuildContext context) =>
      kindLabel ?? builtInLabelsOf(context).videoKindLabel;

  Widget _look(String? text) => MediaPlaceholder(
    icon: PhosphorIconsFill.filmStrip,
    showIcon: showIcon,
    label: text,
    metrics: metrics,
    customStyle: customStyle,
    themeMode: themeMode,
  );
}
