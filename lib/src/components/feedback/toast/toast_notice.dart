import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_notice.dart';

/// Builds the look of one notice, replacing the plain look only: placement,
/// queue, timers, close paths, and the announcement stay the host's.
typedef StratumToastBuilder = Widget Function(
  BuildContext context,
  StratumToastNotice notice,
);
