import '../kit/figma_variant.dart';

import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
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
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'barcode_knobs.dart';
import 'code_figma_examples.dart';

part 'barcode.stories.g.dart';
part 'barcode.stories.usage.g.dart';

/// A coupon code as code 128 bars, with the code under them.
@UsageExample.show()
Widget _code128(BuildContext context) =>
    StratumBarcode(data: 'SAVE-2026-0417', customWidth: 260);

/// A product number as an EAN-13, which holds 13 digits.
@UsageExample.show()
Widget _ean13(BuildContext context) => StratumBarcode(
  data: '8850999320106',
  type: StratumBarcodeType.ean13,
  customWidth: 260,
);

/// An EAN-13 whose check digit is wrong shows the error look.
@UsageExample.show()
Widget _error(BuildContext context) => StratumBarcode(
  data: '8850999320105',
  type: StratumBarcodeType.ean13,
  customWidth: 260,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002391-350430',
  ),
  usage: _$usage,
  dos: [
    'Pass the digits or letters your backend sends as `data`, and pick the '
        '`type` that holds them, such as `ean13` for 13 digits.',
    'Keep the readable text on with `showText` so a person can type the '
        'number when a scan fails.',
    'Set `expired` with `onRefreshPressed` when a code stops working, so the '
        'EndUser can ask for a new one.',
  ],
  donts: [
    'Recolor the bars or flip them in a dark theme; they stay dark on white '
        'so a scanner reads them.',
    'Use it for a link or a ticket; use `StratumQrCode` instead.',
  ],
  accessibility: [
    'A screen reader reads the code as one image named `Barcode`, or your '
        '`semanticLabel`, then the shown text; the raw data stays silent when '
        'the text is hidden.',
    'A change to expired is announced once; a code that is already expired '
        'reads its label, then `Code expired`.',
    'Tab reaches only the Refresh button, when it shows; Enter and Space '
        'press it.',
    'The bars draw dark on white in every theme and mode, and the readable '
        'text, state text, icons, and Refresh button draw under the light '
        'theme, so contrast holds in a dark app.',
    'The expired and error looks pair an icon and text with the dim and '
        'blur, so color is never the only cue.',
    'The readable text grows with the text scale and the card grows taller; '
        'the bars keep their size.',
    'Reduced motion stops the skeleton shimmer, and a state change shows its '
        'new look at once.',
  ],
);

const meta = Meta(StratumBarcode.new, argsType: BarcodeKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Barcode',
  path: CatalogFolder.qrCodeAndBarcode,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The coupon every story encodes.
const _couponCode = 'SAVE-2026-0417';

/// The width of the barcode of the Accessibility scenarios, in px.
const _cardWidth = 300.0;

/// A fresh set of knobs: one per constructor param the page shows, in
/// constructor order.
BarcodeKnobsArgs _knobs() => BarcodeKnobsArgs(
  data: presetKnob('data', barcodeDataPresets),
  semanticLabel: presetKnob('semanticLabel', barcodeSemanticLabelPresets),
  expiredText: presetKnob('expiredText', barcodeExpiredTextPresets),
  refreshLabel: presetKnob('refreshLabel', barcodeRefreshLabelPresets),
  errorText: presetKnob('errorText', barcodeErrorTextPresets),
  customWidth: presetKnob('customWidth', barcodeCustomWidthPresets),
  customHeight: presetKnob('customHeight', barcodeCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BarcodeKnobsArgs _fixedKnobs() => BarcodeKnobsArgs.fixed(
  data: barcodeDataPresets.first,
  semanticLabel: barcodeSemanticLabelPresets.first,
  expiredText: barcodeExpiredTextPresets.first,
  refreshLabel: barcodeRefreshLabelPresets.first,
  errorText: barcodeErrorTextPresets.first,
  customWidth: barcodeCustomWidthPresets.first,
  customHeight: barcodeCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBarcode _frameChild(BuildContext context, BarcodeKnobsArgs args) =>
    const StratumBarcode(data: _couponCode);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumBarcode(
    data: args.data.build(context),
    showText: args.showText,
    semanticLabel: args.semanticLabel.build(context),
    expiredText: args.expiredText.build(context),
    refreshLabel: args.refreshLabel.build(context),
    errorText: args.errorText.build(context),
    expired: args.expired,
    type: args.type,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    loading: args.loading,
    themeMode: args.themeMode,
    onRefreshPressed: args.refreshable
        ? reportCallback(context, 'onRefreshPressed')
        : null,
  ),
);

/// The width of one barcode of the Variants story, in px.
const _variantWidth = 320.0;

/// A barcode of the Variants story at [_variantWidth].
Widget _cell(StratumBarcode barcode) =>
    FigmaFrame(width: _variantWidth, child: barcode);

/// The sample code Figma draws in its Code 128 variants.
const _variantCode = 'STRATUM-2026';

/// The Figma variant of each symbology in its code state.
const _typeVariants = <StratumBarcodeType, _BarcodeVariant>{
  StratumBarcodeType.code128: _BarcodeVariant(
    'CODE_128',
    '40002391:349640',
    _variantCode,
  ),
  StratumBarcodeType.ean13: _BarcodeVariant(
    'EAN_13',
    '40002391:349719',
    '5901234123457',
  ),
  StratumBarcodeType.ean8: _BarcodeVariant(
    'EAN_8',
    '40002391:349798',
    '96385074',
  ),
  StratumBarcodeType.upcA: _BarcodeVariant(
    'UPC_A',
    '40002391:349877',
    '036000291452',
  ),
  StratumBarcodeType.upcE: _BarcodeVariant(
    'UPC_E',
    '40002391:349956',
    '01234565',
  ),
  StratumBarcodeType.code39: _BarcodeVariant(
    'CODE_39',
    '40002391:350035',
    'STRATUM 39',
  ),
  StratumBarcodeType.code93: _BarcodeVariant(
    'CODE_93',
    '40002391:350114',
    'STRATUM93',
  ),
  StratumBarcodeType.itf: _BarcodeVariant('ITF', '40002391:350193', '12345678'),
  StratumBarcodeType.itf14: _BarcodeVariant(
    'ITF_14',
    '40002391:350272',
    '15400141288763',
  ),
  StratumBarcodeType.codabar: _BarcodeVariant(
    'CODABAR',
    '40002391:350351',
    '40156',
  ),
};

/// A code-state Figma variant: its type value, node id, and sample code.
final class _BarcodeVariant {
  const _BarcodeVariant(this.type, this.node, this.data);

  final String type;
  final String node;
  final String data;

  String get caption => '🔖 type=$type, 🚦 state=CODE · $node';
}

/// Every symbology, state, and text and height choice, each labelled with
/// the value it shows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'type',
      cells: [
        for (final MapEntry(:key, :value) in _typeVariants.entries)
          VariantCell(
            caption: value.caption,
            child: _cell(StratumBarcode(data: value.data, type: key)),
          ),
      ],
    ),
    VariantSection(
      title: 'state',
      cells: [
        VariantCell(
          caption: '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
          child: _cell(const StratumBarcode(data: _variantCode)),
        ),
        VariantCell(
          caption: '🔖 type=CODE_128, 🚦 state=LOADING · 40002391:349646',
          child: _cell(const StratumBarcode(loading: true)),
        ),
        VariantCell(
          caption: '🔖 type=CODE_128, 🚦 state=EXPIRED · 40002391:349663',
          child: _cell(
            StratumBarcode(
              data: _variantCode,
              expired: true,
              onRefreshPressed: () {},
            ),
          ),
        ),
        VariantCell(
          caption: '🔖 type=CODE_128, 🚦 state=ERROR · 40002391:349653',
          child: _cell(const StratumBarcode()),
        ),
      ],
    ),
    VariantSection(
      title: 'showText',
      cells: [
        VariantCell(
          caption: '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
          child: _cell(const StratumBarcode(data: _variantCode)),
        ),
        VariantCell(
          caption: 'false',
          child: _cell(
            const StratumBarcode(data: _couponCode, showText: false),
          ),
        ),
      ],
    ),
    VariantSection(
      title: 'customHeight',
      cells: [
        VariantCell(
          caption: '40',
          child: _cell(
            const StratumBarcode(data: _couponCode, customHeight: 40),
          ),
        ),
        VariantCell(
          caption: '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
          child: _cell(const StratumBarcode(data: _variantCode)),
        ),
        VariantCell(
          caption: '120',
          child: _cell(
            const StratumBarcode(data: _couponCode, customHeight: 120),
          ),
        ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The barcode the Accessibility scenarios draw: expired, so its one Tab stop
/// and its state text show.
Widget _scene(BuildContext context) => SizedBox(
  width: _cardWidth,
  child: StratumBarcode(
    data: _couponCode,
    expired: true,
    onRefreshPressed: () {},
  ),
);

final _motionTrigger = MotionTrigger(
  label: const SampleText(th: 'ทำให้โค้ดหมดอายุ', en: 'Expire the code'),
  build: (context, triggered) => SizedBox(
    width: _cardWidth,
    child: StratumBarcode(
      data: _couponCode,
      expired: triggered,
      onRefreshPressed: () {},
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the dim, the blur, and the colors.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แสดงโค้ด', en: 'Code'),
    cue: const SampleText(
      th: 'แถบสีเข้มบนการ์ดสีขาว และตัวอักษรของโค้ดใต้แถบ',
      en: 'Dark bars on a white card, with the code as text under them',
    ),
    build: (context) => const SizedBox(
      width: _cardWidth,
      child: StratumBarcode(data: _couponCode),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'กรอบโครงว่างสูงเท่าโค้ด',
      en: 'An empty skeleton as high as the code',
    ),
    build: (context) =>
        const SizedBox(width: _cardWidth, child: StratumBarcode(loading: true)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'หมดอายุ', en: 'Expired'),
    cue: const SampleText(
      th: 'ไอคอน ข้อความ "Code expired" และปุ่มรีเฟรช',
      en: 'An icon, the text "Code expired", and the Refresh button',
    ),
    build: _scene,
  ),
  AccessibilityState(
    name: const SampleText(th: 'แสดงไม่ได้', en: 'Error'),
    cue: const SampleText(
      th: 'ไอคอนและข้อความ "Can\'t show code"',
      en: 'An icon and the text "Can\'t show code"',
    ),
    build: (context) =>
        const SizedBox(width: _cardWidth, child: StratumBarcode()),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _scene,
    motionTrigger: _motionTrigger,
    states: _contrastStates,
    gestureAlternatives: const [
      GestureAlternative(
        gesture: SampleText(th: 'แตะปุ่มรีเฟรช', en: 'Tap the Refresh button'),
        alternative: SampleText(
          th: 'กด Tab ไปที่ปุ่มรีเฟรช แล้วกด Enter หรือ Space',
          en: 'Tab to the Refresh button, then press Enter or Space',
        ),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: barcodeExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
