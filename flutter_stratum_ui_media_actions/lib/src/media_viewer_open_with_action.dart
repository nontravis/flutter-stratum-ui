import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files_stub.dart'
    if (dart.library.io) 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a copy of the item's file in another app: the default app on desktop,
/// the default app or the system's list of apps on Android, and a preview with
/// its own open menu on iOS.
///
/// It hides on the web, for a file that would run as a program, and for one
/// whose name has no extension.
class MediaViewerOpenWithAction extends MediaViewerReadyAction {
  /// Creates the Open with action; [openOnPhone] and [launch] replace the
  /// plugin calls, and [markDownloaded] the write that marks the copy as come
  /// from the internet on Windows and macOS.
  const new({
    super.label,
    Future<OpenResult> Function(String path, {String? type})? openOnPhone,
    Future<bool> Function(Uri file)? launch,
    Future<void> Function(String path)? markDownloaded,
    this.iosAnswerLimit = const Duration(seconds: 2),
    this.platform = const MediaViewerPlatform(),
  }) : _openOnPhone = openOnPhone,
       _launch = launch,
       _markDownloaded = markDownloaded;

  final Future<OpenResult> Function(String path, {String? type})? _openOnPhone;
  final Future<bool> Function(Uri file)? _launch;
  final Future<void> Function(String path)? _markDownloaded;

  /// How long the action waits for the iOS plugin to answer.
  final Duration iosAnswerLimit;

  /// The platform that decides whether Open with shows and how it opens.
  final MediaViewerPlatform platform;

  @override
  MediaViewerReadyRole get role => MediaViewerReadyRole.openWith;

  @override
  IconData get icon => PhosphorIconsRegular.arrowSquareOut;

  @override
  String builtInLabel(StratumLabels labels) => labels.mediaViewerOpenWith;

  @override
  bool canRun(MediaViewerItem item) {
    final file = item.file;
    return !platform.isWeb && file != null && _isSafeToOpen(_nameOf(file));
  }

  @override
  Future<MediaViewerActionOutcome> run(MediaViewerActionRun run) async {
    final file = run.item.file;
    if (file == null) {
      return MediaViewerActionOutcome.failed(
        StateError('The item carries no file to open.'),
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
      // A file on the device is copied without holding it in memory.
      final path = switch (file) {
        MediaViewerPathFile(:final path) => path,
        _ => null,
      };
      final isOpened = await openPrivateCopy(
        name: _nameOf(file),
        path: path,
        bytes: path == null ? await read() : null,
        open: _open,
      );
      return isOpened
          ? const MediaViewerActionOutcome.done()
          : const MediaViewerActionOutcome.noApp();
    } on Object catch (error, stack) {
      // The viewer reported it when its load failed.
      if (!identical(error, loaderError)) {
        reportActionError(error, stack, action: 'Open with');
      }
      return MediaViewerActionOutcome.failed(error);
    }
  }

  /// Returns false when no app opens the file at [path].
  Future<bool> _open(String path) async {
    switch (platform.targetPlatform) {
      case TargetPlatform.android:
        return _openOnPhonePlugin(path);
      case TargetPlatform.iOS:
        // WORKAROUND: open_filex 5.0.0 answers on iOS only once its preview or
        // menu closes, and never when it can show neither; remove when it
        // answers as soon as it shows one or fails to. The copy stays, as
        // another app may still read it.
        return _openOnPhonePlugin(path)
            .timeout(iosAnswerLimit, onTimeout: () => true);
      case TargetPlatform.windows:
        // Without the mark Windows would open a stranger's file unwarned.
        await (_markDownloaded ?? markAsDownloaded)(path);
        return _launchFile(path);
      case TargetPlatform.macOS:
        await _quarantine(path);
        return _launchFile(path);
      case TargetPlatform.linux || TargetPlatform.fuchsia:
        return _launchOnLinux(path);
    }
  }

  Future<bool> _openOnPhonePlugin(String path) async {
    final result = await (_openOnPhone ?? OpenFilex.open)(
      path,
      type: _missingTypes[_extensionOf(path)],
    );
    return switch (result.type) {
      ResultType.done => true,
      ResultType.noAppToOpen => false,
      final type => throw PlatformException(
        code: type.name,
        message: result.message,
      ),
    };
  }

  Future<bool> _launchFile(String path) =>
      (_launch ?? launchUrl)(Uri.file(path));

  /// The plugin gives every refused launch on Linux one code. The file was
  /// just written, so a missing app is the reason left.
  Future<bool> _launchOnLinux(String path) async {
    try {
      return await _launchFile(path);
    } on PlatformException catch (error, stack) {
      reportActionError(error, stack, action: 'Open with', isExpected: true);
      return false;
    }
  }

  /// The system marks what a sandboxed app writes, and no program gets here,
  /// so a mark that cannot be written stops nothing.
  Future<void> _quarantine(String path) async {
    try {
      await (_markDownloaded ?? quarantine)(path);
    } on Exception catch (error, stack) {
      reportActionError(error, stack, action: 'Open with', isExpected: true);
    }
  }
}

/// The name the copy of [file] gets.
String _nameOf(MediaViewerFile file) {
  final declared = file.mimeType?.split(';').first.trim().toLowerCase() ?? '';
  final (:name, :extension) = safeFileName(file.name, mimeType: declared);
  return extension.isEmpty ? name : '$name.$extension';
}

/// Whether a file called [name] neither runs, installs, nor points at something
/// when it opens, on any platform.
///
/// The system judges a name with no extension by its content, which may be a
/// program, so none is safe. Windows reads `.exe` as all extension.
bool _isSafeToOpen(String name) {
  return name.lastIndexOf('.') > 0 &&
      !_programExtensions.contains(_extensionOf(name));
}

String _extensionOf(String name) =>
    name.substring(name.lastIndexOf('.') + 1).toLowerCase();

/// The types of the extensions open_filex knows none for, which Android would
/// else offer to every app. The sender's declared type is never used.
const Map<String, String> _missingTypes = {
  'webp': 'image/webp',
  'heic': 'image/heic',
  'heif': 'image/heif',
  'avif': 'image/avif',
  'tif': 'image/tiff',
  'tiff': 'image/tiff',
  'svg': 'image/svg+xml',
  'mkv': 'video/x-matroska',
  'webm': 'video/webm',
  'flac': 'audio/flac',
  'aac': 'audio/aac',
  'opus': 'audio/opus',
  'md': 'text/markdown',
  'json': 'application/json',
};

const Set<String> _programExtensions = {
  // Windows programs, installers, and system parts.
  'exe', 'com', 'scr', 'pif', 'cpl', 'dll', 'ocx', 'sys', 'drv', 'gadget', //
  'msi', 'msp', 'mst', 'msu', 'msix', 'msixbundle', 'appx', 'appxbundle', //
  'appinstaller', 'application', 'xbap', 'xll', 'diagcab', 'inf', 'reg', //
  'ppkg', 'vsix', 'ins', 'isp', //
  // Windows scripts.
  'bat', 'cmd', 'ps1', 'ps1xml', 'ps2', 'ps2xml', 'psc1', 'psc2', 'psd1', //
  'psm1', 'vb', 'vbe', 'vbs', 'js', 'jse', 'ws', 'wsf', 'wsc', 'wsh', 'sct', //
  'hta', 'chm', 'hlp', 'msc', 'ahk', 'au3', 'msh', 'msh1', 'msh2', 'mshxml', //
  // Shortcuts and settings that lead to a program.
  'lnk', 'url', 'website', 'scf', 'appref-ms', 'library-ms', 'search-ms', //
  'searchconnector-ms', 'settingcontent-ms', 'theme', 'themepack', //
  'deskthemepack', 'rdp', 'jnlp', 'webloc', 'inetloc', 'fileloc', 'ftploc', //
  'afploc', 'desktop', 'shb', 'shs', 'xnk',
  // Database projects that run their code on opening.
  'ade', 'adp', 'mde', 'accde',
  // Disk images, which lose the internet mark of what they hold.
  'iso', 'img', 'vhd', 'vhdx', 'dmg', 'sparseimage', 'sparsebundle',
  // macOS programs, scripts, and installers.
  'app', 'command', 'tool', 'terminal', 'term', 'action', 'workflow', //
  'scpt', 'scptd', 'applescript', 'pkg', 'mpkg', 'prefpane', 'saver', //
  'kext', 'shortcut', //
  // Unix programs, scripts, and packages.
  'sh', 'bash', 'zsh', 'csh', 'tcsh', 'ksh', 'fish', 'run', 'bin', 'out', //
  'elf', 'appimage', 'deb', 'rpm', 'snap', 'flatpak', 'flatpakref', //
  'flatpakrepo', //
  // Programs and scripts of a runtime found on every desktop.
  'jar', 'py', 'pyw', 'pyc', 'pyz', 'pyzw', 'rb', 'rbw', 'pl', 'php', 'tcl', //
  // Phone apps and profiles.
  'apk', 'apks', 'apkm', 'xapk', 'aab', 'ipa', 'mobileconfig', //
  'mobileprovision',
};
