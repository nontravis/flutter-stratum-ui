import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_share_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_share_web.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:share_plus/share_plus.dart';

/// How much of a picture is read to find its size.
const int _headerBytes = 1024 * 1024;

/// The bytes each run on the web has loaded. A browser refuses a share whose
/// file loaded for longer than it counts the press, and a Retry that loaded the
/// file again would be refused the same way.
final Expando<Uint8List> _loadedBytes = Expando('shared file bytes');

/// Hands the item's file to the platform's share sheet.
///
/// It hides on Linux, which has no sheet, and for a file the browser says it
/// cannot share. Chrome says yes to types it then refuses, so there Share shows
/// and ends as unsupported. It shows for a program too: a sheet runs nothing,
/// and the reader picks who gets the file.
class MediaViewerShareAction extends MediaViewerReadyAction {
  /// Creates the Share action; [share] replaces the plugin call, and
  /// [markDownloaded] the write that marks the copy as come from the internet
  /// on Windows and macOS.
  const new({
    super.label,
    Future<ShareResult> Function(ShareParams sheet)? share,
    Future<void> Function(String path)? markDownloaded,
    this.platform = const MediaViewerPlatform(),
  }) : _share = share,
       _markDownloaded = markDownloaded;

  final Future<ShareResult> Function(ShareParams sheet)? _share;
  final Future<void> Function(String path)? _markDownloaded;

  /// The platform that decides whether Share shows and which sheet it opens.
  final MediaViewerPlatform platform;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.share;

  @override
  IconData get icon => PhosphorIconsRegular.shareNetwork;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerShare;

  @override
  bool canRun(MediaViewerItem item) {
    final file = item.file;
    if (file == null) return false;
    if (platform.isWeb) {
      return canShareInBrowser(
        name: safeFullName(file),
        mimeType: safeMimeType(file),
      );
    }
    return switch (platform.targetPlatform) {
      TargetPlatform.linux || TargetPlatform.fuchsia => false,
      _ => true,
    };
  }

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    final file = run.item.file;
    if (file == null) {
      return MediaViewerActionOutcome.failed(
        StateError('The item carries no file to share.'),
      );
    }
    Object? loaderError;
    Future<Uint8List> read() async {
      try {
        return await run.file();
      } on Object catch (error) {
        loaderError = error;
        rethrow;
      }
    }

    try {
      final isShared = platform.isWeb
          ? await _shareOnWeb(file, _loadedBytes[run] ??= await read())
          : await _shareCopy(file, read, anchor: run.anchor);
      return isShared
          ? const MediaViewerActionOutcome.done()
          : const MediaViewerActionOutcome.cancelled();
    } on MediaViewerRefusal catch (error, stack) {
      reportActionError(error, stack, action: 'Share');
      return const MediaViewerActionOutcome.unsupported();
    } on Object catch (error, stack) {
      // The viewer reported it when its load failed.
      if (!identical(error, loaderError)) {
        reportActionError(error, stack, action: 'Share');
      }
      return MediaViewerActionOutcome.failed(error);
    }
  }

  /// Calls the browser itself: the plugin hides why the browser refused, which
  /// decides whether a Retry can work.
  Future<bool> _shareOnWeb(MediaViewerFile file, Uint8List bytes) =>
      shareInBrowser(
        bytes,
        name: safeFullName(file),
        mimeType: safeMimeType(file),
      );

  /// Returns false when the reader closed the sheet; a system that does not
  /// tell counts as shared.
  Future<bool> _shareCopy(
    MediaViewerFile file,
    Future<Uint8List> Function() read, {
    required Rect anchor,
  }) async {
    // A file on the device is copied without holding it in memory.
    final path = switch (file) {
      MediaViewerPathFile(:final path) => path,
      _ => null,
    };
    final name = safeFullName(file);
    final status = await sharePrivateCopy(
      name: name,
      path: path,
      bytes: path == null ? await read() : null,
      share: (copyPath) async {
        await _mark(copyPath);
        return _openSheet(
          ShareParams(
            files: [XFile.fileSystem(path: copyPath)],
            mimeTypeOverrides: [await _sheetTypeOf(file, copyPath, name: name)],
            // Windows opens no sheet without a title.
            title: name,
            sharePositionOrigin: anchor,
            downloadFallbackEnabled: false,
            mailToFallbackEnabled: false,
          ),
        );
      },
      isKept: _mayStillBeRead,
    );
    return status != ShareResultStatus.dismissed;
  }

  /// Keeps only the code of a failed sheet: its message may hold the file's
  /// path, which a report must not carry.
  Future<ShareResultStatus> _openSheet(ShareParams sheet) async {
    try {
      final result = await (_share ?? SharePlus.instance.share)(sheet);
      return result.status;
    } on PlatformException catch (error, stack) {
      Error.throwWithStackTrace(PlatformException(code: error.code), stack);
      // The plugin's only word for a Windows older than 10 1809.
      // ignore: avoid_catching_errors
    } on UnimplementedError catch (_, stack) {
      Error.throwWithStackTrace(
        const MediaViewerRefusal(
          'The share sheet of this system takes no files.',
        ),
        stack,
      );
    }
  }

  /// Whether an app may read the copy after the sheet answered [status].
  bool _mayStillBeRead(ShareResultStatus status) =>
      switch (platform.targetPlatform) {
        // The plugin shares a copy of its own.
        TargetPlatform.android => false,
        TargetPlatform.macOS => status != ShareResultStatus.dismissed,
        // iOS also answers when the reader backs out of one app and the sheet
        // stays open, and Windows answers before it reads the file.
        _ => true,
      };

  /// The type the plugin is told, or null to let it read the extension in its
  /// own, longer table.
  Future<String?> _sheetTypeOf(
    MediaViewerFile file,
    String copyPath, {
    required String name,
  }) async {
    final type = safeMimeType(file);
    // On iOS the plugin uses the type only to decode a picture for the sheet's
    // preview, at full size and with no limit of its own.
    if (platform.targetPlatform == TargetPlatform.iOS) {
      final isDecodable =
          type.startsWith('image/') &&
          canDecodeMediaPicture(await readStart(copyPath, _headerBytes));
      return isDecodable ? type : unknownMimeType;
    }
    // The plugin's table takes TypeScript code for a video, and the file name
    // `.png` for a picture.
    final isLeftToPlugin =
        type == unknownMimeType &&
        !const {'', 'ts'}.contains(extensionOf(name));
    return isLeftToPlugin ? null : type;
  }

  /// Nothing runs the copy here, so one that takes no mark is still shared.
  Future<void> _mark(String path) async {
    final mark = switch (platform.targetPlatform) {
      TargetPlatform.windows => _markDownloaded ?? markAsDownloaded,
      TargetPlatform.macOS => _markDownloaded ?? quarantine,
      _ => null,
    };
    try {
      await mark?.call(path);
    } on Exception catch (error, stack) {
      reportActionError(error, stack, action: 'Share', isExpected: true);
    }
  }
}
