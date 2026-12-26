import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

const _faintRestOpacity = 0.04;
const _faintHoverOpacity = 0.06;
const _faintPressOpacity = 0.08;

const _strongHoverStep = 0.1;
const _strongPressStep = 0.2;

const _minContrast = 4.5;

/// How many cells the longer side of a picture splits into.
const _cellsPerLongerSide = 64;

/// How far, in logical pixels, a box may pass the picture's edge and still
/// count as on it.
const _edgeSlack = 0.5;

/// Which of the two looks a component on a picture takes.
///
/// Internal: not exported.
enum MediaTone { faint, strong }

/// [plateOpacity] is the theme's `opacity.mediaPlate`; faint ignores it.
///
/// Internal: not exported.
MediaGroundLook mediaLookOf(MediaTone tone, {required double plateOpacity}) =>
    switch (tone) {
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
  const new({required this.width, required this.height, required this.rgba});

  final int width;
  final int height;

  /// Four bytes a pixel, row by row.
  final Uint8List rgba;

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
    // A backdrop blur pulls in what lies beside the box.
    final reach = box.inflate(picture.longestSide / _cellsPerLongerSide);
    final scale = math.max(width, height) / picture.longestSide;
    final right = math.min((reach.right * scale).ceil(), width);
    final bottom = math.min((reach.bottom * scale).ceil(), height);
    for (var y = math.max((reach.top * scale).floor(), 0); y < bottom; y++) {
      for (var x = math.max((reach.left * scale).floor(), 0); x < right; x++) {
        if (!_readsBlack((y * width + x) * 4)) return MediaTone.strong;
      }
    }
    return MediaTone.faint;
  }

  /// Whether black holds its contrast over the pixel at [offset] under the
  /// faint press fill. A premultiplied transparent pixel is black already.
  bool _readsBlack(int offset) {
    const shade = (1 - _faintPressOpacity) / 255;
    final pressed = Color.from(
      alpha: 1,
      red: rgba[offset] * shade,
      green: rgba[offset + 1] * shade,
      blue: rgba[offset + 2] * shade,
    );
    return contrastRatio(_black, pressed) >= _minContrast;
  }
}
