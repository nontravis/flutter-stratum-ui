import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_attachment/stratum_media_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The shortest a single picture stands: a very wide one keeps this height
/// and crops at its sides.
const double _singleMinHeight = 100;

/// The tallest a single picture stands: a very tall one crops to this height.
const double _singleMaxHeight = 320;

/// The row width when the parent gives no width to fill.
const double _unboundedWidth = 250;

/// The width of a square over its height: the tile and each picture of a row.
const double _tileRatio = 1;

/// Previews the pictures attached to one chat message in a compact row, with
/// a "+N" tile for the pictures it does not show.
///
/// Also called: Photo strip, Image attachment.
///
/// The row fills the width of the parent (250 px when it gives none). One
/// picture takes that width and its own `aspectRatio`, no shorter than 100 px
/// and no taller than 320 px: a very tall picture crops to 320 px, and a very
/// wide one keeps 100 px. Two or more pictures are equal squares in one row,
/// 8 px apart, each cropped to cover its square. The first [visible] show; the
/// count of the rest follows as "+2", with no space and no spelled-out word,
/// in a square tile of the same size. The boxes keep their size before and
/// after a picture loads, and a load error draws the image's unavailable look
/// in the same box.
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
///   in the tertiary text color of the theme, in every theme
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : _unboundedWidth;
        if (media.length == 1) {
          return _single(context, theme, media.single, width);
        }
        return SizedBox(width: width, child: _row(context, theme));
      },
    );
  }

  Widget _single(
    BuildContext context,
    StratumTheme theme,
    StratumChatAttachmentMedia picture,
    double width,
  ) {
    final height = math.min(
      math.max(width / picture.aspectRatio, _singleMinHeight),
      _singleMaxHeight,
    );
    return _thumbnail(context, theme, picture, Size(width, height));
  }

  /// The first [visible] pictures and the "+N" tile as equal squares that fill
  /// the row.
  Widget _row(BuildContext context, StratumTheme theme) {
    final shown = media.take(visible).toList();
    final hidden = media.length - shown.length;
    return RowLayout(
      gap: theme.space.xs2,
      children: [
        for (final picture in shown)
          Expanded(child: _thumbnail(context, theme, picture)),
        if (hidden > 0) Expanded(child: _overflow(context, theme, hidden)),
      ],
    );
  }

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
    StratumChatAttachmentMedia picture, [
    Size? size,
  ]) {
    final alt = _altOf(context, picture);
    final onPressed = onMediaPressed;
    final style = customStyle?.picture;
    final tag = picture.tag;
    final Widget image = StratumImage(
      image: picture.image,
      semanticLabel: alt,
      customStyle: style,
    );
    final box = ContainerLayout(
      key: onPressed == null ? ValueKey(picture.id) : null,
      ratio: size == null ? _tileRatio : null,
      style: size == null
          ? null
          : WidgetStyle(width: size.width, height: size.height),
      child: tag == null ? image : SharedElement(tag: tag, child: image),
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

  /// The square tile that counts the [hidden] pictures.
  Widget _overflow(BuildContext context, StratumTheme theme, int hidden) {
    final label =
        moreImagesLabel?.call(hidden) ??
        builtInLabelsOf(context).moreImagesLabel(hidden);
    final tile = ExcludeSemantics(child: _tile(context, theme, hidden));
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

  Widget _tile(BuildContext context, StratumTheme theme, int hidden) {
    final chip = customStyle?.badge;
    final texts = theme.color.text.defaults;
    final words = chip?.labelColor ?? texts.tertiary;
    return ContainerLayout(
      ratio: _tileRatio,
      style: WidgetStyle(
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
