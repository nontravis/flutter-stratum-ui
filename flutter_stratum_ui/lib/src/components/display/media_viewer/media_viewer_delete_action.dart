import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_confirm.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

/// The Delete action of the media viewer: it asks the EndUser to confirm,
/// runs [onDelete] with the item in view, and, when [onDelete] returns true,
/// removes the item from the viewer and shows its neighbor.
///
/// List it as
/// `MediaViewerAction.ready(MediaViewerDeleteAction(onDelete: ...))`.
/// A false result or a throw keeps the item and shows the error Toast, whose
/// Retry runs [onDelete] again with no second confirm. The viewer removes the
/// item from its own copy of the list, so [onDelete] must delete it from the
/// app's data. A delete that succeeds shows no Toast.
class MediaViewerDeleteAction extends MediaViewerReadyAction {
  /// Creates the Delete action; [confirm] false runs [onDelete] at once.
  const new({
    required this.onDelete,
    this.confirm = true,
    super.label,
    this.promptLabel,
  }) : assert(
         promptLabel != '',
         'MediaViewerDeleteAction.promptLabel must not be empty; pass null '
         'for the built-in text.',
       );

  /// Deletes the item in the app's data and returns whether it did.
  final Future<bool> Function(MediaViewerItem item) onDelete;

  /// Whether the EndUser confirms in a modal before [onDelete] runs.
  final bool confirm;

  /// The confirm's question; null reads the built-in label.
  final String? promptLabel;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.delete;

  @override
  IconData get icon => PhosphorIconsRegular.trash;

  @override
  String builtInLabel(StratumLabels labels) => labels.deleteLabel;

  @override
  bool get needsFile => false;

  @override
  bool canRun(MediaViewerItem item) => true;

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    if (confirm && _confirmedRuns[run] != true) {
      final labels = builtInLabelsOf(run.context);
      final isConfirmed = await confirmDelete(
        run.context,
        prompt: promptLabel ?? labels.mediaViewerDeletePrompt,
        deleteLabel: label ?? labels.deleteLabel,
        cancelLabel: labels.cancelLabel,
      );
      if (!isConfirmed) return const MediaViewerActionOutcome.cancelled();
      _confirmedRuns[run] = true;
    }
    final isDeleted = await onDelete(run.item);
    return isDeleted
        ? const MediaViewerActionOutcome.done()
        : MediaViewerActionOutcome.failed(
            StateError('The app reported that it did not delete the item.'),
          );
  }
}

/// The runs the EndUser already confirmed; the viewer runs a Retry on the same
/// run, which then asks no second time.
final _confirmedRuns = Expando<bool>('confirmed delete runs');
