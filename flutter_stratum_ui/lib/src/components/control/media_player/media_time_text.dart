import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// [time] as `mm:ss`, or as `h:mm:ss` when the clip's [duration], or with no
/// [duration] the time itself, is an hour or more. A time under zero reads as
/// zero.
///
/// Internal: no barrel exports this file.
@internal
String mediaTimeText(Duration time, {required Duration? duration}) {
  final shown = time.isNegative ? Duration.zero : time;
  String two(int number) => '$number'.padLeft(2, '0');
  final minutes = two(shown.inMinutes % Duration.minutesPerHour);
  final seconds = two(shown.inSeconds % Duration.secondsPerMinute);
  return (duration ?? shown) >= const Duration(hours: 1)
      ? '${shown.inHours}:$minutes:$seconds'
      : '${two(shown.inMinutes)}:$seconds';
}

/// The figures of a media player's time: the design's lining digits, each as
/// wide as the next.
///
/// Internal: no barrel exports this file.
@internal
const List<FontFeature> mediaTimeFeatures = [
  FontFeature.liningFigures(),
  FontFeature.tabularFigures(),
];

/// One time of a media player, in tabular digits so it keeps its width while
/// it counts.
///
/// Internal: no barrel exports this file.
@internal
class MediaTimeText extends StatelessWidget {
  const new({
    super.key,
    required this.time,
    required this.duration,
    required this.style,
  });

  // MARK: - Properties

  final Duration time;

  /// The length of the clip, which picks the form; null while not known.
  final Duration? duration;

  final TextStyle style;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => Text(
    mediaTimeText(time, duration: duration),
    maxLines: 1,
    softWrap: false,
    textDirection: TextDirection.ltr,
    style: style.copyWith(
      fontFeatures: [...?style.fontFeatures, ...mediaTimeFeatures],
    ),
  );
}
