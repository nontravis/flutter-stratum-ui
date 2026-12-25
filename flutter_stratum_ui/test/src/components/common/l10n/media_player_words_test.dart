import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpIn(
  WidgetTester tester,
  WidgetBuilder builder, {
  Locale locale = const Locale('en'),
}) {
  return tester.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Builder(builder: builder),
    ),
  );
}

Future<MediaPlayerWords> _wordsIn(
  WidgetTester tester,
  MediaPlayerLabels? labels, {
  Locale locale = const Locale('en'),
}) async {
  late MediaPlayerWords words;
  await _pumpIn(tester, locale: locale, (context) {
    words = MediaPlayerWords.of(context, labels);
    return const SizedBox.shrink();
  });
  return words;
}

List<String> _read(MediaPlayerWords words) {
  return [
    words.play,
    words.pause,
    words.replay,
    words.mute,
    words.unmute,
    words.volume,
    words.playbackPosition,
    words.settings,
    words.speed,
    words.normalSpeed,
    words.captions,
    words.captionsOff,
    words.fullScreen,
    words.exitFullScreen,
    words.loading,
    words.retry,
    words.close,
    words.previous,
    words.next,
    words.videoUnavailable,
    words.audioUnavailable,
  ];
}

const _past = Duration(seconds: 25);
const _total = Duration(seconds: 51);

const _english = [
  'Play',
  'Pause',
  'Replay',
  'Mute',
  'Unmute',
  'Volume',
  'Playback position',
  'Settings',
  'Speed',
  'Normal',
  'Captions',
  'Off',
  'Full screen',
  'Exit full screen',
  'Loading',
  'Retry',
  'Close',
  'Previous',
  'Next',
  'Video unavailable',
  'Audio unavailable',
];

const _thai = [
  'เล่น',
  'หยุดชั่วคราว',
  'เล่นอีกครั้ง',
  'ปิดเสียง',
  'เปิดเสียง',
  'ระดับเสียง',
  'ตำแหน่งการเล่น',
  'การตั้งค่า',
  'ความเร็ว',
  'ปกติ',
  'คำบรรยาย',
  'ปิด',
  'เต็มจอ',
  'ออกจากเต็มจอ',
  'กำลังโหลด',
  'ลองอีกครั้ง',
  'ปิด',
  'ก่อนหน้า',
  'ถัดไป',
  'แสดงวิดีโอไม่ได้',
  'เล่นเสียงไม่ได้',
];

void main() {
  testWidgets('each player word given replaces the built-in one', (
    tester,
  ) async {
    final words = await _wordsIn(
      tester,
      MediaPlayerLabels(
        play: 'a',
        pause: 'b',
        replay: 'c',
        mute: 'd',
        unmute: 'e',
        volume: 'f',
        playbackPosition: 'g',
        seekReading: (position, duration) => 'seek',
        settings: 'h',
        speed: 'i',
        normalSpeed: 'j',
        captions: 'k',
        captionsOff: 'l',
        fullScreen: 'm',
        exitFullScreen: 'n',
        loading: 'o',
        retry: 'p',
        close: 'q',
        previous: 'r',
        next: 's',
        videoUnavailable: 't',
        audioUnavailable: 'u',
      ),
    );

    expect(_read(words), 'abcdefghijklmnopqrstu'.split(''));
    expect(words.seekReading(_past, _total), 'seek');
  });

  for (final labels in [const MediaPlayerLabels(), null]) {
    testWidgets('a player word not given reads the built-in one, from '
        '${labels == null ? 'no value' : 'an empty value'}', (tester) async {
      final english = await _wordsIn(tester, labels);

      expect(_read(english), _english);
      expect(english.seekReading(_past, _total), '25 seconds of 51 seconds');

      final thai = await _wordsIn(tester, labels, locale: const Locale('th'));

      expect(_read(thai), _thai);
      expect(thai.seekReading(_past, _total), '25 วินาที จาก 51 วินาที');
    });
  }

  testWidgets('one word given leaves the others built in', (tester) async {
    final words = await _wordsIn(tester, const MediaPlayerLabels(play: 'Go'));

    expect(_read(words), ['Go', ..._english.skip(1)]);
    expect(words.seekReading(_past, _total), '25 seconds of 51 seconds');
  });

  testWidgets("the seek reading takes the app's builder", (tester) async {
    final words = await _wordsIn(
      tester,
      MediaPlayerLabels(
        seekReading: (position, duration) =>
            '${position.inSeconds}/${duration.inSeconds}',
      ),
    );

    expect(words.seekReading(_past, _total), '25/51');
  });

  testWidgets('an empty player word fails a debug build and names its field', (
    tester,
  ) async {
    await _pumpIn(tester, (context) {
      MediaPlayerWords.of(context, const MediaPlayerLabels(captionsOff: ''));
      return const SizedBox.shrink();
    });

    expect(
      tester.takeException(),
      isA<AssertionError>().having(
        (error) => error.message,
        'message',
        contains('MediaPlayerLabels.captionsOff'),
      ),
    );
  });

  testWidgets('an empty seek reading fails a debug build and names its field', (
    tester,
  ) async {
    final words = await _wordsIn(
      tester,
      MediaPlayerLabels(seekReading: (position, duration) => ''),
    );

    expect(
      () => words.seekReading(_past, _total),
      throwsA(
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('MediaPlayerLabels.seekReading'),
        ),
      ),
    );
  });
}
