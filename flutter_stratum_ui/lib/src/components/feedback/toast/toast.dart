/// The notice host, the notice look builder, the plain look, the
/// `showToast` call, and the controller it returns; the placement types live
/// in the common model.
///
/// The placement helpers (`defaultToastPlacement`, `toastManagerKey`) and
/// the close-time rule (`toastCloseTime`) stay inside the toast folder;
/// tests import them by path.
library;

export 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
export 'package:flutter_stratum_ui/src/components/feedback/toast/toast_controller.dart'
    show StratumToastController;
export 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
export 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
export 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart'
    show StratumToastPlainLook;
