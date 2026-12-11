import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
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
import 'button_knobs.dart';
import 'split_button_knobs.dart';

part 'split_button.stories.g.dart';
part 'split_button.stories.usage.g.dart';

/// The callback the shown usage code passes for the main action; it saves
/// nothing.
void saveDocument() {}

/// The callback the shown usage code passes for the caret; the app opens its
/// own menu here.
void showSaveOptions() {}

@UsageExample.show()
Widget _example(BuildContext context) => StratumSplitButton(
  label: 'Save',
  menuLabel: 'More save options',
  onPressed: saveDocument,
  onMenuPressed: showSaveOptions,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55492-38186',
  ),
  usage: _$usage,
  dos: [
    'Name the main action in the label, such as "Save", and let the caret '
        'lead to its alternatives.',
    'Label the caret after the main action, such as "More save options", so a '
        'screen reader does not read an unnamed button.',
    'Open your own menu from onMenuPressed: the package draws none.',
    'Let the label wrap: give the button a tight width or a larger text '
        'scale and both parts grow taller. In a width too narrow for the '
        'caret\'s tap target and the longest word, the label shows one line '
        'with an ellipsis.',
    'Check the caret\'s own hovered and pressed look in the Playground by '
        'hovering or pressing it: the state knob forces the main part only, '
        'so the Variants story draws the main part\'s hovered and pressed '
        'frames.',
  ],
  donts: [
    'Use it when the action has no alternatives; that takes the Button.',
    'Put the only way to a function behind the caret: the main action stays '
        'one tap away.',
    'Rely on the ellipsis a tight width puts on the label; rewrite a longer '
        'label instead.',
  ],
  accessibility: [
    'A screen reader meets two button nodes: the main part, named by the '
        'semantic label or the label, then the badge text; and the caret, '
        'named by the menu label.',
    'Tab reaches the main part, then the caret; Enter and Space run the '
        'focused part, and Down Arrow on the caret opens the menu.',
    'A part with no callback takes no Tab stop and reads as no button; the '
        'other part is unaffected.',
    'The target of each part grows to the platform minimum around its drawn '
        'size, and the label scales and wraps with the text size.',
    'While loading, the button keeps its size and both Tab stops but runs '
        'nothing; one spinner or bar spans the whole button, and a screen '
        'reader reads the loading label, or the percent once progress shows.',
    'The hover and press change jumps when motion is reduced, and the '
        'spinner stops on a still frame.',
  ],
);

const meta = Meta(StratumSplitButton.new, argsType: SplitButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Split button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The sizes the Figma SplitButton set draws; the button has no other step.
const _buttonSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

const _saveLabel = SampleText(th: 'บันทึก', en: 'Save');
const _menuLabel = SampleText(
  th: 'ตัวเลือกการบันทึกเพิ่มเติม',
  en: 'More save options',
);
const _savingLabel = SampleText(th: 'กำลังบันทึก', en: 'Saving');
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Saving', (context) => _savingLabel.of(context)),
];

final _customStyles = <Preset<StratumSplitButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Taller',
    (context) => const StratumSplitButtonCustomStyle(height: 64, iconSide: 28),
  ),
  Preset(
    'Square corners',
    (context) =>
        const StratumSplitButtonCustomStyle(borderRadius: BorderRadius.zero),
  ),
  Preset(
    'Brand colors',
    (context) => StratumSplitButtonCustomStyle(
      background: context.theme.color.background.subtle.brand,
      foreground: context.theme.color.text.color.brand,
      borderColor: context.theme.color.border.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
SplitButtonKnobsArgs _knobs() => SplitButtonKnobsArgs(
  leadingIcon: presetKnob('leadingIcon', buttonIconPresets),
  trailingIcon: presetKnob('trailingIcon', buttonIconPresets),
  badgeText: presetKnob('badgeText', buttonBadgePresets),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _buttonSizes),
  customWidth: presetKnob('customWidth', splitButtonCustomWidthPresets),
  customHeight: presetKnob('customHeight', splitButtonCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  progress: NullableDoubleArg(
    null,
    name: 'progress',
    style: const SliderDoubleArgStyle(min: 0, max: 1, divisions: 100),
  ),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', splitButtonMetricsPresets),
  spinnerMetrics: presetKnob('spinnerMetrics', buttonSpinnerMetricsPresets),
  progressBarMetrics: presetKnob('progressBarMetrics', buttonBarMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SplitButtonKnobsArgs _fixedKnobs() => SplitButtonKnobsArgs.fixed(
  leadingIcon: buttonIconPresets.first,
  trailingIcon: buttonIconPresets.first,
  badgeText: buttonBadgePresets.first,
  loadingLabel: _loadingLabels.first,
  customStyle: _customStyles.first,
  customWidth: splitButtonCustomWidthPresets.first,
  customHeight: splitButtonCustomHeightPresets.first,
  metrics: splitButtonMetricsPresets.first,
  spinnerMetrics: buttonSpinnerMetricsPresets.first,
  progressBarMetrics: buttonBarMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSplitButton _frameChild(
  BuildContext context,
  SplitButtonKnobsArgs args,
) => const StratumSplitButton(label: 'Save', menuLabel: 'More save options');

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumSplitButton(
  label: _saveLabel.of(context),
  menuLabel: _menuLabel.of(context),
  onPressed: () {},
  onMenuPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ข้อความและสิ่งที่จะถูกลบ',
      en: 'The label and the object it removes',
    ),
    build: (context) => StratumSplitButton(
      label: const SampleText(
        th: 'ลบความคิดเห็น',
        en: 'Delete comment',
      ).of(context),
      menuLabel: const SampleText(
        th: 'ตัวเลือกการลบเพิ่มเติม',
        en: 'More delete options',
      ).of(context),
      style: StratumButtonStyle.destructive,
      onPressed: () {},
      onMenuPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumSplitButton(
      label: _saveLabel.of(context),
      menuLabel: _menuLabel.of(context),
      disabled: true,
      onPressed: () {},
      onMenuPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'รูปวงหมุนแทนข้อความ',
      en: 'The spinner shape in place of the label',
    ),
    build: (context) => StratumSplitButton(
      label: _saveLabel.of(context),
      menuLabel: _menuLabel.of(context),
      loading: true,
      onPressed: () {},
      onMenuPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ความคืบหน้า', en: 'Progress'),
    cue: const SampleText(th: 'ความยาวของแถบ 40%', en: 'The bar filled to 40%'),
    build: (context) => StratumSplitButton(
      label: _saveLabel.of(context),
      menuLabel: _menuLabel.of(context),
      loading: true,
      progress: 0.4,
      onPressed: () {},
      onMenuPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่มหลัก',
    en: 'Rest the pointer on the main part',
  ),
  build: (context, triggered) => StratumSplitButton(
    label: _saveLabel.of(context),
    menuLabel: _menuLabel.of(context),
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
    onMenuPressed: () {},
  ),
);

/// One state a Variants row draws, with the label beside each.
class _VariantState {
  const _VariantState(
    this.name, {
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.loading = false,
    this.progress,
  });

  final String name;
  final FullWidgetState state;
  final bool disabled;
  final bool loading;
  final double? progress;
}

const _variantStates = <_VariantState>[
  _VariantState('normal'),
  _VariantState('hovered', state: FullWidgetState.hovered),
  _VariantState('pressed', state: FullWidgetState.pressed),
  _VariantState('disabled', disabled: true),
  _VariantState('loading', loading: true),
  _VariantState('progress', loading: true, progress: 0.4),
];

/// Every style at every size and state, one section per style and state, then
/// one section per style that shows each optional part at the large size.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumButtonStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _buttonSizes)
              VariantCell(
                caption: size.name,
                child: StratumSplitButton(
                  label: _saveLabel.of(context),
                  menuLabel: _menuLabel.of(context),
                  style: style,
                  size: size,
                  state: variant.state,
                  disabled: variant.disabled,
                  loading: variant.loading,
                  progress: variant.progress,
                  onPressed: () {},
                  onMenuPressed: () {},
                ),
              ),
          ],
        ),
    for (final style in StratumButtonStyle.values)
      VariantSection(
        title: '${style.name} parts',
        cells: [
          VariantCell(
            caption: 'leading icon',
            child: StratumSplitButton(
              label: _saveLabel.of(context),
              menuLabel: _menuLabel.of(context),
              style: style,
              size: WidgetSize.large,
              leadingIcon: PhosphorIconsRegular.check,
              onPressed: () {},
              onMenuPressed: () {},
            ),
          ),
          VariantCell(
            caption: 'trailing icon',
            child: StratumSplitButton(
              label: _saveLabel.of(context),
              menuLabel: _menuLabel.of(context),
              style: style,
              size: WidgetSize.large,
              trailingIcon: PhosphorIconsRegular.arrowRight,
              onPressed: () {},
              onMenuPressed: () {},
            ),
          ),
          VariantCell(
            caption: 'badge',
            child: StratumSplitButton(
              label: _saveLabel.of(context),
              menuLabel: _menuLabel.of(context),
              style: style,
              size: WidgetSize.large,
              badgeText: '233',
              onPressed: () {},
              onMenuPressed: () {},
            ),
          ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSplitButton(
    label: args.label,
    menuLabel: args.menuLabel,
    semanticLabel: args.semanticLabel,
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    leadingIcon: args.leadingIcon.build(context),
    trailingIcon: args.trailingIcon.build(context),
    badgeText: args.badgeText.build(context),
    state: args.state,
    disabled: args.disabled,
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    progress: args.progress,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    onMenuPressed: reportCallback(context, 'onMenuPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    spinnerMetrics: args.spinnerMetrics.build(context),
    progressBarMetrics: args.progressBarMetrics.build(context),
  ),
);

/// Every style at every size and state. The hovered and pressed rows force the
/// main part; the caret's hovered and pressed looks show by hovering or
/// pressing the caret in the Playground.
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

const _editorScenario = 'Document editor: saving a draft';
const _mailScenario = 'Email: sending a message';
const _storageScenario = 'File storage: uploading files';

const _draftTitle = SampleText(th: 'รายงานประจำไตรมาส', en: 'Quarterly report');
const _draftNote = SampleText(
  th: 'แก้ไขล่าสุดเมื่อสองนาทีที่แล้ว',
  en: 'Last edited two minutes ago',
);
const _save = SampleText(th: 'บันทึก', en: 'Save');
const _saveOptions = SampleText(
  th: 'ตัวเลือกการบันทึกเพิ่มเติม',
  en: 'More save options',
);
const _share = SampleText(th: 'แชร์', en: 'Share');
const _mailSubject = SampleText(th: 'นัดประชุมวันศุกร์', en: 'Friday meeting');
const _send = SampleText(th: 'ส่ง', en: 'Send');
const _sendOptions = SampleText(
  th: 'ตัวเลือกการส่งเพิ่มเติม',
  en: 'More send options',
);
const _discard = SampleText(th: 'ทิ้งฉบับร่าง', en: 'Discard draft');
const _folder = SampleText(th: 'โฟลเดอร์ภาพถ่าย', en: 'Photos folder');
const _upload = SampleText(th: 'อัปโหลด', en: 'Upload');
const _uploadOptions = SampleText(
  th: 'ตัวเลือกการอัปโหลดเพิ่มเติม',
  en: 'More upload options',
);

Widget _editorScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_draftTitle.of(context)),
    Text(_draftNote.of(context)),
    WrapLayout(
      gap: context.theme.space.xs,
      runGap: context.theme.space.xs,
      children: [
        StratumSplitButton(
          label: _save.of(context),
          menuLabel: _saveOptions.of(context),
          leadingIcon: PhosphorIconsRegular.check,
          onPressed: () {},
          onMenuPressed: () {},
        ),
        StratumSplitButton(
          label: _share.of(context),
          menuLabel: _saveOptions.of(context),
          style: StratumButtonStyle.outline,
          badgeText: '2',
          onPressed: () {},
          onMenuPressed: () {},
        ),
      ],
    ),
  ],
);

Widget _mailScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_mailSubject.of(context)),
    StratumSplitButton(
      label: _send.of(context),
      menuLabel: _sendOptions.of(context),
      size: WidgetSize.large,
      trailingIcon: PhosphorIconsRegular.paperPlaneTilt,
      onPressed: () {},
      onMenuPressed: () {},
    ),
    StratumSplitButton(
      label: _send.of(context),
      menuLabel: _sendOptions.of(context),
      size: WidgetSize.large,
      loading: true,
      progress: 0.6,
      onPressed: () {},
      onMenuPressed: () {},
    ),
    StratumSplitButton(
      label: _discard.of(context),
      menuLabel: _sendOptions.of(context),
      style: StratumButtonStyle.destructive,
      size: WidgetSize.large,
      onPressed: () {},
      onMenuPressed: () {},
    ),
  ],
);

Widget _storageScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_folder.of(context)),
    StratumSplitButton(
      label: _upload.of(context),
      menuLabel: _uploadOptions.of(context),
      style: StratumButtonStyle.filled,
      size: WidgetSize.small,
      leadingIcon: PhosphorIconsRegular.plus,
      onPressed: () {},
      onMenuPressed: () {},
    ),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _editorScenario, scene: _editorScene),
    ExampleScenario(name: _mailScenario, scene: _mailScene),
    ExampleScenario(name: _storageScenario, scene: _storageScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
