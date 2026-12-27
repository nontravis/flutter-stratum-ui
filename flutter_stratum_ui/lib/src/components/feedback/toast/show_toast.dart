import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_request.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

extension StratumToastContextExtension on BuildContext {
  /// Shows one notice on the nearest `StratumToastHost` above this
  /// context: [message] with an optional [title], a [kind] that is null for
  /// the neutral look, an [accent], a [layout], a [size] that is null for
  /// the theme's default, a [placement] that defaults by window size, and a
  /// per-call [customStyle] that wins the notice's style order.
  ///
  /// The host shows and announces [message] and [title] as is, above every
  /// route; never pass a secret or personal data. An empty [message] or
  /// [title] asserts in debug builds. The default placement and size are
  /// read from the host, so this call ties this context to no window size.
  ///
  /// - [primaryButton], [secondaryButton]: a style, size, or theme mode the
  ///   button leaves unset takes its slot's default; a tap runs its
  ///   `onPressed`, then closes the notice.
  /// - [link]: in the plain look an unset outside mark shows the mark; a tap
  ///   runs its `onPressed`, then closes the notice.
  /// - [icon]: drawn in place of the kind's icon, at the icon's size.
  /// - [showIcon]: false draws no icon; the kind's name is still read.
  /// - [showCloseable]: false draws no close button and turns the swipe
  ///   off; a swipe closes a notice only while the close button shows.
  /// - [layout]: `compact` draws a short pill, which takes no swipe or close
  ///   button unless busy, and draws as the inline row with a title, button,
  ///   link, or solid placement.
  /// - [isBusy]: true draws a spinner in the icon's place and runs no close
  ///   timer; [showCloseable] false takes effect only once not busy.
  ///
  /// Every notice carries one screen-reader dismiss action, whatever
  /// [showCloseable] says.
  ///
  /// The returned controller updates or closes this one notice.
  ///
  /// Throws the host's `FlutterError` when none is above.
  StratumToastController showToast({
    required String message,
    String? title,
    FeedbackState? kind,
    StratumFeedbackAccent accent = StratumFeedbackAccent.light,
    StratumToastLayout layout = StratumToastLayout.card,
    WidgetSize? size,
    StratumButton? primaryButton,
    StratumButton? secondaryButton,
    StratumLinkText? link,
    Widget? icon,
    bool showIcon = true,
    bool showCloseable = true,
    bool isBusy = false,
    StratumToastPlacement? placement,
    WidgetStyle? customStyle,
  }) {
    assert(message != '', 'showToast message must not be empty.');
    assert(title != '', 'showToast title must not be empty.');
    return StratumToastHost.of(this).show(
      StratumToastRequest(
        message: message,
        title: title,
        kind: kind,
        accent: accent,
        layout: layout,
        size: size,
        placement: placement,
        primaryButton: primaryButton,
        secondaryButton: secondaryButton,
        link: link,
        icon: icon,
        showIcon: showIcon,
        showCloseable: showCloseable,
        isBusy: isBusy,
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
