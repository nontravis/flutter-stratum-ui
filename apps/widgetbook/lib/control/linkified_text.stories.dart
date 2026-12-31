import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/link/linkified_text.dart';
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
import 'linkified_text_knobs.dart';

part 'linkified_text.stories.g.dart';
part 'linkified_text.stories.usage.g.dart';

/// Opens only the schemes it expects: the address comes from the text as
/// written and a link's label may differ from it.
@UsageExample.show()
Widget _example(BuildContext context) => LinkifiedText(
  text: 'Read the [terms](https://example.com/terms) or write to help@example.com.',
  onLinkPressed: (uri) {
    const allowed = {'http', 'https', 'mailto'};
    if (!allowed.contains(uri.scheme)) return;
    // Open the address with your own launcher; Stratum never opens one.
  },
);

final _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Allowlist the scheme of each address in `onLinkPressed` before you '
        'launch it: the address comes from the text as written, and a '
        "link's label may differ from it.",
    'Give a link in the text a short label, such as `[terms](address)`, or '
        'write the bare address and let it stand for itself.',
    'Pass `isExternal` only to replace the default rule, which counts an '
        '`http` or `https` address as external.',
  ],
  donts: [
    'Use it for one link on a line of its own; `StratumLinkText` takes '
        'that.',
    'Expect markdown beyond links: emphasis, code, and an unclosed '
        '`[text](` show as written.',
    'Launch an address without checking its scheme.',
  ],
  accessibility: [
    'Each link is its own Tab stop and screen reader link, in reading '
        'order; an external link adds "opens in a new tab", or '
        '`externalLabel`, to its label.',
    'A disabled `LinkifiedText` has no Tab stop and every link reads '
        'disabled.',
    'An inline link is exempt from the 24 px target size, as the WCAG 2.5.8 '
        'inline exception allows.',
    'The underline and the outside icon keep a link recognizable without '
        'color.',
  ],
);

const meta = Meta(LinkifiedText.new, argsType: LinkifiedTextKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Linkified text',
  path: CatalogFolder.link,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width the running text wraps at.
const _runningTextWidth = 320.0;

const _opensLabel = SampleText(th: 'เปิดหน้าใหม่', en: 'Opens a new page');

const _runningPlain = SampleText(
  th:
      'อ่าน [ข้อกำหนดและเงื่อนไข](https://example.com/terms) และ '
      '[นโยบายความเป็นส่วนตัว](https://example.com/privacy) ก่อนดำเนินการต่อ',
  en:
      'Read the [terms & conditions](https://example.com/terms) and the '
      '[privacy notice](https://example.com/privacy) before you continue.',
);

/// An Arabic sentence with English link labels, for the right to left looks:
/// a sample in the language of the direction, so the bidi order of the
/// sentence's own punctuation reads correctly.
const _rightToLeftText =
    'اقرأ [terms & conditions](https://example.com/terms) و'
    '[privacy notice](https://example.com/privacy) قبل المتابعة.';

const _runningBare = SampleText(
  th: 'ดูรายละเอียดที่ https://example.com หรือ www.example.com',
  en: 'See https://example.com or www.example.com for details.',
);
const _runningEmail = SampleText(
  th: 'หากต้องการความช่วยเหลือ เขียนถึง help@example.com',
  en: 'For help, write to help@example.com.',
);
const _runningLong = SampleText(
  th:
      'เปิด [หน้าที่อธิบายข้อกำหนดและเงื่อนไขของบริการทั้งหมดอย่างละเอียด]'
      '(https://example.com/terms) แล้วอ่านต่อ',
  en:
      'Open [the page that explains the full terms and conditions of the '
      'whole service in detail](https://example.com/terms) and read on.',
);

final _texts = <RequiredPreset<String>>[
  RequiredPreset('Links', (context) => _runningPlain.of(context)),
  RequiredPreset('Bare addresses', (context) => _runningBare.of(context)),
  RequiredPreset('Email', (context) => _runningEmail.of(context)),
  RequiredPreset('Long link', (context) => _runningLong.of(context)),
];

/// The rules `isExternal` can replace the default with.
final _externalRules = <Preset<bool Function(Uri uri)>>[
  const Preset.none(),
  Preset(
    'None external',
    (context) =>
        (uri) => false,
  ),
  Preset(
    'All external',
    (context) =>
        (uri) => true,
  ),
];

final _externalLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _opensLabel.of(context)),
];

final _styles = <Preset<TextStyle>>[
  const Preset.none(),
  Preset('Large', (context) => const TextStyle(fontSize: 20)),
  Preset(
    'Muted',
    (context) => TextStyle(color: context.theme.color.text.defaults.secondary),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
LinkifiedTextKnobsArgs _knobs() => LinkifiedTextKnobsArgs(
  text: requiredPresetKnob('text', _texts),
  isExternal: presetKnob('isExternal', _externalRules),
  externalLabel: presetKnob('externalLabel', _externalLabels),
  style: presetKnob('style', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
LinkifiedTextKnobsArgs _fixedKnobs() => LinkifiedTextKnobsArgs.fixed(
  text: _texts.first,
  isExternal: _externalRules.first,
  externalLabel: _externalLabels.first,
  style: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
LinkifiedText _frameChild(BuildContext context, LinkifiedTextKnobsArgs args) =>
    LinkifiedText(text: 'Terms', onLinkPressed: (_) {});

/// The running text at its defaults, the Accessibility scenarios' component.
Widget _running(BuildContext context) => SizedBox(
  width: _runningTextWidth,
  child: LinkifiedText(
    text: Directionality.of(context) == TextDirection.rtl
        ? _rightToLeftText
        : _runningPlain.of(context),
    onLinkPressed: (_) {},
  ),
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ลิงก์ปกติ', en: 'Enabled'),
    cue: const SampleText(th: 'เส้นใต้คำ', en: 'The underline'),
    build: _running,
  ),
  AccessibilityState(
    name: const SampleText(th: 'ลิงก์ภายนอก', en: 'External'),
    cue: const SampleText(
      th: 'ไอคอนลูกศรออกนอกกรอบ',
      en: 'The outside-link icon',
    ),
    build: (context) => SizedBox(
      width: _runningTextWidth,
      child: LinkifiedText(
        text: _runningBare.of(context),
        onLinkPressed: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ข้อความจางลง และไม่มีวงโฟกัส',
      en: 'Fainter words and no focus ring',
    ),
    build: (context) => SizedBox(
      width: _runningTextWidth,
      child: LinkifiedText(
        text: _runningPlain.of(context),
        onLinkPressed: (_) {},
        disabled: true,
      ),
    ),
  ),
];

final _disableTrigger = MotionTrigger(
  label: const SampleText(th: 'ปิดใช้งานลิงก์', en: 'Disable the links'),
  build: (context, triggered) => SizedBox(
    width: _runningTextWidth,
    child: LinkifiedText(
      text: _runningPlain.of(context),
      onLinkPressed: (_) {},
      disabled: triggered,
    ),
  ),
);

/// One cell: [text] at [_runningTextWidth], or at [width].
VariantCell _cell(
  String caption,
  String text, {
  double width = _runningTextWidth,
  bool Function(Uri uri)? isExternal,
  bool disabled = false,
  TextDirection? direction,
}) {
  Widget child = LinkifiedText(
    text: text,
    onLinkPressed: (_) {},
    isExternal: isExternal,
    disabled: disabled,
  );
  if (direction != null) {
    child = Directionality(textDirection: direction, child: child);
  }
  return VariantCell(
    caption: caption,
    child: SizedBox(width: width, child: child),
  );
}

/// The sections of `LinkifiedText`: each link syntax, the external rule and
/// the disabled look, a link longer than the line, and right to left.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'Link syntax',
      cells: [
        _cell('links', _runningPlain.of(context)),
        _cell('bare addresses', _runningBare.of(context)),
        _cell('email', _runningEmail.of(context)),
      ],
    ),
    VariantSection(
      title: 'External rule and state',
      cells: [
        _cell('external (default)', _runningPlain.of(context)),
        _cell(
          'not external',
          _runningPlain.of(context),
          isExternal: (uri) => false,
        ),
        _cell('disabled', _runningPlain.of(context), disabled: true),
      ],
    ),
    VariantSection(
      title: 'Long link and direction',
      cells: [
        _cell(
          'link longer than the line',
          _runningLong.of(context),
          width: _runningTextWidth / 2,
        ),
        _cell('right to left', _rightToLeftText, direction: TextDirection.rtl),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    SizedBox(width: _runningTextWidth, child: child),
    args,
  ),
  builder: (context, args) => LinkifiedText(
    text: args.text.valueOf(context),
    onLinkPressed: reportValue<Uri>(context, 'onLinkPressed'),
    isExternal: args.isExternal.build(context),
    externalLabel: args.externalLabel.build(context),
    style: args.style.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _running,
    motionTrigger: _disableTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankingScenario = 'Banking: agreeing to the terms';
const _supportScenario = 'Support: reading a reply';
const _messageScenario = 'Messaging: reading a pasted message';
const _consentText = SampleText(
  th:
      'ฉันยอมรับ [ข้อกำหนดและเงื่อนไข](https://example.com/terms) และ '
      '[นโยบายความเป็นส่วนตัว](https://example.com/privacy) ของธนาคาร',
  en:
      'I agree to the [terms & conditions](https://example.com/terms) and '
      'the [privacy notice](https://example.com/privacy) of the bank.',
);
const _replyTitle = SampleText(
  th: 'ตอบกลับจากทีมช่วยเหลือ',
  en: 'Support reply',
);
const _replyText = SampleText(
  th:
      'ขอบคุณที่แจ้งเรา ขั้นตอนอยู่ที่ https://example.com/help หากยังไม่ได้ผล '
      'ตอบกลับมาที่ help@example.com',
  en:
      'Thanks for writing. The steps are at https://example.com/help; if '
      'they do not work, reply to help@example.com.',
);
const _messageSender = SampleText(th: 'มานี', en: 'Mali');
const _messageBody = SampleText(
  th:
      'ลองดูตั๋วที่ https://example.com/tickets นะ ถ้าติดปัญหาเขียนมาที่ '
      'help@example.com หรืออ่าน [คำถามที่พบบ่อย](https://example.com/faq)',
  en:
      'Check the tickets at https://example.com/tickets. If it fails, write '
      'to help@example.com or read the [FAQ](https://example.com/faq).',
);

Widget _bankingScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    LinkifiedText(text: _consentText.of(context), onLinkPressed: (_) {}),
  ],
);

Widget _supportScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_replyTitle.of(context)),
    LinkifiedText(text: _replyText.of(context), onLinkPressed: (_) {}),
  ],
);

Widget _messageScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_messageSender.of(context)),
    LinkifiedText(text: _messageBody.of(context), onLinkPressed: (_) {}),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankingScenario, scene: _bankingScene),
    ExampleScenario(name: _supportScenario, scene: _supportScene),
    ExampleScenario(name: _messageScenario, scene: _messageScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
