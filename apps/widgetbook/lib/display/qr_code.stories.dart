import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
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
import 'image_knobs.dart' show samplePicturePath;
import 'qr_code_knobs.dart';
import 'code_figma_examples.dart';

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
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002391-349639',
  ),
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
          caption: '🚦 state=CODE, 🔘 logo=False · 40002391:349501',
          child: StratumQrCode(data: _ticketLink),
        ),
        const VariantCell(
          caption: '🚦 state=LOADING, 🔘 logo=False · 40002391:349505',
          child: StratumQrCode(data: _ticketLink, loading: true),
        ),
        VariantCell(
          caption: '🚦 state=EXPIRED, 🔘 logo=False · 40002391:349514',
          child: StratumQrCode(
            data: _ticketLink,
            expired: true,
            onRefreshPressed: () {},
          ),
        ),
        const VariantCell(
          caption: '🚦 state=ERROR, 🔘 logo=False · 40002391:349508',
          child: StratumQrCode(),
        ),
      ],
    ),
    const VariantSection(
      title: 'logo',
      cells: [
        VariantCell(
          caption: '🚦 state=CODE, 🔘 logo=False · 40002391:349501',
          child: StratumQrCode(data: _ticketLink),
        ),
        VariantCell(
          caption: '🚦 state=CODE, 🔘 logo=True · 40002391:349568',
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
          caption: '🚦 state=CODE, 🔘 logo=False · 40002391:349501',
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

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: qrCodeExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
