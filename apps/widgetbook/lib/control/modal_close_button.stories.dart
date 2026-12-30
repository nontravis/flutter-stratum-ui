import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'modal_close_button_knobs.dart';

part 'modal_close_button.stories.g.dart';
part 'modal_close_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumModalCloseButton(semanticLabel: 'Close settings', onPressed: () {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56460-31033',
  ),
  usage: _$usage,
  dos: [
    'Name the dialog, such as "Close settings", when dialogs can stack: no '
        'text shows, so the name is all a screen reader hears.',
    'Place it in the dialog header corner, where the dialog always shows it.',
    'Show the ESC hint only where Escape closes the dialog; the dialog owns '
        'that key.',
  ],
  donts: [
    'Use it on a bottom sheet or an overlay with no header; those take the '
        'CloseButton.',
    'Use it to return to a previous step; that takes the BackButton.',
    'Show a close control on a dialog that must force a decision.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states; it never '
        'reads the ESC text.',
    'A pointer rest, keyboard focus, or a long press shows the name as a '
        'tooltip, even while disabled; a set tooltip text replaces it and '
        'reads after the name, and an empty one shows none.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button. The dialog it sits in owns Escape, and '
        'while the tooltip shows the first Escape closes only the tooltip.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph and the ESC text keep their size at any text scale.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(
  StratumModalCloseButton.new,
  argsType: ModalCloseButtonKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Modal close button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma ModalCloseButton set draws.
const _modalSizes = [WidgetSize.small, WidgetSize.medium];

/// The states the Figma set draws, each with the label beside it.
const _modalStates = <(String, FullWidgetState)>[
  ('normal', FullWidgetState.normal),
  ('hovered', FullWidgetState.hovered),
  ('pressed', FullWidgetState.pressed),
];

const _closeSettings = SampleText(th: 'ปิดการตั้งค่า', en: 'Close settings');
const _closeSizeGuide = SampleText(th: 'ปิดตารางไซซ์', en: 'Close size guide');
const _closePayment = SampleText(
  th: 'ปิดการยืนยันการชำระเงิน',
  en: 'Close payment confirmation',
);

final _escLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Esc', (context) => 'Esc'),
];

const _tooltipDetail = SampleText(
  th: 'ปิดกล่องการตั้งค่า',
  en: 'Close the settings dialog',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
ModalCloseButtonKnobsArgs _knobs() => ModalCloseButtonKnobsArgs(
  escLabel: presetKnob('escLabel', _escLabels),
  tooltip: presetKnob('tooltip', _tooltips),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _modalSizes),
  customSize: presetKnob('customSize', modalCloseButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', modalCloseButtonCustomStylePresets),
  metrics: presetKnob('metrics', modalCloseButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ModalCloseButtonKnobsArgs _fixedKnobs() => ModalCloseButtonKnobsArgs.fixed(
  escLabel: _escLabels.first,
  tooltip: _tooltips.first,
  customSize: modalCloseButtonCustomSizePresets.first,
  customStyle: modalCloseButtonCustomStylePresets.first,
  metrics: modalCloseButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumModalCloseButton _frameChild(
  BuildContext context,
  ModalCloseButtonKnobsArgs args,
) => const StratumModalCloseButton(semanticLabel: 'Close settings');

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumModalCloseButton(
  semanticLabel: _closeSettings.of(context),
  onPressed: () {},
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'วางตัวชี้', en: 'Hovered'),
    cue: const SampleText(
      th: 'ไอคอนเข้มขึ้นบนพื้นสีอ่อน',
      en: 'The darker glyph on the light fill',
    ),
    build: (context) => StratumModalCloseButton(
      semanticLabel: _closeSettings.of(context),
      state: FullWidgetState.hovered,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumModalCloseButton(
      semanticLabel: _closeSettings.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => StratumModalCloseButton(
    semanticLabel: _closeSettings.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// Both sizes in the states the Figma set draws, one section per size. The
/// glyph is the host platform's: the X on iOS and Android, ESC elsewhere.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final size in _modalSizes)
      VariantSection(
        title: size.name,
        cells: [
          for (final (name, state) in _modalStates)
            VariantCell(
              caption: name,
              child: StratumModalCloseButton(
                semanticLabel: _closeSettings.of(context),
                size: size,
                state: state,
                onPressed: () {},
              ),
            ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumModalCloseButton(
    semanticLabel: args.semanticLabel,
    escLabel: args.escLabel.build(context),
    tooltip: args.tooltip.build(context),
    showEscHint: args.showEscHint,
    size: args.size,
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _settingsScenario = 'Settings - closing a preferences dialog';
const _sizeGuideScenario = 'Shopping - closing a size guide';
const _paymentScenario = 'Banking - closing a payment confirmation';

const _settingsTitle = SampleText(th: 'การตั้งค่า', en: 'Preferences');
const _settingsBody = SampleText(
  th: 'ภาษา การแจ้งเตือน และธีม',
  en: 'Language, notifications, and theme',
);
const _sizeGuideTitle = SampleText(th: 'ตารางไซซ์', en: 'Size guide');
const _sizeGuideBody = SampleText(
  th: 'วัดรอบอกและรอบเอวก่อนเลือกไซซ์',
  en: 'Measure your chest and waist before you pick',
);
const _paymentTitle = SampleText(
  th: 'ยืนยันการชำระเงิน',
  en: 'Confirm payment',
);
const _paymentBody = SampleText(
  th: 'ชำระ ฿1,200 ให้สมชาย ใจดี',
  en: 'Pay ฿1,200 to Somchai Jaidee',
);

/// A dialog header: its [title] and [subtitle] beside the close button.
Widget _dialogHeader(
  BuildContext context, {
  required SampleText title,
  required SampleText subtitle,
  required SampleText label,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Expanded(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.xs2,
        children: [Text(title.of(context)), Text(subtitle.of(context))],
      ),
    ),
    StratumModalCloseButton(semanticLabel: label.of(context), onPressed: () {}),
  ],
);

Widget _settingsScene(BuildContext context) => _dialogHeader(
  context,
  title: _settingsTitle,
  subtitle: _settingsBody,
  label: _closeSettings,
);

Widget _sizeGuideScene(BuildContext context) => _dialogHeader(
  context,
  title: _sizeGuideTitle,
  subtitle: _sizeGuideBody,
  label: _closeSizeGuide,
);

Widget _paymentScene(BuildContext context) => _dialogHeader(
  context,
  title: _paymentTitle,
  subtitle: _paymentBody,
  label: _closePayment,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _settingsScenario, scene: _settingsScene),
    ExampleScenario(name: _sizeGuideScenario, scene: _sizeGuideScene),
    ExampleScenario(name: _paymentScenario, scene: _paymentScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
