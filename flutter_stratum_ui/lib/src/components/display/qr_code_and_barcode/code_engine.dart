import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';

const int _cacheCapacity = 64;

/// How far a bar's edge may sit from the code's edge and still touch it.
const double _edgeTolerance = 1e-9;

final _Lru<(String, bool), QrMatrix?> _qrCache = _Lru();
final _Lru<(String, StratumBarcodeType), BarLine?> _barCache = _Lru();

/// Internal. Square module matrix; no barcode type leaks out.
final class QrMatrix {
  new _(this.size, this._dark);

  /// Modules per side.
  final int size;
  final Uint8List _dark;

  /// Whether the module at column [x] and row [y] is dark.
  bool isDark(int x, int y) => _dark[y * size + x] == 1;
}

/// Internal. Bars in narrow-bar units plus the text the type prints.
final class BarLine {
  new _(this.bars, this.totalUnits, this.text, this.frameUnits);

  /// Each dark bar's start and width, in narrow-bar units, the frame left out.
  final List<(double start, double width)> bars;

  /// Full width of the code, in narrow-bar units.
  final double totalUnits;

  /// The human-readable text the type prints under the bars.
  final String text;

  /// The thickness, in narrow-bar units, of the frame around the bars; 0 for a
  /// type with none.
  final double frameUnits;
}

/// Encodes [data] as a QR matrix, or returns `null` when it does not fit.
///
/// A code with a logo encodes at level H, one without at level M.
QrMatrix? qrMatrixOf(String data, {required bool hasLogo}) =>
    _qrCache.putIfAbsent((data, hasLogo), () => _buildQr(data, hasLogo));

/// Encodes [data] as bars of [type], or returns `null` when it is unfit.
BarLine? barLineOf(String data, StratumBarcodeType type) =>
    _barCache.putIfAbsent((data, type), () => _buildBars(data, type));

QrMatrix? _buildQr(String data, bool hasLogo) {
  if (data.isEmpty) return null;
  final barcode = Barcode.qrCode(
    errorCorrectLevel: hasLogo
        ? BarcodeQRCorrectionLevel.high
        : BarcodeQRCorrectionLevel.medium,
  );
  if (_exceedsLength(barcode, data)) return null;
  final elements = _drain(
    () => barcode.make(data, width: 1, height: 1, drawText: false),
  );
  final bars = elements?.whereType<BarcodeBar>().toList();
  if (bars == null || bars.isEmpty) return null;

  final size = (1 / bars.first.height).round();
  final dark = Uint8List(size * size);
  for (final bar in bars.where((bar) => bar.black)) {
    final row = (bar.top * size).round();
    final from = (bar.left * size).round();
    final to = (bar.right * size).round();
    for (var x = from; x < to; x++) {
      dark[row * size + x] = 1;
    }
  }
  return QrMatrix._(size, dark);
}

BarLine? _buildBars(String data, StratumBarcodeType type) {
  if (data.isEmpty) return null;
  final barcode = _barcodeOf(type);
  if (_exceedsLength(barcode, data)) return null;
  final elements = _drain(
    () => barcode.make(data, width: 1, height: 1, drawText: false),
  );
  final labelled = _drain(
    () => barcode.make(
      data,
      width: 1,
      height: 1,
      drawText: true,
      fontHeight: 0.1,
    ),
  );
  if (elements == null || labelled == null) return null;

  final dark = elements
      .whereType<BarcodeBar>()
      .where((bar) => bar.black)
      .toList();
  // A frame has a bar across the whole width at the top and bottom and one at
  // each side edge; its height and width shares agree in a 1 by 1 code.
  final across = dark.where((bar) => bar.width >= 1 - _edgeTolerance);
  final thickness = across.isEmpty ? 0.0 : across.first.height;
  final bars = across.isEmpty
      ? dark
      : dark
            .where(
              (bar) =>
                  bar.left > _edgeTolerance && bar.right < 1 - _edgeTolerance,
            )
            .toList();
  if (bars.isEmpty) return null;

  final unit = bars.map((bar) => bar.width).reduce((a, b) => a < b ? a : b);
  final texts = labelled.whereType<BarcodeText>().toList()
    ..sort((a, b) => a.left.compareTo(b.left));

  return BarLine._(
    [for (final bar in bars) (bar.left / unit, bar.width / unit)],
    1 / unit,
    texts.map((text) => text.text).join(),
    thickness / unit,
  );
}

/// Whether [data] is longer in UTF-8 bytes than [barcode] holds; `make` never
/// checks it. A string with more UTF-16 units than the limit has at least that
/// many bytes, so the common oversized case costs no encoding.
bool _exceedsLength(Barcode barcode, String data) =>
    data.length > barcode.maxLength ||
    utf8.encode(data).length > barcode.maxLength;

/// Runs [make] to its end once; `null` when the encoder raises, since data it
/// cannot encode is unfit data, whether it fails up front or mid-stream.
List<BarcodeElement>? _drain(Iterable<BarcodeElement> Function() make) {
  try {
    return make().toList();
  } on Exception {
    return null;
  }
}

Barcode _barcodeOf(StratumBarcodeType type) => switch (type) {
  StratumBarcodeType.code128 => Barcode.code128(),
  StratumBarcodeType.ean13 => Barcode.ean13(),
  StratumBarcodeType.ean8 => Barcode.ean8(),
  StratumBarcodeType.upcA => Barcode.upcA(),
  StratumBarcodeType.upcE => Barcode.upcE(),
  StratumBarcodeType.code39 => Barcode.code39(),
  StratumBarcodeType.code93 => Barcode.code93(),
  StratumBarcodeType.itf => Barcode.itf(),
  StratumBarcodeType.itf14 => Barcode.itf14(),
  StratumBarcodeType.codabar => Barcode.codabar(),
};

/// Least-recently-used memo that also remembers `null` results.
final class _Lru<K, V> {
  final LinkedHashMap<K, V> _map = LinkedHashMap();

  V putIfAbsent(K key, V Function() build) {
    if (_map.containsKey(key)) {
      final value = _map.remove(key) as V;
      _map[key] = value;
      return value;
    }
    final value = build();
    _map[key] = value;
    if (_map.length > _cacheCapacity) _map.remove(_map.keys.first);
    return value;
  }
}
