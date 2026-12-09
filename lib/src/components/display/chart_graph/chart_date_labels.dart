import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:intl/date_symbol_data_local.dart';

/// The years the Buddhist era runs ahead of the Gregorian one.
const int _buddhistEraOffset = 543;

/// The language that counts years in the Buddhist era.
const String _buddhistEraLanguage = 'th';

/// The fallback locale of a date format.
const String _fallbackLocale = 'en';

/// Loads the date tables once; a no-op when an app loaded them before.
final Future<void> _dateData = initializeDateFormatting();

/// Returns a function that words a date as day, short month, and year in
/// [locale]'s format.
///
/// Thai counts the year in the Buddhist era, such as "1 มี.ค. 2569"; every
/// other language keeps the Gregorian year. A locale the date data lacks
/// reads English. The date format is built once, so a caller wording many
/// dates builds it once.
///
/// Internal: no barrel exports this file.
String Function(DateTime date) chartDateFormatter(Locale locale) {
  final tag = _dateTagOf(locale);
  if (locale.languageCode.toLowerCase() != _buddhistEraLanguage) {
    return DateFormat.yMMMd(tag).format;
  }
  final format = DateFormat.MMMd(tag);
  return (date) => '${format.format(date)} ${date.year + _buddhistEraOffset}';
}

/// Returns a function that words a date as [chartDateFormatter] does, then
/// the time of day in [locale]'s format.
///
/// Internal: no barrel exports this file.
String Function(DateTime date) chartDateTimeFormatter(Locale locale) {
  final day = chartDateFormatter(locale);
  final time = DateFormat.jm(_dateTagOf(locale));
  return (date) => '${day(date)} ${time.format(date)}';
}

/// Returns [date] worded by [chartDateFormatter].
///
/// Internal: no barrel exports this file.
String chartDateLabel(DateTime date, Locale locale) =>
    chartDateFormatter(locale)(date);

/// The Thai word that opens each full weekday name, which the today node
/// leaves out.
const String _thaiWeekdayPrefix = 'วัน';

/// The Thai word that joins a weekday to its day.
const String _thaiDayJoiner = 'ที่';

/// Returns [date] as short weekday and day in [locale]'s format, such as
/// "Mon 16".
///
/// Thai reads the weekday, then "ที่", then the day, such as "จันทร์ที่ 16",
/// with no "วัน" before the weekday. A locale the date data lacks reads
/// English.
///
/// Internal: no barrel exports this file.
String chartWeekdayDayLabel(DateTime date, Locale locale) {
  final tag = _dateTagOf(locale);
  if (locale.languageCode.toLowerCase() != _buddhistEraLanguage) {
    return DateFormat('E d', tag).format(date);
  }
  final weekday = DateFormat.EEEE(tag).format(date);
  final bare = weekday.startsWith(_thaiWeekdayPrefix)
      ? weekday.substring(_thaiWeekdayPrefix.length)
      : weekday;
  return '$bare$_thaiDayJoiner ${DateFormat.d(tag).format(date)}';
}

/// The date-format tag of [locale]: itself when the date data holds it, else
/// English; loads the date tables on first use.
String _dateTagOf(Locale locale) {
  unawaited(_dateData);
  return Intl.verifiedLocale(
    locale.toString(),
    DateFormat.localeExists,
    onFailure: (_) => _fallbackLocale,
  )!;
}

/// The first and last date a chart labels under its plot.
///
/// Internal: no barrel exports this file.
class ChartDates {
  const new({required this.from, required this.to});

  final DateTime from;
  final DateTime to;
}

/// The two date labels of [dates] in [style], the first at the start side
/// and the last at the end side, so right-to-left text mirrors them.
///
/// Each label takes half the row and wraps inside it, so the row grows
/// taller at a large text scale and never runs past the edge.
///
/// Internal: no barrel exports this file.
class ChartDateRow extends StatelessWidget {
  const new({super.key, required this.dates, required this.style});

  final ChartDates dates;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final locale = builtInLocaleOf(context);
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(chartDateLabel(dates.from, locale), style: style)),
        Expanded(
          child: Text(
            chartDateLabel(dates.to, locale),
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
      ],
    );
  }
}
