import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_toast_notice.freezed.dart';

/// One notice as the plain look and an app `builder` read it: its message,
/// kind, action, placement, the edge inset its solid edge pads by, and the
/// page `snack` style layer the host resolved, plus the [close] call that
/// closes it.
@valueModel
class StratumToastNotice with _$StratumToastNotice {
  const new({
    required this.message,
    required this.kind,
    required this.placement,
    required this.insets,
    required this.pageSnack,
    required this.customStyle,
    required this.close,
    required this.closeLabel,
    required this.kindLabel,
    this.action,
  }) : assert(message != '', 'StratumToastNotice.message must not be empty.'),
       assert(
         closeLabel != '',
         'StratumToastNotice.closeLabel must not be empty.',
       ),
       assert(
         kindLabel != '',
         'StratumToastNotice.kindLabel must not be empty.',
       );

  final String message;
  final FeedbackState kind;
  final StratumToastPlacement placement;

  /// The edge inset a solid notice pads its content by; zero on a float.
  final EdgeInsets insets;

  /// The registered page's `PageLayoutStyle.snack` layer, null with no
  /// registered page.
  final WidgetStyle? pageSnack;

  /// The per-call style layer, last in the style order.
  final WidgetStyle? customStyle;

  final StratumToastAction? action;

  /// Closes this notice now, any close path's equal.
  final VoidCallback close;

  /// The close button's accessible name: `StratumToastHost.closeButtonLabel`
  /// when the app set one, else the built-in label.
  final String closeLabel;

  /// The kind's accessible name: `StratumToastHost.kindLabels[kind]` when
  /// the app set one, else the built-in name, the same name the host
  /// announces on show.
  final String kindLabel;
}
