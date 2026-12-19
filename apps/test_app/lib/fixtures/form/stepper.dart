import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// What the stepper counts, which names its buttons and ends its value.
const stepperFixtureUnit = 'guests';

/// The words before the number the echo line shows.
const stepperFixtureValuePrefix = 'Guests:';

/// The number the stepper starts at.
const stepperFixtureStart = 2;

/// The least and the most number the stepper takes.
const stepperFixtureMin = 1;
const stepperFixtureMax = 10;

/// Fixture for the stepper: one stepper that counts `guests` from 1 to 10 in
/// steps of 1, and a line that echoes the number the app holds.
///
/// Each change the user makes with a button, a key, or a screen-reader action
/// updates the line `Guests: <n>`.
class StepperFixture extends StatefulWidget {
  const StepperFixture({super.key});

  @override
  State<StepperFixture> createState() => _StepperFixtureState();
}

class _StepperFixtureState extends State<StepperFixture> {
  num _value = stepperFixtureStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumStepper(
            unit: stepperFixtureUnit,
            value: _value,
            min: stepperFixtureMin,
            max: stepperFixtureMax,
            onChanged: (value) => setState(() => _value = value),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$stepperFixtureValuePrefix $_value'),
          ),
        ],
      ),
    );
  }
}
