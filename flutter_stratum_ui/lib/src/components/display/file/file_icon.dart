/// @docImport 'package:flutter_stratum_ui/src/components/display/file/file.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_page_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the mark of a file format on its own, without a name beside it.
///
/// Also called: File Type Icon, File Badge.
///
/// [file] takes a whole file name, such as `Q3 report.pdf`, or a bare
/// extension, such as `pdf`, in any case. A known extension shows that
/// format's label in the format's color; any other text shows a blank page.
/// Draws the page in [style], outlined by default. The outlined page is white
/// in every theme; the shaded one follows the theme.
///
/// ## Use when
///
/// - Marking the type of a file where its name sits elsewhere, such as in a
///   table cell, a thumbnail corner, or a picker
/// - Showing a file type by extension alone, without a file name
///
/// ## Don't use when
///
/// - The mark sits beside the file's name; use [StratumFile] instead
///
/// ## Accessibility
///
/// - Decorative by default: a screen reader skips it, since the file's name
///   usually sits beside it
/// - Reads [semanticsLabel] as an image when the mark stands alone
/// - Takes no focus and no tap
/// - Holds the shimmer still while reduced motion is on
class StratumFileIcon extends StratumStatelessWidget {
  const new({
    super.key,
    required this.file,
    this.semanticsLabel,
    this.style = StratumFileStyle.outline,
    super.loading,
    this.customStyle,
  }) : assert(
         style != StratumFileStyle.accent,
         'A file icon draws the outline or shaded style only.',
       );

  /// The file name with its extension, or the bare extension, such as `pdf`.
  final String file;

  /// How the tile and its label are colored; the accent style is refused.
  final StratumFileStyle style;

  /// What a screen reader reads for the icon; null makes it decorative. Not
  /// read while [loading].
  final String? semanticsLabel;

  /// The icon's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final label = semanticsLabel;
    assert(
      label == null || label.trim().isNotEmpty,
      'A semantics label cannot be empty or blank; pass null for a '
      'decorative icon.',
    );
    final resolved = resolveStyle(context, const WidgetStyle(), customStyle);
    if (loading) return _skeleton(context, resolved);
    final mark = FileMark(
      format: fileFormatOf(file) ?? fileFormatOfExtension(cleanFileName(file)),
      blank: true,
      style: fileIconStyleOf(style),
      customStyle: resolved,
    );
    if (label == null) return mark;
    return Semantics(label: label, image: true, child: mark);
  }

  Widget _skeleton(BuildContext context, WidgetStyle resolved) {
    final theme = StratumTheme.of(context);
    return ClipPath(
      clipper: FilePageClipper(
        cut: fileMarkHeight * filePageCutShare,
        radius: theme.radius.xs2,
      ),
      child: ContainerLayout(
        style: resolveStyle(
          context,
          const WidgetStyle(width: fileMarkWidth, height: fileMarkHeight),
          resolved,
        ),
        child: const StratumSquareSkeleton(),
      ),
    );
  }
}
