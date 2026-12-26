import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_saver/file_saver.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_download_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cost_ratio.dart';
import 'own_temp_folder.dart';

/// Records what the action asks of the plugin.
class _FakeSaver extends Fake implements FileSaver {
  final List<String> calls = [];

  /// The path the save dialog answers; null is a cancel.
  String? dialogPath = '/saved';

  /// Thrown by every route when set.
  Exception? error;

  /// Holds every route open until completed.
  Completer<void>? gate;

  /// What each call was given to save: a path, or a count of bytes.
  final List<String> sources = [];

  /// What a path held when the plugin got it.
  final List<List<int>> contents = [];

  void _source(String? filePath, Uint8List? bytes) {
    sources.add(filePath ?? '${bytes?.length} bytes');
    if (filePath == null) return;
    final file = File(filePath);
    if (file.existsSync()) contents.add(file.readAsBytesSync());
  }

  Future<String> _record(
    String route,
    String name,
    String extension,
    String? mimeType,
  ) async {
    calls.add('$route $name $extension $mimeType');
    await gate?.future;
    if (error case final error?) throw error;
    return '/saved';
  }

  @override
  Future<String> saveFile({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    MimeType mimeType = MimeType.other,
    String? customMimeType,
    Object? httpClient,
  }) {
    _source(filePath, bytes);
    return _record('browser', name, fileExtension, customMimeType);
  }

  @override
  Future<String?> saveAs({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    required MimeType mimeType,
    String? customMimeType,
    String? initialDirectory,
    String? dialogTitle,
    Object? httpClient,
  }) async {
    _source(filePath, bytes);
    await _record('dialog', name, fileExtension, customMimeType);
    return dialogPath;
  }

  @override
  Future<String?> saveToGallery({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    required MimeType mimeType,
    String? customMimeType,
    String? album,
    Object? httpClient,
  }) {
    _source(filePath, bytes);
    return _record('gallery', name, fileExtension, customMimeType);
  }

  @override
  Future<String?> saveToDownloads({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    MimeType mimeType = MimeType.other,
    String? customMimeType,
    String? subfolder,
    Object? httpClient,
  }) {
    _source(filePath, bytes);
    return _record('downloads', name, fileExtension, customMimeType);
  }
}

/// Fails the test on any read, so an action that touches it is caught.
class _UnreadContext extends Fake implements BuildContext;

/// The main package's default theme, which the viewer reads.
final StratumThemeSet _themes = StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: File('../flutter_stratum_ui/assets/themes/default/theme.yaml')
          .readAsStringSync(),
    ),
  ),
);

final Uint8List _bytes = Uint8List.fromList([1, 2, 3]);

MediaViewerItem _item(String name, {String? mimeType}) => MediaViewerItem.file(
  MediaViewerFile.bytes(_bytes, name: name, mimeType: mimeType),
);

void main() {
  late _FakeSaver saver;

  /// The saved files that were marked as come from the internet.
  late List<String> marked;

  /// Thrown by the marking when set.
  Exception? markError;

  Future<void> mark(String path) async {
    marked.add(path);
    if (markError case final error?) throw error;
  }

  useOwnTempFolder();

  setUp(() {
    saver = _FakeSaver();
    marked = [];
    markError = null;
  });

  Future<MediaViewerActionOutcome> save(
    TargetPlatform platform,
    MediaViewerItem item, {
    bool isWeb = false,
  }) {
    final action = MediaViewerDownloadAction(
      saver: saver,
      markDownloaded: mark,
      platform: MediaViewerPlatform(isWeb: isWeb, targetPlatform: platform),
    );
    return action.run(
      MediaViewerActionRun(
        context: _UnreadContext(),
        item: item,
        file: () async => _bytes,
        anchor: Rect.zero,
      ),
    );
  }

  group("Download saves by each platform's route", () {
    const done = MediaViewerActionOutcome.done();

    test('Android sends a picture and a video to the gallery', () async {
      expect(await save(TargetPlatform.android, _item('a.png')), done);
      expect(
        await save(
          TargetPlatform.android,
          _item('b.mov', mimeType: 'application/octet-stream'),
        ),
        done,
      );

      expect(saver.calls, [
        'gallery a png image/png',
        'gallery b mov video/quicktime',
      ]);
    });

    test('Android sends any other file to Downloads', () async {
      await save(
        TargetPlatform.android,
        _item('a.pdf', mimeType: 'application/pdf'),
      );

      expect(saver.calls, ['downloads a pdf application/pdf']);
    });

    test(
      'iOS sends a picture to Photos and another file to the picker',
      () async {
        await save(TargetPlatform.iOS, _item('a.jpg'));
        await save(TargetPlatform.iOS, _item('b.zip'));

        expect(saver.calls, [
          'gallery a jpg image/jpeg',
          'dialog b zip application/zip',
        ]);
      },
    );

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      test('${platform.name} asks where to save', () async {
        expect(await save(platform, _item('a.png')), done);

        expect(saver.calls, ['dialog a png image/png']);
      });
    }

    test('the web downloads through the browser, whatever its host', () async {
      await save(TargetPlatform.android, _item('a.png'), isWeb: true);

      expect(saver.calls, ['browser a png image/png']);
    });
  });

  test('a file whose type is no picture or video stays out of the gallery, '
      'whatever its name reads as', () async {
    await save(TargetPlatform.android, _item('.png'));
    await save(TargetPlatform.iOS, _item('.png'));

    expect(saver.calls, [
      'downloads .png  application/octet-stream',
      'dialog .png  application/octet-stream',
    ]);
  });

  test("a stranger's file name keeps only its last segment", () async {
    for (final name in ['../../x.png', 'a/b\\c\u0000.txt', '', '..']) {
      await save(TargetPlatform.macOS, _item(name));
    }

    expect(saver.calls, [
      'dialog x png image/png',
      'dialog c txt text/plain',
      'dialog file  application/octet-stream',
      'dialog file  application/octet-stream',
    ]);
  });

  test("off the web the sender's declared type never reaches the "
      'system', () async {
    const package = 'application/vnd.android.package-archive';
    for (final (name, mimeType) in [
      ('holiday.jpg', package),
      ('holiday', package),
      ('page.html', 'text/html'),
      ('clip.flv', 'video/x-flv'),
      // The extension of a TypeScript file is one of video too.
      ('main.ts', 'text/plain'),
      ('clip.ts', 'video/mp2t'),
    ]) {
      await save(TargetPlatform.android, _item(name, mimeType: mimeType));
    }

    expect(saver.calls, [
      'downloads holiday jpg image/jpeg',
      'downloads holiday  application/octet-stream',
      'downloads page html application/octet-stream',
      'gallery clip flv video/x-flv',
      'downloads main ts application/octet-stream',
      'gallery clip ts video/mp2t',
    ]);
  });

  test('a name of 100,000 dots costs no cleaning past its end', () async {
    Future<void> Function() saveNamed(int dots) {
      final item = _item('${'.' * dots}a');
      return () async {
        for (var i = 0; i < 200; i++) {
          await save(TargetPlatform.macOS, item);
        }
      };
    }

    expect(
      // Finding the folder signs reads the whole name, about 5 times the cost;
      // cleaning all of it costs about 40 times.
      await costRatio(saveNamed(100000), baseline: saveNamed(2000)),
      lessThan(15),
    );
    expect(saver.calls.toSet(), {'dialog file a application/octet-stream'});
  });

  /// The name and extension the save dialog gets for a file called [name].
  Future<String> dialogName(String name, {String? mimeType}) async {
    await save(TargetPlatform.windows, _item(name, mimeType: mimeType));
    final parts = saver.calls.removeLast().split(' ');
    final kept = parts.sublist(1, parts.length - 1);
    return kept.last.isEmpty
        ? kept.sublist(0, kept.length - 1).join(' ')
        : '${kept.sublist(0, kept.length - 1).join(' ')}.${kept.last}';
  }

  test('a name Windows refuses is made one it takes', () async {
    final names = {
      'Screenshot 10:30.png': 'Screenshot 10_30.png',
      'a<b>c"d|e?f*g.p?g': 'a_b_c_d_e_f_g.p_g',
      'CON': '_CON',
      'nul.txt': '_nul.txt',
      'Com1.tar.gz': '_Com1.tar.gz',
      'console.txt': 'console.txt',
      'report. . ': 'report',
      // A Windows dialog expands a variable into a folder of its own.
      '%APPDATA%.lnk': '_APPDATA_.lnk',
    };

    for (final MapEntry(:key, :value) in names.entries) {
      expect(await dialogName(key), value, reason: key);
    }
  });

  test('a name with no extension gets the one its MIME type names', () async {
    expect(
      await dialogName('IMG_1234', mimeType: 'image/jpeg'),
      'IMG_1234.jpg',
    );
    expect(
      await dialogName('notes', mimeType: 'text/plain; charset=utf-8'),
      'notes.txt',
    );
    expect(await dialogName('blob', mimeType: 'application/x-own'), 'blob');
  });

  test('a file shown as media or a PDF never keeps an extension of another '
      'type', () async {
    final names = {
      ('holiday.hta', 'image/gif'): 'holiday.hta.gif',
      ('song.exe', 'audio/mpeg'): 'song.exe.mp3',
      ('clip.scr', 'video/mp4'): 'clip.scr.mp4',
      ('paper.js', 'application/pdf'): 'paper.js.pdf',
      ('.hta', 'image/gif'): '.hta.gif',
      // A type with no extension of its own still loses a foreign one.
      ('clip.bat', 'video/x-own'): 'clip.bat.mp4',
      // Video and audio share one list of what a player opens.
      ('clip.flv', 'video/x-flv'): 'clip.flv',
      ('clip.wmv', 'video/x-ms-wmv'): 'clip.wmv',
      ('clip.ogv', 'video/ogg'): 'clip.ogv',
      ('clip.ts', 'video/mp2t'): 'clip.ts',
      ('clip.3gpp', 'video/3gpp'): 'clip.3gpp',
      ('song.wma', 'audio/x-ms-wma'): 'song.wma',
      ('song.aiff', 'audio/aiff'): 'song.aiff',
      ('song.amr', 'audio/amr'): 'song.amr',
      ('clip.mov', 'video/mp4'): 'clip.mov',
      // So do the pictures.
      ('photo.jfif', 'image/jpeg'): 'photo.jfif',
      ('photo.jpg', 'image/png'): 'photo.jpg',
      // A clip with no extension gets its own type's.
      ('clip', 'video/x-flv'): 'clip.flv',
      ('clip', 'video/x-ms-wmv'): 'clip.wmv',
      ('clip', 'video/ogg'): 'clip.ogv',
      ('clip', 'video/mp2t'): 'clip.ts',
      ('clip.hta', 'video/x-flv'): 'clip.hta.flv',
      ('list.m3u', 'audio/mpeg'): 'list.m3u.mp3',
      // An SVG picture can run script, so it shares no list.
      ('logo.png', 'image/svg+xml'): 'logo.png.svg',
      ('logo.svg', 'image/png'): 'logo.svg.png',
      ('clip.mkv', 'video/x-own'): 'clip.mkv',
      ('photo.JPEG', 'image/jpeg'): 'photo.JPEG',
      ('photo.heif', 'image/heic'): 'photo.heif',
      ('song.wav', 'audio/x-wav'): 'song.wav',
      // Text stays as named, since a source file is honest as plain text.
      ('main.rs', 'text/plain'): 'main.rs',
      ('tool.exe', 'application/x-own'): 'tool.exe',
      // A picture type the viewer does not draw keeps the name it came with.
      ('favicon.ico', 'image/x-icon'): 'favicon.ico',
      ('shot.dng', 'image/x-adobe-dng'): 'shot.dng',
    };

    for (final MapEntry(:key, :value) in names.entries) {
      final (name, mimeType) = key;
      expect(
        await dialogName(name, mimeType: mimeType),
        value,
        reason: '$name as $mimeType',
      );
    }
  });

  test('padding and unseen characters never hide the extension', () async {
    final names = {
      'invoice.pdf${' ' * 60}.exe': 'invoice.pdf.exe',
      'a\u3000\u00A0 b.txt': 'a b.txt',
      'b.pdf\u200B': 'b.pdf',
      '\u2060\uFEFFc\u00AD.p\u200Bdf': 'c.pdf',
      'x.\u00A0exe': 'x.exe',
      // Blank characters that are no white space.
      'invoice.pdf${'\u2800' * 60}.exe': 'invoice.pdf.exe',
      'invoice.pdf${'\u3164' * 60}.exe': 'invoice.pdf.exe',
      'a\u115F\u1160\u180E\uFFA0.txt': 'a.txt',
      'b.e\u2061\u2062\u2063\u2064xe': 'b.exe',
      // Some scripts and emoji join their letters with these.
      'a\u200Cb\u200D.txt': 'a\u200Cb\u200D.txt',
    };

    for (final MapEntry(:key, :value) in names.entries) {
      expect(await dialogName(key), value, reason: key);
    }
  });

  test('a long name is cut to 255 bytes with its extension, whole characters '
      'only', () async {
    // Each cluster is a consonant and a vowel mark, 6 bytes in UTF-8.
    final name = await dialogName('${'กิ' * 60}.png');

    expect(name, '${'กิ' * 41}.png');
    expect(utf8.encode(name).length, lessThanOrEqualTo(255));
  });

  test('bidirectional controls never reach the dialog', () async {
    expect(
      await dialogName('photo\u202Egpj\u2066\u2069\u200F.exe'),
      'photogpj.exe',
    );
  });

  /// Saves a file that lives at [path], which no route may read whole.
  Future<MediaViewerActionOutcome> saveUnread(
    String path,
    TargetPlatform platform, {
    bool isWeb = false,
  }) =>
      MediaViewerDownloadAction(
        saver: saver,
        markDownloaded: mark,
        platform: MediaViewerPlatform(isWeb: isWeb, targetPlatform: platform),
      ).run(
        MediaViewerActionRun(
          context: _UnreadContext(),
          item: MediaViewerItem.file(MediaViewerFile.path(path, name: 'a.mp4')),
          file: () async => isWeb ? _bytes : fail('The file was read.'),
          anchor: Rect.zero,
        ),
      );

  /// A file of the reader's own, in a folder the test removes.
  File ownFile() {
    final folder = Directory.systemTemp.createTempSync('own');
    addTearDown(() => folder.deleteSync(recursive: true));
    return File('${folder.path}/a.mp4')..writeAsBytesSync(_bytes);
  }

  test('a file on the device is saved by its path, unread', () async {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      await saveUnread('/videos/a.mp4', platform);
    }
    await saveUnread('/videos/a.mp4', TargetPlatform.macOS, isWeb: true);

    expect(saver.sources, ['/videos/a.mp4', '/videos/a.mp4', '3 bytes']);
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    test('${platform.name} gives the dialog a private copy, never the file '
        'itself, and removes it on every outcome', () async {
      final own = ownFile();
      final reported = <Object>[];
      final onError = FlutterError.onError;
      FlutterError.onError = (details) => reported.add(details.exception);
      addTearDown(() => FlutterError.onError = onError);

      expect(
        await saveUnread(own.path, platform),
        const MediaViewerActionOutcome.done(),
      );
      saver.dialogPath = null;
      expect(
        await saveUnread(own.path, platform),
        const MediaViewerActionOutcome.cancelled(),
      );
      saver.error = Exception('disk full');
      expect(
        await saveUnread(own.path, platform),
        isA<MediaViewerActionFailed>(),
      );

      expect(saver.sources, hasLength(3));
      expect(saver.sources, isNot(contains(own.path)));
      expect(saver.contents, [_bytes, _bytes, _bytes]);
      for (final copy in saver.sources) {
        expect(File(copy).parent.existsSync(), isFalse, reason: copy);
      }
      expect(own.readAsBytesSync(), _bytes);
    });
  }

  /// Runs [body] with a system temporary folder of its own.
  Future<void> inOwnTemp(Future<void> Function(Directory temp) body) {
    final temp = Directory.systemTemp.createTempSync('temp');
    addTearDown(() => temp.deleteSync(recursive: true));
    return IOOverrides.runZoned(
      () => body(temp),
      getSystemTempDirectory: () => temp,
    );
  }

  test('a new copy first removes the copies left behind a day or more ago, '
      'and nothing else', () async {
    final own = ownFile();

    await inOwnTemp((temp) async {
      saver.dialogPath = null;
      await saveUnread(own.path, TargetPlatform.macOS);
      final used = File(saver.sources.single).parent.path;
      final left = Directory(used)..createSync();
      File('${left.path}/source').writeAsBytesSync(_bytes);
      final other = temp.createTempSync('media_viewer');

      Future<void> copyAfter(Duration age) =>
          withPrivateCopy(own.path, (_) async {}, now: DateTime.now().add(age));

      await copyAfter(const Duration(hours: 23));
      expect(left.existsSync(), isTrue);

      await copyAfter(const Duration(days: 2));
      expect(left.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);
    });
  });

  test(
    'removing a left-behind copy follows no link out of its folder',
    () async {
      final own = ownFile();
      final outside = ownFile();

      await inOwnTemp((temp) async {
        saver.dialogPath = null;
        await saveUnread(own.path, TargetPlatform.macOS);
        final left = Directory(File(saver.sources.single).parent.path)
          ..createSync();
        Link('${left.path}/folder').createSync(outside.parent.path);
        Link('${left.path}/file').createSync(outside.path);

        await withPrivateCopy(
          own.path,
          (_) async {},
          now: DateTime.now().add(const Duration(days: 2)),
        );

        expect(left.existsSync(), isFalse);
      });

      expect(outside.readAsBytesSync(), _bytes);
    },
    testOn: '!windows',
  );

  test('a temporary folder that cannot be listed still saves, and is reported '
      'as silent', () async {
    final own = ownFile();
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);

    await inOwnTemp((temp) async {
      // Folders can still be made in it, but its entries cannot be read.
      Process.runSync('chmod', ['300', temp.path]);
      addTearDown(() => Process.runSync('chmod', ['700', temp.path]));

      expect(
        await saveUnread(own.path, TargetPlatform.macOS),
        const MediaViewerActionOutcome.done(),
      );
    });

    expect(saver.contents, [_bytes]);
    expect(reported.single.silent, isTrue);
  }, testOn: '!windows');

  test('a cancelled picker shows nothing', () async {
    saver.dialogPath = null;

    expect(
      await save(TargetPlatform.macOS, _item('a.png')),
      const MediaViewerActionOutcome.cancelled(),
    );
  });

  test('a refused permission fails the save, and is reported by its error '
      'code, with no path or file name', () async {
    final error = PlatformException(
      code: 'PermissionDenied',
      message: '/storage/emulated/0/Pictures/secret.png',
      details: 'secret.png',
    );
    saver.error = error;
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);

    expect(
      await save(TargetPlatform.android, _item('a.png')),
      MediaViewerActionOutcome.failed(error),
    );

    final report = reported.single.exception as PlatformException;
    expect(
      (report.code, report.message, report.details),
      ('PermissionDenied', null, null),
    );
    expect(reported.single.stack, isNotNull);
  });

  test('a refused permission is reported as silent, every other failure '
      "aloud, and the loader's own not at all", () async {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    final failures = <Exception>[
      PlatformException(code: 'PermissionDenied'),
      PlatformException(code: 'permission_denied'),
      PlatformException(code: 'save_failed'),
      MissingPluginException(),
    ];

    for (final failure in failures) {
      saver.error = failure;
      await save(TargetPlatform.android, _item('a.png'));
    }
    final offline = Exception('offline');
    final outcome =
        await MediaViewerDownloadAction(
          saver: saver,
          platform: const MediaViewerPlatform(
            targetPlatform: TargetPlatform.android,
          ),
        ).run(
          MediaViewerActionRun(
            context: _UnreadContext(),
            item: _item('a.png'),
            file: () async => throw offline,
            anchor: Rect.zero,
          ),
        );

    expect(outcome, MediaViewerActionOutcome.failed(offline));
    expect(reported.map((details) => details.silent), [
      true,
      true,
      false,
      false,
    ]);
  });

  test('the web gives a browser the type of a picture, video, audio, or PDF '
      'only', () async {
    final types = {
      'image/png': 'image/png',
      'video/mp4': 'video/mp4',
      'audio/mpeg': 'audio/mpeg',
      'application/pdf': 'application/pdf',
      // Each of these can run a script in the app's own origin.
      'text/html': 'application/octet-stream',
      'image/svg+xml': 'application/octet-stream',
      'application/xhtml+xml': 'application/octet-stream',
      // A browser guesses from the content for the first, and reads the last
      // of the second.
      'image/é': 'application/octet-stream',
      'image/png,text/html': 'application/octet-stream',
    };

    for (final MapEntry(:key, :value) in types.entries) {
      await save(TargetPlatform.macOS, _item('a', mimeType: key), isWeb: true);

      expect(saver.calls.removeLast(), endsWith(' $value'), reason: key);
    }
  });

  test('Windows marks the saved file as come from the internet, and a mark '
      'that cannot be written still saves', () async {
    const done = MediaViewerActionOutcome.done();
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    saver.dialogPath = r'C:\Users\a\setup.exe';

    for (final platform in TargetPlatform.values) {
      await save(platform, _item('setup.exe'));
    }
    await save(TargetPlatform.windows, _item('setup.exe'), isWeb: true);

    expect(marked, [r'C:\Users\a\setup.exe']);

    markError = const FileSystemException('no streams on this drive');
    expect(await save(TargetPlatform.windows, _item('setup.exe')), done);
    expect('${reported.single.exception}', 'FileSystemException');
    expect(reported.single.silent, isTrue);

    marked.clear();
    saver.dialogPath = null;
    await save(TargetPlatform.windows, _item('setup.exe'));
    expect(marked, isEmpty);
  });

  test('the mark is the zone stream of the internet zone', () async {
    final folder = Directory.systemTemp.createTempSync('mark');
    addTearDown(() => folder.deleteSync(recursive: true));

    await markAsDownloaded('${folder.path}/a.exe');

    expect(
      File('${folder.path}/a.exe:Zone.Identifier').readAsStringSync(),
      '[ZoneTransfer]\r\nZoneId=3\r\n',
    );
  });

  /// Opens the real viewer on one file with Download listed.
  Future<void> pressDownload(WidgetTester tester, {String? savedLabel}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: _themes,
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        ),
        home: const SizedBox.expand(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox).first),
        items: [_item('a.zip')],
        savedLabel: savedLabel,
        actions: [
          MediaViewerAction.ready(
            MediaViewerDownloadAction(
              saver: saver,
              platform: const MediaViewerPlatform(
                targetPlatform: TargetPlatform.macOS,
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Download'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Download shows busy, then its saved Toast', (tester) async {
    final semantics = tester.ensureSemantics();
    saver.gate = Completer<void>();

    await pressDownload(tester);

    final busyButton = find.ancestor(
      of: find.byType(StratumSpinnerIndeterminate),
      matching: find.byType(StratumIconButton),
    );
    final label = tester.getSemantics(busyButton).getSemanticsData().label;
    expect(label, contains('Download'));
    expect(label, contains('Loading'));
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(find.text('Saved'), findsNothing);

    saver.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Saved'), findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    semantics.dispose();
  });

  testWidgets("a saved file shows the app's own saved text", (tester) async {
    await pressDownload(tester, savedLabel: 'Kept');
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Kept'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('a refused permission shows the error Toast', (tester) async {
    saver.error = PlatformException(code: 'PermissionDenied');

    await pressDownload(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isA<PlatformException>());

    expect(find.text('Download failed. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  test('Download leaves its success text to the viewer', () async {
    final labels = await StratumLabels.delegate.load(const Locale('en'));
    expect(const MediaViewerDownloadAction().successText(labels), isNull);
  });

  test('download() lists the ready action, with the given label', () {
    final action = MediaViewerActions.download(label: 'Keep');

    expect(
      action,
      isA<MediaViewerReadyEntry>().having(
        (entry) => entry.action.label,
        'label',
        'Keep',
      ),
    );
  });
}
