import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/web_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/story_set.dart' show fixedBox;
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'web_zoom_knobs.dart';

part 'web_zoom.stories.g.dart';
part 'web_zoom.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) =>
    StratumWebZoom(maxScale: 3, child: Image.asset('assets/sample_image.png'));

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Wrap the whole page of a web app that people should pinch or double '
        'tap to zoom.',
    'Set maxScale to at least minScale; the constructor asserts it.',
  ],
  donts: [
    'Expect zoom on Android, iOS, macOS, Windows, or Linux; the widget '
        'builds the child alone there.',
    'Nest it in another zoom or pan area; a pinch there cannot tell which '
        'one to zoom.',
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
  setup: fillingPlaygroundSetup,
  builder: (context, args) => StratumWebZoom(
    minScale: args.minScale,
    maxScale: args.maxScale,
    child:
        slotFor(context, args.child, name: _slotName) ??
        const SizedBox.shrink(),
  ),
);

/// The size of the zoom box of the Variants story, in px.
const _variantSize = (width: 320.0, height: 240.0);

/// The zoom in a box of its own size: it fills the space its parent gives it.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'zoom',
      cells: [
        VariantCell(
          caption: 'zoom area',
          child: fixedBox(
            width: _variantSize.width,
            height: _variantSize.height,
            child: const StratumWebZoom(child: StratumSlot(name: _slotName)),
          ),
        ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

/// The pinch needs two fingers, so a double tap offers the same zoom.
const _pinchAlternative = GestureAlternative(
  gesture: SampleText(th: 'ถ่างสองนิ้ว', en: 'Pinch'),
  alternative: SampleText(
    th: 'แตะสองครั้งบนจุดที่ไม่มีองค์ประกอบรับการแตะ เพื่อซูมเข้า และแตะสองครั้งอีกครั้งเพื่อซูมออก',
    en: 'double tap a spot no child takes to zoom in, and again to zoom out',
  ),
);

/// The browser owns the zoom keys; the widget handles none of them.
const _browserZoomAlternative = GestureAlternative(
  gesture: SampleText(th: 'ซูมของเบราว์เซอร์', en: 'Browser zoom'),
  alternative: SampleText(
    th: 'กด Ctrl/Cmd + = / − / 0',
    en: 'press Ctrl/Cmd + = / − / 0',
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) =>
        const StratumWebZoom(child: StratumSlot(name: _slotName)),
    gestureAlternatives: const [_pinchAlternative, _browserZoomAlternative],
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
    mainAxisSize: MainAxisSize.min,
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
    mainAxisSize: MainAxisSize.min,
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
      mainAxisSize: MainAxisSize.min,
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
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _homeScenario,
      scene: _homeScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _travelScenario,
      scene: _travelScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _lessonScenario,
      scene: _lessonScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
