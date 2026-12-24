import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

void _ignore() {}

/// Tracks leaks in the calling file's tests only and reports them when they
/// end; call it first in `main()`.
///
/// `LeakTesting.enable()` turns tracking on for the whole isolate, which holds
/// many test files when a runner bundles them, so other files stay ignored.
void trackLeaksInThisFile() {
  LeakTesting.enable();
  LeakTesting.settings = LeakTesting.settings.withIgnoredAll();
  setUpAll(() {
    // The font notifier lives as long as the process, and reports its creation
    // at its first listener, so give it that one before tracking starts.
    PatchedFontMetrics.changes
      ..addListener(_ignore)
      ..removeListener(_ignore);
    LeakTesting.settings = LeakTesting.settings.withTrackedAll();
  });
  tearDownAll(() async {
    LeakTesting.settings = LeakTesting.settings.withIgnoredAll();
    await maybeTearDownLeakTrackingForAll();
  });
}
