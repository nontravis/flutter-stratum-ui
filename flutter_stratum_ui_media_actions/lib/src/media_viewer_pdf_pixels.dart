import 'package:flutter/foundation.dart' show ChangeNotifier;

/// The pixels every PDF page on screen shares, so a file cannot draw the app
/// out of memory. Notifies when some come free.
class MediaViewerPdfPixels extends ChangeNotifier {
  /// Shares [total] pixels.
  new(this.total) : _free = total;

  /// The one share of the app: as many pixels as the viewer decodes a zoomed
  /// picture at, 64 MB of memory.
  static final MediaViewerPdfPixels shared = MediaViewerPdfPixels(16000000);

  /// The pixels to share.
  final int total;

  int _free;

  /// The pixels nobody holds now.
  int get free => _free;

  /// The pixels held now.
  int get held => total - _free;

  /// Holds [wanted] pixels, or what is free when that is [atLeast] or more;
  /// returns how many, null for none.
  int? take(int wanted, {required int atLeast}) {
    final granted = wanted < _free ? wanted : _free;
    if (granted < atLeast) return null;
    _free -= granted;
    return granted;
  }

  /// Gives [pixels] back.
  void giveBack(int pixels) {
    _free += pixels;
    notifyListeners();
  }
}
