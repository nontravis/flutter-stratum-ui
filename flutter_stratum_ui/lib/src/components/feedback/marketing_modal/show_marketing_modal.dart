/// @docImport 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the [StratumMarketingModal] that [builder] builds in the look
/// [showAutoModal] picks, always over a backdrop; completes with the value it
/// pops with, else null when the EndUser dismisses it.
///
/// A tap on the backdrop, Esc, back, a drag down on a sheet, and the close
/// button of a centered modal with no `onClose` each dismiss it.
///
/// [semanticsLabel] replaces the modal's title as the name a screen reader
/// reads; it must not be empty. [useRootNavigator] false pushes the route on
/// the nearest navigator, not the root one.
Future<T?> showMarketingModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool useRootNavigator = true,
}) => pushModalLayoutRoute<T>(
  context,
  builder: builder,
  semanticsLabel: semanticsLabel,
  useRootNavigator: useRootNavigator,
  caller: 'showMarketingModal',
);
