/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The height a page header takes at least.
const double _minHeight = 64;

/// The header of a [ModalPage] past the first: a ghost [StratumBackButton]
/// with the arrow only, then [title] on one line.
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
    return ContainerLayout(
      style: const WidgetStyle(minHeight: _minHeight),
      child: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          StratumBackButton(
            semanticLabel: builtInLabelsOf(context).backLabel,
            onPressed: onBack,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StratumTextStyle.header.s20.colorPrimary.build(context),
              ),
            ),
          ),
        ],
      ),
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
