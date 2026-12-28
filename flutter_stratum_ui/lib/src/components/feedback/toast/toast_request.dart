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

part 'generated/toast_request.freezed.dart';

/// The one notice a `showToast` call hands the host.
///
/// Public for the call extension and the host, but no barrel exports it; it
/// stays inside the toast folder.
@valueModel
class StratumToastRequest with _$StratumToastRequest {
  const new({
    required this.message,
    required this.kind,
    required this.accent,
    required this.layout,
    this.title,
    this.size,
    this.placement,
    this.primaryButton,
    this.secondaryButton,
    this.link,
    this.icon,
    this.showIcon = true,
    this.showCloseable = true,
    this.isBusy = false,
    this.customStyle,
  });

  final String message;
  final String? title;
  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;

  /// The size step of the call; null takes the theme's default for the
  /// window, which the host resolves when the call arrives.
  final WidgetSize? size;

  /// Where the notice shows; null takes the host's default for the window
  /// size, read from the host's own context.
  final StratumToastPlacement? placement;
  final StratumButton? primaryButton;
  final StratumButton? secondaryButton;
  final StratumLinkText? link;

  /// Drawn in place of the kind's icon; null draws the kind's icon.
  final Widget? icon;
  final bool showIcon;
  final bool showCloseable;

  /// Whether the work the notice reports still runs.
  final bool isBusy;
  final WidgetStyle? customStyle;

  /// Whether the EndUser can close the notice by its button or a swipe: a
  /// busy one always, since no timer removes it.
  bool get isCloseable => showCloseable || isBusy;

  /// Whether the notice carries a slot a tap can run, which sets its longer
  /// close time: a button or link with a callback that is not disabled.
  bool get hasAction =>
      _isActiveButton(primaryButton) ||
      _isActiveButton(secondaryButton) ||
      _isActiveLink(link);

  static bool _isActiveButton(StratumButton? button) =>
      button != null && button.onPressed != null && !button.disabled;

  static bool _isActiveLink(StratumLinkText? link) =>
      link != null && link.onPressed != null && !link.disabled;
}
