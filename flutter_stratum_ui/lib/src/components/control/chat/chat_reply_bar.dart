import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of the accent line at the start edge of the bar.
const double _accentWidth = 3;

/// The width of the line at the start edge of a quote.
const double _quoteLineWidth = 3;

/// Shows the message the reader is answering above the composer, with a ×
/// that drops the reply.
///
/// The chat view fills the composer's `above` slot with it. It reads the
/// author on one line and a single line of the quoted text under it, inset
/// from each side by the radius of the composer box.
///
/// ## Accessibility
///
/// - The bar is one node that reads "Reply to Anna" and the quoted text; the
///   × is its own button named by [closeLabel], or "Close"
class StratumChatReplyBar extends StratumStatelessWidget {
  const new({
    super.key,
    required this.author,
    this.text,
    this.title,
    this.closeLabel,
    this.onClosed,
  }) : assert(author != '', 'StratumChatReplyBar.author must not be empty.'),
       assert(title != '', 'StratumChatReplyBar.title must not be empty.'),
       assert(
         closeLabel != '',
         'StratumChatReplyBar.closeLabel must not be empty.',
       );

  /// Who wrote the quoted message.
  final String author;

  /// The quoted words, shown on one line; null shows only the author.
  final String? text;

  /// The first line in place of the built-in "Reply to" and [author].
  final String? title;

  /// The name of the × button; null reads the built-in "Close".
  final String? closeLabel;

  /// Called when the × is pressed; null draws no ×.
  final VoidCallback? onClosed;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final heading = title ?? labels.replyToLabel(author);
    final quoted = text;
    final onClosed = this.onClosed;
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.symmetric(horizontal: theme.radius.md),
      ),
      child: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: theme.space.xs2,
        children: [
          ContainerLayout(
            style: WidgetStyle(
              width: _accentWidth,
              height: theme.space.xl,
              backgroundColor: theme.color.background.color.blue,
              borderRadius: BorderRadius.circular(_accentWidth),
            ),
          ),
          Expanded(
            child: Semantics(
              container: true,
              label: quoted == null ? heading : '$heading. $quoted',
              child: ExcludeSemantics(
                child: ColumnLayout(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StratumTextStyle.body.s14.semiBold.colorPrimary
                          .build(context),
                    ),
                    if (quoted != null)
                      Text(
                        quoted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StratumTextStyle.body.s14.regular.colorPrimary
                            .build(context),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (onClosed != null)
            StratumIconButton(
              icon: PhosphorIconsRegular.x,
              semanticLabel: closeLabel ?? labels.closeButtonLabel,
              style: StratumButtonStyle.ghost,
              size: WidgetSize.small,
              onPressed: onClosed,
            ),
        ],
      ),
    );
  }
}

/// A quoted message inside a bubble: its author and a few lines of its text
/// behind a line at the start edge.
///
/// The chat view puts it in a message's `above` slot. It is a button only
/// when [onPressed] is set, so none is dead.
class StratumChatQuote extends StratumStatelessWidget {
  const new({
    super.key,
    required this.author,
    this.text,
    this.outgoing = false,
    this.onPressed,
  }) : assert(author != '', 'StratumChatQuote.author must not be empty.');

  /// Who wrote the quoted message.
  final String author;

  /// The quoted words; null shows only the author.
  final String? text;

  /// Whether the quote sits in an outgoing bubble, which draws its text in
  /// the on-color tone.
  final bool outgoing;

  /// Called when the quote is tapped or Enter or Space presses it; null makes
  /// the quote plain.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final ink = outgoing
        ? theme.color.text.defaults.primaryOnColor
        : theme.color.text.defaults.primary;
    final quoted = text;
    final press = onPressed;
    return ContainerLayout(
      semantics: SemanticsProperties(
        button: press != null,
        label: quoted == null ? author : '$author: $quoted',
      ),
      interaction: press == null ? null : Interaction(onTap: press),
      style: WidgetStyle(
        margin: EdgeInsetsDirectional.fromSTEB(
          theme.space.sm,
          theme.space.xs2,
          theme.space.sm,
          0,
        ),
      ),
      child: ExcludeSemantics(
        child: IntrinsicHeight(
          child: RowLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: theme.space.xs2,
            children: [
              ContainerLayout(
                style: WidgetStyle(
                  width: _quoteLineWidth,
                  backgroundColor: ink.withValues(alpha: _quoteLineOpacity),
                ),
              ),
              Flexible(child: _quoteText(context, ink, quoted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quoteText(BuildContext context, Color ink, String? quoted) =>
      ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: StratumTextStyle.body.s12.semiBold.colorPrimary
                .build(context)
                .copyWith(color: ink),
          ),
          if (quoted != null)
            Text(
              quoted,
              maxLines: _quoteLines,
              overflow: TextOverflow.ellipsis,
              style: StratumTextStyle.body.s12.regular.colorPrimary
                  .build(context)
                  .copyWith(color: ink),
            ),
        ],
      );
}

/// How many lines of the quoted text a quote shows.
const int _quoteLines = 2;

/// How much of the text tone the line of a quote keeps.
const double _quoteLineOpacity = 0.6;
