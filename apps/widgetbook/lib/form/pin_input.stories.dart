import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/pin_input/stratum_pin_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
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
import 'pin_input_knobs.dart';
import '../kit/sideways_sample.dart';

part 'pin_input.stories.g.dart';
part 'pin_input.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumPinInput(
  semanticLabel: 'Verification code from your email',
  onCompleted: (code) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=3629-26124',
  ),
  usage: _$usage,
  dos: [
    'Use it for a 4 to 8 digit code sent by SMS or email, or a numeric PIN. '
        'The product itself has to enforce the exact length.',
    'Name the code by its source, such as "Verification code from your '
        'email"; the field reads the length after that name.',
    'Make the error text name the cause, such as "Incorrect code".',
    'Place a heading above the field when the screen needs a visible label; '
        'the field draws none.',
    'Disable the field while the app verifies the code; it has no loading '
        'state.',
  ],
  donts: [
    'Use it when the length varies, as with a password; use a text input.',
    'Use it for letters or mixed codes; the field takes digits only.',
  ],
  accessibility: [
    'A screen reader reads one text field as large as the row, named by the '
        'label and then the length, such as "6-digit code".',
    'Tab reaches the field once; a digit fills the next cell and Backspace '
        'empties the last filled one.',
    'A long press or a right click opens a menu with Paste; a keyboard paste '
        'replaces the whole code too.',
    'The error text is the hint, is announced when it appears or changes, and '
        'carries the meaning beside the error color.',
    'In an iOS or iPadOS app, the hint of a secure field ends with its filled '
        'count, such as "3 of 6".',
    'Border and fill changes jump under reduced motion, and the caret stays '
        'steady.',
  ],
);

const meta = Meta(StratumPinInput.new, argsType: PinInputKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Pin input',
  path: CatalogFolder.textInput,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width of six cells at their largest, 48 px each, with 12 px gaps.
const _fieldWidth = 348.0;

/// The frame width of every Figma variant.
const _variantWidth = 320.0;

const _emailLabel = SampleText(
  th: 'รหัสยืนยันจากอีเมลของคุณ',
  en: 'Verification code from your email',
);
const _codeLabel = SampleText(th: 'รหัสยืนยัน', en: 'Verification code');
const _pinLabel = SampleText(th: 'รหัส PIN', en: 'PIN');
const _smsLabel = SampleText(th: 'รหัสจาก SMS', en: 'Code from your SMS');
const _errorText = SampleText(th: 'รหัสไม่ถูกต้อง', en: 'Incorrect code');
const _variantErrorText = SampleText(
  th: 'รหัสไม่ถูกต้อง กรุณาใส่รหัสอีกครั้ง',
  en: 'Incorrect code. Please enter the code again',
);
const _shortReference = SampleText(
  th: 'รหัสอ้างอิง {reference}',
  en: 'Ref. {reference}',
);
const _numbersLength = SampleText(
  th: 'ตัวเลข {length} หลัก',
  en: '{length} numbers',
);
const _slashCount = SampleText(
  th: 'กรอกแล้ว {filled}/{length}',
  en: '{filled}/{length} filled',
);
const _reference = 'ABCD';

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

RequiredPreset<String> _requiredSample(SampleText text) =>
    RequiredPreset(text.en, (context) => text.of(context));

final _semanticLabels = [
  _requiredSample(_emailLabel),
  _requiredSample(_codeLabel),
  _requiredSample(_pinLabel),
];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _references = <Preset<String>>[
  const Preset.none(),
  Preset(_reference, (context) => _reference),
];
final _referenceLabels = <Preset<String Function(String reference)>>[
  const Preset.none(),
  Preset('Short', (context) {
    final template = _shortReference.of(context);
    return (reference) => template.replaceAll('{reference}', reference);
  }),
];
final _codeLengthLabels = <Preset<String Function(int length)>>[
  const Preset.none(),
  Preset('Numbers', (context) {
    final template = _numbersLength.of(context);
    return (length) => template.replaceAll('{length}', '$length');
  }),
];
final _filledCountLabels = <Preset<String Function(int filled, int length)>>[
  const Preset.none(),
  Preset('Slash', (context) {
    final template = _slashCount.of(context);
    return (filled, length) => template
        .replaceAll('{filled}', '$filled')
        .replaceAll('{length}', '$length');
  }),
];
final _customStyles = <Preset<StratumPinInputCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand digits',
    (context) => StratumPinInputCustomStyle(
      digitColor: context.theme.color.text.color.brand,
      caretColor: context.theme.color.brand.normal,
    ),
  ),
  Preset(
    'Every color',
    (context) => StratumPinInputCustomStyle(
      background: context.theme.color.background.color.gray,
      borderColor: context.theme.color.brand.normal,
      digitColor: context.theme.color.text.color.brand,
      caretColor: context.theme.color.brand.normal,
      errorTextColor: context.theme.color.text.color.negative,
      referenceTextColor: context.theme.color.text.color.brand,
    ),
  ),
];

/// A pin input that starts at [code] in a controller of its own.
class _Pin extends StatefulWidget {
  const _Pin({
    this.semanticLabel = _emailLabel,
    this.code = '',
    this.length = 6,
    this.secure = true,
    this.autofocus = false,
    this.error,
    this.reference,
    this.style = StratumFieldStyle.outline,
    this.disabled = false,
  });

  final SampleText semanticLabel;
  final String code;
  final int length;
  final bool secure;
  final bool autofocus;
  final SampleText? error;
  final String? reference;
  final StratumFieldStyle style;
  final bool disabled;

  @override
  State<_Pin> createState() => _PinState();
}

class _PinState extends State<_Pin> {
  late final _controller = TextEditingController(text: widget.code);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumPinInput(
    semanticLabel: widget.semanticLabel.of(context),
    controller: _controller,
    length: widget.length,
    secure: widget.secure,
    autofocus: widget.autofocus,
    errorText: widget.error?.of(context),
    reference: widget.reference,
    style: widget.style,
    disabled: widget.disabled,
  );
}

/// A fresh set of knobs: one per constructor param but the controller, the
/// focus node, and the callbacks.
PinInputKnobsArgs _knobs() => PinInputKnobsArgs(
  semanticLabel: requiredPresetKnob('semanticLabel', _semanticLabels),
  length: requiredPresetKnob('length', pinInputLengthPresets),
  errorText: presetKnob('errorText', _errors),
  reference: presetKnob('reference', _references),
  referenceLabel: presetKnob('referenceLabel', _referenceLabels),
  codeLengthLabel: presetKnob('codeLengthLabel', _codeLengthLabels),
  filledCountLabel: presetKnob('filledCountLabel', _filledCountLabels),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PinInputKnobsArgs _fixedKnobs() => PinInputKnobsArgs.fixed(
  semanticLabel: _semanticLabels.first,
  length: pinInputLengthPresets.first,
  errorText: _errors.first,
  reference: _references.first,
  referenceLabel: _referenceLabels.first,
  codeLengthLabel: _codeLengthLabels.first,
  filledCountLabel: _filledCountLabels.first,
  customStyle: _customStyles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPinInput _frameChild(BuildContext context, PinInputKnobsArgs args) =>
    const StratumPinInput(semanticLabel: 'Code');

/// The pin input with a reference line, the Accessibility scenarios'
/// component.
Widget _area(BuildContext context) =>
    const _Pin(code: '12', reference: _reference);

final _states = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'ข้อความใต้ช่อง',
      en: 'A message under the cells',
    ),
    build: (context) => const _Pin(code: '123456', error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ช่องจางลงและโฟกัสไม่เข้า',
      en: 'Dimmed cells that take no focus',
    ),
    build: (context) => const _Pin(disabled: true),
  ),
];

final _errorTrigger = MotionTrigger(
  label: const SampleText(th: 'แสดงข้อผิดพลาด', en: 'Show the error'),
  build: (context, triggered) =>
      _Pin(code: '123456', error: triggered ? _errorText : null),
);

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(
      th: 'กดค้างเพื่อเปิดเมนูวาง',
      en: 'Long press for Paste',
    ),
    alternative: SampleText(
      th: 'คลิกขวา หรือกด Ctrl หรือ Cmd + V',
      en: 'Right-click, or press Ctrl or Cmd + V',
    ),
  ),
];

/// One Figma variant of both styles: its state, whether it hides digits,
/// whether the whole code is filled, and its node id in each style.
final class _Variant {
  const _Variant(
    this.state, {
    required this.secure,
    required this.outlineNode,
    required this.shadedNode,
    this.filled = false,
  });

  final String state;
  final bool secure;
  final bool filled;
  final String outlineNode;
  final String shadedNode;

  /// The digits the Figma variant draws in its cells.
  String get code => switch (state) {
    'FOCUSED' => '12',
    'NEGATIVE' => '123456',
    _ => filled ? '123456' : '',
  };

  /// The Figma variant name and node id.
  String caption(StratumFieldStyle style) {
    final stateName = state == 'NEGATIVE' ? '🔴 NEGATIVE' : state;
    final node = switch (style) {
      StratumFieldStyle.outline => outlineNode,
      StratumFieldStyle.shaded => shadedNode,
    };
    final caption =
        '🕶️ style=${style.name.toUpperCase()}, 🚦 state=$stateName, '
        '🔘 secure=${secure ? 'True' : 'False'}, '
        '✍️ filled=${filled ? 'True' : 'False'} · $node';
    return state == 'FOCUSED' ? '$caption (click the field)' : caption;
  }
}

const _variants = [
  _Variant(
    'FOCUSED',
    secure: true,
    outlineNode: '3629:26125',
    shadedNode: '3959:109573',
  ),
  _Variant(
    'FOCUSED',
    secure: false,
    outlineNode: '3629:26136',
    shadedNode: '3959:109584',
  ),
  _Variant(
    'NORMAL',
    secure: true,
    filled: true,
    outlineNode: '3629:26147',
    shadedNode: '3959:109595',
  ),
  _Variant(
    'NORMAL',
    secure: false,
    filled: true,
    outlineNode: '3629:26158',
    shadedNode: '3959:109606',
  ),
  _Variant(
    'NEGATIVE',
    secure: true,
    outlineNode: '3629:26169',
    shadedNode: '3959:109617',
  ),
  _Variant(
    'NEGATIVE',
    secure: false,
    outlineNode: '3629:26180',
    shadedNode: '3959:109628',
  ),
  _Variant(
    'NORMAL',
    secure: true,
    outlineNode: '3629:26191',
    shadedNode: '3959:109639',
  ),
  _Variant(
    'NORMAL',
    secure: false,
    outlineNode: '3629:26202',
    shadedNode: '3959:109650',
  ),
  _Variant(
    'DISABLED',
    secure: true,
    outlineNode: '3629:26213',
    shadedNode: '3959:109661',
  ),
  _Variant(
    'DISABLED',
    secure: false,
    outlineNode: '3629:26224',
    shadedNode: '3959:109672',
  ),
];

/// [child] at [width], scrolling in a window narrower than it, with room
/// around it for the border a cell draws outside its box.
Widget _framed(Widget child, {double width = _fieldWidth}) => Builder(
  builder: (context) => SidewaysSample(
    child: ContainerLayout(
      style: WidgetStyle(
        width: width,
        margin: EdgeInsets.all(context.theme.border.md),
      ),
      child: child,
    ),
  ),
);

/// Every Figma variant, a section per style.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          for (final variant in _variants)
            VariantCell(
              caption: variant.caption(style),
              child: _framed(
                width: _variantWidth,
                _Pin(
                  code: variant.code,
                  secure: variant.secure,
                  style: style,
                  reference: _reference,
                  error: variant.state == 'NEGATIVE' ? _variantErrorText : null,
                  disabled: variant.state == 'DISABLED',
                ),
              ),
            ),
        ],
      ),
  ],
);

const _streamingScenario = 'Streaming - log in on a new TV';
const _walletScenario = 'Wallet - unlock before paying';
const _deliveryScenario = 'Delivery - enter a parcel pickup number';
const _bankingScenario = 'Banking - approve a transfer';
const _clinicScenario = 'Clinic - retry after a mistyped entry';
const _messengerScenario = 'Messenger - first step after signing up';
const _ticketingScenario = 'Ticketing - hold while the booking is confirmed';
const _insuranceScenario = 'Insurance - sign a policy over a tinted screen';

const _streamingTitle = SampleText(
  th: 'เข้าสู่ระบบบนทีวี',
  en: 'Log in on your TV',
);
const _streamingLine = SampleText(
  th: 'เราส่งรหัสไปที่ s•••@example.com เพื่อเปิดใช้ทีวีห้องนั่งเล่น',
  en: 'We sent a code to s•••@example.com for the living room TV',
);
const _walletTitle = SampleText(th: 'ปลดล็อกกระเป๋าเงิน', en: 'Unlock wallet');
const _walletLine = SampleText(
  th: 'ร้านกาแฟบ้านสวน ยอดชำระ ฿185.00',
  en: 'Baan Suan Coffee, total ฿185.00',
);
const _deliveryTitle = SampleText(th: 'รับพัสดุ', en: 'Pick up a parcel');
const _deliveryLine = SampleText(
  th: 'จุดรับพัสดุสาขาอารีย์ รับได้ถึง 20:00 น. วันนี้',
  en: 'Ari parcel shop, pick up by 20:00 today',
);
const _bankingTitle = SampleText(th: 'ยืนยันการโอน', en: 'Confirm transfer');
const _bankingLine = SampleText(
  th: 'โอน ฿12,500.00 ให้ สมชาย ใจดี ตรวจรหัสอ้างอิงให้ตรงกับข้อความ',
  en: 'Send ฿12,500.00 to Somchai Jaidee. Match the reference with the message',
);
const _clinicTitle = SampleText(th: 'ลงทะเบียนคลินิก', en: 'Clinic sign-up');
const _clinicLine = SampleText(
  th: 'คลินิกทันตกรรมยิ้มสวย นัด 14 ม.ค. เวลา 10:30 น.',
  en: 'Smile Dental Clinic, appointment on 14 Jan at 10:30',
);
const _messengerTitle = SampleText(
  th: 'ยืนยันเบอร์ของคุณ',
  en: 'Verify your number',
);
const _messengerLine = SampleText(
  th: 'เราส่ง SMS ไปที่ 08•-•••-4721',
  en: 'We texted a code to 08•-•••-4721',
);
const _ticketingTitle = SampleText(th: 'จองตั๋ว', en: 'Book tickets');
const _ticketingLine = SampleText(
  th: 'ภาพยนตร์ ดาวเหนือ ที่นั่ง F7, F8 รวม ฿480',
  en: 'North Star, seats F7 and F8, ฿480 total',
);
const _insuranceTitle = SampleText(th: 'ลงนามกรมธรรม์', en: 'Sign policy');
const _insuranceLine = SampleText(
  th: 'คุณมาลี ศรีสุข เบี้ยประกันสุขภาพ ฿18,900 ต่อปี',
  en: 'Malee Srisuk, health premium ฿18,900 a year',
);

/// A scene: [title], a line of context, then [field] under it.
Widget _scene(
  BuildContext context, {
  required SampleText title,
  required SampleText line,
  required Widget field,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(title.of(context)), Text(line.of(context)), field],
);

ExampleScenario<StratumPinInput, PinInputKnobsArgs> _scenario(
  String name, {
  required SampleText title,
  required SampleText line,
  required Widget field,
  bool needsWholeStage = false,
}) => ExampleScenario(
  name: name,
  needsWholeStage: needsWholeStage,
  scene: (context) =>
      _scene(context, title: title, line: line, field: _framed(field)),
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumPinInput(
    semanticLabel: args.semanticLabel.valueOf(context),
    length: args.length.valueOf(context),
    autofocus: args.autofocus,
    secure: args.secure,
    errorText: args.errorText.build(context),
    reference: args.reference.build(context),
    referenceLabel: args.referenceLabel.build(context),
    codeLengthLabel: args.codeLengthLabel.build(context),
    filledCountLabel: args.filledCountLabel.build(context),
    style: args.style,
    disabled: args.disabled,
    customStyle: args.customStyle.build(context),
    onChanged: reportValue<String>(context, 'onChanged'),
    onCompleted: reportValue<String>(context, 'onCompleted'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _area,
    states: _states,
    motionTrigger: _errorTrigger,
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    _scenario(
      _streamingScenario,
      title: _streamingTitle,
      line: _streamingLine,
      field: const _Pin(),
    ),
    _scenario(
      _walletScenario,
      title: _walletTitle,
      line: _walletLine,
      field: const _Pin(semanticLabel: _pinLabel, length: 4),
    ),
    _scenario(
      _deliveryScenario,
      title: _deliveryTitle,
      line: _deliveryLine,
      field: const _Pin(semanticLabel: _codeLabel, secure: false),
    ),
    _scenario(
      _bankingScenario,
      title: _bankingTitle,
      line: _bankingLine,
      field: const _Pin(semanticLabel: _smsLabel, reference: _reference),
    ),
    _scenario(
      _clinicScenario,
      title: _clinicTitle,
      line: _clinicLine,
      field: const _Pin(
        semanticLabel: _codeLabel,
        code: '123456',
        error: _errorText,
      ),
    ),
    _scenario(
      _messengerScenario,
      title: _messengerTitle,
      line: _messengerLine,
      field: const _Pin(semanticLabel: _codeLabel, autofocus: true),
      needsWholeStage: true,
    ),
    _scenario(
      _ticketingScenario,
      title: _ticketingTitle,
      line: _ticketingLine,
      field: const _Pin(
        semanticLabel: _codeLabel,
        code: '123456',
        disabled: true,
      ),
    ),
    ExampleScenario(
      name: _insuranceScenario,
      scene: (context) => ContainerLayout(
        style: WidgetStyle(
          backgroundColor: context.theme.color.background.color.gray,
        ),
        child: _scene(
          context,
          title: _insuranceTitle,
          line: _insuranceLine,
          field: _framed(
            const _Pin(
              semanticLabel: _codeLabel,
              style: StratumFieldStyle.shaded,
            ),
          ),
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
