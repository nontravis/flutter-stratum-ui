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

/// Label of the button whose alert loads, then shows the failed text.
const alertModalFixtureFailLabel = 'Fail after loading';

/// Label of the button whose alert loads, then keeps its text.
const alertModalFixtureSameTextLabel = 'Finish with the same text';

/// The title the alert shows once its action failed.
const alertModalFixtureFailedTitle = 'Could not delete the file';

/// The description the alert shows once its action failed.
const alertModalFixtureFailedDescription =
    'Check your connection, then try again.';

/// How long a timed alert stays idle, so a screen reader reads it through.
const alertModalFixtureReadTime = Duration(seconds: 8);

/// How long a timed alert stays loading.
const alertModalFixtureLoadingTime = Duration(seconds: 5);

/// Fixture for an alert modal's name and role in the OS accessibility tree and
/// its screen reader.
///
/// `Open alert` opens a `StratumAlertModal` with `showCenterModal`, and
/// `Run sequence` opens it after [alertModalFixtureStartDelay] for a screen
/// reader that swallows a touch. `Fail after loading` and
/// `Finish with the same text` wait the same delay, open it, turn loading on
/// after [alertModalFixtureReadTime], and off after
/// [alertModalFixtureLoadingTime], with and without a new text.
class AlertModalFixture extends StatefulWidget {
  const AlertModalFixture({super.key});

  @override
  State<AlertModalFixture> createState() => _AlertModalFixtureState();
}

class _AlertModalFixtureState extends State<AlertModalFixture> {
  // MARK: - Properties

  Timer? _timer;
  final ValueNotifier<bool> _loading = ValueNotifier(false);
  final ValueNotifier<bool> _failed = ValueNotifier(false);

  // MARK: - Lifecycle

  @override
  void dispose() {
    _timer?.cancel();
    _loading.dispose();
    _failed.dispose();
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
        _button(alertModalFixtureFailLabel, () => _runAction(fails: true)),
        _button(alertModalFixtureSameTextLabel, () => _runAction(fails: false)),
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

  /// Opens the alert, then loads and ends as an action that [fails] or not.
  void _runAction({required bool fails}) {
    _timer?.cancel();
    _timer = Timer(alertModalFixtureStartDelay, () {
      _open();
      _timer = Timer(alertModalFixtureReadTime, () {
        _loading.value = true;
        _timer = Timer(alertModalFixtureLoadingTime, () {
          _failed.value = fails;
          _loading.value = false;
        });
      });
    });
  }

  void _open() {
    _loading.value = false;
    _failed.value = false;
    unawaited(
      showCenterModal<void>(
        context,
        builder: (modalContext) => ListenableBuilder(
          listenable: Listenable.merge([_loading, _failed]),
          builder: (_, _) => StratumAlertModal(
            title: _failed.value
                ? alertModalFixtureFailedTitle
                : alertModalFixtureTitle,
            description: _failed.value
                ? alertModalFixtureFailedDescription
                : alertModalFixtureDescription,
            loading: _loading.value,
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
      ),
    );
  }
}
