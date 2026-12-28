/// @docImport 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the [StratumAlertModal] that [builder] builds in the look
/// [showAutoModal] picks; completes with the value it pops with, else null when
/// the EndUser dismisses it.
///
/// A tap outside closes it only when the alert sets `dismissOnTapOutside`.
/// [builder] returns the alert from its first frame, with no placeholder before
/// it: until the alert is there, a tap outside closes the modal.
///
/// [semanticsLabel] replaces the alert's title as the name a screen reader
/// reads; it must not be empty. [useRootNavigator] false pushes the route on
/// the nearest navigator, not the root one, and the alert's loading layer then
/// covers that navigator alone.
Future<T?> showAlertModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool useRootNavigator = true,
}) => pushModalLayoutRoute<T>(
  context,
  builder: builder,
  semanticsLabel: semanticsLabel,
  useRootNavigator: useRootNavigator,
  caller: 'showAlertModal',
);
