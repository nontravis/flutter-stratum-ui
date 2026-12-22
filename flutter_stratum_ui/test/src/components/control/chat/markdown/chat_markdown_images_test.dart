import 'dart:io';

import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_markdown_host.dart';

/// Records each client the code under test opens, so a fetch shows.
class _RecordingHttp extends HttpOverrides {
  int clients = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    clients++;
    return super.createHttpClient(context);
  }
}

const String _document =
    'before\n\n'
    '![chart](https://example.com/p.gif?q=secret)\n\n'
    '![](https://example.com/vector.svg)\n\n'
    '<img src="https://example.com/h.png" alt="html">\n\n'
    'after';

void main() {
  group('ChatMarkdown images', () {
    testWidgets('an image in model output is never fetched: no image widget, '
        'no http client, and the text around it stays', (tester) async {
      final http = _RecordingHttp();
      final previous = HttpOverrides.current;
      HttpOverrides.global = http;
      addTearDown(() => HttpOverrides.global = previous);

      await tester.pumpWidget(
        markdownHost(const ChatMarkdown(text: _document)),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Image), findsNothing);
      expect(find.byType(RawImage), findsNothing);
      expect(http.clients, 0);
      expect(find.textContaining('before', findRichText: true), findsOneWidget);
      expect(find.textContaining('after', findRichText: true), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
