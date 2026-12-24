import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// An Open with action that records its runs and ends each with [outcome].
class FakeOpenWithAction extends MediaViewerReadyAction {
  new({
    super.label,
    this.canOpen = true,
    this.outcome = const MediaViewerActionOutcome.done(),
    this.gate,
  });

  /// Whether the action takes an item.
  final bool canOpen;

  /// How each run ends.
  final MediaViewerActionOutcome outcome;

  /// Holds each run open until completed.
  final Completer<void>? gate;

  /// The runs so far.
  final List<MediaViewerActionRun> runs = [];

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.openWith;

  @override
  IconData get icon => PhosphorIconsRegular.arrowSquareOut;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerOpenWith;

  @override
  bool canRun(MediaViewerItem item) => canOpen;

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    runs.add(run);
    await gate?.future;
    return outcome;
  }
}
