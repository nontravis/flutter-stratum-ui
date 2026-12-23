import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart'
    show ModalLayout;
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart'
    show showCenterModal;
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Asks the EndUser to confirm a delete in a centered modal and completes
/// with true once they press [deleteLabel]; false when they press
/// [cancelLabel], press Esc, or tap outside.
///
/// Focus starts on Cancel, so an Enter press never deletes.
Future<bool> confirmDelete(
  BuildContext context, {
  required String prompt,
  required String deleteLabel,
  required String cancelLabel,
}) async {
  final isConfirmed = await showCenterModal<bool>(
    context,
    semanticsLabel: prompt,
    builder: (_) => ModalLayout(
      showClose: false,
      body: _DeleteConfirm(
        prompt: prompt,
        deleteLabel: deleteLabel,
        cancelLabel: cancelLabel,
      ),
    ),
  );
  return isConfirmed ?? false;
}

class _DeleteConfirm extends StatefulWidget {
  const new({
    required this.prompt,
    required this.deleteLabel,
    required this.cancelLabel,
  });

  final String prompt;
  final String deleteLabel;
  final String cancelLabel;

  @override
  State<_DeleteConfirm> createState() => _DeleteConfirmState();
}

class _DeleteConfirmState extends State<_DeleteConfirm> {
  final _cancelFocus = FocusNode(debugLabel: 'Cancel delete');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cancelFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _cancelFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final space = StratumTheme.of(context).space;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      gap: space.md,
      children: [
        Text(
          widget.prompt,
          softWrap: true,
          style: StratumTextStyle.header.s20.colorPrimary.build(context),
        ),
        WrapLayout(
          alignment: WrapAlignment.end,
          gap: space.sm,
          runGap: space.sm,
          children: [
            ButtonFocusNode(
              focusNode: _cancelFocus,
              child: StratumButton(
                label: widget.cancelLabel,
                style: StratumButtonStyle.outline,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            StratumButton(
              label: widget.deleteLabel,
              style: StratumButtonStyle.destructive,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ],
    );
  }
}
