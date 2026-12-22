import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/widgets.dart';

/// The width, in logical pixels, of the text caret of a form field.
///
/// Internal: no barrel exports this file.
const double fieldCaretWidth = 1;

const double _largeCaretFontSize = 14;
const double _largeCaretHeight = 18;
const double _smallCaretHeight = 16;

/// The height of the text caret of a form field whose text is [fontSize]
/// points before scaling: 18 from the 14 point type up and 16 below it, as the
/// design draws it at the large, medium, and small steps, grown with the text
/// scale of [context].
///
/// Flutter paints the caret two points taller than asked on iOS and macOS, so
/// the helper asks for two points less there, and every platform paints the
/// design's height.
///
/// Internal: no barrel exports this file.
double fieldCaretHeight(BuildContext context, double fontSize) {
  final base = fontSize >= _largeCaretFontSize
      ? _largeCaretHeight
      : _smallCaretHeight;
  final scaled =
      base * MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
  final appleExtra = switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => 2.0,
    _ => 0.0,
  };
  return scaled - appleExtra;
}
