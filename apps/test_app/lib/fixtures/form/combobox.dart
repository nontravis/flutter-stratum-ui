import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const comboboxFixtureLabel = 'City';

/// The text the field shows while it is empty.
const comboboxFixturePlaceholder = 'Search cities';

/// The words before the picked city the echo line shows.
const comboboxFixturePickedPrefix = 'Picked:';

/// The cities the list offers.
const comboboxFixtureCities = [
  'Amsterdam',
  'Athens',
  'Berlin',
  'Bern',
  'Bogota',
  'Boston',
];

/// Fixture for the combobox: one field named `City` that lists the cities
/// whose name holds the typed text, and a line that echoes the pick.
///
/// Picking a row, with a tap or with Enter on the highlighted one, updates
/// the line `Picked: <city>`; text the list lacks stays in the field and
/// leaves the line alone.
class ComboboxFixture extends StatefulWidget {
  const ComboboxFixture({super.key});

  @override
  State<ComboboxFixture> createState() => _ComboboxFixtureState();
}

class _ComboboxFixtureState extends State<ComboboxFixture> {
  String? _city;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumCombobox<String>(
            label: comboboxFixtureLabel,
            placeholder: comboboxFixturePlaceholder,
            value: _city,
            optionsBuilder: (query) => [
              for (final city in comboboxFixtureCities)
                if (city.toLowerCase().contains(query.toLowerCase())) city,
            ],
            onSelected: (city) => setState(() => _city = city),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$comboboxFixturePickedPrefix ${_city ?? '-'}'),
          ),
        ],
      ),
    );
  }
}
