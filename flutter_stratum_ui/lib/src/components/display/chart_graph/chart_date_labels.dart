import 'dart:math' as math;

import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/date_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';

/// The language whose weekday names carry a prefix the today node drops.
const String _thaiLanguage = 'th';

/// Returns a function that words a date as day, short month, and year in
/// [locale]'s format, as `shortDateFormatter` does.
///
/// Internal: no barrel exports this file.
String Function(DateTime date) chartDateFormatter(Locale locale) =>
    shortDateFormatter(locale);

/// Returns a function that words a date as [chartDateFormatter] does, then
/// the time of day in [locale]'s format.
///
/// Internal: no barrel exports this file.
String Function(DateTime date) chartDateTimeFormatter(Locale locale) {
  final day = chartDateFormatter(locale);
  final time = DateFormat.jm(dateTagOf(locale));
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
  final tag = dateTagOf(locale);
  if (locale.languageCode.toLowerCase() != _thaiLanguage) {
    return DateFormat('E d', tag).format(date);
  }
  final weekday = DateFormat.EEEE(tag).format(date);
  final bare = weekday.startsWith(_thaiWeekdayPrefix)
      ? weekday.substring(_thaiWeekdayPrefix.length)
      : weekday;
  return '$bare$_thaiDayJoiner ${DateFormat.d(tag).format(date)}';
}

/// The first and last date a chart labels under its plot.
///
/// Internal: no barrel exports this file.
class ChartDates {
  const new({required this.from, required this.to});

  final DateTime from;
  final DateTime to;
}

/// The most lines a date label shows before it ends in an ellipsis.
const int _maxDateLines = 2;

/// The two date labels of [dates] in [style], the first at the start side
/// and the last at the end side, so right-to-left text mirrors them.
///
/// Each label takes half the row and wraps inside it to at most two lines,
/// ending in an ellipsis when cut, so the row never runs past the edge.
///
/// Internal: no barrel exports this file.
class ChartDateRow extends StatelessWidget {
  const new({super.key, required this.dates, required this.style});

  final ChartDates dates;
  final TextStyle style;

  /// The height of a row [width] wide at the text scale: its two dates share
  /// the width equally and the taller one sets it.
  static double heightAt(
    BuildContext context, {
    required ChartDates dates,
    required TextStyle style,
    required double width,
  }) {
    final locale = builtInLocaleOf(context);
    return [dates.from, dates.to]
        .map(
          (date) => chartTextHeight(
            context,
            text: chartDateLabel(date, locale),
            style: style,
            maxWidth: math.max(0, width / 2),
            maxLines: _maxDateLines,
          ),
        )
        .reduce(math.max);
  }

  @override
  Widget build(BuildContext context) {
    final locale = builtInLocaleOf(context);
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _label(chartDateLabel(dates.from, locale))),
        Expanded(
          child: _label(chartDateLabel(dates.to, locale), TextAlign.end),
        ),
      ],
    );
  }

  Widget _label(String text, [TextAlign? align]) => Text(
    text,
    maxLines: _maxDateLines,
    overflow: TextOverflow.ellipsis,
    textAlign: align,
    style: style,
  );
}
