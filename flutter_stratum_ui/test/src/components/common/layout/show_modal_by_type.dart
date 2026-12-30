import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';

/// Opens the modal layout of the show function that [type] maps to; a null
/// [type] maps to [showAutoModal].
///
/// A test harness that gets its look at run time calls this, so it keeps
/// testing the public functions.
Future<T?> showModalByType<T>(
  BuildContext context,
  ModalLayoutStyle? type, {
  required WidgetBuilder builder,
  String? semanticsLabel,
  bool showBackground = true,
  bool inverseBackground = false,
  bool dismissOnDrag = true,
  bool dismissOnTapOutside = true,
  bool useRootNavigator = true,
}) => switch (type) {
  null => showAutoModal<T>(
    context,
    builder: builder,
    semanticsLabel: semanticsLabel,
    showBackground: showBackground,
    inverseBackground: inverseBackground,
    dismissOnDrag: dismissOnDrag,
    dismissOnTapOutside: dismissOnTapOutside,
    useRootNavigator: useRootNavigator,
  ),
  ModalLayoutStyle.bottomSheet => showSheetModal<T>(
    context,
    builder: builder,
    semanticsLabel: semanticsLabel,
    showBackground: showBackground,
    inverseBackground: inverseBackground,
    dismissOnDrag: dismissOnDrag,
    dismissOnTapOutside: dismissOnTapOutside,
    useRootNavigator: useRootNavigator,
  ),
  ModalLayoutStyle.float => showFloatModal<T>(
    context,
    builder: builder,
    semanticsLabel: semanticsLabel,
    showBackground: showBackground,
    inverseBackground: inverseBackground,
    dismissOnDrag: dismissOnDrag,
    dismissOnTapOutside: dismissOnTapOutside,
    useRootNavigator: useRootNavigator,
  ),
  ModalLayoutStyle.modal => showCenterModal<T>(
    context,
    builder: builder,
    semanticsLabel: semanticsLabel,
    showBackground: showBackground,
    inverseBackground: inverseBackground,
    dismissOnTapOutside: dismissOnTapOutside,
    useRootNavigator: useRootNavigator,
  ),
};
