import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the QR codes, in Figma order.
final List<GalleryExample> qrCodeExamples = [
  (
    caption: 'Open a page on a phone',
    build: (context) => StratumQrCode(
      data: 'https://example.com/tickets/TH-2026-0417',
      semanticLabel: _ticketCode.of(context),
    ),
  ),
  (
    caption: 'Pay at a shop',
    build: (context) => StratumQrCode(
      data: 'https://example.com/pay/INV-2041',
      logo: const AssetImage('assets/sample_shop_mark.png'),
      semanticLabel: _paymentCode.of(context),
    ),
  ),
  (
    caption: 'A pass that ran out',
    build: (context) => RefreshableCode(
      build: (expired, onRefresh) => StratumQrCode(
        data: 'https://example.com/pass/DP-88213',
        semanticLabel: _dayPassCode.of(context),
        expired: expired,
        onRefreshPressed: onRefresh,
      ),
    ),
  ),
];

/// The Figma examples of the barcodes, in Figma order.
final List<GalleryExample> barcodeExamples = [
  (
    caption: 'A product at the till',
    build: (context) => StratumBarcode(
      data: '5901234123457',
      type: StratumBarcodeType.ean13,
      semanticLabel: _productCode.of(context),
      customWidth: _barcodeWidth,
    ),
  ),
  (
    caption: "A parcel's tracking number",
    build: (context) => StratumBarcode(
      data: 'TH2712345678',
      semanticLabel: _parcelCode.of(context),
      customWidth: _barcodeWidth,
    ),
  ),
  (
    caption: 'A coupon that ran out',
    build: (context) => RefreshableCode(
      build: (expired, onRefresh) => StratumBarcode(
        data: 'SAVE-2026-0417',
        semanticLabel: _couponCode.of(context),
        customWidth: _barcodeWidth,
        expired: expired,
        onRefreshPressed: onRefresh,
      ),
    ),
  ),
];

// MARK: - Texts

const _ticketCode = SampleText(
  th: 'คิวอาร์โค้ดหน้าตั๋ว',
  en: 'Ticket page QR code',
);
const _paymentCode = SampleText(
  th: 'คิวอาร์โค้ดชำระเงิน',
  en: 'Payment QR code',
);
const _dayPassCode = SampleText(
  th: 'คิวอาร์โค้ดบัตรรายวัน',
  en: 'Day pass QR code',
);
const _productCode = SampleText(th: 'บาร์โค้ดสินค้า', en: 'Product barcode');
const _parcelCode = SampleText(th: 'บาร์โค้ดพัสดุ', en: 'Parcel barcode');
const _couponCode = SampleText(th: 'บาร์โค้ดคูปอง', en: 'Coupon barcode');

// MARK: - Drawings

/// The width of the barcodes, in px.
const _barcodeWidth = 320.0;

/// A code that starts expired and comes back when Refresh is pressed.
class RefreshableCode extends StatefulWidget {
  const RefreshableCode({super.key, required this.build});

  /// Draws the code; `onRefresh` brings it back.
  final Widget Function(bool expired, VoidCallback onRefresh) build;

  @override
  State<RefreshableCode> createState() => _RefreshableCodeState();
}

class _RefreshableCodeState extends State<RefreshableCode> {
  bool _isExpired = true;

  void _refresh() => setState(() => _isExpired = false);

  @override
  Widget build(BuildContext context) => widget.build(_isExpired, _refresh);
}
