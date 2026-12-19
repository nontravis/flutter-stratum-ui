import 'dart:ui';

import 'package:flutter/rendering.dart' show BoxConstraints;
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_placement.dart';
import 'package:flutter_test/flutter_test.dart';

const _safeArea = Rect.fromLTWH(0, 0, 400, 800);
const _content = Size(100, 50);
const _gap = 6.0;

OverlayPlacement _place({
  required Rect trigger,
  required StratumOverlaySide preferred,
  Size content = _content,
  Rect safeArea = _safeArea,
  TextDirection direction = TextDirection.ltr,
}) => placeOverlay(
  trigger: trigger,
  content: content,
  safeArea: safeArea,
  preferred: preferred,
  direction: direction,
  gap: _gap,
);

void main() {
  group('preferred side', () {
    const centered = Rect.fromLTWH(150, 380, 100, 40);

    for (final (side, origin) in <(StratumOverlaySide, Offset)>[
      (StratumOverlaySide.top, const Offset(150, 324)),
      (StratumOverlaySide.bottom, const Offset(150, 426)),
      (StratumOverlaySide.start, const Offset(44, 375)),
      (StratumOverlaySide.end, const Offset(256, 375)),
    ]) {
      test('opens on the $side side when it has room', () {
        final placement = _place(trigger: centered, preferred: side);

        expect(placement.side, side);
        expect(placement.origin, origin);
      });
    }

    test('start sits on the right of the trigger in right-to-left text', () {
      final placement = _place(
        trigger: centered,
        preferred: StratumOverlaySide.start,
        direction: TextDirection.rtl,
      );

      expect(placement.side, StratumOverlaySide.start);
      expect(placement.origin, const Offset(256, 375));
    });

    test('end sits on the left of the trigger in right-to-left text', () {
      final placement = _place(
        trigger: centered,
        preferred: StratumOverlaySide.end,
        direction: TextDirection.rtl,
      );

      expect(placement.side, StratumOverlaySide.end);
      expect(placement.origin, const Offset(44, 375));
    });
  });

  group('flip to the opposite side', () {
    for (final (name, trigger, preferred, direction, side, origin)
        in <
          (
            String,
            Rect,
            StratumOverlaySide,
            TextDirection,
            StratumOverlaySide,
            Offset,
          )
        >[
          (
            'top lacks room',
            const Rect.fromLTWH(150, 20, 100, 40),
            StratumOverlaySide.top,
            TextDirection.ltr,
            StratumOverlaySide.bottom,
            const Offset(150, 66),
          ),
          (
            'bottom lacks room',
            const Rect.fromLTWH(150, 740, 100, 40),
            StratumOverlaySide.bottom,
            TextDirection.ltr,
            StratumOverlaySide.top,
            const Offset(150, 684),
          ),
          (
            'start lacks room',
            const Rect.fromLTWH(20, 380, 100, 40),
            StratumOverlaySide.start,
            TextDirection.ltr,
            StratumOverlaySide.end,
            const Offset(126, 375),
          ),
          (
            'end lacks room',
            const Rect.fromLTWH(280, 380, 100, 40),
            StratumOverlaySide.end,
            TextDirection.ltr,
            StratumOverlaySide.start,
            const Offset(174, 375),
          ),
          (
            'start lacks room in right-to-left text',
            const Rect.fromLTWH(280, 380, 100, 40),
            StratumOverlaySide.start,
            TextDirection.rtl,
            StratumOverlaySide.end,
            const Offset(174, 375),
          ),
        ]) {
      test('flips when the $name', () {
        final placement = _place(
          trigger: trigger,
          preferred: preferred,
          direction: direction,
        );

        expect(placement.side, side);
        expect(placement.origin, origin);
      });
    }

    test('start flips onto end at the visual left in right-to-left text', () {
      final placement = _place(
        trigger: const Rect.fromLTWH(290, 380, 100, 40),
        preferred: StratumOverlaySide.start,
        direction: TextDirection.rtl,
      );

      expect(placement.side, StratumOverlaySide.end);
      expect(placement.origin.dx, 290 - 6 - 100);
    });

    test('keeps the preferred side when its room equals the content size', () {
      final placement = _place(
        trigger: const Rect.fromLTWH(150, 696, 100, 40),
        preferred: StratumOverlaySide.bottom,
      );

      expect(placement.side, StratumOverlaySide.bottom);
      expect(placement.origin, const Offset(150, 742));
    });

    test('takes the side with more room when neither side fits', () {
      final placement = _place(
        trigger: const Rect.fromLTWH(100, 380, 100, 40),
        preferred: StratumOverlaySide.start,
        content: const Size(200, 50),
      );

      expect(placement.side, StratumOverlaySide.end);
      expect(placement.constraints.maxWidth, 186);
    });
  });

  group('shift along the edge', () {
    for (final (name, trigger, preferred, origin, arrow)
        in <(String, Rect, StratumOverlaySide, Offset, double)>[
          (
            'left edge on a bottom overlay',
            const Rect.fromLTWH(10, 380, 40, 40),
            StratumOverlaySide.bottom,
            const Offset(overlayScreenMargin, 426),
            0.22,
          ),
          (
            'right edge on a top overlay',
            const Rect.fromLTWH(350, 380, 40, 40),
            StratumOverlaySide.top,
            const Offset(292, 324),
            0.78,
          ),
          (
            'top edge on an end overlay',
            const Rect.fromLTWH(150, 10, 100, 40),
            StratumOverlaySide.end,
            const Offset(256, overlayScreenMargin),
            0.44,
          ),
        ]) {
      test('keeps the margin from the $name and aims at the trigger', () {
        final placement = _place(trigger: trigger, preferred: preferred);

        expect(placement.origin, origin);
        expect(placement.arrowOffset, closeTo(arrow, 1e-9));
      });
    }

    for (final (preferred, x) in <(StratumOverlaySide, double)>[
      (StratumOverlaySide.start, 256),
      (StratumOverlaySide.end, 44),
    ]) {
      test(
        'shifts a $preferred overlay along the edge in right-to-left text',
        () {
          final placement = _place(
            trigger: const Rect.fromLTWH(150, 10, 100, 40),
            preferred: preferred,
            direction: TextDirection.rtl,
          );

          expect(placement.side, preferred);
          expect(placement.origin, Offset(x, overlayScreenMargin));
          expect(placement.arrowOffset, closeTo(0.44, 1e-9));
        },
      );
    }

    test('arrow sits at the middle when no shift is needed', () {
      final placement = _place(
        trigger: const Rect.fromLTWH(150, 380, 100, 40),
        preferred: StratumOverlaySide.bottom,
      );

      expect(placement.arrowOffset, 0.5);
    });

    test(
      'arrow offset is measured from the visual left in right-to-left text',
      () {
        final placement = _place(
          trigger: const Rect.fromLTWH(10, 380, 40, 40),
          preferred: StratumOverlaySide.bottom,
          direction: TextDirection.rtl,
        );

        expect(placement.origin.dx, overlayScreenMargin);
        expect(placement.arrowOffset, closeTo(0.22, 1e-9));
      },
    );

    test('keeps the margin from an inset safe area', () {
      final placement = _place(
        trigger: const Rect.fromLTWH(30, 380, 40, 40),
        preferred: StratumOverlaySide.bottom,
        safeArea: const Rect.fromLTRB(20, 40, 380, 760),
      );

      expect(placement.origin.dx, 20 + overlayScreenMargin);
    });
  });

  group('size caps', () {
    const trigger = Rect.fromLTWH(150, 380, 100, 40);

    test('caps width to the safe width less the margin on each side', () {
      final placement = _place(
        trigger: trigger,
        preferred: StratumOverlaySide.bottom,
        content: const Size(1000, 2000),
      );

      expect(placement.constraints.maxWidth, 400 - 2 * overlayScreenMargin);
      expect(placement.origin.dx, overlayScreenMargin);
    });

    test('caps height to the room on the open side', () {
      final placement = _place(
        trigger: trigger,
        preferred: StratumOverlaySide.bottom,
        content: const Size(1000, 2000),
      );

      expect(placement.side, StratumOverlaySide.bottom);
      expect(placement.constraints.maxHeight, 366);
    });

    test('caps width to the room on a horizontal open side', () {
      final placement = _place(
        trigger: trigger,
        preferred: StratumOverlaySide.end,
        content: const Size(1000, 2000),
      );

      expect(
        placement.constraints,
        const BoxConstraints(maxWidth: 136, maxHeight: 784),
      );
    });

    test('leaves content that fits capped only by the room around it', () {
      final placement = _place(
        trigger: trigger,
        preferred: StratumOverlaySide.bottom,
      );

      expect(
        placement.constraints,
        const BoxConstraints(maxWidth: 384, maxHeight: 366),
      );
    });
  });
}
