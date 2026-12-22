import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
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
import 'image_knobs.dart' show samplePicturePath;
import 'qr_code_knobs.dart';

part 'qr_code.stories.g.dart';
part 'qr_code.stories.usage.g.dart';

/// A ticket link as a plain code.
@UsageExample.show()
Widget _plain(BuildContext context) =>
    StratumQrCode(data: 'https://example.com/tickets/TH-2026-0417');

/// The same link with the app's logo at the center.
@UsageExample.show()
Widget _withLogo(BuildContext context) => StratumQrCode(
  data: 'https://example.com/tickets/TH-2026-0417',
  logo: AssetImage('assets/sample_image.png'),
);

/// An expired ticket, with a Refresh button that asks for a new one.
@UsageExample.show()
Widget _expired(BuildContext context) => StratumQrCode(
  data: 'https://example.com/tickets/TH-2026-0417',
  expired: true,
  onRefreshPressed: () {},
);

final _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Pass the text your backend sends as `data`; the code encodes it as it '
        'is.',
    'Give `semanticLabel` a name that says what the code opens, such as '
        '`Concert ticket QR code`.',
    'Set `expired` with `onRefreshPressed` when a code stops working, so the '
        'EndUser can ask for a new one.',
  ],
  donts: [
    'Recolor the code or flip it in a dark theme; it stays dark on white so '
        'a phone camera reads it.',
    'Use it for a product number in bars; use `StratumBarcode` instead.',
  ],
  accessibility: [
    'A screen reader reads the code as one image named `QR code`, or your '
        '`semanticLabel`; it never reads the data.',
    'A change to expired is announced once; a code that is already expired '
        'reads its label, then `Code expired`.',
    'Tab reaches only the Refresh button, when it shows; Enter and Space '
        'press it.',
    'The modules draw dark on white in every theme and mode, and the state '
        'text, icons, and Refresh button draw under the light theme, so '
        'contrast holds in a dark app.',
    'The expired and error looks pair an icon and text with the dim and '
        'blur, so color is never the only cue.',
    'The state texts wrap at 200% text scale and the card grows taller; the '
        'code keeps its size.',
    'Reduced motion stops the skeleton shimmer, and a state change shows its '
        'new look at once.',
  ],
);

const meta = Meta(StratumQrCode.new, argsType: QrCodeKnobs.new);

final componentMeta = ComponentMeta(
  name: 'QR code',
  path: CatalogFolder.qrCodeAndBarcode,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The text every story encodes.
const _ticketLink = 'https://example.com/tickets/TH-2026-0417';

/// The width of the cards of the Example story, in px.
const _cardWidth = 260.0;

/// A fresh set of knobs: one per constructor param the page shows, in
/// constructor order.
QrCodeKnobsArgs _knobs() => QrCodeKnobsArgs(
  data: presetKnob('data', qrDataPresets),
  logo: presetKnob('logo', qrLogoPresets),
  semanticLabel: presetKnob('semanticLabel', qrSemanticLabelPresets),
  expiredText: presetKnob('expiredText', qrExpiredTextPresets),
  refreshLabel: presetKnob('refreshLabel', qrRefreshLabelPresets),
  errorText: presetKnob('errorText', qrErrorTextPresets),
  customSize: presetKnob('customSize', qrCustomSizePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
QrCodeKnobsArgs _fixedKnobs() => QrCodeKnobsArgs.fixed(
  data: qrDataPresets.first,
  logo: qrLogoPresets.first,
  semanticLabel: qrSemanticLabelPresets.first,
  expiredText: qrExpiredTextPresets.first,
  refreshLabel: qrRefreshLabelPresets.first,
  errorText: qrErrorTextPresets.first,
  customSize: qrCustomSizePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumQrCode _frameChild(BuildContext context, QrCodeKnobsArgs args) =>
    const StratumQrCode(data: _ticketLink);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumQrCode(
    data: args.data.build(context),
    logo: args.logo.build(context),
    semanticLabel: args.semanticLabel.build(context),
    expiredText: args.expiredText.build(context),
    refreshLabel: args.refreshLabel.build(context),
    errorText: args.errorText.build(context),
    expired: args.expired,
    customSize: args.customSize.build(context),
    loading: args.loading,
    themeMode: args.themeMode,
    onRefreshPressed: args.refreshable
        ? reportCallback(context, 'onRefreshPressed')
        : null,
  ),
);

/// Every state and size of the code, labelled with the value it shows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'state',
      cells: [
        const VariantCell(
          caption: 'code',
          child: StratumQrCode(data: _ticketLink),
        ),
        const VariantCell(
          caption: 'loading',
          child: StratumQrCode(data: _ticketLink, loading: true),
        ),
        VariantCell(
          caption: 'expired',
          child: StratumQrCode(
            data: _ticketLink,
            expired: true,
            onRefreshPressed: () {},
          ),
        ),
        const VariantCell(caption: 'error', child: StratumQrCode()),
      ],
    ),
    const VariantSection(
      title: 'logo',
      cells: [
        VariantCell(
          caption: 'none',
          child: StratumQrCode(data: _ticketLink),
        ),
        VariantCell(
          caption: 'logo',
          child: StratumQrCode(
            data: _ticketLink,
            logo: AssetImage(samplePicturePath),
          ),
        ),
      ],
    ),
    const VariantSection(
      title: 'customSize',
      cells: [
        VariantCell(
          caption: '120 (the least)',
          child: StratumQrCode(data: _ticketLink, customSize: 120),
        ),
        VariantCell(
          caption: '200 (default)',
          child: StratumQrCode(data: _ticketLink),
        ),
        VariantCell(
          caption: '280',
          child: StratumQrCode(data: _ticketLink, customSize: 280),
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

/// The code the Accessibility scenarios draw: expired, so its one Tab stop
/// and its state text show.
Widget _scene(BuildContext context) =>
    StratumQrCode(data: _ticketLink, expired: true, onRefreshPressed: () {});

final _motionTrigger = MotionTrigger(
  label: const SampleText(th: 'ทำให้โค้ดหมดอายุ', en: 'Expire the code'),
  build: (context, triggered) => StratumQrCode(
    data: _ticketLink,
    expired: triggered,
    onRefreshPressed: () {},
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the dim, the blur, and the colors.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แสดงโค้ด', en: 'Code'),
    cue: const SampleText(
      th: 'โมดูลสีเข้มบนการ์ดสีขาว',
      en: 'Dark modules on a white card',
    ),
    build: (context) => const StratumQrCode(data: _ticketLink),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'กรอบโครงว่างขนาดเท่าโค้ด',
      en: 'An empty skeleton the size of the code',
    ),
    build: (context) => const StratumQrCode(loading: true),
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
    build: (context) => const StratumQrCode(),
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

const _eventsScenario = 'Events - concert ticket at the door';
const _bankingScenario = 'Banking - pay by scanning a code';
const _transitScenario = 'Transit - day pass that expired';

const _concertName = SampleText(th: 'คอนเสิร์ตริมน้ำ', en: 'Riverside concert');
const _concertDetail = SampleText(
  th: 'ประตู 3 · ที่นั่ง B12 · 19:00',
  en: 'Gate 3 · Seat B12 · 7:00 PM',
);
const _concertLabel = SampleText(
  th: 'คิวอาร์โค้ดบัตรคอนเสิร์ต',
  en: 'Concert ticket QR code',
);
const _transferName = SampleText(th: 'โอนเงินให้ร้านค้า', en: 'Pay the shop');
const _transferDetail = SampleText(
  th: 'ยอดชำระ ฿1,290',
  en: 'Amount due ฿1,290',
);
const _transferLabel = SampleText(
  th: 'คิวอาร์โค้ดรับชำระเงิน',
  en: 'Payment QR code',
);
const _passName = SampleText(th: 'บัตรโดยสารรายวัน', en: 'Day pass');
const _passDetail = SampleText(
  th: 'ใช้ได้ถึง 23:59 น. เมื่อวาน',
  en: 'Valid until 11:59 PM yesterday',
);
const _passLabel = SampleText(
  th: 'คิวอาร์โค้ดบัตรโดยสาร',
  en: 'Transit pass QR code',
);
const _passExpired = SampleText(th: 'บัตรหมดอายุแล้ว', en: 'Pass expired');
const _passRefresh = SampleText(th: 'ซื้อบัตรใหม่', en: 'Buy a new pass');

/// A [code] under its [name] and [detail], as a pass or a payment screen
/// draws them.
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

Widget _eventsScene(BuildContext context) => _card(
  context,
  name: _concertName,
  detail: _concertDetail,
  code: StratumQrCode(
    data: _ticketLink,
    semanticLabel: _concertLabel.of(context),
    customSize: 180,
  ),
);

Widget _bankingScene(BuildContext context) => _card(
  context,
  name: _transferName,
  detail: _transferDetail,
  code: StratumQrCode(
    data: 'https://example.com/pay/INV-2041?amount=1290',
    logo: const AssetImage(samplePicturePath),
    semanticLabel: _transferLabel.of(context),
    customSize: 180,
  ),
);

Widget _transitScene(BuildContext context) => _card(
  context,
  name: _passName,
  detail: _passDetail,
  code: StratumQrCode(
    data: 'https://example.com/pass/DP-88213',
    semanticLabel: _passLabel.of(context),
    expiredText: _passExpired.of(context),
    refreshLabel: _passRefresh.of(context),
    expired: true,
    customSize: 180,
    onRefreshPressed: () {},
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _eventsScenario, scene: _eventsScene),
    ExampleScenario(name: _bankingScenario, scene: _bankingScene),
    ExampleScenario(name: _transitScenario, scene: _transitScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
