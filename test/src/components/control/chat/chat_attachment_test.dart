import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/file_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

/// Counts the routes the app pushes, to prove a tap opens no viewer.
class _RouteCounter extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
  }
}

/// [child] as the only page of a navigator that [observer] watches.
Widget _page(Widget child, _RouteCounter observer) => themedHost(
  Navigator(
    observers: [observer],
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (_, _, _) =>
          Align(alignment: AlignmentDirectional.topStart, child: child),
    ),
  ),
);

void main() {
  group('Chat attachment taps', () {
    testWidgets('a tap on a picture tells the app which picture and opens no '
        'viewer', (tester) async {
      final decoded = await pictureOf(tester, width: 6, height: 4);
      final media = [
        for (var i = 0; i < 2; i++)
          StratumChatAttachmentMedia(
            id: 'p$i',
            image: ReadyPicture(decoded),
            aspectRatio: 1.5,
            caption: 'Photo $i',
          ),
      ];
      final tapped = <StratumChatAttachment>[];
      final routes = _RouteCounter();
      await tester.pumpWidget(
        _page(
          StratumMediaAttachment(media: media, onMediaPressed: tapped.add),
          routes,
        ),
      );
      final pushedAtStart = routes.pushes;

      await tester.tap(find.byType(StratumImage).at(1));
      await tester.pumpAndSettle();

      expect(tapped, [media[1]]);
      expect(routes.pushes, pushedAtStart);
      expect(find.byType(StratumImage), findsNWidgets(2));
    });

    testWidgets('a tap on a file tells the app which file and opens no '
        'viewer', (tester) async {
      const files = [
        StratumChatAttachmentFile(id: 'a', name: 'Report.pdf'),
        StratumChatAttachmentFile(id: 'b', name: 'Budget.xlsx'),
      ];
      final tapped = <StratumChatAttachment>[];
      final routes = _RouteCounter();
      await tester.pumpWidget(
        _page(
          StratumFileAttachment(files: files, onFilePressed: tapped.add),
          routes,
        ),
      );
      final pushedAtStart = routes.pushes;

      await tester.tap(find.text('Budget.xlsx'));
      await tester.pumpAndSettle();

      expect(tapped, [files[1]]);
      expect(routes.pushes, pushedAtStart);
      expect(find.byType(StratumLinkText), findsNWidgets(2));
      expect(find.text('Report.pdf'), findsOneWidget);
      expect(find.text('Budget.xlsx'), findsOneWidget);
    });
  });
}
