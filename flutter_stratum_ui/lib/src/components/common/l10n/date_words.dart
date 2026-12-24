import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// The years the Buddhist era runs ahead of the Gregorian one.
const int _buddhistEraOffset = 543;

/// The language that counts years in the Buddhist era.
const String _buddhistEraLanguage = 'th';

/// The fallback locale of a date format.
const String _fallbackLocale = 'en';

/// Loads the date tables once; a no-op when an app loaded them before.
final Future<void> _dateData = initializeDateFormatting();

/// The date-format tag of [locale]: itself when the date data holds it, else
/// English; loads the date tables on first use.
///
/// Internal: no barrel exports this file.
String dateTagOf(Locale locale) {
  unawaited(_dateData);
  return Intl.verifiedLocale(
    locale.toString(),
    DateFormat.localeExists,
    onFailure: (_) => _fallbackLocale,
  )!;
}

/// Returns a function that words a date as day, short month, and year in
/// [locale]'s format.
///
/// Thai counts the year in the Buddhist era, such as "1 มี.ค. 2569"; every
/// other language keeps the Gregorian year. A locale the date data lacks
/// reads English. The date format is built once, so a caller wording many
/// dates builds it once.
///
/// Internal: no barrel exports this file.
String Function(DateTime date) shortDateFormatter(Locale locale) {
  final tag = dateTagOf(locale);
  if (locale.languageCode.toLowerCase() != _buddhistEraLanguage) {
    return DateFormat.yMMMd(tag).format;
  }
  final format = DateFormat.MMMd(tag);
  return (date) => '${format.format(date)} ${date.year + _buddhistEraOffset}';
}

/// Returns [date] worded by [shortDateFormatter].
///
/// Internal: no barrel exports this file.
String shortDateLabel(DateTime date, Locale locale) =>
    shortDateFormatter(locale)(date);

/// The word for [day] counted from [now] (null reads the clock): the built-in
/// "Today" on the same local calendar day, "Yesterday" for the day before,
/// and otherwise [shortDateLabel] in the locale of [context].
///
/// Both moments read in local time. Internal: no barrel exports this file.
String dayLabelOf(BuildContext context, DateTime day, {DateTime? now}) {
  final local = day.toLocal();
  final behind = _calendarDay(now ?? clock.now())
      .difference(_calendarDay(local))
      .inDays;
  final labels = builtInLabelsOf(context);
  return switch (behind) {
    0 => labels.chartToday,
    1 => labels.yesterdayLabel,
    _ => shortDateLabel(local, builtInLocaleOf(context)),
  };
}

/// The word for the moment of a message: "5 min ago" or "3 hr ago" while it
/// is under a day old, and after that its short date and clock time in the
/// locale of [context], such as "Mar 1, 2026 7:37 AM".
///
/// A moment under a minute old, or ahead of [now] (null reads the clock),
/// reads as one minute. Both moments read in local time. Internal: no barrel
/// exports this file.
String messageTimeLabel(BuildContext context, DateTime time, {DateTime? now}) {
  final local = time.toLocal();
  final age = (now ?? clock.now()).toLocal().difference(local);
  final labels = builtInLabelsOf(context);
  if (age < const Duration(hours: 1)) {
    return labels.relativeMinutesAgo(math.max(1, age.inMinutes));
  }
  if (age < const Duration(days: 1)) {
    return labels.relativeHoursAgo(age.inHours);
  }
  final locale = builtInLocaleOf(context);
  final timeOfDay = DateFormat.jm(dateTagOf(locale)).format(local);
  return '${shortDateLabel(local, locale)} $timeOfDay';
}

/// How long until the word [messageTimeLabel] gives for [time] changes, counted
/// from [now]; null once the message is a day old, when its word is final.
///
/// Under an hour the word changes on each whole minute and, after that, on each
/// whole hour. Internal: no barrel exports this file.
Duration? untilWordingChanges(DateTime time, DateTime now) {
  final age = now.toLocal().difference(time.toLocal());
  if (age >= const Duration(days: 1)) return null;
  final next = age < const Duration(hours: 1)
      ? Duration(minutes: math.max(1, age.inMinutes) + 1)
      : Duration(hours: age.inHours + 1);
  return next - age;
}

/// How long from [now] until the next local midnight, when the word of
/// [dayLabelOf] changes.
///
/// Internal: no barrel exports this file.
Duration untilNextDay(DateTime now) {
  final local = now.toLocal();
  return DateTime(local.year, local.month, local.day + 1).difference(local);
}

/// [moment] in local time, cut to its calendar day in UTC arithmetic, so a
/// daylight-saving change never makes a day 23 or 25 hours long.
DateTime _calendarDay(DateTime moment) {
  final local = moment.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}
