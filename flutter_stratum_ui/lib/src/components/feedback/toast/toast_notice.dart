import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/toast_notice.freezed.dart';

/// Builds the look of one notice, replacing the plain look only: placement,
/// queue, timers, close paths, and the announcement stay the host's.
typedef StratumToastBuilder = Widget Function(
  BuildContext context,
  StratumToastNotice notice,
);

/// One notice as the plain look and an app `builder` read it: its message,
/// title, kind, accent, layout, size, buttons, link, icon, show flags,
/// placement, the edge inset its solid edge pads by, and the page `snack`
/// style layer the host resolved, plus the [close] call that closes it.
///
/// Under the host, a tap on [primaryButton], [secondaryButton], or [link]
/// runs its callback, then [close], wherever a look places that same widget;
/// a look that rebuilds or copies one calls [close] itself.
@valueModel
class StratumToastNotice with _$StratumToastNotice {
  const new({
    required this.message,
    required this.kind,
    required this.accent,
    required this.layout,
    required this.size,
    required this.placement,
    required this.insets,
    required this.pageSnack,
    required this.customStyle,
    required this.close,
    required this.closeLabel,
    required this.kindLabel,
    this.title,
    this.primaryButton,
    this.secondaryButton,
    this.link,
    this.icon,
    this.showIcon = true,
    this.showCloseable = true,
    this.isBusy = false,
  }) : assert(message != '', 'StratumToastNotice.message must not be empty.'),
       assert(title != '', 'StratumToastNotice.title must not be empty.'),
       assert(
         closeLabel != '',
         'StratumToastNotice.closeLabel must not be empty.',
       ),
       assert(
         kindLabel != '',
         'StratumToastNotice.kindLabel must not be empty.',
       );

  final String message;

  /// The line above the message on a card, before it on an inline row; null
  /// draws none.
  final String? title;

  /// Null draws the neutral colors and the info icon, and names no kind.
  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;

  /// The size step the host resolved: the call's, else the theme's default
  /// for the window.
  final WidgetSize size;
  final StratumToastPlacement placement;

  /// The edge inset a solid notice pads its content by; zero on a float.
  final EdgeInsets insets;

  /// The registered page's `PageLayoutStyle.snack` layer, null with no
  /// registered page.
  final WidgetStyle? pageSnack;

  /// The per-call style layer, last in the style order.
  final WidgetStyle? customStyle;

  /// The main button; a style, size, or mode it leaves unset takes the
  /// look's default for its slot. Null draws none.
  final StratumButton? primaryButton;

  /// The lesser button, defaulted like [primaryButton]; null draws none.
  final StratumButton? secondaryButton;

  /// The link; in the plain look an unset outside mark shows the mark. Null
  /// draws none.
  final StratumLinkText? link;

  /// Drawn in place of the kind's icon, at the icon's size; null draws the
  /// kind's icon.
  final Widget? icon;

  /// Whether an icon draws; the kind's name stays in the label either way.
  final bool showIcon;

  /// Whether the close button draws; the host hands true while [isBusy], and
  /// false to the Figma look for a compact pill that is not busy.
  final bool showCloseable;

  /// Whether the work the notice reports still runs, so a look draws its
  /// busy mark; the host runs no close timer for such a notice.
  final bool isBusy;

  /// Closes this notice now, any close path's equal.
  final VoidCallback close;

  /// The close button's accessible name: `StratumToastHost.closeButtonLabel`
  /// when the app set one, else the built-in label.
  final String closeLabel;

  /// The kind's accessible name: `StratumToastHost.kindLabels[kind]` when
  /// the app set one, else the built-in name, the same name the host
  /// announces on show; null with no kind.
  final String? kindLabel;
}
