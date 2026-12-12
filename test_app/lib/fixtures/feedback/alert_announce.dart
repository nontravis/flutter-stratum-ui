import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// How long the timed run waits before it shows the alert, so a screen
/// reader turned on after the click is ready for the announcement.
const alertFixtureStartDelay = Duration(seconds: 10);

/// Label of the button that shows the alert.
const alertFixtureShowLabel = 'Show alert';

/// Label of the button that shows the alert after [alertFixtureStartDelay].
const alertFixtureSequenceLabel = 'Run sequence';

/// The alert's title, as the screen reader speaks it.
const alertFixtureTitle = 'Sync stopped';

/// The alert's description, as the screen reader speaks it.
const alertFixtureDescription = 'The last sync did not finish.';

/// Fixture for an alert and the screen reader's announcement of it.
///
/// The alert draws [feedbackState], a warning by default. With [showAtStart]
/// true it is on the screen at the first build; otherwise `Show alert` adds it, and `Run sequence` adds it after
/// [alertFixtureStartDelay] for a screen reader that swallows a touch.
class AlertAnnounceFixture extends StatefulWidget {
  const AlertAnnounceFixture({
    this.showAtStart = false,
    this.feedbackState = FeedbackState.warning,
    super.key,
  });

  /// The kind the alert draws.
  final FeedbackState feedbackState;

  /// Whether the alert is on the screen at the first build.
  final bool showAtStart;

  @override
  State<AlertAnnounceFixture> createState() => _AlertAnnounceFixtureState();
}

class _AlertAnnounceFixtureState extends State<AlertAnnounceFixture> {
  late bool _shown = widget.showAtStart;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _show() => setState(() => _shown = true);

  void _runSequence() {
    _timer?.cancel();
    _timer = Timer(alertFixtureStartDelay, _show);
  }

  Widget _button(String label, VoidCallback onPressed) =>
      FilledButton(onPressed: onPressed, child: Text(label));

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      gap: 8,
      children: [
        _button(alertFixtureShowLabel, _show),
        _button(alertFixtureSequenceLabel, _runSequence),
        if (_shown)
          StratumAlert(
            feedbackState: widget.feedbackState,
            title: alertFixtureTitle,
            description: alertFixtureDescription,
          ),
      ],
    );
  }
}
