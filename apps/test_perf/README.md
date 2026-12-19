# stratum_ui_test_perf

The frame-time benchmark of `flutter_stratum_ui`. It runs ABBA comparisons of the layout primitives against a frozen
baseline, in a macOS profile build.

- Run a comparison: `dart run tools/perf_abba.dart run --runs 12`, from this folder.
- Read the last report: `dart run tools/perf_abba.dart report`.
- Freeze a baseline: `dart run tools/perf_freeze.dart <commit> <path>...`.

Keep the app window visible until a run ends.
