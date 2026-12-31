import 'package:flutter/widgets.dart';

import '../callback_report.dart';
import 'catalog_usage.dart';

/// Shows under a live Docs sample which function of its code ran, for a
/// function the code names and does not show.
///
/// It holds no state of its own: with the page closed, [report] does nothing.
class UsageReport {
  UsageReport();

  final _sampleKey = GlobalKey();

  /// [usages] with its one live sample drawn above the report.
  List<CatalogUsage> around(List<CatalogUsage> usages) {
    assert(
      usages.whereType<ShowUsage>().length == 1,
      'A UsageReport takes a page with one live sample.',
    );
    return [
      for (final usage in usages)
        if (usage is ShowUsage) _reported(usage) else usage,
    ];
  }

  ShowUsage _reported(ShowUsage usage) => ShowUsage(
    code: usage.code,
    caption: usage.caption,
    fill: usage.fill,
    build: (_) => CallbackReport(
      // The report stretches its child, which a sample must not follow.
      child: Center(
        key: _sampleKey,
        child: Builder(builder: usage.build),
      ),
    ),
  );

  /// Shows `'$name called'` under the open sample.
  void report(String name) {
    final sample = _sampleKey.currentContext;
    if (sample != null) CallbackReport.report(sample, name);
  }
}
