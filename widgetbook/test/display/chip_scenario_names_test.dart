import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';

const _chipPages = [
  'Badge',
  'Tag',
  'Counter',
  'Status dot',
  'Status indicator',
];

void main() {
  // Widgetbook builds a node's path with `package:path`, whose join and split
  // follow the platform's style. In the browser that is the URL style, which
  // reads a name with a colon before any slash as a URL scheme and drops the
  // path above it, so the node opens the welcome page instead of its scene.
  group('a chip page scenario name opens by its path in the browser', () {
    for (final name in _chipPages) {
      test(name, () {
        final page = components.singleWhere(
          (component) => component.name == name,
        );
        final scenarios = [
          for (final story in page.stories)
            for (final scenario in story.scenarios) scenario.name,
        ];

        expect(scenarios, isNotEmpty);
        for (final scenario in scenarios) {
          expect(scenario, isNot(contains(':')), reason: scenario);
          expect(scenario, isNot(contains('/')), reason: scenario);
        }
      });
    }
  });
}
