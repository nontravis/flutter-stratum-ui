import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/form/common/lead_clip.dart';
import 'package:flutter_test/flutter_test.dart';

const Key _leadKey = ValueKey('lead');
const Key _boxKey = ValueKey('box');

Widget _host(TextDirection direction, {required VoidCallback onTapLead}) {
  return Directionality(
    textDirection: direction,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        key: _boxKey,
        width: 16,
        child: LeadClip(
          least: 32,
          child: Row(
            textDirection: direction,
            children: [
              GestureDetector(
                key: _leadKey,
                behavior: HitTestBehavior.opaque,
                onTap: onTapLead,
                child: const SizedBox(width: 24, height: 24),
              ),
              const SizedBox(width: 8),
              const Flexible(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('LeadClip', () {
    testWidgets('narrow width: the lead clips at its end, on the right under '
        'right-to-left text as on the left under left-to-right text', (
      tester,
    ) async {
      var taps = 0;

      await tester.pumpWidget(_host(TextDirection.ltr, onTapLead: () {}));
      final box = tester.getRect(find.byKey(_boxKey));
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.byKey(_leadKey)).dx, box.left);

      await tester.pumpWidget(
        _host(TextDirection.rtl, onTapLead: () => taps++),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getTopRight(find.byKey(_leadKey)).dx, box.right);

      await tester.tapAt(Offset(box.right - 2, box.center.dy));
      expect(taps, 1);
    });
  });
}
