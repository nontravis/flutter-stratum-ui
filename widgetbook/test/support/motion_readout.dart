import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The distance in px the Reduced motion readout prints for the first frame,
/// in English or Thai; fails when no such line shows.
double firstFrameMove(WidgetTester tester) => double.parse(
  _readout(
    tester,
    RegExp(r'^(?:First frame|เฟรมแรก): (?:moved|เลื่อน) ([0-9.]+) px'),
  ),
);

/// The number of frames the Reduced motion readout prints the stage
/// repainted, in English or Thai; fails when no such line shows.
int framesRepainted(WidgetTester tester) => int.parse(
  _readout(
    tester,
    RegExp(r'^(?:Frames repainted|จำนวนเฟรมที่วาดใหม่): (\d+)$'),
  ),
);

String _readout(WidgetTester tester, RegExp line) {
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final match = line.firstMatch(text.data ?? '');
    if (match != null) return match.group(1)!;
  }
  fail('the readout prints no line matching ${line.pattern}');
}
