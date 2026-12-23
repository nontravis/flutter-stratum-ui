import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_copy_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_download_action.dart';

/// The ready actions of this package, to list in the viewer's actions.
abstract final class MediaViewerActions {
  /// Saves the item's file; a null [label] reads the built-in "Download".
  static MediaViewerAction download({String? label}) =>
      MediaViewerAction.ready(MediaViewerDownloadAction(label: label));

  /// Copies a picture or a text file; a null [label] reads the built-in "Copy".
  static MediaViewerAction copy({String? label}) =>
      MediaViewerAction.ready(MediaViewerCopyAction(label: label));
}
