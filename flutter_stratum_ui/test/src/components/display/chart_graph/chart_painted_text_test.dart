import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chart_painted_text.dart';

void main() {
  testWidgets('a failing text is kept beside a passing text of the same '
      'string', (tester) async {
    const page = Color(0xFFFFFFFF);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            Text('Jan 1', style: TextStyle(color: Color(0xFFCCCCCC))),
            Text('Jan 1', style: TextStyle(color: Color(0xFF000000))),
          ],
        ),
      ),
    );
    final within = find.byType(Column);

    expect(paintedTextRatios(page, within: within), hasLength(2));
    expect(lowContrastText(page, within: within), hasLength(1));
  });
}
