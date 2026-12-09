import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

extension StratumToastContextExtension on BuildContext {
  /// Shows one notice on the nearest `StratumToastHost` above this
  /// context: [message], an optional action, a [kind] that defaults to
  /// `info`, a [placement] that defaults by window size, and a per-call
  /// [customStyle] that wins the notice's style order.
  ///
  /// The host shows and announces [message] as is, above every route;
  /// never pass a secret or personal data. An empty [message] asserts in
  /// debug builds. The default placement is read
  /// from the host, so this call ties this context to no window size.
  ///
  /// Throws the host's `FlutterError` when none is above.
  void showToast({
    required String message,
    StratumToastAction? action,
    FeedbackState kind = FeedbackState.info,
    StratumToastPlacement? placement,
    WidgetStyle? customStyle,
  }) {
    assert(message != '', 'showToast message must not be empty.');
    StratumToastHost.of(this).show(
      StratumToastRequest(
        message: message,
        kind: kind,
        placement: placement,
        action: action,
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
