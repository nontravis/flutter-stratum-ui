import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// How long the timed run waits before it opens the alert, so a screen reader
/// turned on after the click is ready when the dialog opens.
const alertModalFixtureStartDelay = Duration(seconds: 10);

/// Label of the button that opens the alert.
const alertModalFixtureOpenLabel = 'Open alert';

/// Label of the button that opens the alert after [alertModalFixtureStartDelay].
const alertModalFixtureSequenceLabel = 'Run sequence';

/// The alert's title, as the screen reader speaks it.
const alertModalFixtureTitle = 'Delete this file?';

/// The alert's description, as the screen reader speaks it.
const alertModalFixtureDescription = 'You cannot undo this.';

/// Fixture for an alert modal's name and role in the OS accessibility tree and
/// its screen reader.
///
/// `Open alert` opens a `StratumAlertModal` with `showCenterModal`, and
/// `Run sequence` opens it after [alertModalFixtureStartDelay] for a screen
/// reader that swallows a touch.
class AlertModalFixture extends StatefulWidget {
  const AlertModalFixture({super.key});

  @override
  State<AlertModalFixture> createState() => _AlertModalFixtureState();
}

class _AlertModalFixtureState extends State<AlertModalFixture> {
  // MARK: - Properties

  Timer? _timer;

  // MARK: - Lifecycle

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      gap: 8,
      children: [
        _button(alertModalFixtureOpenLabel, _open),
        _button(alertModalFixtureSequenceLabel, _runSequence),
      ],
    );
  }

  // MARK: - Private Methods

  Widget _button(String label, VoidCallback onPressed) =>
      FilledButton(onPressed: onPressed, child: Text(label));

  void _runSequence() {
    _timer?.cancel();
    _timer = Timer(alertModalFixtureStartDelay, _open);
  }

  void _open() {
    unawaited(
      showCenterModal<void>(
        context,
        builder: (modalContext) => StratumAlertModal(
          title: alertModalFixtureTitle,
          description: alertModalFixtureDescription,
          primaryButton: StratumButton(
            label: 'Delete',
            onPressed: () => Navigator.of(modalContext).pop(),
          ),
          secondaryButton: StratumButton(
            label: 'Keep',
            onPressed: () => Navigator.of(modalContext).pop(),
          ),
        ),
      ),
    );
  }
}
