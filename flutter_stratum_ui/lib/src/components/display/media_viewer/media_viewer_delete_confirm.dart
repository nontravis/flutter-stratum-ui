import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart'
    show ModalLayout;
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart'
    show showCenterModal;
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Asks the EndUser to confirm a delete in a centered modal and completes
/// with true once they press [deleteLabel]; false when they press
/// [cancelLabel], press Esc, or tap outside.
///
/// Focus starts on Cancel, so an Enter press never deletes. A confirm completes
/// once the modal has left the screen, since a screen reader hears nothing of
/// the viewer under it before.
Future<bool> confirmDelete(
  BuildContext context, {
  required String prompt,
  required String deleteLabel,
  required String cancelLabel,
}) async {
  ModalRoute<Object?>? route;
  final isConfirmed = await showCenterModal<bool>(
    context,
    semanticsLabel: prompt,
    builder: (context) {
      route = ModalRoute.of(context);
      return ModalLayout(
        showClose: false,
        body: MediaViewerDeletePrompt(
          prompt: prompt,
          deleteLabel: deleteLabel,
          cancelLabel: cancelLabel,
          onAnswered: (isConfirmed) => Navigator.pop(context, isConfirmed),
        ),
      );
    },
  );
  if (isConfirmed != true) return false;
  await route?.completed;
  return true;
}

/// The question and its two buttons, the body of the confirm's modal.
class MediaViewerDeletePrompt extends StatefulWidget {
  const new({
    super.key,
    required this.prompt,
    required this.deleteLabel,
    required this.cancelLabel,
    this.autofocus = true,
    required this.onAnswered,
  });

  final String prompt;
  final String deleteLabel;
  final String cancelLabel;

  /// Whether Cancel takes focus once the prompt shows.
  final bool autofocus;

  /// Called with true for [deleteLabel] and false for [cancelLabel].
  final ValueChanged<bool> onAnswered;

  @override
  State<MediaViewerDeletePrompt> createState() =>
      _MediaViewerDeletePromptState();
}

class _MediaViewerDeletePromptState extends State<MediaViewerDeletePrompt> {
  final _cancelFocus = FocusNode(debugLabel: 'Cancel delete');

  @override
  void initState() {
    super.initState();
    if (!widget.autofocus) return;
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
      // The modal pads no slot of its own.
      style: WidgetStyle(padding: EdgeInsets.all(space.lg)),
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
                onPressed: () => widget.onAnswered(false),
              ),
            ),
            StratumButton(
              label: widget.deleteLabel,
              style: StratumButtonStyle.destructive,
              onPressed: () => widget.onAnswered(true),
            ),
          ],
        ),
      ],
    );
  }
}
