// The browser engine leaves a fringe where the two edges of a band coincide;
// the VM engine leaves none, so this runs in a browser only.
@TestOn('browser')
library;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../../common/fakes/toast_surface.dart';

void _noop() {}

StratumToastNotice _notice(
  StratumToastLayout layout, {
  required WidgetStyle? customStyle,
}) => StratumToastNotice(
  message: 'Could not save',
  title: null,
  kind: FeedbackState.positive,
  accent: StratumFeedbackAccent.medium,
  layout: layout,
  size: WidgetSize.large,
  placement: const StratumToastPlacement.float(StratumToastCorner.bottomEnd),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: customStyle,
  close: _noop,
  closeLabel: 'Close it',
  kindLabel: 'Success',
  primaryButton: null,
  secondaryButton: null,
);

/// [look] 360 wide at the top of the page, in [direction].
Widget _app(TextDirection direction, Widget look) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Scaffold(
    body: Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 360, child: look),
      ),
    ),
  ),
);

Color _pixelAt(RenderedPixels pixels, int x, int y) {
  final i = (y * pixels.width + x) * 4;
  final rgba = pixels.rgba;
  return Color.fromARGB(rgba[i + 3], rgba[i], rgba[i + 1], rgba[i + 2]);
}

/// The pixels of the [RepaintBoundary] [boundary] finds, at [ratio] device
/// pixels per logical px.
Future<RenderedPixels> _pixelsAt(
  WidgetTester tester,
  Finder boundary,
  double ratio,
) async {
  final renderObject = tester.renderObject<RenderRepaintBoundary>(boundary);
  final pixels = await tester.runAsync(() async {
    final image = await renderObject.toImage(pixelRatio: ratio);
    final data = (await image.toByteData())!;
    final pixels = RenderedPixels(
      image.width,
      image.height,
      data.buffer.asUint8List(),
    );
    image.dispose();
    return pixels;
  });
  return pixels!;
}

void main() {
  for (final (name, layout, direction, corners) in [
    ('card', StratumToastLayout.card, TextDirection.ltr, null),
    ('inline', StratumToastLayout.inline, TextDirection.ltr, null),
    (
      'inline right to left',
      StratumToastLayout.inline,
      TextDirection.rtl,
      null,
    ),
    (
      'card with a square corner',
      StratumToastLayout.card,
      TextDirection.ltr,
      const BorderRadius.only(topRight: Radius.circular(16)),
    ),
    (
      'inline with a square corner',
      StratumToastLayout.inline,
      TextDirection.ltr,
      const BorderRadius.only(bottomLeft: Radius.circular(16)),
    ),
    (
      'inline with one arc past the middle',
      StratumToastLayout.inline,
      TextDirection.ltr,
      const BorderRadius.only(bottomLeft: Radius.circular(200)),
    ),
  ]) {
    testWidgets('a medium accent bar is whole and colors nothing else: '
        '$name', (tester) async {
      // Both put every edge of the card between two device pixels.
      const ratio = 1.25;
      const offset = 0.3;
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      Future<RenderedPixels> paint({required bool hasBar}) async {
        await tester.pumpWidget(
          _app(
            direction,
            RepaintBoundary(
              key: boundary,
              child: Padding(
                padding: const EdgeInsets.all(offset),
                child: StratumToastPlainLook(
                  notice: _notice(
                    layout,
                    // A border of the app's own replaces the bar.
                    customStyle: hasBar
                        ? null
                        : const WidgetStyle(border: Border()),
                  ),
                  corners: corners,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return _pixelsAt(tester, find.byKey(boundary), ratio);
      }

      final withBar = await paint(hasBar: true);
      final radii = toastSurfaceStyle(tester).borderRadius!.resolve(direction);
      final card = tester.getSize(find.byType(StratumToastPlainLook));
      final plain = await paint(hasBar: false);
      const bar = 4.0;
      final isCard = layout == StratumToastLayout.card;
      final isRtl = direction == TextDirection.rtl;
      final outer = radii.toRRect(Offset.zero & card).scaleRadii();
      final inner = radii.toRRect(
        switch ((isCard, isRtl)) {
          (true, _) => const EdgeInsets.only(top: bar),
          (false, false) => const EdgeInsets.only(left: bar),
          (false, true) => const EdgeInsets.only(right: bar),
        }.deflateRect(Offset.zero & card),
      );

      // The bar-side corners as (radius along the side, radius into the
      // card), the one at the side's start first.
      final (first, last) = switch ((isCard, isRtl)) {
        (true, _) => (
          (outer.tlRadiusX, outer.tlRadiusY),
          (outer.trRadiusX, outer.trRadiusY),
        ),
        (false, false) => (
          (outer.tlRadiusY, outer.tlRadiusX),
          (outer.blRadiusY, outer.blRadiusX),
        ),
        (false, true) => (
          (outer.trRadiusY, outer.trRadiusX),
          (outer.brRadiusY, outer.brRadiusX),
        ),
      };
      final length = isCard ? card.width : card.height;

      // How far the bar reaches from its side, [along] it.
      double reach(double along) => [
        bar,
        if (along <= first.$1 + 1) bar + first.$2,
        if (along >= length - last.$1 - 1) bar + last.$2,
      ].reduce((a, b) => a > b ? a : b);

      expect(withBar.width, plain.width);
      final leaks = <(int, int)>[];
      final gaps = <(int, int)>[];
      for (var py = 0; py < withBar.height; py++) {
        for (var px = 0; px < withBar.width; px++) {
          final x = px / ratio - offset;
          final y = py / ratio - offset;
          final depth = isCard ? y : (isRtl ? card.width - x : x);
          if (_pixelAt(withBar, px, py) != _pixelAt(plain, px, py)) {
            // One logical px of slack for the arc's own soft edge.
            if (depth > reach(isCard ? x : y) + 1) leaks.add((px, py));
          } else if ([
            // One logical px around the pixel, clear of the soft edges.
            for (final dx in const [-1.0, 0.0, 1.0])
              for (final dy in const [-1.0, 0.0, 1.0]) Offset(x + dx, y + dy),
          ].every((at) => outer.contains(at) && !inner.contains(at))) {
            gaps.add((px, py));
          }
        }
      }
      expect(leaks, isEmpty, reason: 'color past the bar');
      expect(gaps, isEmpty, reason: 'holes in the bar');
    });
  }
}
