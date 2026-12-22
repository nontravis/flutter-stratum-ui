import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'image_knobs.dart' show samplePicturePath;

/// One field per `StratumQrCode` constructor param, the `argsType` of its
/// stories.
///
/// `onRefreshPressed` has no field: `refreshable` decides whether the story
/// passes a callback that reports `onRefreshPressed called`.
class QrCodeKnobs {
  const QrCodeKnobs({
    required this.data,
    required this.logo,
    required this.semanticLabel,
    required this.expiredText,
    required this.refreshLabel,
    required this.errorText,
    this.expired = false,
    required this.customSize,
    this.loading = false,
    this.themeMode,
    this.refreshable = false,
  });

  final Preset<String> data;
  final Preset<ImageProvider> logo;
  final Preset<String> semanticLabel;
  final Preset<String> expiredText;
  final Preset<String> refreshLabel;
  final Preset<String> errorText;
  final bool expired;
  final Preset<double> customSize;
  final bool loading;
  final ThemeMode? themeMode;
  final bool refreshable;
}

/// The longest text a QR code holds is under 3,000 bytes, so this one fits no
/// code.
final _tooLongData = 'A' * 4000;

/// A link, a ticket number, then `Too long` and `Empty`, which show the error
/// look, and `None`, which is null.
final qrDataPresets = <Preset<String>>[
  Preset(
    'Ticket link',
    (context) => 'https://example.com/tickets/TH-2026-0417',
  ),
  Preset('Ticket number', (context) => 'TKT-2026-0417-A12'),
  Preset('Too long', (context) => _tooLongData),
  Preset('Empty', (context) => ''),
  const Preset.none(),
];

/// `None`, then the catalog's sample picture.
final qrLogoPresets = <Preset<ImageProvider>>[
  const Preset.none(),
  Preset('Sample logo', (context) => const AssetImage(samplePicturePath)),
];

const _sampleLabel = SampleText(
  th: 'คิวอาร์โค้ดบัตรคอนเสิร์ต',
  en: 'Concert ticket QR code',
);
const _sampleExpiredText = SampleText(
  th: 'บัตรนี้หมดอายุแล้ว',
  en: 'This ticket has expired',
);
const _sampleRefreshLabel = SampleText(
  th: 'ขอบัตรใหม่',
  en: 'Get a new ticket',
);
const _sampleErrorText = SampleText(
  th: 'แสดงบัตรไม่ได้',
  en: 'The ticket cannot show',
);

/// `None`, which reads the built-in name, then a name of the app's own.
final qrSemanticLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample label', _sampleLabel.of),
];

/// `None`, which reads the built-in text, then a text of the app's own.
final qrExpiredTextPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample text', _sampleExpiredText.of),
];

/// `None`, which reads the built-in label, then a label of the app's own.
final qrRefreshLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample label', _sampleRefreshLabel.of),
];

/// `None`, which reads the built-in text, then a text of the app's own.
final qrErrorTextPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample text', _sampleErrorText.of),
];

/// `None`, which draws the 200 px default, then 100 px (below the 120 px
/// floor), 160, and 280.
final qrCustomSizePresets = customSizePresets(const [100.0, 160.0, 280.0]);
