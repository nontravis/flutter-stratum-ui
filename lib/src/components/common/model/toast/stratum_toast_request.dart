import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_toast_request.freezed.dart';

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
    this.primaryAction,
    this.secondaryAction,
    this.link,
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
  final StratumFeedbackAction? primaryAction;
  final StratumFeedbackAction? secondaryAction;
  final StratumFeedbackLink? link;
  final WidgetStyle? customStyle;

  /// Whether the notice carries a button or a link, which sets its longer
  /// close time.
  bool get hasAction =>
      primaryAction != null || secondaryAction != null || link != null;
}
