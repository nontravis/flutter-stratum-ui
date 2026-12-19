import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'loading_host.dart';

/// The bar a [LoadingBarFixture] draws.
enum LoadingBarKind { progress, indeterminate, segmented, buffering }

const _segmentCount = 10;

/// Fixture for a loading bar's announcements: the chosen bar shows on
/// `Start work`, then follows the host's outcome and value, with no label or
/// message of its own.
class LoadingBarFixture extends StatelessWidget {
  const LoadingBarFixture({this.kind = LoadingBarKind.progress, super.key});

  final LoadingBarKind kind;

  @override
  Widget build(BuildContext context) {
    return LoadingFixtureHost(
      builder: (context, feedbackState, value) => switch (kind) {
        LoadingBarKind.progress => StratumProgressBar(
          value: value,
          feedbackState: feedbackState,
        ),
        LoadingBarKind.indeterminate => StratumIndeterminateProgressBar(
          feedbackState: feedbackState,
        ),
        LoadingBarKind.segmented => StratumSegmentedBar(
          segmentCount: _segmentCount,
          completedCount: (value * _segmentCount).round(),
          feedbackState: feedbackState,
        ),
        LoadingBarKind.buffering => StratumBufferingBar(
          value: value,
          feedbackState: feedbackState,
        ),
      },
    );
  }
}
