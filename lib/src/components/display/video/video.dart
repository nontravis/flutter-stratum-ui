import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/src.dart';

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
    super.loading,
    this.onRemove,
    this.removeLabel,
    this.child,
    this.customStyle,
    super.themeMode,
  });

  /// What the clip shows, in words, read by a screen reader as the video's
  /// name after the kind word; empty reads the kind word alone.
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
  /// string. No text shows while the clip has no poster.
  final String? label;

  /// The word read before the name; null or empty reads the built-in word.
  final String? kindLabel;

  /// What shows while the poster loads.
  final StratumMediaLoadingLook loadingLook;

  /// Runs when the close button is pressed; null shows no close button.
  final VoidCallback? onRemove;

  /// The close button's name; null or empty reads the built-in label.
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

  /// This video's own surface, radius, and spacing, over the theme's.
  final StratumMediaStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final failedText = label == null || label!.isEmpty
        ? builtInLabelsOf(context).videoUnavailableLabel
        : label;
    final kind = _kindWord(context);
    final name = semanticLabel.isEmpty ? kind : '$kind, $semanticLabel';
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
      label: switch (removeLabel) {
        final name? when name.isNotEmpty => name,
        _ => builtInLabelsOf(context).removeVideoLabel,
      },
    ),
    null => null,
  };

  String _kindWord(BuildContext context) =>
      kindLabel == null || kindLabel!.isEmpty
      ? builtInLabelsOf(context).videoKindLabel
      : kindLabel!;

  Widget _look(String? text) => MediaPlaceholder(
    icon: StratumIcons.filmStripFill,
    showIcon: showIcon,
    label: text,
    customStyle: customStyle,
    themeMode: themeMode,
  );
}
