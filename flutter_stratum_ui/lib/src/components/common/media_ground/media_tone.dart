import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

const _faintRestOpacity = 0.04;
const _faintHoverOpacity = 0.06;
const _faintPressOpacity = 0.08;

const _strongHoverStep = 0.1;
const _strongPressStep = 0.2;

const _minContrast = 4.5;

/// What WCAG adds to both luminances of a contrast ratio; black's own is 0.
const _contrastFlare = 0.05;

/// How far short of a whole pixel the arithmetic of a ratio may land.
const _roundingSlack = 1e-6;

/// How many cells the longer side of a picture splits into.
const _cellsPerLongerSide = 64;

/// How far, in logical pixels, a box may pass the picture's edge and still
/// count as on it.
const _edgeSlack = 0.5;

/// Which look a component on a picture takes; [unread] while it waits for the
/// first reading, and never again after.
///
/// Internal: not exported.
enum MediaTone { unread, faint, strong }

const _seeThrough = Color(0x00000000);

/// The look of [MediaTone.unread], which draws nothing.
const _unreadLook = MediaGroundLook(
  fill: _seeThrough,
  hoverFill: _seeThrough,
  pressFill: _seeThrough,
  content: _seeThrough,
);

/// Whether [look] is still the one that draws nothing.
///
/// Internal: not exported.
bool isUnreadLook(MediaGroundLook look) => look.content.a == 0;

/// [plateOpacity] is the theme's `opacity.mediaPlate`, for the strong look.
///
/// Internal: not exported.
MediaGroundLook mediaLookOf(MediaTone tone, {required double plateOpacity}) =>
    switch (tone) {
      MediaTone.unread => _unreadLook,
      MediaTone.faint => MediaGroundLook(
        fill: _black.withValues(alpha: _faintRestOpacity),
        hoverFill: _black.withValues(alpha: _faintHoverOpacity),
        pressFill: _black.withValues(alpha: _faintPressOpacity),
        content: _black,
      ),
      MediaTone.strong => MediaGroundLook(
        fill: _black.withValues(alpha: plateOpacity),
        hoverFill: _black.withValues(
          alpha: math.min(plateOpacity + _strongHoverStep, 1),
        ),
        pressFill: _black.withValues(
          alpha: math.min(plateOpacity + _strongPressStep, 1),
        ),
        content: _white,
      ),
    };

/// The premultiplied RGBA pixels of one reading.
///
/// Internal: not exported.
class MediaPixelGrid {
  new({required this.width, required this.height, required this.rgba});

  final int width;
  final int height;

  /// Four bytes a pixel, row by row; read once, at the first [toneUnder].
  final Uint8List rgba;

  /// How many pixels above and left of each corner black cannot be read on,
  /// [width] + 1 corners a row, so any box is counted by four look-ups.
  late final Int32List _darkCounts = _countDark();

  /// The tone for [box], both it and [picture] in the picture's own logical
  /// pixels.
  ///
  /// The darkest pixel decides, not the average, which would call a half white,
  /// half black patch gray. A box passing the picture's edge is strong.
  MediaTone toneUnder(Rect box, {required Size picture}) {
    final bounds = (Offset.zero & picture).inflate(_edgeSlack);
    if (box.left < bounds.left ||
        box.top < bounds.top ||
        box.right > bounds.right ||
        box.bottom > bounds.bottom) {
      return MediaTone.strong;
    }
    final scale = math.max(width, height) / picture.longestSide;
    // A pixel the picture covers in part at its right or bottom edge is partly
    // transparent whatever it shows, so the whole ones beside it stand for it.
    final columns = _wholePixels(picture.width * scale, limit: width);
    final rows = _wholePixels(picture.height * scale, limit: height);
    if (columns == 0 || rows == 0) return MediaTone.strong;
    // A backdrop blur pulls in what lies beside the box.
    final reach = box.inflate(picture.longestSide / _cellsPerLongerSide);
    final isDark = _hasDark(
      left: (reach.left * scale).floor().clamp(0, columns - 1),
      top: (reach.top * scale).floor().clamp(0, rows - 1),
      right: (reach.right * scale).ceil().clamp(0, columns),
      bottom: (reach.bottom * scale).ceil().clamp(0, rows),
    );
    return isDark ? MediaTone.strong : MediaTone.faint;
  }

  /// How many pixels of a side that spans [span] of them are covered in full.
  int _wholePixels(double span, {required int limit}) =>
      math.min((span + _roundingSlack).floor(), limit);

  bool _hasDark({
    required int left,
    required int top,
    required int right,
    required int bottom,
  }) {
    final corners = width + 1;
    final count =
        _darkCounts[bottom * corners + right] -
        _darkCounts[top * corners + right] -
        _darkCounts[bottom * corners + left] +
        _darkCounts[top * corners + left];
    return count > 0;
  }

  Int32List _countDark() {
    final corners = width + 1;
    final counts = Int32List(corners * (height + 1));
    for (var y = 0; y < height; y++) {
      var inRow = 0;
      for (var x = 0; x < width; x++) {
        if (!_readsBlack((y * width + x) * 4)) inRow++;
        counts[(y + 1) * corners + x + 1] = counts[y * corners + x + 1] + inRow;
      }
    }
    return counts;
  }

  /// Whether black holds its contrast over the pixel at [offset] under the
  /// faint press fill. A premultiplied transparent pixel is black already.
  bool _readsBlack(int offset) {
    final luminance =
        _redLuminance[rgba[offset]] +
        _greenLuminance[rgba[offset + 1]] +
        _blueLuminance[rgba[offset + 2]];
    return (luminance + _contrastFlare) / _contrastFlare >= _minContrast;
  }
}

/// What each value of one channel adds to the luminance of a pixel under the
/// faint press fill. Worked out once, since the sRGB curve is slow.
final Float64List _redLuminance = _luminanceOf(
  (value) => Color.from(alpha: 1, red: value, green: 0, blue: 0),
);
final Float64List _greenLuminance = _luminanceOf(
  (value) => Color.from(alpha: 1, red: 0, green: value, blue: 0),
);
final Float64List _blueLuminance = _luminanceOf(
  (value) => Color.from(alpha: 1, red: 0, green: 0, blue: value),
);

Float64List _luminanceOf(Color Function(double value) colorOf) {
  const shade = (1 - _faintPressOpacity) / 255;
  return Float64List.fromList([
    for (var value = 0; value < 256; value++)
      colorOf(value * shade).computeLuminance(),
  ]);
}
