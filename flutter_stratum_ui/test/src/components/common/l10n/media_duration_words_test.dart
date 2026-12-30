import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_duration_words.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupStratumLabels(const Locale('en'));
  final th = lookupStratumLabels(const Locale('th'));

  test('a time reads its hours, minutes, and seconds', () {
    const time = Duration(seconds: 3725);

    expect(mediaDurationWords(en, time), '1 hour 2 minutes 5 seconds');
    expect(mediaDurationWords(th, time), '1 ชั่วโมง 2 นาที 5 วินาที');
  });

  test('a time leaves out a unit of zero', () {
    const noMinutes = Duration(seconds: 3605);
    const minuteAlone = Duration(seconds: 60);

    expect(mediaDurationWords(en, noMinutes), '1 hour 5 seconds');
    expect(mediaDurationWords(th, noMinutes), '1 ชั่วโมง 5 วินาที');
    expect(mediaDurationWords(en, minuteAlone), '1 minute');
    expect(mediaDurationWords(th, minuteAlone), '1 นาที');
  });

  test('a time of nothing reads its seconds', () {
    const underOneSecond = Duration(milliseconds: 999);

    expect(mediaDurationWords(en, Duration.zero), '0 seconds');
    expect(mediaDurationWords(th, Duration.zero), '0 วินาที');
    expect(mediaDurationWords(en, underOneSecond), '0 seconds');
  });

  test('a length under zero reads as zero seconds', () {
    const underZero = Duration(seconds: -5);

    expect(mediaDurationWords(en, underZero), '0 seconds');
    expect(mediaDurationWords(th, underZero), '0 วินาที');
  });

  test('one of a unit reads in the singular', () {
    const oneSecond = Duration(seconds: 1);

    expect(mediaDurationWords(en, oneSecond), '1 second');
    expect(mediaDurationWords(th, oneSecond), '1 วินาที');
  });
}
