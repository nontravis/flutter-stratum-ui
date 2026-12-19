import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_card.dart';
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
import 'radio_card_knobs.dart';

part 'radio_card.stories.g.dart';
part 'radio_card.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => RadioGroup<String>(
  groupValue: 'starter',
  onChanged: (value) {},
  child: const ColumnLayout(
    gap: 12,
    children: [
      StratumRadioCard<String>(
        value: 'starter',
        label: 'Starter plan',
        helperText: 'Up to 3 projects',
        icon: Icon(PhosphorIconsRegular.package),
      ),
      StratumRadioCard<String>(
        value: 'team',
        label: 'Team plan',
        helperText: 'Unlimited projects',
        icon: Icon(PhosphorIconsRegular.users),
      ),
    ],
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55596-48394',
  ),
  usage: _$usage,
  dos: [
    'Wrap the cards of one question in one RadioGroup of the same value type, '
        'at least two cards; the group holds the pick and reports a change.',
    'Put the option in label, such as "Starter plan": the label is the name a '
        'screen reader reads, and a tap anywhere on the card picks it.',
    'Use helperText for a short description of what the option includes and '
        'errorText for what to fix; errorText draws the radio and its line in '
        'the negative look.',
    'Give every card of a set an icon, or none of them, so the set reads as '
        'equals.',
    'Turn on showSplit and pass onContentPressed when the text should open '
        'something, such as a detail screen: the card then has two targets, '
        'one that picks it and one that calls onContentPressed.',
  ],
  donts: [
    'Use it outside a RadioGroup: a debug build asserts.',
    'Use it for more than six to eight options; use a radio row instead.',
    'Use it in a tight grid where a description does not fit; use RadioTile '
        'instead.',
    'Use it when several answers may hold at once; use a checkbox card '
        'instead.',
  ],
  accessibility: [
    'A screen reader reads the label as the name of one node, with selected '
        'or not in a mutually exclusive group, and enabled or not; the helper '
        'text, then the error text, read after it, and the icon reads '
        'nothing.',
    'Tab enters the group on the selected card, else the first enabled one; '
        'the arrow keys move the pick and Space picks the focused card, with '
        'the focus ring around the card.',
    'With showSplit the card has two focus stops: the radio side reads as the '
        'radio and the content side as a button, both named by the label; Tab '
        'stops on every content side, and an arrow key there picks nothing.',
    'The card wraps its text at any text scale and the radio keeps its size.',
    'A picked card draws an inner dot and a thicker border, and an error '
        'draws a warning glyph beside its line, so nothing rests on color '
        'alone.',
    'The change jumps to its end look when motion is reduced.',
  ],
);

const meta = Meta(StratumRadioCard.new, argsType: RadioCardKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Radio card',
  path: CatalogFolder.radio,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three steps the Figma RadioCard set draws.
const _cardSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width a card gets in a story, a phone's content width.
const _cardWidth = 360.0;

const _starterLabel = SampleText(th: 'แผนเริ่มต้น', en: 'Starter plan');
const _starterHelper = SampleText(
  th: 'ได้สูงสุด 3 โปรเจกต์',
  en: 'Up to 3 projects',
);
const _teamLabel = SampleText(th: 'แผนทีม', en: 'Team plan');
const _teamHelper = SampleText(
  th: 'โปรเจกต์ไม่จำกัด',
  en: 'Unlimited projects',
);
const _enterpriseLabel = SampleText(th: 'แผนองค์กร', en: 'Enterprise plan');
const _enterpriseHelper = SampleText(
  th: 'มีการเข้าสู่ระบบครั้งเดียวและบันทึกการตรวจสอบ',
  en: 'Single sign-on and audit logs',
);
const _planError = SampleText(
  th: 'เลือกแผนก่อนไปต่อ',
  en: 'Choose a plan to continue',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _helpers = <Preset<String>>[const Preset.none(), _sample(_starterHelper)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_planError)];

/// `None`, which keeps the themed colors, then one set of brand colors.
final _customStyles = <Preset<StratumRadioCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand colors',
    (context) => StratumRadioCustomStyle(
      background: context.theme.color.background.subtle.brand,
      borderColor: context.theme.color.border.color.brand,
      knobColor: context.theme.color.icon.color.brand,
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
RadioCardKnobsArgs _knobs() => RadioCardKnobsArgs(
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
RadioCardKnobsArgs _fixedKnobs() => RadioCardKnobsArgs.fixed(
  helperText: _helpers.first,
  errorText: _errors.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumRadioCard<String> _frameChild(
  BuildContext context,
  RadioCardKnobsArgs args,
) => const StratumRadioCard<String>(value: 'starter', label: 'Starter plan');

/// Gives [child] the width of a phone's content, as a card fills its parent.
Widget _inRow(Widget child) => ContainerLayout(
  style: WidgetStyle(width: _cardWidth),
  child: child,
);

/// Holds the group value a story's cards share and sets it on each pick, so a
/// card answers a tap; a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({
    super.key,
    required this.initial,
    this.onChanged,
    required this.builder,
  });

  final String? initial;
  final ValueChanged<String?>? onChanged;
  final Widget Function(BuildContext context, String? group) builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late String? _group = widget.initial;

  @override
  Widget build(BuildContext context) => RadioGroup<String>(
    groupValue: _group,
    onChanged: (next) {
      widget.onChanged?.call(next);
      setState(() => _group = next);
    },
    child: Builder(builder: (context) => widget.builder(context, _group)),
  );
}

/// The plan card [value] with its icon and description.
StratumRadioCard<String> _plan(
  BuildContext context,
  String value,
  SampleText label,
  SampleText helper,
  IconData icon,
) => StratumRadioCard<String>(
  value: value,
  label: label.of(context),
  helperText: helper.of(context),
  icon: Icon(icon),
);

/// Two cards of one group, the first picked: the Accessibility scenarios'
/// component, so the keyboard scene has a group to move through.
Widget _pair(BuildContext context) => _Live(
  initial: 'starter',
  builder: (context, group) => _inRow(
    ColumnLayout(
      gap: context.theme.space.sm,
      children: [
        _plan(
          context,
          'starter',
          _starterLabel,
          _starterHelper,
          PhosphorIconsRegular.package,
        ),
        _plan(
          context,
          'team',
          _teamLabel,
          _teamHelper,
          PhosphorIconsRegular.users,
        ),
      ],
    ),
  ),
);

/// One card in a group of its own, picked or not.
Widget _single({
  required bool picked,
  required String label,
  String? errorText,
  bool disabled = false,
}) => RadioGroup<String>(
  groupValue: picked ? 'only' : null,
  onChanged: (_) {},
  child: _inRow(
    StratumRadioCard<String>(
      value: 'only',
      label: label,
      errorText: errorText,
      disabled: disabled,
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เลือกแล้ว', en: 'Selected'),
    cue: const SampleText(
      th: 'จุดตรงกลางวงกลมและเส้นขอบที่หนาขึ้น',
      en: 'The dot inside the circle and a thicker border',
    ),
    build: (context) => _single(picked: true, label: _starterLabel.of(context)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'มีข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'ข้อความข้อผิดพลาดพร้อมสัญลักษณ์เตือน',
      en: 'The error line with a warning glyph',
    ),
    build: (context) => _single(
      picked: false,
      label: _starterLabel.of(context),
      errorText: _planError.of(context),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'สีจางและไม่มีวงโฟกัส',
      en: 'Faded colors and no focus ring',
    ),
    build: (context) =>
        _single(picked: true, label: _starterLabel.of(context), disabled: true),
  ),
];

final _changeTrigger = MotionTrigger(
  label: const SampleText(th: 'กดที่การ์ด', en: 'Press the card'),
  build: (context, triggered) =>
      _single(picked: triggered, label: _starterLabel.of(context)),
);

/// The states one Variants section draws, with the label beside each.
typedef _VariantState = ({
  String name,
  FullWidgetState state,
  FeedbackState? feedbackState,
  bool disabled,
});

const _variantStates = <_VariantState>[
  (
    name: 'normal',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'hovered',
    state: FullWidgetState.hovered,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'pressed',
    state: FullWidgetState.pressed,
    feedbackState: null,
    disabled: false,
  ),
  (
    name: 'negative',
    state: FullWidgetState.normal,
    feedbackState: FeedbackState.negative,
    disabled: false,
  ),
  (
    name: 'disabled',
    state: FullWidgetState.normal,
    feedbackState: null,
    disabled: true,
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

/// Every style at every size and pick, one section per style and state, then
/// one section per style of the text lines.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      for (final variant in _variantStates)
        VariantSection(
          title: '${style.name} ${variant.name}',
          cells: [
            for (final size in _cardSizes)
              for (final (name, picked) in const [('off', false), ('on', true)])
                VariantCell(
                  caption: '${size.name} $name',
                  child: RadioGroup<String>(
                    groupValue: picked ? 'only' : null,
                    onChanged: (_) {},
                    child: _inRow(
                      StratumRadioCard<String>(
                        value: 'only',
                        label: _starterLabel.of(context),
                        helperText: _starterHelper.of(context),
                        icon: const Icon(PhosphorIconsRegular.package),
                        style: style,
                        size: size,
                        state: variant.state,
                        feedbackState: variant.feedbackState,
                        disabled: variant.disabled,
                      ),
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
              child: RadioGroup<String>(
                groupValue: 'only',
                onChanged: (_) {},
                child: _inRow(
                  StratumRadioCard<String>(
                    value: 'only',
                    label: _starterLabel.of(context),
                    helperText: lines.helper
                        ? _starterHelper.of(context)
                        : null,
                    errorText: lines.error ? _planError.of(context) : null,
                    icon: lines.icon
                        ? const Icon(PhosphorIconsRegular.package)
                        : null,
                    showSplit: lines.split,
                    onContentPressed: lines.split ? () {} : null,
                    style: style,
                  ),
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The Playground's cards, drawn from [args]: the card under test and a
/// sibling of the same group.
Widget _playgroundField(BuildContext context, RadioCardKnobsArgs args) =>
    _inRow(
      ColumnLayout(
        gap: context.theme.space.sm,
        children: [
          StratumRadioCard<String>(
            value: args.value,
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
            onContentPressed: args.showSplit
                ? reportCallback(context, 'onContentPressed')
                : null,
            customStyle: args.customStyle.build(context),
          ),
          StratumRadioCard<String>(
            value: '${args.value} sibling',
            label: _teamLabel.of(context),
            helperText: _teamHelper.of(context),
            icon: slotFor(context, args.icon, name: 'icon'),
            style: args.style,
            size: args.size,
            themeMode: args.themeMode,
            customStyle: args.customStyle.build(context),
          ),
        ],
      ),
    );

/// The Playground's stage: a group that keeps the pick the user makes until a
/// knob changes `value` or `selected`, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  RadioCardKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => _Live(
      key: ValueKey((args.value, args.selected)),
      initial: args.selected ? args.value : null,
      onChanged: reportValue<String?>(context, 'onChanged'),
      builder: (context, group) => _playgroundField(context, args),
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: _frameChild,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _pair,
    motionTrigger: _changeTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _plansScenario = 'Pricing - choosing a plan';
const _deliveryScenario = 'Shopping - delivery with one unavailable';
const _paymentScenario = 'Checkout - a payment method left unpicked';

const _plansTitle = SampleText(th: 'เลือกแผนของคุณ', en: 'Choose your plan');
const _deliveryTitle = SampleText(th: 'วิธีจัดส่ง', en: 'Delivery');
const _expressLabel = SampleText(th: 'จัดส่งแบบด่วน', en: 'Express shipping');
const _expressHelper = SampleText(
  th: 'ถึงภายใน 1 ถึง 2 วัน',
  en: 'Arrives in 1 to 2 days',
);
const _droneLabel = SampleText(th: 'จัดส่งด้วยโดรน', en: 'Drone delivery');
const _droneHelper = SampleText(
  th: 'ยังไม่เปิดให้บริการในพื้นที่ของคุณ',
  en: 'Not available in your area yet',
);
const _paymentTitle = SampleText(th: 'วิธีชำระเงิน', en: 'Payment method');
const _cardLabel = SampleText(th: 'บัตรเครดิต', en: 'Credit card');
const _walletLabel = SampleText(th: 'วอลเล็ต', en: 'Wallet');
const _paymentError = SampleText(
  th: 'เลือกวิธีชำระเงินก่อนไปต่อ',
  en: 'Choose a payment method to continue',
);

Widget _plansScene(BuildContext context) => _Live(
  initial: 'team',
  builder: (context, group) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_plansTitle.of(context)),
      _plan(
        context,
        'starter',
        _starterLabel,
        _starterHelper,
        PhosphorIconsRegular.package,
      ),
      _plan(
        context,
        'team',
        _teamLabel,
        _teamHelper,
        PhosphorIconsRegular.users,
      ),
      _plan(
        context,
        'enterprise',
        _enterpriseLabel,
        _enterpriseHelper,
        PhosphorIconsRegular.shieldCheck,
      ),
    ],
  ),
);

Widget _deliveryScene(BuildContext context) => _Live(
  initial: 'express',
  builder: (context, group) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_deliveryTitle.of(context)),
      _plan(
        context,
        'express',
        _expressLabel,
        _expressHelper,
        PhosphorIconsRegular.truck,
      ),
      StratumRadioCard<String>(
        value: 'drone',
        label: _droneLabel.of(context),
        helperText: _droneHelper.of(context),
        icon: const Icon(PhosphorIconsRegular.airplane),
        disabled: true,
      ),
    ],
  ),
);

Widget _paymentScene(BuildContext context) => _Live(
  initial: null,
  builder: (context, group) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_paymentTitle.of(context)),
      StratumRadioCard<String>(
        value: 'card',
        label: _cardLabel.of(context),
        errorText: _paymentError.of(context),
        icon: const Icon(PhosphorIconsRegular.creditCard),
      ),
      StratumRadioCard<String>(
        value: 'wallet',
        label: _walletLabel.of(context),
        icon: const Icon(PhosphorIconsRegular.storefront),
        feedbackState: FeedbackState.negative,
      ),
    ],
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _plansScenario, scene: _plansScene),
    ExampleScenario(name: _deliveryScenario, scene: _deliveryScene),
    ExampleScenario(name: _paymentScenario, scene: _paymentScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
