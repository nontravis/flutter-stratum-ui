import 'dart:async';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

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
