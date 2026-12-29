import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'loading_range_knob.dart';
import 'spinner_indeterminate_knobs.dart';

part 'spinner_indeterminate.stories.g.dart';
part 'spinner_indeterminate.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumSpinnerIndeterminate(size: WidgetSize.small);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55676-46613',
  ),
  usage: _$usage,
  dos: [
    'Put it inside a control that waits on its own work, such as a button '
        'while it submits.',
    'Report the busy state on the control that holds it.',
  ],
  donts: [
    'Use it alone for a wait the screen reader must hear; that takes '
        'StratumSpinner.',
    'Use it to lock the whole screen; that takes the planned full loading '
        'modal.',
  ],
  accessibility: [
    'The arc stays out of the semantics tree; the control that holds it '
        'announces the busy state.',
    'The arc shows a still quarter arc when motion is reduced.',
  ],
);

const meta = Meta(
  StratumSpinnerIndeterminate.new,
  argsType: SpinnerIndeterminateKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Spinner indeterminate',
  path: CatalogFolder.loading,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SpinnerIndeterminateKnobsArgs _knobs() => SpinnerIndeterminateKnobsArgs(
  customSize: presetKnob('customSize', spinnerCustomSizePresets),
  customStyle: presetKnob('customStyle', widgetStylePresets),
  metrics: presetKnob('metrics', spinnerMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SpinnerIndeterminateKnobsArgs _fixedKnobs() =>
    SpinnerIndeterminateKnobsArgs.fixed(
      customSize: spinnerCustomSizePresets.first,
      customStyle: widgetStylePresets.first,
      metrics: spinnerMetricsPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSpinnerIndeterminate _frameChild(
  BuildContext context,
  SpinnerIndeterminateKnobsArgs args,
) => const StratumSpinnerIndeterminate(size: WidgetSize.medium);

/// The arc at the medium size.
Widget _arc(BuildContext context) =>
    const StratumSpinnerIndeterminate(size: WidgetSize.medium);

/// The seven sizes the Figma spinner pages draw.
const _spinnerSizes = [
  WidgetSize.extraTiny,
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
  WidgetSize.extraHuge,
];

/// Every size of the set, plain then colored.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final colored in [false, true])
      VariantSection(
        title: colored ? 'Colored' : 'Plain',
        cells: [
          for (final size in _spinnerSizes)
            VariantCell(
              caption: size.name,
              child: StratumSpinnerIndeterminate(size: size, colored: colored),
            ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => args.fill
      ? StratumSpinnerIndeterminate.fill(
          customStyle: args.customStyle.build(context),
          metrics: args.metrics.build(context),
          themeMode: args.themeMode,
          colored: args.colored,
        )
      : switch (args.size) {
          // An empty size knob omits `size:`, so the arc keeps its own default.
          null => StratumSpinnerIndeterminate(
            customSize: args.customSize.build(context),
            customStyle: args.customStyle.build(context),
            metrics: args.metrics.build(context),
            themeMode: args.themeMode,
            colored: args.colored,
          ),
          final size => StratumSpinnerIndeterminate(
            size: size,
            customSize: args.customSize.build(context),
            customStyle: args.customStyle.build(context),
            metrics: args.metrics.build(context),
            themeMode: args.themeMode,
            colored: args.colored,
          ),
        },
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _arc),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _mailScenario = 'Email: sending a message';
const _shopScenario = 'Shopping: placing an order';
const _musicScenario = 'Music: connecting to a speaker';

const _mailSubject = SampleText(
  th: 'เรื่อง: นัดประชุมวันจันทร์',
  en: 'Subject: Monday meeting',
);
const _sending = SampleText(th: 'กำลังส่ง', en: 'Sending');
const _cartTotal = SampleText(
  th: 'ตะกร้า 3 ชิ้น ฿890',
  en: 'Cart: 3 items, ฿890',
);
const _placing = SampleText(th: 'กำลังสั่งซื้อ', en: 'Placing the order');
const _speakerName = SampleText(
  th: 'ลำโพงห้องนั่งเล่น',
  en: 'Living room speaker',
);
const _connecting = SampleText(
  th: 'กำลังเชื่อมต่อ',
  en: 'Connecting to the speaker',
);

/// A control that waits inside itself: the arc beside its [label].
Widget _waitingControl(BuildContext context, SampleText label) => RowLayout(
  gap: context.theme.space.sm,
  children: [
    const StratumSpinnerIndeterminate(size: WidgetSize.small),
    Flexible(child: Text(label.of(context))),
  ],
);

Widget _screen(BuildContext context, SampleText line, SampleText waiting) =>
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.md,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [Text(line.of(context)), _waitingControl(context, waiting)],
    );

Widget _mailScene(BuildContext context) =>
    _screen(context, _mailSubject, _sending);

Widget _shopScene(BuildContext context) =>
    _screen(context, _cartTotal, _placing);

Widget _musicScene(BuildContext context) =>
    _screen(context, _speakerName, _connecting);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _mailScenario, scene: _mailScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
