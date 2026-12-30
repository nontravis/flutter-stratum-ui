import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_duration_words.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';

/// The words a media player shows and reads: each word of the app's
/// [MediaPlayerLabels], else the built-in one.
///
/// Internal: no barrel exports this file.
@immutable
final class MediaPlayerWords {
  const new _(this._labels, this._builtIn);

  /// Reads the words for [context]'s locale, with [labels] over the built-in
  /// ones.
  ///
  /// A debug build fails an assertion that names a word of [labels] that is
  /// empty; a release build shows it as given.
  static MediaPlayerWords of(BuildContext context, MediaPlayerLabels? labels) {
    final given = labels ?? const MediaPlayerLabels();
    assert(
      _emptyFields(given).isEmpty,
      _emptyWordMessage(_emptyFields(given).first),
    );
    return MediaPlayerWords._(given, builtInLabelsOf(context));
  }

  final MediaPlayerLabels _labels;
  final StratumLabels _builtIn;

  String get play => _labels.play ?? _builtIn.playLabel;
  String get pause => _labels.pause ?? _builtIn.pauseLabel;
  String get replay => _labels.replay ?? _builtIn.replayLabel;
  String get mute => _labels.mute ?? _builtIn.muteLabel;
  String get unmute => _labels.unmute ?? _builtIn.unmuteLabel;
  String get volume => _labels.volume ?? _builtIn.volumeLabel;
  String get playbackPosition =>
      _labels.playbackPosition ?? _builtIn.playbackPositionLabel;
  String get settings => _labels.settings ?? _builtIn.settingsLabel;
  String get speed => _labels.speed ?? _builtIn.speedLabel;
  String get normalSpeed => _labels.normalSpeed ?? _builtIn.normalSpeedLabel;
  String get captions => _labels.captions ?? _builtIn.captionsLabel;
  String get captionsOff => _labels.captionsOff ?? _builtIn.captionsOffLabel;
  String get fullScreen => _labels.fullScreen ?? _builtIn.fullScreenLabel;
  String get exitFullScreen =>
      _labels.exitFullScreen ?? _builtIn.exitFullScreenLabel;
  String get loading => _labels.loading ?? _builtIn.loadingLabel;
  String get retry => _labels.retry ?? _builtIn.retryLabel;
  String get close => _labels.close ?? _builtIn.closeButtonLabel;
  String get previous => _labels.previous ?? _builtIn.previousLabel;
  String get next => _labels.next ?? _builtIn.nextLabel;
  String get videoUnavailable =>
      _labels.videoUnavailable ?? _builtIn.videoUnavailableLabel;
  String get audioUnavailable =>
      _labels.audioUnavailable ?? _builtIn.audioUnavailableLabel;

  /// [time] in words, for a clip with no known length.
  String timeReading(Duration time) => mediaDurationWords(_builtIn, time);

  /// The value of the scrubber at [position] of a clip of [duration].
  String seekReading(Duration position, Duration duration) {
    final reading = _labels.seekReading?.call(position, duration);
    assert(reading != '', _emptyWordMessage('seekReading'));
    return reading ??
        _builtIn.mediaSeekReading(
          mediaDurationWords(_builtIn, position),
          mediaDurationWords(_builtIn, duration),
        );
  }

  static Iterable<String> _emptyFields(MediaPlayerLabels labels) {
    final words = <String, String?>{
      'play': labels.play,
      'pause': labels.pause,
      'replay': labels.replay,
      'mute': labels.mute,
      'unmute': labels.unmute,
      'volume': labels.volume,
      'playbackPosition': labels.playbackPosition,
      'settings': labels.settings,
      'speed': labels.speed,
      'normalSpeed': labels.normalSpeed,
      'captions': labels.captions,
      'captionsOff': labels.captionsOff,
      'fullScreen': labels.fullScreen,
      'exitFullScreen': labels.exitFullScreen,
      'loading': labels.loading,
      'retry': labels.retry,
      'close': labels.close,
      'previous': labels.previous,
      'next': labels.next,
      'videoUnavailable': labels.videoUnavailable,
      'audioUnavailable': labels.audioUnavailable,
    };
    return words.keys.where((field) => words[field] == '');
  }

  static String _emptyWordMessage(String field) {
    return 'MediaPlayerLabels.$field must not be empty; leave it out for the '
        'built-in word.';
  }
}
