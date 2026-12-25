import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';

/// Words [duration] in whole seconds, leaving out each unit of zero, except
/// that a time of zero reads its seconds. A [duration] under zero reads as
/// zero.
///
/// Internal: no barrel exports this file.
String mediaDurationWords(StratumLabels labels, Duration duration) {
  final length = duration.isNegative ? Duration.zero : duration;
  final total = length.inSeconds;
  final hours = length.inHours;
  final minutes = length.inMinutes % Duration.minutesPerHour;
  final seconds = total % Duration.secondsPerMinute;
  return [
    if (hours > 0) labels.durationHours(hours),
    if (minutes > 0) labels.durationMinutes(minutes),
    if (seconds > 0 || total == 0) labels.durationSeconds(seconds),
  ].join(' ');
}
