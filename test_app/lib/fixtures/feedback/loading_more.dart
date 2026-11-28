import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'loading_host.dart';

/// Fixture for the loading more row: it shows on `Start work` and reads its
/// built-in label.
class LoadingMoreFixture extends StatelessWidget {
  const LoadingMoreFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadingFixtureHost(
      hasOutcome: false,
      builder: (context, feedbackState, value) => const StratumLoadingMore(),
    );
  }
}
