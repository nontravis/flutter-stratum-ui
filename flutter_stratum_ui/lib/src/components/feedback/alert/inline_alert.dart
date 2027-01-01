/// @docImport 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_inline_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_inline_alert_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/alert_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_body.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_kind_label.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Reports the status of one row, record, or field, such as a failed upload,
/// beside the thing it describes.
///
/// [feedbackState] picks the kind and its icon, `info` when null. A null
/// [title] draws no headline, and [showIcon] false draws no icon.
///
/// ## Use when
///
/// - A status belongs to one row, record, or field
///
/// ## Don't use when
///
/// - The status covers a whole page or section; use [StratumAlert] instead
/// - The message is guidance to read before continuing; use
///   [StratumInlineCallout] instead
class StratumInlineAlert extends StratumStatelessWidget {
  const new({
    super.key,
    required this.description,
    this.title,
    this.closeLabel,
    this.kindLabel,
    this.announce,
    this.showIcon = true,
    this.icon,
    this.primaryButton,
    this.secondaryButton,
    this.link,
    this.accent = StratumFeedbackAccent.light,
    super.feedbackState,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.onClose,
    this.customStyle,
  }) : assert(description != '', 'A StratumInlineAlert needs a description.'),
       assert(title != '', 'A StratumInlineAlert title must not be empty.'),
       assert(
         closeLabel != '',
         'A StratumInlineAlert closeLabel must not be empty; pass null for '
         'the built-in label.',
       ),
       assert(
         kindLabel != '',
         'A StratumInlineAlert kindLabel must not be empty; pass null for '
         'the built-in label.',
       );

  /// The body text, one or two sentences.
  final String description;

  /// The headline, one short phrase; null draws none.
  final String? title;

  /// The close button's spoken name; null reads the built-in "Close" in the
  /// language of the locale. Must not be empty: a debug build asserts.
  final String? closeLabel;

  /// The kind word a screen reader reads first, such as "Warning"; null reads
  /// the built-in word in the language of the locale. Must not be empty: a
  /// debug build asserts.
  final String? kindLabel;

  /// Whether a screen reader speaks the alert once, when it mounts.
  ///
  /// Null speaks only an alert that appears after its screen finished
  /// opening. Pass false where that reads wrong: a screen opened with no
  /// transition, a tab inside one route, the first screen after a splash
  /// screen, a covered route, or a list row, which speaks each time it builds.
  final bool? announce;

  /// Whether the kind's icon is drawn before the text.
  final bool showIcon;

  /// Drawn in place of the kind's glyph, in its box; a screen reader skips it.
  /// Null draws the kind's glyph.
  final Widget? icon;

  /// The main action, a button that takes the alert's primary look where it
  /// sets none; null draws none.
  final StratumButton? primaryButton;

  /// The lesser action, a button beside the primary one that takes the
  /// secondary look where it sets none; null draws none.
  final StratumButton? secondaryButton;

  /// A link to more, drawn before the buttons; it shows the outside mark unless
  /// it sets one. Null draws none.
  final StratumLinkText? link;

  /// How strongly the alert stands out.
  final StratumFeedbackAccent accent;

  /// Runs when the close button is pressed, after focus has moved to the
  /// next control outside the widget, else the previous one; null draws no
  /// close button. The widget never hides itself: the app removes it.
  final VoidCallback? onClose;

  /// The alert's own colors over the theme's, field by field.
  final StratumInlineAlertCustomStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final kind = feedbackState ?? FeedbackState.info;
    final custom = customStyle;
    final look = AlertLook.of(context, theme, kind, accent).recolored(
      background: custom?.background,
      borderColor: custom?.borderColor,
      text: custom?.textColor,
      icon: custom?.iconColor,
    );
    final box = resolveBoxSize(
      context,
      boxOf: (_) => 0,
      steps: const [WidgetSize.medium],
    );
    final size = resolveDefaultSize(context);
    final statusLabel = _statusLabel(context, kind);
    return MessageAnnouncer(
      message: statusLabel,
      kind: kind,
      announce: announce,
      builder: (context, {required liveRegion}) => MessageBody(
        title: title,
        statusLabel: statusLabel,
        statusIsLiveRegion: liveRegion,
        description: description,
        showIcon: showIcon,
        icon: icon ?? Icon(AlertLook.glyphOf(kind)),
        actions: _actionsOf(theme, look, size, kind),
        close: MessageCloseButton.maybe(
          context,
          onClose: onClose,
          label: closeLabel,
          look: look,
          themeMode: themeMode,
        ),
        customWidth: box.width,
        customHeight: box.height,
        style: _styleOf(theme, look, size),
      ),
    );
  }

  /// The kind word, the title, and the description as one label.
  String _statusLabel(BuildContext context, FeedbackState kind) => [
    messageKindLabel(context, kind, kindLabel),
    ?title,
    description,
  ].join(', ');

  MessageActionRow? _actionsOf(
    StratumTheme theme,
    MessageLook look,
    WidgetSize size,
    FeedbackState kind,
  ) {
    final buttonMode = _buttonModeOf(kind);
    return MessageActionRow.maybe(
      primary: primaryButton,
      secondary: secondaryButton,
      link: link,
      primaryStyle: StratumButtonStyle.shaded,
      secondaryStyle: StratumButtonStyle.ghost,
      order: MessageRowOrder.inline,
      size: size,
      theme: theme,
      themeMode: themeMode,
      primaryThemeMode: buttonMode,
      secondaryThemeMode: buttonMode,
      linkColor: accent == StratumFeedbackAccent.strong ? look.text : null,
    );
  }

  /// A strong alert draws its buttons in the dark mode, except on the warning
  /// kind, whose yellow fill keeps the light one.
  ThemeMode? _buttonModeOf(FeedbackState kind) {
    if (accent != StratumFeedbackAccent.strong) return themeMode;
    return kind == FeedbackState.warning ? ThemeMode.light : ThemeMode.dark;
  }

  /// The least width the text keeps beside the actions before they move under
  /// it, in logical px; Figma binds it to no token.
  static const double _textLeastWidth = 120;

  /// The two Figma steps: [WidgetSize.medium] and below draw the medium one,
  /// every other size the large one.
  static MessageBodyStyle _styleOf(
    StratumTheme theme,
    MessageLook look,
    WidgetSize size,
  ) {
    final space = theme.space;
    final metrics = StratumInlineAlertMetrics.of(size);
    if (size <= WidgetSize.medium) {
      return MessageBodyStyle(
        look: look,
        layout: MessageRowOrder.inline,
        minWidth: metrics.minWidth,
        radius: theme.radius.md,
        padding: SpaceDirectional.insetSymmetric(
          horizontal: space.sm,
          vertical: space.xs4,
        ),
        minHeight: space.xl4,
        iconSize: space.lg,
        iconGap: space.xs2,
        textGap: space.xs2,
        title: StratumTextStyle.body.s14.semiBold,
        description: StratumTextStyle.body.s14.regular,
        lineHeight: space.xl3,
        textPadding: space.xs4,
        textLeastWidth: _textLeastWidth,
        actionsGap: space.zero,
        stackedBottomSpace: math.max(0, space.sm - space.xs4),
      );
    }
    return MessageBodyStyle(
      look: look,
      layout: MessageRowOrder.inline,
      minWidth: metrics.minWidth,
      radius: theme.radius.md,
      padding: SpaceDirectional.insetOnly(
        start: space.sm,
        top: space.xs2,
        end: space.sm,
        bottom: space.xs2,
      ),
      minHeight: space.xl5,
      iconSize: space.xl,
      iconGap: space.sm,
      textGap: space.xs2,
      title: StratumTextStyle.body.s14.semiBold,
      description: StratumTextStyle.body.s14.regular,
      textCanStack: true,
      lineHeight: space.xl3,
      textPadding: space.xs4,
      textLeastWidth: _textLeastWidth,
      actionsGap: space.xs4,
      stackedBottomSpace: math.max(0, space.sm - space.xs2),
    );
  }
}
