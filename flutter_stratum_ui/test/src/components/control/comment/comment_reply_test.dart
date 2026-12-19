import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

final DateTime _time = DateTime(2026, 2, 19, 7, 37);

StratumCommentData _data(String id, String author) => StratumCommentData(
  id: id,
  author: author,
  body: 'A comment by $author.',
  time: _time,
);

/// A thread whose Reply buttons open a reply form under their comment, the
/// way an app wires the block.
class _Thread extends StatefulWidget {
  const new({super.key, this.announcement});

  /// The words the block announces a saved comment with; null for built-in.
  final String? announcement;

  @override
  State<_Thread> createState() => _ThreadState();
}

class _ThreadState extends State<_Thread> {
  List<String>? _replying;
  bool _replyPosting = false;
  bool _topPosting = false;
  List<String>? _postedPath;

  void _close() => setState(() => _replying = null);

  /// The app starts saving the reply.
  void startReply() => setState(() => _replyPosting = true);

  /// The app ends saving the reply and closes its form in one update.
  void replySaved(String id) => setState(() {
    _replyPosting = false;
    _replying = null;
    _postedPath = [id];
  });

  /// The app starts saving a top-level comment.
  void startTop() => setState(() => _topPosting = true);

  /// The app ends saving the top-level comment.
  void topSaved(String id) => setState(() {
    _topPosting = false;
    _postedPath = [id];
  });

  /// The app rebuilds the block with nothing new.
  void rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 560,
    child: StratumCommentsBlock(
      comments: [_data('jane', 'Jane Cooper'), _data('kristin', 'Kristin')],
      form: StratumCommentForm(loading: _topPosting),
      replyingToPath: _replying,
      postedCommentPath: _postedPath,
      postedAnnouncement: widget.announcement,
      commentBuilder: (context, comment, level, replyTo) => StratumComment(
        comment: comment,
        level: level,
        replyToAuthor: replyTo,
        onLikePressed: () {},
        onDislikePressed: () {},
        onReplyPressed: () => setState(() => _replying = [comment.id]),
      ),
      replyFormBuilder: (context, comment) => StratumCommentForm(
        replyTo: comment.author,
        loading: _replyPosting,
        onCancelled: _close,
      ),
    ),
  );
}

Widget _host(Widget child) => themedHost(
  Overlay.wrap(
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: {
          ...WidgetsApp.defaultActions,
          DismissIntent: DoNothingAction(),
        },
        child: DefaultTextEditingShortcuts(
          child: FocusScope(
            autofocus: true,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    ),
  ),
);

Finder _commentOf(String author) =>
    find.ancestor(of: find.text(author), matching: find.byType(StratumComment));

Finder _replyOf(String author) => find.descendant(
  of: _commentOf(author),
  matching: find.widgetWithText(StratumButton, 'Reply'),
);

Finder get _replyForm => find.ancestor(
  of: find.widgetWithText(StratumButton, 'Cancel'),
  matching: find.byType(StratumCommentForm),
);

Finder get _replyField => find.descendant(
  of: _replyForm,
  matching: find.descendant(
    of: find.byType(StratumTextArea),
    matching: find.byType(EditableText),
  ),
);

bool _focusIn(WidgetTester tester, Finder target) {
  final element = tester.element(target);
  var found = false;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
    ancestor,
  ) {
    if (ancestor == element) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

/// Tabs to [button] and presses it with Enter.
Future<void> _pressByKeyboard(WidgetTester tester, Finder button) async {
  for (var tab = 0; tab < 20 && !_focusIn(tester, button); tab++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(_focusIn(tester, button), isTrue);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pump();
  await tester.pump();
}

/// Records what a screen reader is told to announce until the test ends.
List<String> _announcements(WidgetTester tester) {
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

Future<void> _typeInReplyField(WidgetTester tester, String text) async {
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    ),
  );
  await tester.pump();
}

void main() {
  void test(String description, WidgetTesterCallback callback) =>
      testWidgets(description, (tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await callback(tester);
      });

  group('StratumCommentsBlock reply and post', () {
    test('Reply opens the form under its comment and focus enters its '
        'named field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const _Thread()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      expect(_replyForm, findsOneWidget);
      expect(
        tester.getTopLeft(_replyForm).dy,
        greaterThan(tester.getBottomLeft(_commentOf('Jane Cooper')).dy - 1),
      );
      expect(
        tester.getBottomLeft(_replyForm).dy,
        lessThan(tester.getTopLeft(_commentOf('Kristin')).dy + 1),
      );
      expect(_focusIn(tester, _replyField), isTrue);
      expect(tester.getSemantics(_replyField).label, 'Reply to Jane Cooper');
      handle.dispose();
    });

    test('Cancel closes the form, drops its text, and returns focus to '
        'Reply', (tester) async {
      await tester.pumpWidget(_host(const _Thread()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      await _typeInReplyField(tester, 'Half a thought');
      expect(find.text('Half a thought'), findsOneWidget);
      await tester.tap(find.widgetWithText(StratumButton, 'Cancel'));
      await tester.pump();
      await tester.pump();
      expect(_replyForm, findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
      await tester.tap(_replyOf('Jane Cooper'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Half a thought'), findsNothing);
    });

    test('Esc closes the form, drops its text, and returns focus to '
        'Reply', (tester) async {
      await tester.pumpWidget(_host(const _Thread()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      await _typeInReplyField(tester, 'Half a thought');
      expect(find.text('Half a thought'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(_replyForm, findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      expect(find.text('Half a thought'), findsNothing);
    });

    test('a reply saved as its form closes in one update announces once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final thread = GlobalKey<_ThreadState>();
      await tester.pumpWidget(_host(_Thread(key: thread)));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      await _typeInReplyField(tester, 'Well said');
      thread.currentState!.startReply();
      await tester.pump();
      thread.currentState!.replySaved('reply-1');
      await tester.pump();
      await tester.pump();
      expect(_replyForm, findsNothing);
      expect(announced, ['Comment posted']);
      handle.dispose();
    });

    test('a top-level comment saved inside the block announces once, not '
        'twice', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final thread = GlobalKey<_ThreadState>();
      await tester.pumpWidget(_host(_Thread(key: thread)));
      await tester.tap(find.byType(StratumTextArea));
      await tester.pump();
      await _typeInReplyField(tester, 'First!');
      thread.currentState!.startTop();
      await tester.pump();
      thread.currentState!.topSaved('top-1');
      await tester.pump();
      await tester.pump();
      expect(announced, ['Comment posted']);
      expect(find.text('First!'), findsNothing);
      handle.dispose();
    });

    test('a saved comment announces on a platform that reports no announce '
        'support', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final thread = GlobalKey<_ThreadState>();
      await tester.pumpWidget(_host(_Thread(key: thread)));
      thread.currentState!.topSaved('top-1');
      await tester.pump();
      await tester.pump();
      expect(
        MediaQuery.supportsAnnounceOf(
          tester.element(find.byType(StratumCommentsBlock)),
        ),
        isFalse,
      );
      expect(announced, ['Comment posted']);
      handle.dispose();
    });

    test('a new id announces again, the same id does not', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final thread = GlobalKey<_ThreadState>();
      await tester.pumpWidget(_host(_Thread(key: thread)));
      thread.currentState!.topSaved('top-1');
      await tester.pump();
      await tester.pump();
      thread.currentState!.rebuild();
      await tester.pump();
      await tester.pump();
      expect(announced, ['Comment posted']);
      thread.currentState!.topSaved('top-2');
      await tester.pump();
      await tester.pump();
      expect(announced, ['Comment posted', 'Comment posted']);
      handle.dispose();
    });

    test('postedAnnouncement replaces the built-in words', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final thread = GlobalKey<_ThreadState>();
      await tester.pumpWidget(
        _host(_Thread(key: thread, announcement: 'Your note is live')),
      );
      thread.currentState!.topSaved('top-1');
      await tester.pump();
      await tester.pump();
      expect(announced, ['Your note is live']);
      handle.dispose();
    });

    test('the sliver block announces a saved comment once', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final id = ValueNotifier<List<String>?>(null);
      addTearDown(id.dispose);
      await tester.pumpWidget(
        themedHost(
          Overlay.wrap(
            child: ValueListenableBuilder<List<String>?>(
              valueListenable: id,
              builder: (context, posted, _) => CustomScrollView(
                slivers: [
                  StratumSliverCommentsBlock(
                    comments: [_data('jane', 'Jane Cooper')],
                    form: const StratumCommentForm(),
                    postedCommentPath: posted,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      id.value = ['top-1'];
      await tester.pump();
      await tester.pump();
      expect(announced, ['Comment posted']);
      handle.dispose();
    });
  });
}
