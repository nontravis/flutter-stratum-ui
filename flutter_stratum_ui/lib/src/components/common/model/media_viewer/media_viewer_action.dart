import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_action.freezed.dart';

/// One action in the media viewer's top bar: the app's own, or a ready one.
///
/// The viewer saves, shares, forwards, and deletes nothing itself; only an app
/// action's `onPressed`, or a ready action's own run, does.
@valueModel
sealed class MediaViewerAction with _$MediaViewerAction {
  /// An app action; [onPressed] runs with the item in view.
  const factory({
    /// The button's icon.
    required IconData icon,

    /// The button's name on screen and to a screen reader.
    required String label,

    /// Runs with the item in view.
    required void Function(MediaViewerItem item) onPressed,
  }) = MediaViewerAppAction;

  /// A ready [action] the viewer runs and reports on.
  const factory ready(MediaViewerReadyAction action) = MediaViewerReadyEntry;

  const new _();

  /// Whether the action can run on [item]: an app action always can; a ready
  /// one needs a file when it says so and then its own check.
  @internal
  bool canTake(MediaViewerItem item) => switch (this) {
    MediaViewerAppAction() => true,
    MediaViewerReadyEntry(:final action) =>
      (!action.needsFile || item.file != null) && action.canRun(item),
  };
}
