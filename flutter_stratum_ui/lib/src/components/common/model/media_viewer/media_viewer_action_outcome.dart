import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_action_outcome.freezed.dart';

/// How a ready action ended.
///
/// An action returns its outcome and never throws one: the viewer shows a
/// Toast for each outcome except a cancelled one and a done one with no text to
/// show. A done download or copy with no success text of its own reads "Saved"
/// or "Copied".
@valueModel
sealed class MediaViewerActionOutcome with _$MediaViewerActionOutcome {
  /// The action did its work.
  const factory done() = MediaViewerActionDone;

  /// The EndUser backed out, for example by closing a save dialog.
  const factory cancelled() = MediaViewerActionCancelled;

  /// The action failed; [error] is what went wrong.
  const factory failed(Object error) = MediaViewerActionFailed;

  /// The file does not fit the action, such as a text too long to copy, so
  /// running it again ends the same way.
  const factory unsupported() = MediaViewerActionUnsupported;

  /// No app on the device opens the file.
  const factory noApp() = MediaViewerActionNoApp;
}
