import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_card.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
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
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'checkbox_card_knobs.dart';

part 'checkbox_card.stories.g.dart';
part 'checkbox_card.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCheckboxCard(
  value: true,
  label: 'Priority support',
  helperText: 'Replies within one hour',
  icon: const Icon(PhosphorIconsRegular.headset),
  onChanged: (value) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55588-41255',
  ),
  usage: _$usage,
  dos: [
    'Put the option in label, such as "Priority support": the label is the '
        'name a screen reader reads, and a tap anywhere on the card ticks it.',
    'Use helperText for a short description of what the option includes and '
        'errorText for what to fix; errorText draws the checkbox and its line '
        'in the negative look.',
    'Give every card of a set an icon, or none of them, so the set reads as '
        'equals.',
    'Pass null as onChanged for a card the user may see but not change.',
    'Turn on showSplit and pass onContentPressed when the text should open '
        'something, such as a detail screen: the card then has two targets, '
        'one that ticks it and one that calls onContentPressed.',
  ],
  donts: [
    'Use it for more than six to eight options; use a checkbox row instead.',
    'Use it in a tight grid where a description does not fit; use '
        'CheckboxTile instead.',
    'Use it for one choice among several; use a radio card instead.',
    'Use it for a setting that applies at once; use a card toggle instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one node, with checked '
        'or unchecked, and enabled or not; the helper text, then the error '
        'text, read after it, and the icon reads nothing.',
    'Without showSplit the whole card is one Tab stop; Enter and Space run '
        'onChanged and the focus ring draws around the card.',
    'With showSplit the card has two Tab stops: the checkbox side reads as '
        'the checkbox and the content side as a button, both named by the '
        'label.',
    'The card wraps its text at any text scale and the checkbox keeps its '
        'size.',
    'A ticked card draws a checkmark and a thicker border, and an error draws '
        'a warning glyph beside its line, so nothing rests on color alone.',
    'The change jumps to its end look when motion is reduced.',
  ],
);

const meta = Meta(StratumCheckboxCard.new, argsType: CheckboxCardKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Checkbox card',
  path: CatalogFolder.checkbox,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma CheckboxCard set draws.
const _cardSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a card gets in a story, a phone's content width.
const _cardWidth = 360.0;

const _supportLabel = SampleText(
  th: 'บริการช่วยเหลือเร่งด่วน',
  en: 'Priority support',
);
const _supportHelper = SampleText(
  th: 'ตอบกลับภายใน 1 ชั่วโมง',
  en: 'Replies within one hour',
);
const _supportError = SampleText(
  th: 'เลือกส่วนเสริมอย่างน้อยหนึ่งอย่าง',
  en: 'Pick at least one add-on',
);
const _storageLabel = SampleText(
  th: 'พื้นที่จัดเก็บเพิ่ม',
  en: 'Extra storage',
);
const _storageHelper = SampleText(th: 'เพิ่ม 100 GB', en: 'Adds 100 GB');
const _seatsLabel = SampleText(th: 'ที่นั่งสำหรับทีม', en: 'Team seats');
const _seatsHelper = SampleText(
  th: 'เชิญได้สูงสุด 10 คน',
  en: 'Invite up to 10 people',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[const Preset.none(), _sample(_supportHelper)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_supportError)];

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumCheckboxCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumCheckboxCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      markColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CheckboxCardKnobsArgs _knobs() => CheckboxCardKnobsArgs(
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  feedbackState: NullableEnumArg<FeedbackState>(
    null,
    name: 'feedbackState',
    values: const [FeedbackState.negative],
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _cardSizes),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CheckboxCardKnobsArgs _fixedKnobs() => CheckboxCardKnobsArgs.fixed(
  helperText: _helpers.first,
  errorText: _errors.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCheckboxCard _frameChild(
  BuildContext context,
  CheckboxCardKnobsArgs args,
) => const StratumCheckboxCard(
  value: false,
  label: 'Priority support',
  onChanged: null,
);

/// Gives [child] the width of a phone's content, as a card fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _cardWidth),
  child: child,
);

/// Holds the value a card shows and sets it on each change, so a story's card
/// answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({super.key, required this.initial, required this.builder});

  final bool initial;
  final Widget Function(
    BuildContext context,
    bool value,
    ValueChanged<bool> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The card with a description and an icon, the Accessibility scenarios'
/// component.
Widget _card(BuildContext context) => _Live(
  initial: false,
  builder: (context, value, set) => _inRow(
    StratumCheckboxCard(
      value: value,
      label: _supportLabel.of(context),
      helperText: _supportHelper.of(context),
      icon: const Icon(PhosphorIconsRegular.headset),
      onChanged: set,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ติ๊กแล้ว', en: 'Checked'),
    cue: const SampleText(
      th: 'เครื่องหมายถูกและเส้นขอบที่หนาขึ้น',
      en: 'The checkmark and a thicker border',
    ),
    build: (context) => _inRow(
      StratumCheckboxCard(
        value: true,
        label: _supportLabel.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'ข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'The error line with a warning glyph',
    ),
    build: (context) => _inRow(
      StratumCheckboxCard(
        value: false,
        label: _supportLabel.of(context),
        errorText: _supportError.of(context),
        onChanged: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'สีจางและไม่มีวงโฟกัส',
      en: 'Faded colors and no focus ring',
    ),
    build: (context) => _inRow(
      StratumCheckboxCard(
        value: true,
        label: _supportLabel.of(context),
        disabled: true,
        onChanged: (_) {},
      ),
    ),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่การ์ด', en: 'Press the card'),
  build: (context, triggered) => _inRow(
    StratumCheckboxCard(
      value: triggered,
      label: _supportLabel.of(context),
      onChanged: (_) {},
    ),
  ),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
  bool readOnly,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
    readOnly: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
    readOnly: false,
  ),
  (
    name: 'read-only',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
    readOnly: true,
  ),
];

/// The text lines one Variants section draws, with the label beside each.
typedef _TextLines = ({
  String name,
  bool icon,
  bool helper,
  bool error,
  bool split,
});

const _textLines = <_TextLines>[
  (name: 'label only', icon: false, helper: false, error: false, split: false),
  (name: 'icon', icon: true, helper: false, error: false, split: false),
  (name: 'helper text', icon: true, helper: true, error: false, split: false),
  (name: 'error text', icon: true, helper: false, error: true, split: false),
  (
    name: 'helper and error text',
    icon: true,
    helper: true,
    error: true,
    split: false,
  ),
  (name: 'split', icon: true, helper: true, error: false, split: true),
];

/// Every style at every size and value, one section per style and state, then
/// one section per style of the text lines.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _cardSizes)
              for (final (name, value) in const [('off', false), ('on', true)])
                VariantCell(
                  caption: '${size.name} $name',
                  child: _inRow(
                    StratumCheckboxCard(
                      value: value,
                      label: _supportLabel.of(context),
                      helperText: _supportHelper.of(context),
                      icon: const Icon(PhosphorIconsRegular.headset),
                      style: style,
                      size: size,
                      state: variant.state,
                      feedbackState: variant.feedbackState,
                      disabled: variant.disabled,
                      onChanged: variant.readOnly ? null : (_) {},
                    ),
                  ),
                ),
          ],
        ),
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: '${style.name} text lines',
        cells: [
          for (final lines in _textLines)
            VariantCell(
              caption: lines.name,
              child: _inRow(
                StratumCheckboxCard(
                  value: true,
                  label: _supportLabel.of(context),
                  helperText: lines.helper ? _supportHelper.of(context) : null,
                  errorText: lines.error ? _supportError.of(context) : null,
                  icon: lines.icon
                      ? const Icon(PhosphorIconsRegular.headset)
                      : null,
                  showSplit: lines.split,
                  style: style,
                  onChanged: (_) {},
                  onContentPressed: lines.split ? () {} : null,
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's card, drawn from [args] at [value].
StratumCheckboxCard _playgroundField(
  BuildContext context,
  CheckboxCardKnobsArgs args, {
  required bool value,
  required ValueChanged<bool> onChanged,
  required VoidCallback onContentPressed,
}) => StratumCheckboxCard(
  value: value,
  label: args.label,
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  icon: slotFor(context, args.icon, name: 'icon'),
  showSplit: args.showSplit,
  feedbackState: args.feedbackState,
  style: args.style,
  size: args.size,
  state: args.state,
  disabled: args.disabled,
  themeMode: args.themeMode,
  onChanged: onChanged,
  onContentPressed: args.showSplit ? onContentPressed : null,
  customStyle: args.customStyle.build(context),
);

/// The Playground's stage: a host that keeps the value the user ticks until a
/// knob changes `value`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  CheckboxCardKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey(args.value),
    initial: args.value,
    builder: (context, value, set) {
      final report = reportValue<bool>(context, 'onChanged');
      return _inRow(
        _playgroundField(
          context,
          args,
          value: value,
          onChanged: (next) {
            report(next);
            set(next);
          },
          onContentPressed: reportCallback(context, 'onContentPressed'),
        ),
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    value: args.value,
    onChanged: (_) {},
    onContentPressed: () {},
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _card,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _plansScenario = 'Subscription - choosing add-ons';
const _bookingScenario = 'Booking - extras with one sold out';
const _onboardingScenario = 'Onboarding - interests with an error';

const _addOnsTitle = SampleText(
  th: 'เลือกส่วนเสริม',
  en: 'Choose your add-ons',
);
const _extrasTitle = SampleText(th: 'ส่วนเสริมการเดินทาง', en: 'Trip extras');
const _bagLabel = SampleText(th: 'กระเป๋าสัมภาระเพิ่ม', en: 'Extra bag');
const _bagHelper = SampleText(th: 'เพิ่ม 20 กก.', en: 'Adds 20 kg');
const _loungeLabel = SampleText(th: 'ห้องรับรอง', en: 'Lounge access');
const _loungeFull = SampleText(th: 'เต็มแล้ว', en: 'Sold out');
const _interestsTitle = SampleText(
  th: 'คุณสนใจเรื่องอะไร',
  en: 'What are you interested in?',
);
const _interestError = SampleText(
  th: 'เลือกอย่างน้อยหนึ่งเรื่อง',
  en: 'Pick at least one topic',
);
const _travelLabel = SampleText(th: 'การเดินทาง', en: 'Travel');
const _foodLabel = SampleText(th: 'อาหาร', en: 'Food');

Widget _plansScene(BuildContext context) => _Live(
  initial: true,
  builder: (context, support, setSupport) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_addOnsTitle.of(context)),
      StratumCheckboxCard(
        value: support,
        label: _supportLabel.of(context),
        helperText: _supportHelper.of(context),
        icon: const Icon(PhosphorIconsRegular.headset),
        onChanged: setSupport,
      ),
      _Live(
        initial: false,
        builder: (context, storage, setStorage) => StratumCheckboxCard(
          value: storage,
          label: _storageLabel.of(context),
          helperText: _storageHelper.of(context),
          icon: const Icon(PhosphorIconsRegular.database),
          onChanged: setStorage,
        ),
      ),
      _Live(
        initial: false,
        builder: (context, seats, setSeats) => StratumCheckboxCard(
          value: seats,
          label: _seatsLabel.of(context),
          helperText: _seatsHelper.of(context),
          icon: const Icon(PhosphorIconsRegular.users),
          onChanged: setSeats,
        ),
      ),
    ],
  ),
);

Widget _bookingScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_extrasTitle.of(context)),
    _Live(
      initial: true,
      builder: (context, bag, setBag) => StratumCheckboxCard(
        value: bag,
        label: _bagLabel.of(context),
        helperText: _bagHelper.of(context),
        icon: const Icon(PhosphorIconsRegular.package),
        onChanged: setBag,
      ),
    ),
    StratumCheckboxCard(
      value: false,
      label: _loungeLabel.of(context),
      helperText: _loungeFull.of(context),
      icon: const Icon(PhosphorIconsRegular.sparkle),
      disabled: true,
      onChanged: (_) {},
    ),
  ],
);

Widget _onboardingScene(BuildContext context) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_interestsTitle.of(context)),
    StratumCheckboxCard(
      value: false,
      label: _travelLabel.of(context),
      errorText: _interestError.of(context),
      icon: const Icon(PhosphorIconsRegular.airplane),
      onChanged: (_) {},
    ),
    StratumCheckboxCard(
      value: false,
      label: _foodLabel.of(context),
      icon: const Icon(PhosphorIconsRegular.storefront),
      feedbackState: FeedbackState.negative,
      onChanged: (_) {},
    ),
  ],
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _plansScenario, scene: _plansScene),
    ExampleScenario(name: _bookingScenario, scene: _bookingScene),
    ExampleScenario(name: _onboardingScenario, scene: _onboardingScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
