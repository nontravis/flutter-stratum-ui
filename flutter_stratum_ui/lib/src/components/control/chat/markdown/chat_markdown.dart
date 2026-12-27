import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart'
    show ScrollFocus, resolveScrollBehavior;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown_alt_text.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws the markdown of an assistant message in theme tokens.
///
/// Internal to the chat: the only file that imports `gpt_markdown`, so a
/// change of renderer touches this file alone. Draws each code block with a
/// [StratumIconButton] that reports the block's text through
/// [onCopyPressed], also while a streamed fence is still open.
///
/// Model output is untrusted: an image is never fetched, so it reads as its
/// alt text, and a link is a link only while [onLinkOpened] is set.
class ChatMarkdown extends StatefulWidget {
  const new({
    super.key,
    required this.text,
    this.copyLabel,
    this.alertNoteLabel,
    this.alertTipLabel,
    this.alertImportantLabel,
    this.alertWarningLabel,
    this.alertCautionLabel,
    this.onCopyPressed,
    this.onLinkOpened,
  });

  /// The markdown source; may end inside an open code fence.
  final String text;

  /// The name of each code block's copy button; null reads the built-in
  /// copy label.
  final String? copyLabel;

  /// Runs with the text of the code block whose copy button was pressed;
  /// null draws no copy button.
  final ValueChanged<String>? onCopyPressed;

  /// Runs with the URL of a link that was activated by tap or Enter.
  /// Only an absolute http, https, or mailto URL is a link; any other URL,
  /// and every link while this is null, draws as plain body text, with no
  /// underline, link color, pointer cursor, focus, or link semantics.
  final ValueChanged<String>? onLinkOpened;

  /// The title of a note alert; null reads the built-in word.
  final String? alertNoteLabel;

  /// The title of a tip alert; null reads the built-in word.
  final String? alertTipLabel;

  /// The title of an important alert; null reads the built-in word.
  final String? alertImportantLabel;

  /// The title of a warning alert; null reads the built-in word.
  final String? alertWarningLabel;

  /// The title of a caution alert; null reads the built-in word.
  final String? alertCautionLabel;

  @override
  State<ChatMarkdown> createState() => _ChatMarkdownState();
}

class _ChatMarkdownState extends State<ChatMarkdown> {
  static const WidgetSize _copySize = WidgetSize.small;
  static final double _copySide = StratumIconButtonMetrics.of(_copySize).side;

  /// Built once per change of what they read, not per build: the markdown
  /// package compares its theme by identity, and a new one drops everything
  /// it has laid out, which on a growing reply is the whole reply each frame.
  late ThemeData _ambient;
  late GptMarkdownThemeData _gptTheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _buildThemes();
  }

  @override
  void didUpdateWidget(ChatMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.alertNoteLabel != widget.alertNoteLabel ||
        oldWidget.alertTipLabel != widget.alertTipLabel ||
        oldWidget.alertImportantLabel != widget.alertImportantLabel ||
        oldWidget.alertWarningLabel != widget.alertWarningLabel ||
        oldWidget.alertCautionLabel != widget.alertCautionLabel) {
      _buildThemes();
    }
  }

  void _buildThemes() {
    final theme = StratumTheme.of(context);
    _ambient = _ambientTheme(context, theme);
    _gptTheme = _themeData(context, theme);
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return Theme(
      data: _ambient,
      child: GptMarkdownTheme(
        gptThemeData: _gptTheme,
        // The package draws its own bar on a wide table, so the behavior's
        // would be a second one. The code block resolves its own behavior.
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: GptMarkdown(
            replaceImagesWithAltText(widget.text),
            style: _paragraph(context),
            followLinkColor: false,
            inlineLinkBuilder: _link,
            imageBuilder: _image,
            headingBuilder: _heading,
            codeBuilder: (context, name, code, closed) =>
                _codeBlock(context, theme, name, code),
          ),
        ),
      ),
    );
  }

  /// The ambient Material theme with the one color the package reads for a
  /// footnote reference, which no style sheet reaches, set to a token.
  ThemeData _ambientTheme(BuildContext context, StratumTheme theme) {
    final base = Theme.of(context);
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: theme.color.text.color.brand,
      ),
    );
  }

  TextStyle _paragraph(BuildContext context) =>
      StratumTextStyle.paragraph.s16.regular.colorPrimary.build(context);

  GptMarkdownThemeData _themeData(BuildContext context, StratumTheme theme) {
    final colors = theme.color;
    final code = StratumTextStyle.code.s14.regular.colorPrimary.build(context);
    return GptMarkdownThemeData(
      brightness: theme.themeMode == ThemeMode.dark
          ? Brightness.dark
          : Brightness.light,
      h1: _headingStyle(context, StratumTextStyle.header.s24),
      h2: _headingStyle(context, StratumTextStyle.header.s20),
      h3: _headingStyle(context, StratumTextStyle.header.s18),
      h4: _headingStyle(context, StratumTextStyle.header.s14),
      h5: _headingStyle(context, StratumTextStyle.header.s14),
      h6: _headingStyle(context, StratumTextStyle.header.s12),
      linkColor: colors.text.color.brand,
      linkHoverColor: colors.text.color.brand,
      hrLineColor: colors.border.defaults.normal,
      autoAddDividerLineAfterH1: false,
      inlineCode: InlineCodeStyle(
        fontFamily: code.fontFamily,
        color: colors.text.defaults.primary,
        backgroundColor: colors.background.defaults.surface,
        borderRadius: Radius.circular(theme.radius.sm),
      ),
      styleSheet: _styleSheet(context, theme),
    );
  }

  /// Every element the package draws with its own colors, set to tokens so
  /// none reads the ambient Material color scheme.
  GptMarkdownStyleSheet _styleSheet(BuildContext context, StratumTheme theme) {
    final colors = theme.color;
    final labels = builtInLabelsOf(context);
    final primary = colors.text.defaults.primary;
    return GptMarkdownStyleSheet(
      link: LinkStyle(
        color: primary,
        hoverColor: primary,
        decoration: TextDecoration.none,
      ),
      table: TableStyle(
        borderColor: colors.border.defaults.normal,
        headerBackground: colors.background.defaults.surface,
        borderRadius: Radius.circular(theme.radius.sm),
      ),
      blockQuote: BlockQuoteStyle(barColor: colors.border.defaults.contrast),
      list: ListStyle(bulletColor: primary),
      hr: HrStyle(color: colors.border.defaults.normal),
      sourceTag: SourceTagStyle(
        backgroundColor: colors.background.defaults.surfaceStrong,
        textStyle: StratumTextStyle.body.s12.regular.colorPrimary.build(
          context,
        ),
      ),
      checkbox: CheckboxStyle(
        checkedColor: colors.background.color.brand,
        uncheckedColor: colors.border.defaults.contrast,
        checkColor: colors.text.defaults.primaryOnColor,
      ),
      alert: AlertStyle(
        note: AlertStyle(
          color: colors.text.color.blue,
          title: widget.alertNoteLabel ?? labels.alertNoteLabel,
        ),
        tip: AlertStyle(
          color: colors.text.color.positive,
          title: widget.alertTipLabel ?? labels.alertTipLabel,
        ),
        important: AlertStyle(
          color: colors.text.color.purple,
          title: widget.alertImportantLabel ?? labels.alertImportantLabel,
        ),
        warning: AlertStyle(
          color: colors.text.color.warning,
          title: widget.alertWarningLabel ?? labels.alertWarningLabel,
        ),
        caution: AlertStyle(
          color: colors.text.color.negative,
          title: widget.alertCautionLabel ?? labels.alertCautionLabel,
        ),
      ),
    );
  }

  TextStyle _headingStyle(BuildContext context, StratumTextStyle style) =>
      style.colorPrimary.build(context);

  Widget _heading(
    BuildContext context,
    int level,
    Widget content,
    HeadingStyle style,
  ) => Semantics(header: true, child: content);

  /// A safe link is a [LinkSurface], which owns focus, Enter, the focus
  /// ring, and the cursor; the package's own tap handling stays off, so a
  /// citation tag with a URL opens nothing. A link with no label text shows
  /// and reads its URL, so no link is left without a name.
  InlineSpan _link(LinkBuildDetails details) {
    final url = details.url;
    if (widget.onLinkOpened == null || !_isSafeLink(url)) {
      return TextSpan(children: details.labelSpans, style: details.style);
    }
    final label = details.label.trim();
    return details.asWidgetSpan(
      LinkSurface(
        text: label.isEmpty ? url.trim() : details.label,
        isExternal: false,
        inlineStyle: details.style,
        onPressed: () => widget.onLinkOpened?.call(url.trim()),
      ),
    );
  }

  /// Draws no image: the model's URL is never fetched, since a fetch tells
  /// the host of that URL the reader's address and any query the model put
  /// in it.
  Widget _image(
    BuildContext context,
    String url,
    double? width,
    double? height,
  ) => const SizedBox.shrink();

  Widget _codeBlock(
    BuildContext context,
    StratumTheme theme,
    String name,
    String code,
  ) {
    final colors = theme.color;
    final label = widget.copyLabel ?? builtInLabelsOf(context).copyLabel;
    final source = code.trimRight();
    final copyable = widget.onCopyPressed != null;
    final ringReach = focusBorderOutsideReach(
      context,
      customStyle: StratumComponentDefaults.partsOf<ScrollFocusStyle>(
        context,
        ScrollFocus,
      )?.focus,
    );
    final barThickness =
        buildsScrollbar(
          context,
          resolveScrollBehavior(context),
          axis: Axis.horizontal,
        )
        ? StratumScrollbarMetrics.of(scrollbarLookOf(context)).barThickness
        : 0.0;
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: colors.background.defaults.surface,
        border: Border.all(color: colors.border.defaults.normal),
        borderRadius: BorderRadius.circular(theme.radius.md),
        // The bottom padding under the code holds the focus ring; the rest
        // scrolls with the code, so the bar lies in it.
        padding: EdgeInsets.fromLTRB(
          theme.space.sm,
          theme.space.sm,
          theme.space.sm,
          ringReach,
        ),
        clipBehavior: Clip.antiAlias,
      ),
      child: StackLayout(
        children: [
          ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: theme.space.xs,
            children: [
              ContainerLayout(
                style: WidgetStyle(minHeight: copyable ? _copySide : null),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    name,
                    style: StratumTextStyle.body.s12.regular.colorPrimary.build(
                      context,
                    ),
                  ),
                ),
              ),
              ContainerLayout(
                scroll: const Scroll(direction: Axis.horizontal),
                style: WidgetStyle(
                  padding: EdgeInsets.only(
                    bottom: math.max(theme.space.sm - ringReach, barThickness),
                  ),
                ),
                child: Text(
                  source,
                  style: StratumTextStyle.code.s14.regular.colorPrimary.build(
                    context,
                  ),
                ),
              ),
            ],
          ),
          if (copyable)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: StratumIconButton(
                icon: PhosphorIconsRegular.copy,
                semanticLabel: label,
                style: StratumButtonStyle.ghost,
                size: _copySize,
                onPressed: () => widget.onCopyPressed?.call(source),
              ),
            ),
        ],
      ),
    );
  }
}

final RegExp _unsafeUrlCharacter = RegExp(r'[\u0000-\u0020\u007F]');

/// Whether [url] is an absolute http, https, or mailto URL; model output
/// also holds `javascript:`, `data:`, `file:`, and relative URLs, which are
/// never links.
bool _isSafeLink(String url) {
  final trimmed = url.trim();
  if (_unsafeUrlCharacter.hasMatch(trimmed)) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return false;
  return switch (uri.scheme) {
    'http' || 'https' => uri.host.isNotEmpty,
    'mailto' => uri.path.isNotEmpty,
    _ => false,
  };
}
