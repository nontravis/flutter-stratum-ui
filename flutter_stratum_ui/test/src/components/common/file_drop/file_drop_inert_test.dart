import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_target.dart';
import 'package:flutter_stratum_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a target built under no adapter scope pumps with no '
      'exception once the inert bridge is on', (tester) async {
    useInertFileDropBridge();

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropTarget(
          onFilesDropped: (files) {},
          builder: (context, dragged) => const Text('target'),
        ),
      ),
    );

    expect(find.text('target'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
