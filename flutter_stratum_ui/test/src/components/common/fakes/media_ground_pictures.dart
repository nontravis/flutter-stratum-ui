import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_test/flutter_test.dart';

/// How long a picture holds still before it is read.
const _quiet = Duration(milliseconds: 200);

/// The longest a test waits, on the real clock, for the reads under way.
const _readBudget = Duration(seconds: 10);

/// A picture of one [color] that fills the space it gets.
Widget solidPicture(Color color) => _painted(
  (canvas, size) => canvas.drawRect(Offset.zero & size, Paint()..color = color),
);

/// A picture of two halves, [top] over [bottom].
Widget splitPicture({required Color top, required Color bottom}) =>
    _painted((canvas, size) {
      final half = Size(size.width, size.height / 2);
      canvas
        ..drawRect(Offset.zero & half, Paint()..color = top)
        ..drawRect(Offset(0, half.height) & half, Paint()..color = bottom);
    });

/// A black and white checkerboard, [cell] logical pixels a square.
Widget checkerPicture({required double cell}) => _painted((canvas, size) {
  final black = Paint()
    ..color = const Color(0xFF000000)
    ..isAntiAlias = false;
  canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFFFF));
  for (var row = 0; row * cell < size.height; row++) {
    for (var column = row % 2; column * cell < size.width; column += 2) {
      canvas.drawRect(
        Rect.fromLTWH(column * cell, row * cell, cell, cell),
        black,
      );
    }
  }
});

/// Pumps past the quiet wait, lets the snapshot finish in real time, and
/// pumps the frame that takes it.
Future<void> settleMediaGround(WidgetTester tester) async {
  await tester.pump(_quiet);
  final clock = Stopwatch()..start();
  while (_isReading(tester)) {
    if (clock.elapsed > _readBudget) fail('a media ground is still reading');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1)),
    );
    await tester.pump();
  }
  await tester.pump();
}

bool _isReading(WidgetTester tester) =>
    MediaReadQueue.isWaiting ||
    tester
        .widgetList<MediaGroundPicture>(
          find.byWidgetPredicate(
            (widget) => widget is MediaGroundPicture,
            skipOffstage: false,
          ),
        )
        .any((picture) => picture.link.isReading);

Widget _painted(void Function(Canvas canvas, Size size) draw) =>
    CustomPaint(painter: _Painter(draw), child: const SizedBox.expand());

class _Painter extends CustomPainter {
  const new(this.draw);

  final void Function(Canvas canvas, Size size) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(_Painter oldDelegate) => true;
}
