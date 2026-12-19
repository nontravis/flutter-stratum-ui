/// The mask rewrite that keeps artwork edges anti-aliased.
library;

final _mask = RegExp(r'<mask\b([^>]*)>(.*?)</mask>', dotAll: true);

final _opaqueWhiteShapes = RegExp(
  r'^\s*(?:<(?:path|rect|circle|ellipse|polygon)\b[^>]*\bfill="white"[^>]*/>\s*)+$',
);

final _blendingAttribute = RegExp(r'opacity|stroke|filter');

const _luminance = 'mask-type:luminance';
const _alpha = 'mask-type:alpha';

/// Returns [svg] with each luminance mask that holds only opaque white fills
/// written as an alpha mask; every other mask stays as it is.
///
/// Both types give the same coverage for such a mask.
// WORKAROUND: vector_graphics draws luminance masks without anti-aliasing; remove when it draws them premultiplied
String maskAsAlpha(String svg) => svg.replaceAllMapped(_mask, (match) {
  final attributes = match[1]!;
  final shapes = match[2]!;
  if (!attributes.contains(_luminance) ||
      !_opaqueWhiteShapes.hasMatch(shapes) ||
      _blendingAttribute.hasMatch(shapes)) {
    return match[0]!;
  }
  return '<mask${attributes.replaceFirst(_luminance, _alpha)}>$shapes</mask>';
});
