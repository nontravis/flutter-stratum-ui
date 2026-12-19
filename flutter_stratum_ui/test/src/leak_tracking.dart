import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

/// Tracks leaks in the calling file's tests only and reports them when they
/// end; call it first in `main()`.
///
/// `LeakTesting.enable()` turns tracking on for the whole isolate, which holds
/// many test files when a runner bundles them, so other files stay ignored.
void trackLeaksInThisFile() {
  LeakTesting.enable();
  LeakTesting.settings = LeakTesting.settings.withIgnoredAll();
  setUpAll(() => LeakTesting.settings = LeakTesting.settings.withTrackedAll());
  tearDownAll(() async {
    LeakTesting.settings = LeakTesting.settings.withIgnoredAll();
    await maybeTearDownLeakTrackingForAll();
  });
}
