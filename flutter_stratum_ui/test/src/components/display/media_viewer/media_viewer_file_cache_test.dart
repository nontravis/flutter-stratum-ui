@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:cross_file_io/cross_file_io.dart';
import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_test/flutter_test.dart';

import 'guarded_picture_fixtures.dart';

const int _mib = 1024 * 1024;

void main() {
  late MediaViewerFileCache cache;

  setUp(() => cache = MediaViewerFileCache());
  tearDown(() => cache.dispose());

  /// An item whose loader returns [mib] MiB and counts its runs in [calls].
  MediaViewerItem loaded(int mib, [List<int>? calls]) => MediaViewerItem.file(
    MediaViewerFile.load((_) async {
      calls?.add(calls.length);
      return Uint8List(mib * _mib);
    }, name: 'f.bin'),
  );

  /// Marks [item] as in view, then loads it.
  Future<Uint8List> view(MediaViewerItem item) {
    cache.keep([item]);
    return cache.bytesOf(item);
  }

  bool isReady(MediaViewerItem item) =>
      cache.stateOf(item).value is MediaViewerFileReady;

  bool isIdle(MediaViewerItem item) =>
      cache.stateOf(item).value is MediaViewerFileIdle;

  group('keep loaded files within a byte budget', () {
    test('a file outside the window and over the cap is dropped, least '
        'recently viewed first', () async {
      final a = loaded(20);
      final b = loaded(20);
      final c = loaded(20);
      final d = loaded(20);
      await view(a);
      await view(b);
      await view(c);
      expect([isReady(a), isReady(b), isReady(c)], everyElement(isTrue));

      await view(d);

      expect(isIdle(a), isTrue);
      expect([isReady(b), isReady(c), isReady(d)], everyElement(isTrue));
    });

    test('the item in view and one neighbor each side stay kept even when '
        'they pass the cap', () async {
      final outside = loaded(10);
      final window = [loaded(30), loaded(30), loaded(30)];
      await view(outside);
      cache.keep(window);
      await Future.wait(window.map(cache.bytesOf));

      expect(isIdle(outside), isTrue);
      expect(window.map(isReady), everyElement(isTrue));
    });

    test('other files fill only the room the window leaves', () async {
      final older = loaded(16);
      final newer = loaded(20);
      final window = loaded(40);
      await view(older);
      await view(newer);

      await view(window);

      expect(isIdle(older), isTrue);
      expect(isReady(newer), isTrue);
      expect(isReady(window), isTrue);
    });

    test('a dropped file runs its loader again when needed', () async {
      final calls = <int>[];
      final a = loaded(40, calls);
      await view(a);
      await view(loaded(40));
      expect(isIdle(a), isTrue);

      cache.keep([a]);
      await cache.bytesOf(a);

      expect(calls, hasLength(2));
      expect(isReady(a), isTrue);
    });

    test('a file just requested outside the window is not dropped before an '
        'older one', () async {
      final older = loaded(30);
      final window = loaded(30);
      final fresh = loaded(30);
      await view(older);
      await view(window);

      await cache.bytesOf(fresh);

      expect(isIdle(older), isTrue);
      expect(isReady(window), isTrue);
      expect(isReady(fresh), isTrue);
    });

    test('bytes the app passed in are never dropped', () async {
      final held = MediaViewerItem.file(
        MediaViewerFile.bytes(Uint8List(70 * _mib), name: 'held.bin'),
      );
      final other = loaded(30);
      final last = loaded(40);
      cache.keep([held]);
      await view(other);

      await view(last);

      expect(isReady(held), isTrue);
      expect(isIdle(other), isTrue);
      expect(isReady(last), isTrue);
    });

    test('an action that already has its bytes keeps them after the file is '
        'dropped', () async {
      final a = loaded(40);
      final bytes = await view(a);

      await view(loaded(40));

      expect(isIdle(a), isTrue);
      expect(bytes, hasLength(40 * _mib));
    });

    test('a load that finishes over the cap is trimmed', () async {
      final gate = Completer<Uint8List>();
      final slow = MediaViewerItem.file(
        MediaViewerFile.load((_) => gate.future, name: 'slow.bin'),
      );
      cache.keep([slow]);
      final pending = cache.bytesOf(slow);
      final window = loaded(40);
      await view(window);

      gate.complete(Uint8List(30 * _mib));
      final bytes = await pending;

      expect(isIdle(slow), isTrue);
      expect(isReady(window), isTrue);
      expect(bytes, hasLength(30 * _mib));
    });

    MediaViewerHeldBytes heldOf(MediaViewerItem item) =>
        (cache.stateOf(item).value as MediaViewerFileReady).held;

    test('a dropped file leaves no bytes in its holder', () async {
      final a = loaded(40);
      await view(a);
      final held = heldOf(a);

      await view(loaded(40));

      expect(held.bytes, isNull);
    });

    test('a released item leaves no bytes in its holder', () async {
      final a = loaded(1);
      await view(a);
      final held = heldOf(a);

      cache.release(a);

      expect(held.bytes, isNull);
    });

    test('a released item leaves no animated codec behind', () async {
      final a = loaded(1);
      await view(a);
      final codec = await ui.instantiateImageCodec(
        animatedGif(4, 3, loops: true),
      );
      final held = heldOf(a)..own(codec);
      expect(held.liveCodecs, 1);

      cache.release(a);

      expect(held.liveCodecs, 0);
    });

    test("a closed cache leaves no bytes in any holder, the app's own "
        'included', () async {
      final a = loaded(1);
      final own = MediaViewerItem.file(
        MediaViewerFile.bytes(Uint8List(1), name: 'own.bin'),
      );
      await view(a);
      final held = [heldOf(a), heldOf(own)];

      cache.dispose();

      expect(held.map((holder) => holder.bytes), everyElement(isNull));
      cache = MediaViewerFileCache();
    });

    test('a load that ends after its item is released holds nothing', () async {
      final gate = Completer<Uint8List>();
      final item = MediaViewerItem.file(
        MediaViewerFile.load((_) => gate.future, name: 'slow.bin'),
      );
      final state = cache.stateOf(item);
      final pending = cache.bytesOf(item);

      cache.release(item);
      gate.complete(Uint8List(1));

      expect(await pending, hasLength(1));
      expect(state.value, isNot(isA<MediaViewerFileReady>()));
    });

    test('a claimed file over the cap stays until its last claim is given '
        'back', () async {
      final a = loaded(40);
      final first = cache.claim(a);
      final second = cache.claim(a);
      await view(a);
      final held = heldOf(a);

      await view(loaded(40));

      expect(isReady(a), isTrue);
      expect(held.bytes, isNotNull);
      first
        ..giveBack()
        ..giveBack();
      expect(isReady(a), isTrue);
      second.giveBack();
      expect(isReady(a), isTrue);
      await null;
      expect(isIdle(a), isTrue);
      expect(held.bytes, isNull);
    });

    test('a claimed file of a removed item is let go once the claim is given '
        'back', () async {
      final a = loaded(1);
      final claim = cache.claim(a);
      await view(a);
      final held = heldOf(a);

      cache.release(a);

      expect(held.bytes, isNotNull);
      claim.giveBack();
      expect(held.bytes, isNull);
    });

    test('a closed cache lets a claimed file go, and a late give back does '
        'nothing', () async {
      final a = loaded(1);
      final claim = cache.claim(a);
      await view(a);
      final held = heldOf(a);

      cache.dispose();
      claim.giveBack();

      expect(held.bytes, isNull);
      cache = MediaViewerFileCache();
    });
  });

  group('refuse a file too big to preview', () {
    const over = kMediaViewerMaxPreviewBytes + 1;

    bool isTooLarge(MediaViewerItem item) =>
        cache.stateOf(item).value is MediaViewerFileTooLarge;

    MediaViewerItem declared(int byteSize, List<int> calls) =>
        MediaViewerItem.file(
          MediaViewerFile.load(
            (_) async {
              calls.add(calls.length);
              return Uint8List(4);
            },
            name: 'f.txt',
            byteSize: byteSize,
          ),
        );

    test('a file that declares more than the limit never loads for its page, '
        'and one at the limit does', () async {
      final calls = <int>[];
      final big = declared(over, calls);
      final fits = declared(kMediaViewerMaxPreviewBytes, calls);

      cache
        ..preview(big)
        ..preview(fits);
      await pumpEventQueue();

      expect(calls, hasLength(1));
      expect(isTooLarge(big), isTrue);
      expect(isReady(fits), isTrue);
    });

    test('an action still gets the bytes of a file over the limit, which '
        'leaves its page as it is', () async {
      final calls = <int>[];
      final big = declared(over, calls);

      expect(await cache.bytesOf(big), hasLength(4));

      expect(calls, hasLength(1));
      expect(isTooLarge(big), isTrue);
    });

    test('a loader that returns more than the limit is let go of', () async {
      final item = loaded(101);
      final claim = cache.claim(item);
      cache.preview(item);
      await pumpEventQueue();

      expect(isTooLarge(item), isTrue);
      expect(claim.loadedSize, 101 * _mib);
      claim.giveBack();
    });

    group('by path', () {
      late Directory folder;

      setUp(() {
        CrossFileIO.registerWith();
        folder = Directory.systemTemp.createTempSync('viewer');
      });
      tearDown(() => folder.deleteSync(recursive: true));

      /// A file on disk of [length] bytes that take no room there.
      MediaViewerItem onDisk(int length, {int? byteSize}) {
        final file = File('${folder.path}/log.txt');
        file.openSync(mode: FileMode.write)
          ..truncateSync(length)
          ..closeSync();
        return MediaViewerItem.file(
          MediaViewerFile.path(file.path, name: 'log.txt', byteSize: byteSize),
        );
      }

      Future<MediaViewerFileState> previewed(MediaViewerItem item) async {
        final state = cache.stateOf(item);
        final ended = Completer<void>();
        state.addListener(() {
          if (state.value is! MediaViewerFileLoading && !ended.isCompleted) {
            ended.complete();
          }
        });
        cache.preview(item);
        await ended.future;
        return state.value;
      }

      test('a file longer than the limit is refused by its length on disk, '
          'whatever size it declares', () async {
        final item = onDisk(over, byteSize: 10);
        final claim = cache.claim(item);

        expect(await previewed(item), isA<MediaViewerFileTooLarge>());
        expect(claim.loadedSize, over);
        claim.giveBack();
      });

      test('a file within the limit is read', () async {
        expect(await previewed(onDisk(10)), isA<MediaViewerFileReady>());
      });

      test('a file is lent only within the limit, and the cache keeps nothing '
          'of it', () async {
        final item = onDisk(10);
        MediaViewerHeldBytes? lent;
        final length = await cache.lend(item, (held) async {
          lent = held;
          return held.bytes!.length;
        });
        expect(length, 10);
        expect(lent!.bytes, isNull);
        expect(isIdle(item), isTrue);

        expect(await cache.lend(onDisk(over), (_) async => 1), isNull);
      });
    });
  });

  group('report a failed load', () {
    test(
      'a failed load is reported once, however many requests join it',
      () async {
        final reported = <FlutterErrorDetails>[];
        final old = FlutterError.onError;
        FlutterError.onError = reported.add;
        addTearDown(() => FlutterError.onError = old);
        final error = StateError('offline');
        final item = MediaViewerItem.file(
          MediaViewerFile.load((_) async => throw error, name: 'f.txt'),
        );

        final first = expectLater(cache.bytesOf(item), throwsStateError);
        final second = expectLater(cache.bytesOf(item), throwsStateError);
        await Future.wait([first, second]);

        expect(reported.single.exception, same(error));
        expect(reported.single.library, 'flutter_stratum_ui');
        expect(reported.single.silent, isTrue);
      },
    );

    test('a file missing at its path is reported by what went wrong, with no '
        'path or file name', () async {
      final reported = <FlutterErrorDetails>[];
      final old = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = old);
      CrossFileIO.registerWith();
      const item = MediaViewerItem.file(
        MediaViewerFile.path('/home/jane/secret.txt', name: 'secret.txt'),
      );

      await expectLater(
        cache.bytesOf(item),
        throwsA(isA<PathNotFoundException>()),
      );

      final report = '${reported.single.exception}';
      expect(report, contains('PathNotFoundException'));
      expect(report, isNot(contains('jane')));
      expect(report, isNot(contains('secret')));
    });

    test('a load that fails after the cache closed is reported too', () async {
      final reported = <FlutterErrorDetails>[];
      final old = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = old);
      final error = StateError('offline');
      final item = MediaViewerItem.file(
        MediaViewerFile.load((_) async => throw error, name: 'f.txt'),
      );
      cache.dispose();

      await expectLater(cache.bytesOf(item), throwsStateError);

      expect(reported.single.exception, same(error));
      expect(reported.single.silent, isTrue);
      cache = MediaViewerFileCache();
    });
  });
}
