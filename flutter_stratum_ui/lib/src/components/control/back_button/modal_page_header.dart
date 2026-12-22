/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
library;

import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart';

/// The header of a [ModalPage] past the first: a [StratumTopNavigation] of
/// the title type at the mobile size, so one look holds on every window.
///
/// It is at least 64 px high and grows with scaled text; a long title ends
/// in an ellipsis. The Back button reads the built-in back label and the
/// title reads as a header.
///
/// Internal: no barrel exports this file; `StratumApplication` hands
/// [buildModalPageHeader] to every [ModalLayout].
class ModalPageHeader extends StatelessWidget {
  const new({super.key, required this.title, required this.onBack});

  /// The page's title.
  final String title;

  /// Runs when the Back button is pressed.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return StratumTopNavigation(
      title: title,
      fullWidth: true,
      primary: false,
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.title,
      onBack: onBack,
    );
  }
}

/// Builds a [ModalPageHeader]; the builder `ModalPageHeaderScope` carries.
///
/// Internal: no barrel exports this file.
Widget buildModalPageHeader(
  BuildContext context, {
  required String title,
  required VoidCallback onBack,
}) => ModalPageHeader(title: title, onBack: onBack);
