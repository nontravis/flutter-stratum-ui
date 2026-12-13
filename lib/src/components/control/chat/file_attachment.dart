import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file_attachment/stratum_file_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the paperclip in logical px.
const double _clipSide = 16;

/// How much of its color the underline of a name keeps.
const double _underlineOpacity = 0.2;

/// Lists the files attached to one chat message by name, each as a link, with
/// a "+ N" count for the files it does not name.
///
/// Also called: Attached files, File list.
///
/// A name shows whole, with its extension, after a paperclip; a long name
/// wraps rather than losing the extension. The first [visible] files show; the
/// count of the rest follows as "+ 3", with a space before the number. The
/// design draws a row 24 px tall, padded 8 px above and below, 12 px at the
/// start and 16 px at the end, with 8 px between rows; a row grows to the
/// platform's smallest tap target (48 px on Android, 44 px on iOS, 24 px on
/// desktop and web) when the name is a link.
///
/// A name is a link only when [onFilePressed] is set, and the count only when
/// [onOverflowPressed] is set; with none, each reads as plain text, so no link
/// is a dead control. The package never opens a file: the app does.
///
/// ## Use when
///
/// - One or more files, such as a .zip, .pdf, or .docx, are attached to a
///   single chat message
///
/// ## Don't use when
///
/// - The attachments are images; use the media attachment instead
/// - The user must rename or delete files; open a file detail panel instead
///
/// ## Accessibility
///
/// - Each name reads as a link, "name, kind word", such as "Report.pdf,
///   document", in English or Thai; [fileLabel] replaces that text
/// - Tab moves across the names and then the count in reading order; Enter
///   or a tap on a name runs [onFilePressed] with that file
/// - Each link's target grows to the platform's smallest tap target around
///   the drawn row
/// - A name keeps its faint underline and the paperclip, so it never reads by
///   color alone; the count draws no underline; under high contrast the names
///   and their underline draw at full strength
/// - The count shows "+ 3" and reads "3 more files", or [moreFilesLabel]
class StratumFileAttachment extends StratumStatelessWidget {
  const new({
    super.key,
    required this.files,
    this.visible = 2,
    this.fileLabel,
    this.moreFilesLabel,
    this.onFilePressed,
    this.onOverflowPressed,
    this.customStyle,
  }) : assert(visible > 0, 'StratumFileAttachment.visible must be positive.');

  /// The files of the message, in the order they list.
  final List<StratumChatAttachmentFile> files;

  /// How many names show before the rest collapse into a "+ N" count.
  final int visible;

  /// What a screen reader reads for a file, in place of its name and kind
  /// word; null reads "name, kind word". Never shows on screen.
  final String Function(StratumChatAttachmentFile file)? fileLabel;

  /// What a screen reader reads for the "+ N" count, given the number of
  /// files it hides; null reads the built-in "N more files". Never shows on
  /// screen.
  final String Function(int hidden)? moreFilesLabel;

  /// Called with the file when its name is tapped or Enter presses it; null
  /// leaves each name as plain text.
  final ValueChanged<StratumChatAttachmentFile>? onFilePressed;

  /// Called when the "+ N" count is pressed, such as to show every file;
  /// null leaves the count as plain text.
  final VoidCallback? onOverflowPressed;

  /// The attachment's own colors over the theme's, field by field.
  final StratumFileAttachmentCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    assert(files.isNotEmpty, 'StratumFileAttachment.files must not be empty.');
    final theme = StratumTheme.of(context);
    final shown = files.take(visible).toList();
    final hidden = files.length - shown.length;
    final linkColor =
        customStyle?.linkColor ?? theme.color.text.defaults.primary;
    final clipColor = customStyle?.iconColor ?? _clipColor(context, theme);
    final underline = _underlineColor(context, linkColor);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: theme.space.xs2,
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.fromSTEB(
          theme.space.sm,
          theme.space.xs2,
          theme.space.md,
          theme.space.xs2,
        ),
      ),
      children: [
        for (final file in shown)
          _fileRow(context, theme, file, linkColor, underline, clipColor),
        if (hidden > 0) _overflow(context, hidden, linkColor),
      ],
    );
  }

  /// The theme's color of the paperclip: the secondary icon color, and the
  /// primary one under high contrast.
  Color _clipColor(BuildContext context, StratumTheme theme) {
    final icons = theme.color.icon.defaults;
    return StratumThemeApplication.isHighContrast(context)
        ? icons.primary
        : icons.secondary;
  }

  /// The color of a name's underline: its own color at a fifth of the strength,
  /// and at full strength under high contrast.
  Color _underlineColor(BuildContext context, Color color) =>
      StratumThemeApplication.isHighContrast(context)
      ? color
      : color.withValues(alpha: color.a * _underlineOpacity);

  Widget _fileRow(
    BuildContext context,
    StratumTheme theme,
    StratumChatAttachmentFile file,
    Color linkColor,
    Color underline,
    Color iconColor,
  ) {
    return RowLayout(
      key: ValueKey(file.id),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.xs4,
      children: [
        ExcludeSemantics(
          child: Icon(
            PhosphorIconsRegular.paperclip,
            size: _clipSide,
            color: iconColor,
          ),
        ),
        Flexible(child: _name(context, file, linkColor, underline)),
      ],
    );
  }

  Widget _name(
    BuildContext context,
    StratumChatAttachmentFile file,
    Color color,
    Color underline,
  ) {
    final onPressed = onFilePressed;
    final label = fileLabel?.call(file) ?? _builtLabel(context, file);
    if (onPressed == null) return _plain(context, file.name, label, color);
    return _link(
      file.name,
      label,
      color,
      onPressed: () => onPressed(file),
      underline: underline,
    );
  }

  String _builtLabel(BuildContext context, StratumChatAttachmentFile file) {
    final word = fileKindWord(
      fileFormatOf(file.name),
      file.kind,
      builtInLabelsOf(context),
    );
    return '${file.name}, $word';
  }

  Widget _overflow(BuildContext context, int hidden, Color color) {
    final text = '+ $hidden';
    final label =
        moreFilesLabel?.call(hidden) ??
        builtInLabelsOf(context).moreFilesLabel(hidden);
    final onPressed = onOverflowPressed;
    if (onPressed == null) return _plain(context, text, label, color);
    return _link(text, label, color, onPressed: onPressed);
  }

  /// A link of [text]; with no [underline] it draws none, as the count does.
  Widget _link(
    String text,
    String label,
    Color color, {
    required VoidCallback onPressed,
    Color? underline,
  }) => StratumLinkText(
    text: text,
    semanticLabel: label,
    size: WidgetSize.medium,
    underlined: underline != null,
    onPressed: onPressed,
    customStyle: StratumLinkTextStyle(color: color, underlineColor: underline),
  );

  Widget _plain(BuildContext context, String text, String label, Color color) =>
      Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: Text(
          text,
          style: StratumTextStyle.body.s14.color(color).build(context),
        ),
      );
}
