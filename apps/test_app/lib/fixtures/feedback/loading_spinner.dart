import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import 'loading_host.dart';

/// Fixture for the spinner's announcements: a progress spinner that shows on
/// `Start work`, then follows the host's outcome and value, with no label or
/// message of its own.
class LoadingSpinnerFixture extends StatelessWidget {
  const LoadingSpinnerFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadingFixtureHost(
      builder: (context, feedbackState, value) => StratumSpinner(
        type: StratumSpinnerType.progress,
        value: value,
        feedbackState: feedbackState,
      ),
    );
  }
}
