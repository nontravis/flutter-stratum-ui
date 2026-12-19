// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'barcode.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'StratumBarcode(data: \'SAVE-2026-0417\', customWidth: 260)',
    caption: 'A coupon code as code 128 bars, with the code under them.',
    build: _code128,
  ),
  ShowUsage(
    code: 'StratumBarcode(\n  data: \'8850999320106\',\n  type: StratumBarcodeType.ean13,\n  customWidth: 260,\n)',
    caption: 'A product number as an EAN-13, which holds 13 digits.',
    build: _ean13,
  ),
  ShowUsage(
    code: 'StratumBarcode(\n  data: \'8850999320105\',\n  type: StratumBarcodeType.ean13,\n  customWidth: 260,\n)',
    caption: 'An EAN-13 whose check digit is wrong shows the error look.',
    build: _error,
  ),
];
