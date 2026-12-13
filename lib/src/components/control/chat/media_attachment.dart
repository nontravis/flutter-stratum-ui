import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_attachment/stratum_media_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The height of the one picture of a message.
const double _singleHeight = 125;

/// The height of each picture when a message holds two or three.
const double _pairHeight = 100;

/// The height of each picture when a message holds four or more.
const double _crowdHeight = 73;

/// The width of the "+N" tile over its height: it is square.
const double _tileRatio = 1;

/// Previews the pictures attached to one chat message in a compact row, with
/// a "+N" tile for the pictures it does not show.
///
/// Also called: Photo strip, Image attachment.
///
/// Each picture draws in a box reserved from its `aspectRatio`, as tall as the
/// design gives the count of the message: 125 px for one picture, 100 px for
/// two or three, and 73 px for four or more, or shorter when the parent is
/// narrower than the box, so the box always keeps its ratio. The box keeps its
/// size before and after the picture loads; a wrong ratio crops the picture to
/// cover the box and never overflows. The first [visible] pictures show in a
/// row, 8 px apart, that wraps 8 px below when the parent is too narrow; the
/// count of the rest follows as "+2", with no space and no spelled-out word, in
/// a square tile as tall as the pictures. A load error draws the image's
/// unavailable look in the same box.
///
/// A picture is a button only when [onMediaPressed] is set, and the tile only
/// when [onOverflowPressed] is set; with none, each reads as an image or as
/// text, so no control is dead. The package never opens a picture: the app
/// does. [customStyle] restyles the pictures and the tile.
///
/// ## Use when
///
/// - One or more images are attached to a single chat message
///
/// ## Don't use when
///
/// - The attachments are documents or other files; use the file attachment
///   instead
/// - The user must browse the images at full size; open an image viewer from
///   [onMediaPressed] instead
///
/// ## Accessibility
///
/// - Each picture reads its caption, else its file name, else the word
///   "image", as alt text; a pressable one reads it as an image button
/// - The tile shows "+2" and reads "2 more images", in English or Thai, or
///   [moreImagesLabel]
/// - Tab moves across the pictures in reading order and then the tile; Enter,
///   Space, or a tap runs the callback
/// - Each button keeps the platform's smallest tap target (48 px on Android,
///   44 px on iOS, 24 px on desktop and web), growing around a picture too
///   narrow for it and around the tile
/// - The tile carries the count as text, never by color alone; its label draws
///   in the tertiary text color, and in the primary one under high contrast
class StratumMediaAttachment extends StratumStatelessWidget {
  const new({
    super.key,
    required this.media,
    this.visible = 3,
    this.moreImagesLabel,
    this.onMediaPressed,
    this.onOverflowPressed,
    this.customStyle,
  }) : assert(visible > 0, 'StratumMediaAttachment.visible must be positive.');

  /// The pictures of the message, in the order they show.
  final List<StratumChatAttachmentMedia> media;

  /// How many pictures show before the rest collapse into a "+N" tile.
  final int visible;

  /// What a screen reader reads for the tile, given the number of pictures it
  /// hides; null reads the built-in "N more images". Never shows on screen.
  final String Function(int hidden)? moreImagesLabel;

  /// Called with the picture when it is tapped or Enter or Space presses it;
  /// null leaves each picture as a plain image.
  final ValueChanged<StratumChatAttachmentMedia>? onMediaPressed;

  /// Called when the "+N" tile is pressed, such as to show every picture;
  /// null leaves the tile as plain text.
  final VoidCallback? onOverflowPressed;

  /// The pictures' and the tile's own look over the theme's, field by field.
  final StratumMediaAttachmentCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    assert(media.isNotEmpty, 'StratumMediaAttachment.media must not be empty.');
    final theme = StratumTheme.of(context);
    final height = _heightOf(media.length);
    final shown = media.take(visible).toList();
    final hidden = media.length - shown.length;
    return LayoutBuilder(
      builder: (context, constraints) => WrapLayout(
        gap: theme.space.xs2,
        runGap: theme.space.xs2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final picture in shown)
            _thumbnail(
              context,
              theme,
              picture,
              _fittedHeight(height, picture.aspectRatio, constraints),
            ),
          if (hidden > 0)
            _overflow(
              context,
              theme,
              hidden,
              _fittedHeight(height, _tileRatio, constraints),
            ),
        ],
      ),
    );
  }

  /// [height], or less when the box of that height and [ratio] would be wider
  /// than the row, so the box keeps its ratio in a narrow parent.
  double _fittedHeight(
    double height,
    double ratio,
    BoxConstraints constraints,
  ) => constraints.hasBoundedWidth
      ? math.min(height, constraints.maxWidth / ratio)
      : height;

  double _heightOf(int count) => switch (count) {
    1 => _singleHeight,
    2 || 3 => _pairHeight,
    _ => _crowdHeight,
  };

  /// The words a screen reader reads for [picture]: its caption, else its file
  /// name, else the built-in word for an image.
  String _altOf(BuildContext context, StratumChatAttachmentMedia picture) {
    final caption = picture.caption;
    if (caption != null && caption.isNotEmpty) return caption;
    final name = picture.name;
    if (name != null && name.isNotEmpty) return name;
    return builtInLabelsOf(context).fileKindImage;
  }

  Widget _thumbnail(
    BuildContext context,
    StratumTheme theme,
    StratumChatAttachmentMedia picture,
    double height,
  ) {
    final alt = _altOf(context, picture);
    final onPressed = onMediaPressed;
    final style = customStyle?.picture;
    final image = StratumImage(
      image: picture.image,
      semanticLabel: alt,
      customStyle: style,
    );
    final box = ContainerLayout(
      key: onPressed == null ? ValueKey(picture.id) : null,
      ratio: picture.aspectRatio,
      style: WidgetStyle(height: height),
      child: image,
    );
    if (onPressed == null) return box;
    return MergeSemantics(
      key: ValueKey(picture.id),
      child: StratumInkWell(
        borderRadius:
            style?.borderRadius ?? BorderRadius.circular(theme.radius.md),
        onTap: () => onPressed(picture),
        child: box,
      ),
    );
  }

  /// The square tile of [height] that counts the [hidden] pictures.
  Widget _overflow(
    BuildContext context,
    StratumTheme theme,
    int hidden,
    double height,
  ) {
    final label =
        moreImagesLabel?.call(hidden) ??
        builtInLabelsOf(context).moreImagesLabel(hidden);
    final tile = ExcludeSemantics(child: _tile(context, theme, hidden, height));
    final onPressed = onOverflowPressed;
    if (onPressed == null) {
      return Semantics(container: true, label: label, child: tile);
    }
    return StratumInkWell(
      borderRadius: _tileRadius(theme),
      semantics: SemanticsProperties(label: label),
      onTap: onPressed,
      child: tile,
    );
  }

  BorderRadiusGeometry _tileRadius(StratumTheme theme) =>
      customStyle?.badge?.box?.borderRadius ??
      BorderRadius.circular(theme.radius.md);

  Widget _tile(
    BuildContext context,
    StratumTheme theme,
    int hidden,
    double height,
  ) {
    final chip = customStyle?.badge;
    final texts = theme.color.text.defaults;
    final words =
        chip?.labelColor ??
        (StratumThemeApplication.isHighContrast(context)
            ? texts.primary
            : texts.tertiary);
    return ContainerLayout(
      ratio: _tileRatio,
      style: WidgetStyle(
        height: height,
        backgroundColor: theme.color.background.defaults.surfaceLight,
        borderRadius: _tileRadius(theme),
      ).merge(chip?.box),
      child: Center(
        child: Text(
          '+$hidden',
          style: StratumTextStyle.body.s14.medium.color(words).build(context),
        ),
      ),
    );
  }
}
