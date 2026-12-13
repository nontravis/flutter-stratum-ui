// Proves, on every engine and with no test seam, that a saved comment is
// spoken once: a form posting alone announces its own words when the post
// ends, a block announces the comment its app marks as just saved, and a form
// inside a block stays silent so the two never speak together. The words go
// to the engine on every target, as a loading spinner's and a field's do;
// whether a screen reader then speaks them is the e2e leg's.
//
//   flutter test integration_test/control/comments_block_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/control/comments_block_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _formWords = 'Reply saved';
const _blockWords = 'Comment landed';

final _comment = StratumCommentData(
  id: 'c1',
  author: 'Jane Cooper',
  body: 'Towards the end of November, during a thaw.',
  time: DateTime(2026, 2, 19, 7, 37),
);

/// Records every `announce` message sent on the accessibility channel.
List<String> _announceRecorder(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

/// Draws [child] under a Stratum theme at a window that holds all of it, and
/// returns the announcements sent from now on.
Future<List<String>> _open(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  Widget child,
) async {
  await binding.setSurfaceSize(const Size(400, 800));
  addTearDown(() => binding.setSurfaceSize(null));
  final controller = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(controller.dispose);
  final announced = _announceRecorder(tester);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, page) => StratumThemeApplication.controlled(
        controller: controller,
        themeMode: ThemeMode.light,
        child: page!,
      ),
      home: Scaffold(
        body: SafeArea(child: SingleChildScrollView(child: child)),
      ),
    ),
  );
  return announced;
}

/// Lets the post-frame callbacks and the entrance animation run.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a form announces its saved post once when the post ends', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final loading = ValueNotifier(false);
    addTearDown(loading.dispose);
    final announced = await _open(
      binding,
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: loading,
        builder: (context, busy, _) =>
            StratumCommentForm(loading: busy, postedAnnouncement: _formWords),
      ),
    );

    loading.value = true;
    await _settle(tester);
    expect(announced, isEmpty);

    loading.value = false;
    await _settle(tester);
    expect(announced, const [_formWords]);
    handle.dispose();
  });

  testWidgets('a block announces the comment just saved once, and not again '
      'for the same path', (tester) async {
    final handle = tester.ensureSemantics();
    final saved = ValueNotifier<List<String>?>(null);
    addTearDown(saved.dispose);
    final announced = await _open(
      binding,
      tester,
      ValueListenableBuilder<List<String>?>(
        valueListenable: saved,
        builder: (context, path, _) => StratumCommentsBlock(
          comments: [_comment],
          form: const StratumCommentForm(),
          postedCommentPath: path,
          postedAnnouncement: _blockWords,
        ),
      ),
    );
    expect(announced, isEmpty);

    saved.value = ['c1'];
    await _settle(tester);
    expect(announced, const [_blockWords]);

    saved.value = ['c1'];
    await _settle(tester);
    expect(announced, const [_blockWords]);
    handle.dispose();
  });

  testWidgets('a form inside a block stays silent when its post ends', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final loading = ValueNotifier(false);
    addTearDown(loading.dispose);
    final announced = await _open(
      binding,
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: loading,
        builder: (context, busy, _) => StratumCommentsBlock(
          comments: [_comment],
          form: StratumCommentForm(
            loading: busy,
            postedAnnouncement: _formWords,
          ),
        ),
      ),
    );

    loading.value = true;
    await _settle(tester);
    loading.value = false;
    await _settle(tester);

    expect(announced, isEmpty);
    handle.dispose();
  });
}
