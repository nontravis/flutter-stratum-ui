import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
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
import 'barcode_knobs.dart';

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
  figma: null,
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

/// The width of the cards of the Example story, in px.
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
const _variantWidth = 240.0;

/// A barcode of the Variants story at [_variantWidth].
Widget _cell(StratumBarcode barcode) =>
    SizedBox(width: _variantWidth, child: barcode);

/// The sample number each symbology of the Variants story holds.
const _typeData = <StratumBarcodeType, String>{
  StratumBarcodeType.code128: 'SAVE-2026-0417',
  StratumBarcodeType.ean13: '8850999320106',
  StratumBarcodeType.ean8: '96385074',
  StratumBarcodeType.upcA: '036000291452',
  StratumBarcodeType.upcE: '01234565',
  StratumBarcodeType.code39: 'PARCEL-0032',
  StratumBarcodeType.code93: 'PARCEL0032',
  StratumBarcodeType.itf: '0123456789',
  StratumBarcodeType.itf14: '10012345000017',
  StratumBarcodeType.codabar: '123456',
};

/// Every symbology, state, and text and height choice, each labelled with
/// the value it shows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'type',
      cells: [
        for (final MapEntry(:key, :value) in _typeData.entries)
          VariantCell(
            caption: key.name,
            child: _cell(StratumBarcode(data: value, type: key)),
          ),
      ],
    ),
    VariantSection(
      title: 'state',
      cells: [
        VariantCell(
          caption: 'code',
          child: _cell(const StratumBarcode(data: _couponCode)),
        ),
        VariantCell(
          caption: 'loading',
          child: _cell(const StratumBarcode(loading: true)),
        ),
        VariantCell(
          caption: 'expired',
          child: _cell(
            StratumBarcode(
              data: _couponCode,
              expired: true,
              onRefreshPressed: () {},
            ),
          ),
        ),
        VariantCell(caption: 'error', child: _cell(const StratumBarcode())),
      ],
    ),
    VariantSection(
      title: 'showText',
      cells: [
        VariantCell(
          caption: 'true',
          child: _cell(const StratumBarcode(data: _couponCode)),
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
          caption: '80 (default)',
          child: _cell(const StratumBarcode(data: _couponCode)),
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

const _retailScenario = 'Retail - discount coupon at the till';
const _shopScenario = 'E-commerce - product label in a stock list';
const _parcelScenario = 'Logistics - parcel waybill for a courier';

const _couponName = SampleText(th: 'ส่วนลด 20%', en: '20% off');
const _couponDetail = SampleText(
  th: 'ยื่นให้แคชเชียร์สแกนก่อนชำระเงิน',
  en: 'Show it to the cashier before paying',
);
const _couponLabel = SampleText(
  th: 'บาร์โค้ดคูปองส่วนลด',
  en: 'Discount coupon barcode',
);
const _productName = SampleText(th: 'ผ้าไหมทอมือ', en: 'Handwoven silk scarf');
const _productDetail = SampleText(th: 'สต็อก 24 ชิ้น', en: '24 in stock');
const _productLabel = SampleText(th: 'บาร์โค้ดสินค้า', en: 'Product barcode');
const _parcelName = SampleText(th: 'พัสดุถึงผู้รับ', en: 'Parcel for pickup');
const _parcelDetail = SampleText(
  th: 'ให้พนักงานสแกนเมื่อรับของ',
  en: 'Let the courier scan it on handover',
);
const _parcelLabel = SampleText(th: 'บาร์โค้ดพัสดุ', en: 'Parcel barcode');

/// A [code] under its [name] and [detail], as a coupon or a label draws them.
Widget _card(
  BuildContext context, {
  required SampleText name,
  required SampleText detail,
  required Widget code,
}) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: context.theme.space.xs,
    style: WidgetStyle(
      width: _cardWidth,
      padding: EdgeInsets.all(context.theme.space.md),
    ),
    children: [Text(name.of(context)), Text(detail.of(context)), code],
  ),
);

Widget _retailScene(BuildContext context) => _card(
  context,
  name: _couponName,
  detail: _couponDetail,
  code: StratumBarcode(
    data: _couponCode,
    semanticLabel: _couponLabel.of(context),
  ),
);

Widget _shopScene(BuildContext context) => _card(
  context,
  name: _productName,
  detail: _productDetail,
  code: StratumBarcode(
    data: '8850999320106',
    type: StratumBarcodeType.ean13,
    semanticLabel: _productLabel.of(context),
    customHeight: 60,
  ),
);

Widget _parcelScene(BuildContext context) => _card(
  context,
  name: _parcelName,
  detail: _parcelDetail,
  code: StratumBarcode(
    data: 'SP240817TH0032',
    semanticLabel: _parcelLabel.of(context),
    customHeight: 100,
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _retailScenario, scene: _retailScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _parcelScenario, scene: _parcelScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
