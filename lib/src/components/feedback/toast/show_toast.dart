import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_request.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

extension StratumToastContextExtension on BuildContext {
  /// Shows one notice on the nearest `StratumToastHost` above this
  /// context: [message] with an optional [title], a [kind] that is null for
  /// the neutral look, an [accent], a [layout], up to two buttons and one
  /// link that each run their callback and close the notice, a [size] that
  /// is null for the theme's default, a [placement] that defaults by window
  /// size, and a per-call [customStyle] that wins the notice's style order.
  ///
  /// The host shows and announces [message] and [title] as is, above every
  /// route; never pass a secret or personal data. An empty [message] or
  /// [title] asserts in debug builds. The default placement and size are
  /// read from the host, so this call ties this context to no window size.
  ///
  /// Throws the host's `FlutterError` when none is above.
  void showToast({
    required String message,
    String? title,
    FeedbackState? kind,
    StratumFeedbackAccent accent = StratumFeedbackAccent.light,
    StratumToastLayout layout = StratumToastLayout.card,
    WidgetSize? size,
    StratumFeedbackAction? primaryAction,
    StratumFeedbackAction? secondaryAction,
    StratumFeedbackLink? link,
    StratumToastPlacement? placement,
    WidgetStyle? customStyle,
  }) {
    assert(message != '', 'showToast message must not be empty.');
    assert(title != '', 'showToast title must not be empty.');
    StratumToastHost.of(this).show(
      StratumToastRequest(
        message: message,
        title: title,
        kind: kind,
        accent: accent,
        layout: layout,
        size: size,
        placement: placement,
        primaryAction: primaryAction,
        secondaryAction: secondaryAction,
        link: link,
        customStyle: customStyle,
      ),
    );
  }

  /// Closes every notice of the nearest `StratumToastHost` at once, float
  /// and solid, and empties its solid queue; does nothing while none shows
  /// or waits.
  ///
  /// Call it on logout and on account switch, so a notice from the ended
  /// session never reaches the next one, as
  /// `ScaffoldMessenger.clearSnackBars()` does for snack bars.
  ///
  /// Throws the host's `FlutterError` when none is above.
  void dismissAllToasts() => StratumToastHost.of(this).dismissAll();
}
