import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_request.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:meta/meta.dart';

/// Turns a notice's content into its next one.
typedef ToastContentChange = StratumToastRequest Function(
  StratumToastRequest current,
);

/// Changes or closes the one notice a `showToast` call made.
///
/// A busy notice the user or a newer notice closed keeps its outcome: the
/// first [update] that is not busy shows it as a new notice. Call [close] from
/// a Cancel button's callback so that no outcome shows.
final class StratumToastController {
  /// Only the host makes one.
  @internal
  new({
    required void Function(ToastContentChange change) onUpdate,
    required VoidCallback onClose,
  }) : _onUpdate = onUpdate,
       _onClose = onClose;

  final void Function(ToastContentChange change) _onUpdate;
  final VoidCallback _onClose;

  /// Replaces the notice's whole content and restarts its close time; a screen
  /// reader reads each changed message aloud.
  ///
  /// A value left out takes its `showToast` default, [accent] excepted; layout,
  /// size, placement, and style never change. A tap on a button runs its
  /// callback, then closes the notice, so a result set in that callback is not
  /// seen: call `showToast` for it. An ended notice ignores this, and an empty
  /// [message] or [title] asserts.
  void update({
    required String message,
    String? title,
    FeedbackState? kind,
    StratumFeedbackAccent? accent,
    StratumButton? primaryButton,
    StratumButton? secondaryButton,
    StratumLinkText? link,
    Widget? icon,
    bool showIcon = true,
    bool showCloseable = true,
    bool isBusy = false,
  }) {
    assert(message != '', 'StratumToastController message must not be empty.');
    assert(title != '', 'StratumToastController title must not be empty.');
    _onUpdate(
      (current) => current.copyWith(
        message: message,
        title: title,
        kind: kind,
        accent: accent ?? current.accent,
        primaryButton: primaryButton,
        secondaryButton: secondaryButton,
        link: link,
        icon: icon,
        showIcon: showIcon,
        showCloseable: showCloseable,
        isBusy: isBusy,
      ),
    );
  }

  /// Closes the notice now, or takes it out of the solid queue before it
  /// shows, and drops any outcome still to come; does nothing once it ended.
  ///
  /// `dismissAllToasts` ends every notice of the host this way.
  void close() => _onClose();
}
