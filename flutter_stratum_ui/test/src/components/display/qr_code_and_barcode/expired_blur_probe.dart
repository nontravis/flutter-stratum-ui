import 'dart:ui' show ImageFilter, TileMode;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_test/flutter_test.dart';

/// Proves the expired blur reaches the compositor: one image filter layer holds
/// the gaussian blur of the probed sigma with the decal tile mode, under a clip
/// layer the size of the blurred box. Returns that sigma.
double expectExpiredBlurPainted(WidgetTester tester) {
  final blur = find.byType(ExpiredCodeBlur);
  final render = tester.renderObject<RenderExpiredCodeBlur>(blur);
  final sigma = render.sigma;
  final filters = tester.layers.whereType<ImageFilterLayer>().toList();
  expect(filters, hasLength(1));
  expect(
    filters.single.imageFilter,
    ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.decal),
  );
  Layer? ancestor = filters.single.parent;
  while (ancestor != null && ancestor is! ClipRectLayer) {
    ancestor = ancestor.parent;
  }
  expect(ancestor, isA<ClipRectLayer>());
  expect((ancestor! as ClipRectLayer).clipRect?.size, render.size);
  return sigma;
}
