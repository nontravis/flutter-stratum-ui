# stratum_ui_test_perf

The frame-time benchmark of `flutter_stratum_ui`. It runs ABBA comparisons of the layout primitives against a frozen
baseline, in a macOS profile build.

- Run a comparison: `dart run tools/perf_abba.dart run --runs 12`, from this folder.
- Read the last report: `dart run tools/perf_abba.dart report`.
- Freeze a baseline: `dart run tools/perf_freeze.dart <commit> <path>...`.

Keep the app window visible until a run ends.

## Trace one budget scene

A budget scene is held against the 8.3 ms frame budget alone, with no baseline. From this folder, with the scene's
name in `PERF_SCENES`:

1. `flutter build macos --profile --target=integration_test/layout_perf_test.dart --dart-define=PERF_SCENES=S15-chart-read --dart-define=PERF_RUNS=10`
2. `flutter drive --profile --endless-trace-buffer -d macos --driver=test_driver/perf_driver.dart --target=integration_test/layout_perf_test.dart --use-application-binary=build/macos/Build/Products/Profile/stratum_ui_test_perf.app`

Each trace prints a `PERF_SUMMARY` line with its `p99Build` and `p99Raster` in ms.
