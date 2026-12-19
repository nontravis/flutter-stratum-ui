import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const numberInputFixtureLabel = 'Quantity';

/// The words before the value the echo line shows.
const numberInputFixtureValuePrefix = 'Value:';

/// The number the field starts at.
const numberInputFixtureStart = 5;

/// The least and the most number the field takes.
const numberInputFixtureMin = 0;
const numberInputFixtureMax = 10;

/// Fixture for the number input: one field named `Quantity` that takes 0 to
/// 10 in steps of 1, and a line that echoes the number the app holds.
///
/// Each change the user types, steps with a chip, or steps with a key or a
/// screen-reader action updates the line `Value: <n>`.
class NumberInputFixture extends StatefulWidget {
  const NumberInputFixture({super.key});

  @override
  State<NumberInputFixture> createState() => _NumberInputFixtureState();
}

class _NumberInputFixtureState extends State<NumberInputFixture> {
  num _value = numberInputFixtureStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumNumberInput(
            label: numberInputFixtureLabel,
            value: _value,
            min: numberInputFixtureMin,
            max: numberInputFixtureMax,
            onChanged: (value) => setState(() => _value = value),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$numberInputFixtureValuePrefix $_value'),
          ),
        ],
      ),
    );
  }
}
