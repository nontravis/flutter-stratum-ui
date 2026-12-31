import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_copy_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_download_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart'
    as local_files;
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_open_with_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_share_action.dart';

/// The ready actions of this package, to list in the viewer's actions.
///
/// List them as Download, Share, Copy, Open with, then the app's own, with
/// Delete last: the bar draws the first two the item can take.
abstract final class MediaViewerActions {
  /// Saves the item's file; a null [label] reads the built-in "Download".
  static MediaViewerAction download({String? label}) =>
      MediaViewerAction.ready(MediaViewerDownloadAction(label: label));

  /// Copies the item's file, on the web a picture or a text only; a null
  /// [label] reads the built-in "Copy".
  static MediaViewerAction copy({String? label}) =>
      MediaViewerAction.ready(MediaViewerCopyAction(label: label));

  /// Opens the item's file in another app, on the web in a new tab; a null
  /// [label] reads the viewer's `openWithLabel`, else the built-in "Open with",
  /// or "Open in new tab" on the web.
  static MediaViewerAction openWith({String? label}) =>
      MediaViewerAction.ready(MediaViewerOpenWithAction(label: label));

  /// Opens the platform's share sheet with the item's file; a null [label]
  /// reads the built-in "Share".
  static MediaViewerAction share({String? label}) =>
      MediaViewerAction.ready(MediaViewerShareAction(label: label));

  /// Removes the copies of files that Open with, Share, and Copy made for other
  /// apps, but for one whose run has not ended.
  ///
  /// Do not call it right after a Share: on Windows, and at times on iOS, the
  /// run ends while the sheet is still open, and the receiving app may read the
  /// copy later on any system. Nor right after a Copy of a file, whose paste
  /// reads that copy.
  ///
  /// Call it at app start, at sign-out, and after a delete, since a copy
  /// outlives the item it came from. On Android it also removes a file your app
  /// last shared through `share_plus` itself. Does nothing on the web.
  static Future<void> removeOpenedCopies() => local_files.removeOpenedCopies();
}
