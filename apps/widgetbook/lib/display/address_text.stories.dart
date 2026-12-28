import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'address_text_knobs.dart';
import 'text_and_number_figma_examples.dart';

part 'address_text.stories.g.dart';
part 'address_text.stories.usage.g.dart';

/// A wallet address in a list, copied by a press.
@UsageExample.show()
Widget _walletAddress(BuildContext context) => const StratumAddressText(
  '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123',
  prefix: '0x',
  name: 'Wallet address',
);

/// The same address with a copy button beside it.
@UsageExample.show()
Widget _withButton(BuildContext context) => const StratumAddressText(
  '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123',
  prefix: '0x',
  showCopyButton: true,
);

/// A bank account to check in full before a transfer.
@UsageExample.show()
Widget _bankAccount(BuildContext context) => const StratumAddressText(
  '123-4-56789-0',
  layout: StratumAddressTextLayout.full,
  startLength: 0,
  endLength: 6,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002796-61250',
  ),
  usage: _$usage,
  dos: [
    'Use it when people compare or copy a code, such as a wallet address '
        'before a transfer.',
    'Use the short layout in lists and rows, and the full layout where people '
        'check every character before they confirm.',
  ],
  donts: [
    'Show an amount with it; use `StratumNumberText` instead.',
    'Show source code or a command with it.',
    'Shorten a code on the screen that confirms a transfer, because two '
        'addresses can share both ends.',
  ],
  accessibility: [
    'A screen reader reads the name, then the whole code character by '
        'character, as a button with the action `Copy`.',
    'The code and its copy button are one Tab stop; Enter or Space copies.',
    '`Copied` and `Copy failed` are announced, and focus does not move.',
    'A cut code shows whole in a tooltip on hover, long press, or keyboard '
        'focus.',
    'With reduced motion the copy button shows and hides at once.',
  ],
);

const meta = Meta(StratumAddressText.new, argsType: AddressTextKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Address text',
  path: CatalogFolder.textAndNumber,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _walletName = SampleText(th: 'ที่อยู่กระเป๋าเงิน', en: 'Wallet address');
const _ownCopy = SampleText(th: 'คัดลอกที่อยู่', en: 'Copy the address');
const _ownCopied = SampleText(th: 'คัดลอกให้แล้ว', en: 'Address copied');
const _ownFailed = SampleText(th: 'คัดลอกไม่ได้', en: 'Could not copy');

/// `None`, which reads the built-in word, then a word of the app's own.
List<Preset<String>> _wordPresets(SampleText own) => [
  const Preset.none(),
  Preset('Sample', own.of),
];

final _codes = <RequiredPreset<String>>[
  RequiredPreset(
    'Wallet address',
    (context) => '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123',
  ),
  RequiredPreset('Bank account', (context) => '123-4-56789-0'),
  RequiredPreset('Short code', (context) => 'TH01'),
];

final _fontSizes = <RequiredPreset<FontSize>>[
  RequiredPreset('s16', (context) => FontSize.s16),
  RequiredPreset('s14', (context) => FontSize.s14),
  RequiredPreset('s12', (context) => FontSize.s12),
  RequiredPreset('s10', (context) => FontSize.s10),
];

final _prefixes = <Preset<String>>[
  Preset('0x', (context) => '0x'),
  const Preset.none(),
];

final _names = <Preset<String>>[
  Preset('Wallet address', _walletName.of),
  const Preset.none(),
];

final _copyLabels = _wordPresets(_ownCopy);
final _copiedLabels = _wordPresets(_ownCopied);
final _copyFailedLabels = _wordPresets(_ownFailed);

/// A fresh set of knobs: one per constructor param, in constructor order.
AddressTextKnobsArgs _knobs() => AddressTextKnobsArgs(
  code: requiredPresetKnob('code', _codes),
  fontSize: requiredPresetKnob('fontSize', _fontSizes),
  prefix: presetKnob('prefix', _prefixes),
  name: presetKnob('name', _names),
  copyLabel: presetKnob('copyLabel', _copyLabels),
  copiedLabel: presetKnob('copiedLabel', _copiedLabels),
  copyFailedLabel: presetKnob('copyFailedLabel', _copyFailedLabels),
  customStyle: presetKnob('customStyle', widgetStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AddressTextKnobsArgs _fixedKnobs() => AddressTextKnobsArgs.fixed(
  code: _codes.first,
  fontSize: _fontSizes.first,
  prefix: _prefixes.first,
  name: _names.first,
  copyLabel: _copyLabels.first,
  copiedLabel: _copiedLabels.first,
  copyFailedLabel: _copyFailedLabels.first,
  customStyle: widgetStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumAddressText _frameChild(
  BuildContext context,
  AddressTextKnobsArgs args,
) => const StratumAddressText('TH01');

StratumAddressText _playground(
  BuildContext context,
  AddressTextKnobsArgs args,
) => StratumAddressText(
  args.code.valueOf(context),
  layout: args.layout,
  fontSize: args.fontSize.valueOf(context),
  prefix: args.prefix.build(context),
  // The component refuses a shorter start or end.
  startLength: math.max(0, args.startLength),
  endLength: math.max(1, args.endLength),
  showCopyButton: args.showCopyButton,
  copiesOnPress: args.copiesOnPress,
  name: args.name.build(context),
  copyLabel: args.copyLabel.build(context),
  copiedLabel: args.copiedLabel.build(context),
  copyFailedLabel: args.copyFailedLabel.build(context),
  themeMode: args.themeMode,
  onCopied: reportCallback(context, 'onCopied'),
  onCopyFailed: reportValue(context, 'onCopyFailed'),
  customStyle: args.customStyle.build(context),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: _playground,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) =>
      VariantsGrid(sections: addressTextVariantSections()),
);

/// The code of an Accessibility scenario: a named address with its button.
Widget _address(BuildContext context) => StratumAddressText(
  _codes.first.valueOf(context),
  prefix: '0x',
  name: _walletName.of(context),
  showCopyButton: true,
);

const _pointAtCode = SampleText(th: 'ชี้เมาส์ที่โค้ด', en: 'Point at the code');
const _refusedState = SampleText(th: 'คัดลอกไม่สำเร็จ', en: 'Copy refused');
const _copiedState = SampleText(th: 'คัดลอกแล้ว', en: 'Copied');
const _copyOffState = SampleText(th: 'ปิดการคัดลอก', en: 'Copy off');

/// The code under the bubble a press opens, which says [word]; drawn still,
/// since the app holds one open tooltip at a time.
Widget _afterPress(
  BuildContext context,
  String word, {
  required bool isCopied,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.xs4,
  children: [
    StratumSimpleTooltip(text: word, tailSide: StratumOverlaySide.bottom),
    // ignore: invalid_use_of_internal_member, a picture takes no press.
    AddressTextBody(
      _codes.first.valueOf(context),
      prefix: '0x',
      showCopyButton: true,
      isForcedHovered: isCopied,
      isForcedCopied: isCopied,
    ),
  ],
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _address,
    motionTrigger: MotionTrigger(
      label: _pointAtCode,
      // ignore: invalid_use_of_internal_member, a button moves no pointer.
      build: (context, triggered) => AddressTextBody(
        _codes.first.valueOf(context),
        prefix: '0x',
        showCopyButton: true,
        isForcedHovered: triggered,
      ),
    ),
    states: [
      AccessibilityState(
        name: _refusedState,
        cue: const SampleText(
          th: 'คำว่าคัดลอกไม่สำเร็จในกรอบข้อความ',
          en: 'The words "Copy failed" in a bubble',
        ),
        build: (context) => _afterPress(
          context,
          builtInLabelsOf(context).copyFailedLabel,
          isCopied: false,
        ),
      ),
      AccessibilityState(
        name: _copiedState,
        cue: const SampleText(
          th: 'คำว่าคัดลอกแล้ว และเครื่องหมายถูกที่ปุ่ม',
          en: 'The word "Copied" and a check on the button',
        ),
        build: (context) => _afterPress(
          context,
          builtInLabelsOf(context).copiedLabel,
          isCopied: true,
        ),
      ),
      AccessibilityState(
        name: _copyOffState,
        cue: const SampleText(
          th: 'ไม่มีปุ่มคัดลอก',
          en: 'No copy button, and no press',
        ),
        build: (context) => StratumAddressText(
          _codes.first.valueOf(context),
          prefix: '0x',
          copiesOnPress: false,
        ),
      ),
    ],
    gestureAlternatives: const [
      GestureAlternative(
        gesture: SampleText(
          th: 'กดค้างที่โค้ดที่ถูกตัด',
          en: 'Long press on a cut code',
        ),
        alternative: SampleText(
          th: 'ชี้เมาส์หรือโฟกัสด้วยคีย์บอร์ด',
          en: 'Pointer rest or keyboard focus',
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: addressTextFigmaExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
