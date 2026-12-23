import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the first field carries; it shows its digits.
const pinInputFixtureLabel = 'Code';

/// The name the second field carries; it hides its digits.
const pinInputFixtureSecureLabel = 'PIN';

/// The message the failed check shows under the first field.
const pinInputFixtureError = 'That code has expired';

/// The name of the button that runs the check.
const pinInputFixtureAction = 'Check';

/// The words before the code the completion line shows.
const pinInputFixtureCompletedPrefix = 'Completed:';

/// Fixture for the pin input: a six-digit field named `Code` that shows its
/// digits, a second one named `PIN` that hides them, and a button whose check
/// always fails.
///
/// Filling the first field updates the line `Completed: <code>`. Pressing
/// `Check` sets the error `That code has expired` on the first field.
class PinInputFixture extends StatefulWidget {
  const PinInputFixture({super.key});

  @override
  State<PinInputFixture> createState() => _PinInputFixtureState();
}

class _PinInputFixtureState extends State<PinInputFixture> {
  String _completed = '-';
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumPinInput(
            semanticLabel: pinInputFixtureLabel,
            secure: false,
            errorText: _failed ? pinInputFixtureError : null,
            onCompleted: (code) => setState(() => _completed = code),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$pinInputFixtureCompletedPrefix $_completed'),
          ),
          const StratumPinInput(semanticLabel: pinInputFixtureSecureLabel),
          Semantics(
            button: true,
            label: pinInputFixtureAction,
            excludeSemantics: true,
            onTap: () => setState(() => _failed = true),
            child: GestureDetector(
              onTap: () => setState(() => _failed = true),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(pinInputFixtureAction),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
