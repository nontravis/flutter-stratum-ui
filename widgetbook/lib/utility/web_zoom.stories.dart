import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/example_scenario.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../shell/catalog_section.dart';
import 'web_zoom_knobs.dart';

part 'web_zoom.stories.g.dart';

const _docs = CatalogDocs(
  figma: null,
  usage: '''
StratumWebZoom(
  maxScale: 3,
  child: Image.asset('assets/map.png'),
)''',
  dos: [
    'Wrap the whole page of a web app that people should pinch to zoom.',
    'Set maxScale to at least minScale; the constructor asserts it.',
  ],
  donts: [
    'Expect zoom on Android, iOS, macOS, Windows, or Linux; the widget '
        'builds the child alone there.',
    'Nest it in another zoom or pan area.',
  ],
  accessibility: [
    'It adds no semantics; the child keeps its own.',
    'Zoom eases at once under reduced motion.',
  ],
);

const meta = Meta(StratumWebZoom.new, argsType: WebZoomKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Web zoom',
  path: CatalogSection.utility.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The slot every story but the example puts inside the zoom.
const _slotName = 'content';

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
WebZoomKnobsArgs _fixedKnobs() => WebZoomKnobsArgs.fixed();

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumWebZoom _frameChild(BuildContext context, WebZoomKnobsArgs args) =>
    const StratumWebZoom(child: StratumSlot(name: _slotName));

final $Playground = _Story(
  args: WebZoomKnobsArgs(),
  builder: (context, args) => StratumWebZoom(
    minScale: args.minScale,
    maxScale: args.maxScale,
    child:
        slotFor(context, args.child, name: _slotName) ??
        const SizedBox.shrink(),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => const StratumWebZoom(child: StratumSlot(name: _slotName)),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) =>
        const StratumWebZoom(child: StratumSlot(name: _slotName)),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _homeScenario = 'Real estate: zoom into the floor plan';
const _travelScenario = 'Travel: zoom the airport terminal map';
const _lessonScenario = 'Education: zoom a diagram in a lesson';

const _floorPlanTitle = SampleText(
  th: 'ผังห้อง 2 ห้องนอน',
  en: '2-bedroom plan',
);
const _floorPlanHint = SampleText(
  th: 'ซูมดูขนาดห้องแต่ละห้อง',
  en: 'Zoom in to see each room',
);

const _terminalTitle = SampleText(
  th: 'แผนผังอาคารผู้โดยสาร',
  en: 'Terminal map',
);
const _gates = [
  SampleText(th: 'ประตู A1', en: 'Gate A1'),
  SampleText(th: 'ประตู A2', en: 'Gate A2'),
  SampleText(th: 'ประตู B7', en: 'Gate B7'),
];

const _lessonTitle = SampleText(th: 'วงจรของน้ำ', en: 'The water cycle');
const _lessonText = SampleText(
  th: 'น้ำระเหยจากทะเล รวมตัวเป็นเมฆ แล้วตกลงมาเป็นฝน',
  en: 'Water evaporates from the sea, forms clouds, and falls as rain.',
);

Widget _homeScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      Text(_floorPlanTitle.of(context)),
      Text(_floorPlanHint.of(context)),
      const StratumWebZoom(
        maxScale: 3,
        child: StratumSlot(name: 'floor plan', width: 320, height: 240),
      ),
    ],
  );
}

Widget _travelScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      Text(_terminalTitle.of(context)),
      StratumWebZoom(
        maxScale: 4,
        child: ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: space.sm,
          children: [
            const StratumSlot(name: 'terminal map', width: 320, height: 200),
            WrapLayout(
              gap: space.sm,
              runGap: space.xs,
              children: [for (final gate in _gates) Text(gate.of(context))],
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _lessonScene(BuildContext context) {
  final space = context.theme.space;
  return StratumWebZoom(
    maxScale: 3,
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(space.md)),
      children: [
        Text(_lessonTitle.of(context)),
        Text(_lessonText.of(context)),
        const StratumSlot(name: 'water cycle diagram', height: 200),
      ],
    ),
  );
}

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _homeScenario, scene: _homeScene),
    ExampleScenario(name: _travelScenario, scene: _travelScene),
    ExampleScenario(name: _lessonScenario, scene: _lessonScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
