import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name of the toggle the app switches.
const toggleFixtureSwitchLabel = 'Dark mode';

/// The name of the toggle that holds the mixed value.
const toggleFixtureMixedLabel = 'Notifications';

/// The name of the toggle that is loading.
const toggleFixtureLoadingLabel = 'Auto save';

/// The words before the on or off the echo line shows.
const toggleFixtureSwitchPrefix = 'Dark mode is';

/// The words before the number of changes the loading toggle reported.
const toggleFixtureLoadingPrefix = 'Auto save changes:';

/// Fixture for the toggle: one toggle the app switches, one that holds the
/// mixed value, and one that is loading and on, each with its own name, plus
/// lines that echo what the app holds.
///
/// The first line reads `Dark mode is off` or `Dark mode is on`; the second
/// counts the changes the loading toggle reported, which stays `0`.
class ToggleFixture extends StatefulWidget {
  const ToggleFixture({super.key});

  @override
  State<ToggleFixture> createState() => _ToggleFixtureState();
}

class _ToggleFixtureState extends State<ToggleFixture> {
  bool _on = false;
  int _loadingChanges = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumToggle(
            value: _on,
            semanticLabel: toggleFixtureSwitchLabel,
            onChanged: (value) => setState(() => _on = value ?? false),
          ),
          const SizedBox(height: 16),
          StratumToggle(
            value: null,
            semanticLabel: toggleFixtureMixedLabel,
            onChanged: (value) {},
          ),
          const SizedBox(height: 16),
          StratumToggle(
            value: true,
            loading: true,
            semanticLabel: toggleFixtureLoadingLabel,
            onChanged: (value) => setState(() => _loadingChanges++),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _line(
              'control.toggle.switched',
              '$toggleFixtureSwitchPrefix ${_on ? 'on' : 'off'}',
            ),
          ),
          _line(
            'control.toggle.loading_changes',
            '$toggleFixtureLoadingPrefix $_loadingChanges',
          ),
        ],
      ),
    );
  }

  // The browser's ARIA snapshot joins adjacent text nodes into one line, so
  // each echo line carries its own identifier for the e2e leg to read it by.
  static Widget _line(String identifier, String text) =>
      Semantics(container: true, identifier: identifier, child: Text(text));
}
