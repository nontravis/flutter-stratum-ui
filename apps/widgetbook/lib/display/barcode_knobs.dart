import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumBarcode` constructor param, the `argsType` of its
/// stories.
///
/// `onRefreshPressed` has no field: `refreshable` decides whether the story
/// passes a callback that reports `onRefreshPressed called`.
class BarcodeKnobs {
  const BarcodeKnobs({
    required this.data,
    this.showText = true,
    required this.semanticLabel,
    required this.expiredText,
    required this.refreshLabel,
    required this.errorText,
    this.expired = false,
    this.type = StratumBarcodeType.code128,
    required this.customWidth,
    required this.customHeight,
    this.loading = false,
    this.themeMode,
    this.refreshable = false,
  });

  final Preset<String> data;
  final bool showText;
  final Preset<String> semanticLabel;
  final Preset<String> expiredText;
  final Preset<String> refreshLabel;
  final Preset<String> errorText;
  final bool expired;
  final StratumBarcodeType type;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool loading;
  final ThemeMode? themeMode;
  final bool refreshable;
}

/// A coupon code and a parcel number, which code 128 holds, an EAN-13 of 13
/// digits, then `Empty` and `None`, which show the error look.
final barcodeDataPresets = <Preset<String>>[
  Preset('Coupon code', (context) => 'SAVE-2026-0417'),
  Preset('Parcel number', (context) => 'SP240817TH0032'),
  Preset('EAN-13', (context) => '8850999320106'),
  Preset('Empty', (context) => ''),
  const Preset.none(),
];

const _sampleLabel = SampleText(
  th: 'บาร์โค้ดคูปองส่วนลด',
  en: 'Discount coupon barcode',
);
const _sampleExpiredText = SampleText(
  th: 'คูปองนี้หมดอายุแล้ว',
  en: 'This coupon has expired',
);
const _sampleRefreshLabel = SampleText(
  th: 'ขอคูปองใหม่',
  en: 'Get a new coupon',
);
const _sampleErrorText = SampleText(
  th: 'แสดงคูปองไม่ได้',
  en: 'The coupon cannot show',
);

/// `None`, which reads the built-in name, then a name of the app's own.
final barcodeSemanticLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample label', _sampleLabel.of),
];

/// `None`, which reads the built-in text, then a text of the app's own.
final barcodeExpiredTextPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample text', _sampleExpiredText.of),
];

/// `None`, which reads the built-in label, then a label of the app's own.
final barcodeRefreshLabelPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample label', _sampleRefreshLabel.of),
];

/// `None`, which reads the built-in text, then a text of the app's own.
final barcodeErrorTextPresets = <Preset<String>>[
  const Preset.none(),
  Preset('Sample text', _sampleErrorText.of),
];

/// `None`, which fills the parent's width, then 160, 240, and 320 px.
final barcodeCustomWidthPresets = customSizePresets(const [
  160.0,
  240.0,
  320.0,
]);

/// `None`, which draws bars 80 px high, then 40 and 120 px.
final barcodeCustomHeightPresets = customSizePresets(const [40.0, 120.0]);
