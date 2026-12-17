import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_sort.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comments_block_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const double _hostWidth = 560;
const double _indentStep = 44;
const String _formKeyName = 'post-form';

/// The height of a list too short to show a reply form under its comment.
const double _shortListHeight = 120;

final DateTime _time = DateTime(2026, 2, 19, 7, 37);

StratumCommentData _data(
  String id,
  String author, {
  List<StratumCommentData> replies = const [],
  int hiddenReplyCount = 0,
}) => StratumCommentData(
  id: id,
  author: author,
  body: 'A comment by $author.',
  time: _time,
  replies: replies,
  hiddenReplyCount: hiddenReplyCount,
);

/// A thread: Jane holds a reply from Leslie, who holds a reply from Esther,
/// who holds a reply from Cody; Kristin comments on the page.
StratumCommentData get _jane => _data(
  'jane',
  'Jane Cooper',
  replies: [
    _data(
      'leslie',
      'Leslie Alexander',
      replies: [
        _data(
          'esther',
          'Esther Howard',
          replies: [_data('cody', 'Cody Fisher')],
        ),
      ],
    ),
  ],
);

final StratumCommentData _kristin = _data('kristin', 'Kristin Watson');

/// A thread whose first comment holds a reply and three more the app has not
/// passed yet, so Show more replies draws.
List<StratumCommentData> get _hiddenThread => [
  _data(
    'jane',
    'Jane Cooper',
    replies: [_data('leslie', 'Leslie Alexander')],
    hiddenReplyCount: 3,
  ),
  _kristin,
];

const Widget _form = SizedBox(key: ValueKey(_formKeyName), height: 48);

/// Draws a comment with every action wired, so each button takes focus and
/// shows enabled.
Widget _wired(
  BuildContext context,
  StratumCommentData comment,
  StratumCommentLevel level,
  String? replyToAuthor,
) => StratumComment(
  comment: comment,
  level: level,
  replyToAuthor: replyToAuthor,
  onLikePressed: _noop,
  onDislikePressed: _noop,
  onReplyPressed: _noop,
);

Widget _block({
  List<StratumCommentData>? comments,
  Widget form = _form,
  int? totalCount,
  StratumCommentSort? sort,
  String Function(int count)? countLabel,
  String? emptyLabel,
  String? loadMoreLabel,
  String Function(int hidden)? showMoreRepliesLabel,
  List<String>? replyingToPath,
  List<String>? postedCommentPath,
  Widget Function(
    BuildContext,
    StratumCommentData,
    StratumCommentLevel,
    String?,
  )?
  commentBuilder,
  Widget Function(BuildContext, StratumCommentData)? replyFormBuilder,
  Widget Function(
    BuildContext,
    StratumCommentSort?,
    ValueChanged<StratumCommentSort>,
  )?
  sortControlBuilder,
  ValueChanged<StratumCommentSort>? onSortChanged,
  VoidCallback? onLoadMore,
  ValueChanged<StratumCommentData>? onLoadMoreReplies,
  StratumCommentsBlockCustomStyle? customStyle,
}) => SizedBox(
  width: _hostWidth,
  child: StratumCommentsBlock(
    comments: comments ?? [_jane, _kristin],
    form: form,
    totalCount: totalCount,
    sort: sort,
    countLabel: countLabel,
    emptyLabel: emptyLabel,
    loadMoreLabel: loadMoreLabel,
    showMoreRepliesLabel: showMoreRepliesLabel,
    replyingToPath: replyingToPath,
    postedCommentPath: postedCommentPath,
    commentBuilder: commentBuilder,
    replyFormBuilder: replyFormBuilder,
    sortControlBuilder: sortControlBuilder,
    onSortChanged: onSortChanged,
    onLoadMore: onLoadMore,
    onLoadMoreReplies: onLoadMoreReplies,
    customStyle: customStyle,
  ),
);

void _noop() {}

/// A [testWidgets] on a view tall enough to hold the whole thread, so every
/// control sits on screen.
void _test(String description, WidgetTesterCallback callback) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await callback(tester);
  });
}

Finder get _subject => find.byType(StratumCommentsBlock);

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

/// The level of each comment the block draws, from the top.
List<StratumCommentLevel> _levels(WidgetTester tester) => [
  for (final comment in tester.widgetList<StratumComment>(
    find.byType(StratumComment),
  ))
    comment.level,
];

/// [child] under a theme, a text direction, and the overlay an editable text
/// asks for.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Overlay.wrap(
    child: SingleChildScrollView(
      child: Align(alignment: Alignment.topCenter, child: child),
    ),
  ),
  theme: theme,
  textDirection: textDirection,
);

/// [child] under the app's default Tab, activation, and text editing keys, in
/// a focused scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: {...WidgetsApp.defaultActions, DismissIntent: DoNothingAction()},
      child: DefaultTextEditingShortcuts(
        child: FocusScope(autofocus: true, child: child),
      ),
    ),
  ),
);

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return _host(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] on the page of the bundled theme [name], applied the way an app
/// does: the dark or light mode, and high contrast on or off.
Widget _namedThemeHost(Widget child, String name) {
  final dark = name.endsWith('Dark') || name == 'dark';
  final highContrast = name.startsWith('highContrast');
  final theme = defaultThemeSet.pick(dark: dark, highContrast: highContrast);
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Overlay.wrap(
        child: ColoredBox(
          color: theme.color.background.defaults.normal,
          child: SingleChildScrollView(child: Center(child: child)),
        ),
      ),
    ),
  );
}

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Overlay.wrap(child: Center(child: child)),
  ),
);

/// [child] in the language [code], with the built-in labels of that language.
Widget _inLocale(String code, Widget child) => Localizations(
  locale: Locale(code),
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// The themes whose time line misses text contrast at 4.00 to 1: Figma draws
/// it in the secondary text color at half opacity, an accepted gap of the
/// default theme. No high-contrast theme is on the list.
const Set<String> _timeLineGapThemes = {'light'};

/// Expects the text contrast guideline to hold in the theme named [theme],
/// apart from the accepted time line gap of that theme.
Future<void> _expectTextContrast(WidgetTester tester, String theme) async {
  final result = await textContrastGuideline.evaluate(tester);
  final reason = result.reason ?? '';
  final timeLines = RegExp('7:37').allMatches(reason).length;
  final onlyTimeLines =
      _timeLineGapThemes.contains(theme) &&
      RegExp('SemanticsNode#').allMatches(reason).length == timeLines &&
      RegExp('found 4.00').allMatches(reason).length == timeLines;
  expect(result.passed || onlyTimeLines, isTrue, reason: '$theme: $reason');
}

/// Whether the primary focus sits inside the widget [target] finds.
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

/// The color of the focus ring [button] paints, the last `drawDRRect` under
/// its focus border.
Color _ring(WidgetTester tester, Finder button) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: button, matching: find.byType(StratumFocusBorder))
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// The opacity of the row that holds the text [text].
double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

/// The comment the block draws for [author].
Finder _commentOf(String author) =>
    find.ancestor(of: find.text(author), matching: find.byType(StratumComment));

/// A thread whose Reply buttons open a reply form under their comment, the
/// way an app wires the block; [deleteFirst] puts a Delete button above each
/// comment, ahead of its Reply in Tab order.
class _ReplyDemo extends StatefulWidget {
  const new({
    super.key,
    this.deleteFirst = false,
    this.replyLabel,
    this.bottomButton = false,
    this.focusableCard = false,
  });

  final bool deleteFirst;

  /// The text of each Reply button, else the built-in one.
  final String? replyLabel;

  /// Whether a button that opens the reply form under Jane's comment, in
  /// place of a form, ends the thread, so focus has somewhere to sit outside
  /// any comment.
  final bool bottomButton;

  /// Whether each comment card sits in a focusable wrapper of its own.
  final bool focusableCard;

  @override
  State<_ReplyDemo> createState() => _ReplyDemoState();
}

class _ReplyDemoState extends State<_ReplyDemo> {
  List<String>? _replying;

  /// Opens the reply form under the comment [id] of the demo's thread, the way
  /// an app does from outside.
  void open(String id) => setState(() => _replying = _pathTo(id));

  @override
  Widget build(BuildContext context) => _block(
    replyingToPath: _replying,
    form: widget.bottomButton
        ? StratumButton(label: 'Bottom', onPressed: () => open('jane'))
        : _form,
    commentBuilder: (context, comment, level, replyTo) {
      final row = StratumComment(
        comment: comment,
        level: level,
        replyToAuthor: replyTo,
        replyLabel: widget.replyLabel,
        onLikePressed: _noop,
        onDislikePressed: _noop,
        onReplyPressed: () => setState(() => _replying = _pathTo(comment.id)),
      );
      final card = widget.deleteFirst
          ? ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StratumButton(label: 'Delete', onPressed: _noop),
                row,
              ],
            )
          : row;
      return widget.focusableCard ? Focus(child: card) : card;
    },
    replyFormBuilder: (context, comment) => StratumCommentForm(
      replyTo: comment.author,
      onCancelled: () => setState(() => _replying = null),
    ),
  );
}

/// The ids from the page down to the comment [id] of the default thread.
List<String> _pathTo(String id) {
  List<String>? search(List<StratumCommentData> level, List<String> above) {
    for (final comment in level) {
      final path = [...above, comment.id];
      if (comment.id == id) return path;
      final found = search(comment.replies, path);
      if (found != null) return found;
    }
    return null;
  }

  return search([_jane, _kristin], const [])!;
}

/// The Reply button of the comment by [author].
Finder _replyOf(String author, {String label = 'Reply'}) => find.descendant(
  of: _commentOf(author),
  matching: find.widgetWithText(StratumButton, label),
);

/// Presses Shift+Tab.
Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

/// Tabs to [button] and presses it with Enter, the keyboard way an app opens
/// a reply form.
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

void main() {
  group('StratumCommentsBlock count and empty state', () {
    _test('the count header reads the singular for one comment', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(comments: [_kristin])));
      expect(find.text('1 comment'), findsOneWidget);
    });

    _test('the count header reads the plural for many comments, '
        'replies included', (tester) async {
      await tester.pumpWidget(_host(_block()));
      expect(find.text('5 comments'), findsOneWidget);
    });

    _test('the count header adds the hidden replies to the loaded comments', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(comments: _hiddenThread)));
      expect(find.text('6 comments'), findsOneWidget);
    });

    _test('two parents may each hold a child of the same id', (tester) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: [
              _data('p1', 'Parent One', replies: [_data('x', 'Child One')]),
              _data('p2', 'Parent Two', replies: [_data('x', 'Child Two')]),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Child One'), findsOneWidget);
      expect(find.text('Child Two'), findsOneWidget);
    });

    _test('two comments that share an id under one parent name the id', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: [
              _data(
                'p1',
                'Parent One',
                replies: [
                  _data('twin', 'Child One'),
                  _data('twin', 'Child Two'),
                ],
              ),
            ],
          ),
        ),
      );
      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          allOf(contains('"twin"'), contains('siblings')),
        ),
      );
    });

    _test('an id that holds a slash does not collide with a nested id', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: [
              _data('a/b', 'Slash Id'),
              _data('a', 'Parent A', replies: [_data('b', 'Nested B')]),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Slash Id'), findsOneWidget);
      expect(find.text('Nested B'), findsOneWidget);
    });

    _test('a comment with no commentBuilder draws no action buttons', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(comments: [_jane])));
      expect(find.byType(StratumIconButton), findsNothing);
      expect(find.byType(StratumButton), findsNothing);
      expect(find.text('Reply'), findsNothing);
    });

    _test('the count header reads totalCount over the loaded comments', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(totalCount: 128)));
      expect(find.text('128 comments'), findsOneWidget);
      expect(find.text('5 comments'), findsNothing);
    });

    _test('an empty list shows the empty text and no count header', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(comments: [])));
      expect(find.text('No comments yet'), findsOneWidget);
      expect(find.textContaining('comment'), findsOneWidget);
      expect(find.byKey(const ValueKey(_formKeyName)), findsOneWidget);
    });

    _test('a list with comments shows no empty text', (tester) async {
      await tester.pumpWidget(_host(_block()));
      expect(find.text('No comments yet'), findsNothing);
    });

    _test('an empty list that reports more comments shows the count, '
        'not the empty text', (tester) async {
      await tester.pumpWidget(_host(_block(comments: [], totalCount: 12)));
      expect(find.text('12 comments'), findsOneWidget);
      expect(find.text('No comments yet'), findsNothing);
    });
  });

  group('StratumCommentsBlock thread', () {
    _test('comments and replies draw top-down with the form last', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block()));
      final authors = [
        'Jane Cooper',
        'Leslie Alexander',
        'Esther Howard',
        'Cody Fisher',
        'Kristin Watson',
      ];
      final tops = [
        for (final author in authors) tester.getTopLeft(find.text(author)).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(
        tester.getTopLeft(find.byKey(const ValueKey(_formKeyName))).dy,
        greaterThan(tops.last),
      );
    });

    _test('a reply deeper than the third level draws at the third', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block()));
      expect(_levels(tester), [
        StratumCommentLevel.first,
        StratumCommentLevel.second,
        StratumCommentLevel.third,
        StratumCommentLevel.third,
        StratumCommentLevel.first,
      ]);
    });

    _test('each reply names the author it answers', (tester) async {
      await tester.pumpWidget(_host(_block()));
      expect(
        tester
            .widgetList<StratumComment>(find.byType(StratumComment))
            .map((comment) => comment.replyToAuthor),
        [null, 'Jane Cooper', 'Leslie Alexander', 'Esther Howard', null],
      );
    });

    _test('commentBuilder draws each comment at its level', (tester) async {
      final seen = <String, StratumCommentLevel>{};
      await tester.pumpWidget(
        _host(
          _block(
            commentBuilder: (context, comment, level, replyTo) {
              seen[comment.id] = level;
              return Text('custom ${comment.author}');
            },
          ),
        ),
      );
      expect(find.text('custom Jane Cooper'), findsOneWidget);
      expect(find.byType(StratumComment), findsNothing);
      expect(seen['leslie'], StratumCommentLevel.second);
      expect(seen['cody'], StratumCommentLevel.third);
    });

    _test('Load more comments shows only with onLoadMore and fires it', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block()));
      expect(find.text('Load more comments'), findsNothing);
      var loads = 0;
      await tester.pumpWidget(_host(_block(onLoadMore: () => loads++)));
      await tester.tap(find.text('Load more comments'));
      expect(loads, 1);
    });

    _test('Show more replies sits under its replies and fires '
        'onLoadMoreReplies with its comment', (tester) async {
      final loaded = <String>[];
      final comments = [
        _data(
          'jane',
          'Jane Cooper',
          replies: [_data('leslie', 'Leslie Alexander')],
          hiddenReplyCount: 3,
        ),
        _kristin,
      ];
      await tester.pumpWidget(
        _host(
          _block(
            comments: comments,
            onLoadMoreReplies: (comment) => loaded.add(comment.id),
          ),
        ),
      );
      final more = find.text('Show 3 more replies');
      expect(more, findsOneWidget);
      expect(
        tester.getTopLeft(more).dy,
        greaterThan(tester.getBottomLeft(find.text('Leslie Alexander')).dy),
      );
      expect(
        tester.getTopLeft(more).dy,
        lessThan(tester.getTopLeft(find.text('Kristin Watson')).dy),
      );
      await tester.tap(more);
      expect(loaded, ['jane']);
    });

    _test('Show more replies shows only with onLoadMoreReplies and '
        'hidden replies', (tester) async {
      final hidden = [_data('jane', 'Jane Cooper', hiddenReplyCount: 1)];
      await tester.pumpWidget(_host(_block(comments: hidden)));
      expect(find.textContaining('more repl'), findsNothing);
      await tester.pumpWidget(
        _host(_block(comments: hidden, onLoadMoreReplies: (_) {})),
      );
      expect(find.text('Show 1 more reply'), findsOneWidget);
      await tester.pumpWidget(
        _host(_block(comments: [_kristin], onLoadMoreReplies: (_) {})),
      );
      expect(find.textContaining('more repl'), findsNothing);
    });
  });

  group('StratumCommentsBlock reading a thread', () {
    _test('the count header sits above the first comment and the form below '
        'the last', (tester) async {
      await tester.pumpWidget(_host(_block(comments: [_kristin])));
      final header = tester.getTopLeft(find.text('1 comment')).dy;
      final comment = tester.getTopLeft(find.text('Kristin Watson')).dy;
      final form = tester.getTopLeft(find.byKey(const ValueKey(_formKeyName)));
      expect(header, lessThan(comment));
      expect(form.dy, greaterThan(comment));
    });

    _test('the replies of one comment draw under it in the order passed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: [
              _data(
                'jane',
                'Jane Cooper',
                replies: [
                  _data('first', 'Earliest Reply'),
                  _data('second', 'Latest Reply'),
                ],
              ),
              _kristin,
            ],
          ),
        ),
      );
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Jane Cooper'), lessThan(top('Earliest Reply')));
      expect(top('Earliest Reply'), lessThan(top('Latest Reply')));
      expect(top('Latest Reply'), lessThan(top('Kristin Watson')));
    });

    _test('an empty thread shows No comments yet above the form', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(comments: [])));
      expect(
        tester.getTopLeft(find.text('No comments yet')).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey(_formKeyName))).dy,
        ),
      );
    });

    _test('Show more replies under a level-three comment sits at the third '
        'indent', (tester) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: [
              _data(
                'jane',
                'Jane Cooper',
                replies: [
                  _data(
                    'leslie',
                    'Leslie Alexander',
                    replies: [
                      _data(
                        'esther',
                        'Esther Howard',
                        replies: [
                          _data('cody', 'Cody Fisher', hiddenReplyCount: 4),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
            onLoadMoreReplies: (_) {},
          ),
        ),
      );
      final more = find.widgetWithText(StratumButton, 'Show 4 more replies');
      final third = tester.getRect(find.byType(StratumCircleAvatar).at(2));
      expect(tester.getTopLeft(more).dx, third.left);
    });

    _test('Load more comments sits under the last comment, above the form', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(onLoadMore: _noop)));
      final load = tester.getTopLeft(find.text('Load more comments')).dy;
      expect(
        load,
        greaterThan(tester.getBottomLeft(_commentOf('Kristin Watson')).dy),
      );
      expect(
        load,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey(_formKeyName))).dy,
        ),
      );
    });

    _test('Load more comments shows while totalCount names more comments than '
        'the list holds', (tester) async {
      await tester.pumpWidget(_host(_block(totalCount: 6, onLoadMore: _noop)));
      expect(find.text('Load more comments'), findsOneWidget);
    });

    _test('Load more comments hides once the list holds the totalCount '
        'comments', (tester) async {
      await tester.pumpWidget(_host(_block(totalCount: 5, onLoadMore: _noop)));
      expect(find.text('Load more comments'), findsNothing);
    });

    _test('commentBuilder gets the author a reply answers, null on the page', (
      tester,
    ) async {
      final answered = <String, String?>{};
      await tester.pumpWidget(
        _host(
          _block(
            commentBuilder: (context, comment, level, replyTo) {
              answered[comment.id] = replyTo;
              return Text('custom ${comment.author}');
            },
          ),
        ),
      );
      expect(answered, {
        'jane': null,
        'leslie': 'Jane Cooper',
        'esther': 'Leslie Alexander',
        'cody': 'Esther Howard',
        'kristin': null,
      });
    });

    _test('the default comment reads the same reply target the builder gets', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block()));
      expect(
        tester
            .widgetList<StratumComment>(find.byType(StratumComment))
            .map((comment) => comment.replyToAuthor),
        [null, 'Jane Cooper', 'Leslie Alexander', 'Esther Howard', null],
      );
    });

    _test('Load more comments hides when totalCount equals every comment and '
        'hidden reply', (tester) async {
      await tester.pumpWidget(
        _host(
          _block(comments: _hiddenThread, totalCount: 6, onLoadMore: _noop),
        ),
      );
      expect(find.text('Load more comments'), findsNothing);
    });

    _test('Load more comments shows when totalCount passes every comment and '
        'hidden reply', (tester) async {
      await tester.pumpWidget(
        _host(
          _block(comments: _hiddenThread, totalCount: 7, onLoadMore: _noop),
        ),
      );
      expect(find.text('Load more comments'), findsOneWidget);
    });

    _test('the same list passed again keeps every row and fades none in', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_block(onLoadMore: _noop)));
      await tester.pumpAndSettle();
      final before = tester.element(find.text('Kristin Watson'));
      await tester.pumpWidget(_host(_block(onLoadMore: _noop)));
      expect(tester.element(find.text('Kristin Watson')), same(before));
      expect(find.byType(StratumComment), findsNWidgets(5));
      expect(_opacityOf(tester, 'Kristin Watson'), 1);
      expect(_opacityOf(tester, 'Jane Cooper'), 1);
    });

    _test('a longer list the app passes shows its new comments and count', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_block(comments: [_jane], onLoadMore: _noop)),
      );
      expect(find.text('4 comments'), findsOneWidget);
      expect(find.text('Kristin Watson'), findsNothing);
      await tester.pumpWidget(_host(_block(onLoadMore: _noop)));
      expect(find.text('5 comments'), findsOneWidget);
      expect(find.text('Kristin Watson'), findsOneWidget);
    });

    _test('text scale: long bodies wrap inside a narrow parent at twice the '
        'text size with no overflow or clipped text', (tester) async {
      const narrow = 200.0;
      final longBody = List.filled(40, 'wrapping').join(' ');
      final comments = [
        StratumCommentData(
          id: 'jane',
          author: 'Jane Cooper',
          body: longBody,
          time: _time,
          replies: [
            StratumCommentData(
              id: 'leslie',
              author: 'Leslie Alexander',
              body: longBody,
              time: _time,
            ),
          ],
        ),
      ];
      Future<List<double>> bodyHeights(double scale) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: _host(
              SizedBox(
                width: narrow,
                child: StratumCommentsBlock(comments: comments, form: _form),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).width, narrow);
        final parent = tester.getRect(_subject);
        for (final comment in tester.widgetList(find.byType(StratumComment))) {
          final rect = tester.getRect(find.byWidget(comment));
          expect(rect.left, greaterThanOrEqualTo(parent.left));
          expect(rect.right, lessThanOrEqualTo(parent.right));
        }
        final bodies = find.text(longBody);
        for (final body in bodies.evaluate().map((e) => e.renderObject!)) {
          final box = body as RenderBox;
          expect(
            box.size.width,
            lessThanOrEqualTo(narrow),
            reason: 'a body wider than its parent is clipped',
          );
        }
        return [
          for (var index = 0; index < 2; index++)
            tester.getSize(bodies.at(index)).height,
        ];
      }

      final single = await bodyHeights(1);
      final doubled = await bodyHeights(2);
      expect(doubled.first, greaterThan(single.first));
      expect(doubled.last, greaterThan(single.last));
    });
  });

  group('StratumCommentsBlock sort', () {
    Widget sortBuilder(
      BuildContext context,
      StratumCommentSort? current,
      ValueChanged<StratumCommentSort> onPick,
    ) => StratumButton(
      label: 'Sorted by ${current?.name ?? 'none'}',
      onPressed: () => onPick(StratumCommentSort.newest),
    );

    _test('the sort control shows only with onSortChanged', (tester) async {
      await tester.pumpWidget(_host(_block(sortControlBuilder: sortBuilder)));
      expect(find.textContaining('Sorted by'), findsNothing);
      await tester.pumpWidget(
        _host(_block(sortControlBuilder: sortBuilder, onSortChanged: (_) {})),
      );
      expect(find.textContaining('Sorted by'), findsOneWidget);
    });

    _test('the sort control gets the current order and forwards a pick '
        'to onSortChanged', (tester) async {
      final picks = <StratumCommentSort>[];
      await tester.pumpWidget(
        _host(
          _block(
            sort: StratumCommentSort.top,
            sortControlBuilder: sortBuilder,
            onSortChanged: picks.add,
          ),
        ),
      );
      await tester.tap(find.text('Sorted by top'));
      expect(picks, [StratumCommentSort.newest]);
    });

    _test('the sort control draws beside the count header', (tester) async {
      await tester.pumpWidget(
        _host(_block(sortControlBuilder: sortBuilder, onSortChanged: (_) {})),
      );
      final count = tester.getRect(find.text('5 comments'));
      final sort = tester.getRect(find.textContaining('Sorted by'));
      expect(sort.center.dy, closeTo(count.center.dy, count.height));
      expect(sort.left, greaterThan(count.right));
    });
  });

  group('StratumCommentsBlock reply form', () {
    _test('the reply form opens right under its comment, before its '
        'replies', (tester) async {
      await tester.pumpWidget(
        _host(
          _block(
            replyingToPath: const ['jane'],
            replyFormBuilder: (context, comment) =>
                SizedBox(key: ValueKey('reply-${comment.id}'), height: 60),
          ),
        ),
      );
      final form = tester.getRect(find.byKey(const ValueKey('reply-jane')));
      expect(
        form.top,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('Jane Cooper')).dy),
      );
      expect(
        form.bottom,
        lessThanOrEqualTo(tester.getTopLeft(find.text('Leslie Alexander')).dy),
      );
    });

    for (final direction in TextDirection.values) {
      _test('a narrow comment, reply form, and Show more replies button '
          'start at their indent and fill the width in $direction', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            _block(
              comments: [
                _data(
                  'jane',
                  'Jane Cooper',
                  replies: [_data('leslie', 'Leslie Alexander')],
                  hiddenReplyCount: 2,
                ),
              ],
              replyingToPath: const ['jane'],
              commentBuilder: (context, comment, level, replyTo) =>
                  SizedBox(key: ValueKey('comment-${comment.id}'), height: 40),
              replyFormBuilder: (context, comment) =>
                  const SizedBox(key: ValueKey('reply'), height: 60),
              onLoadMoreReplies: (_) {},
            ),
            textDirection: direction,
          ),
        );
        final block = tester.getRect(_subject);
        final rtl = direction == TextDirection.rtl;
        double start(Rect rect) =>
            rtl ? block.right - rect.right : rect.left - block.left;
        final comment = tester.getRect(
          find.byKey(const ValueKey('comment-jane')),
        );
        final reply = tester.getRect(find.byKey(const ValueKey('reply')));
        final more = tester.getRect(
          find.widgetWithText(StratumButton, 'Show 2 more replies'),
        );
        expect(start(comment), 0);
        expect(comment.width, block.width);
        expect(start(reply), _indentStep);
        expect(reply.width, block.width - _indentStep);
        expect(start(more), _indentStep);
      });
    }

    _test('no reply form shows without replyingToPath or without a '
        'builder', (tester) async {
      Widget builder(BuildContext context, StratumCommentData comment) =>
          const SizedBox(key: ValueKey('reply'), height: 60);
      await tester.pumpWidget(_host(_block(replyFormBuilder: builder)));
      expect(find.byKey(const ValueKey('reply')), findsNothing);
      await tester.pumpWidget(_host(_block(replyingToPath: const ['jane'])));
      expect(find.byKey(const ValueKey('reply')), findsNothing);
    });

    final twinThread = [
      _data('p1', 'Parent One', replies: [_data('x', 'Child One')]),
      _data('p2', 'Parent Two', replies: [_data('x', 'Child Two')]),
    ];
    Widget replyKeyed(BuildContext context, StratumCommentData comment) =>
        const SizedBox(key: ValueKey('reply'), height: 60);

    _test('a reply path opens one form when two parents hold a child of the '
        'same id', (tester) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: twinThread,
            replyingToPath: const ['p2', 'x'],
            replyFormBuilder: replyKeyed,
          ),
        ),
      );
      final form = find.byKey(const ValueKey('reply'));
      expect(form, findsOneWidget);
      final second = find.text('A comment by Child Two.');
      expect(
        tester.getTopLeft(form).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(second).dy),
      );
      expect(
        tester.getTopLeft(form).dy,
        greaterThan(
          tester.getTopLeft(find.text('A comment by Parent Two.')).dy,
        ),
        reason: 'the form sits under the second parent, not the first',
      );
    });

    _test('an id alone opens no form under a comment that is not on the page', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _block(
            comments: twinThread,
            replyingToPath: const ['x'],
            replyFormBuilder: replyKeyed,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('reply')), findsNothing);
    });

    _test('the same reply path in a new list leaves focus where it is', (
      tester,
    ) async {
      final other = FocusNode(debugLabel: 'elsewhere');
      addTearDown(other.dispose);
      Widget host(List<String> path) => _keyboardHost(
        _block(
          form: Focus(
            focusNode: other,
            child: const SizedBox(key: ValueKey(_formKeyName), height: 48),
          ),
          replyingToPath: path,
          replyFormBuilder: (context, comment) =>
              StratumCommentForm(replyTo: comment.author),
        ),
      );
      await tester.pumpWidget(host(['jane']));
      await tester.pump();
      other.requestFocus();
      await tester.pump();
      expect(other.hasFocus, isTrue);

      await tester.pumpWidget(host(['jane']));
      await tester.pump();
      await tester.pump();
      expect(other.hasFocus, isTrue);
    });

    _test('a saved comment is announced once for its path, not again for an '
        'equal path in a new list', (tester) async {
      final announced = _announcements(tester);
      Widget host(List<String>? path) =>
          _host(_block(comments: twinThread, postedCommentPath: path));
      await tester.pumpWidget(host(null));
      await tester.pumpWidget(host(['p2', 'x']));
      await tester.pump();
      expect(announced, ['Comment posted']);

      await tester.pumpWidget(host(['p2', 'x']));
      await tester.pump();
      expect(announced, ['Comment posted']);

      await tester.pumpWidget(host(['p1', 'x']));
      await tester.pump();
      expect(announced, ['Comment posted', 'Comment posted']);
    });

    _test('a Reply press opens the form with focus in its field', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(const _ReplyDemo()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      final editable = find.descendant(
        of: find.byType(StratumTextArea),
        matching: find.byType(EditableText),
      );
      expect(editable, findsOneWidget);
      expect(_focusIn(tester, editable), isTrue);
    });

    _test('Esc closes the reply form and returns focus to the Reply button '
        'that opened it', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _ReplyDemo()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
    });

    _test('Esc returns focus to the Reply button even after focus moved '
        'inside the open form and out to another comment', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _ReplyDemo()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      final cancel = find.widgetWithText(StratumButton, 'Cancel');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, cancel), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, cancel), isFalse);
      await _shiftTab(tester);
      expect(_focusIn(tester, cancel), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
    });

    _test('a form opened by a pointer press focuses its field, and closing '
        "it focuses that comment's Reply button, not an earlier focus", (
      tester,
    ) async {
      await tester.pumpWidget(
        _keyboardHost(const _ReplyDemo(bottomButton: true)),
      );
      final bottom = find.widgetWithText(StratumButton, 'Bottom');
      for (var tab = 0; tab < 30 && !_focusIn(tester, bottom); tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(_focusIn(tester, bottom), isTrue);
      await tester.tap(_replyOf('Jane Cooper'));
      await tester.pump();
      await tester.pump();
      final editable = find.descendant(
        of: find.byType(StratumTextArea),
        matching: find.byType(EditableText),
      );
      expect(_focusIn(tester, editable), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
    });

    _test('a Reply button with its own text gets focus back after a '
        'pointer press', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(const _ReplyDemo(replyLabel: 'Answer')),
      );
      await tester.tap(_replyOf('Jane Cooper', label: 'Answer'));
      await tester.pump();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(
        _focusIn(tester, _replyOf('Jane Cooper', label: 'Answer')),
        isTrue,
      );
    });

    _test('a Delete button ahead of Reply does not take focus back after a '
        'pointer press', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(const _ReplyDemo(deleteFirst: true)),
      );
      await tester.tap(_replyOf('Jane Cooper'));
      await tester.pump();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
    });

    _test('moving focus inside a pressed comment does not rebuild it', (
      tester,
    ) async {
      var janeBuilds = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _block(
            commentBuilder: (context, comment, level, replyTo) {
              if (comment.id == 'jane') janeBuilds++;
              return _wired(context, comment, level, replyTo);
            },
          ),
        ),
      );
      final controls = find.descendant(
        of: _commentOf('Jane Cooper'),
        matching: find.byType(StratumIconButton),
      );
      await tester.tap(controls.first);
      await tester.pump();
      final builds = janeBuilds;
      for (var tab = 0; tab < 20 && !_focusIn(tester, controls.first); tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(_focusIn(tester, controls.first), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, controls.last), isTrue);
      expect(janeBuilds, builds);
    });

    _test('a focusable card around a comment does not take focus back from '
        'its Reply after a pointer press', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(const _ReplyDemo(focusableCard: true)),
      );
      await tester.tap(_replyOf('Jane Cooper'));
      await tester.pump();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
    });

    _test('a Reply pressed at the bottom of a scrolling list gets focus back '
        'after the list scrolled its open form into view', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(
          const SizedBox(
            height: _shortListHeight,
            child: SingleChildScrollView(child: _ReplyDemo()),
          ),
        ),
      );
      final reply = _replyOf('Jane Cooper');
      await Scrollable.ensureVisible(tester.element(reply), alignment: 1);
      await tester.pump();
      final pressedAt = tester.getCenter(reply);
      await tester.tap(reply);
      await tester.pump();
      await tester.pump();
      final form = find.byType(StratumCommentForm);
      await Scrollable.ensureVisible(tester.element(form), alignment: 1);
      await tester.pump();
      expect(tester.getRect(reply).contains(pressedAt), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(form, findsNothing);
      expect(_focusIn(tester, reply), isTrue);
    });

    final pointerPreludes = <String, Future<void> Function(WidgetTester)>{
      'opened and closed a form': (tester) async {
        await tester.tap(_replyOf('Jane Cooper'));
        await tester.pump();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump();
      },
      'opened nothing': (tester) async {
        await tester.tap(
          find
              .descendant(
                of: _commentOf('Jane Cooper'),
                matching: find.byType(StratumIconButton),
              )
              .first,
        );
        await tester.pump();
      },
    };
    for (final MapEntry(key: prelude, value: press)
        in pointerPreludes.entries) {
      _test('a form opened from the keyboard after a pointer press that '
          '$prelude returns focus to the keyboard origin', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(const _ReplyDemo(bottomButton: true)),
        );
        await press(tester);
        final bottom = find.widgetWithText(StratumButton, 'Bottom');
        await _pressByKeyboard(tester, bottom);
        expect(find.byType(StratumCommentForm), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump();
        expect(find.byType(StratumCommentForm), findsNothing);
        expect(_focusIn(tester, bottom), isTrue);
      });
    }

    _test('switching the open form from one comment to another while the '
        'first holds focus does not send focus back to the first', (
      tester,
    ) async {
      final key = GlobalKey<_ReplyDemoState>();
      await tester.pumpWidget(_keyboardHost(_ReplyDemo(key: key)));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      key.currentState!.open('leslie');
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsNothing);
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isFalse);
    });

    _test('a Delete button ahead of Reply does not take the returned focus', (
      tester,
    ) async {
      await tester.pumpWidget(
        _keyboardHost(const _ReplyDemo(deleteFirst: true)),
      );
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(_focusIn(tester, _replyOf('Jane Cooper')), isTrue);
    });

    _test('pressing another Reply while a form is open opens that form, and '
        'closing it returns focus to that Reply', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _ReplyDemo()));
      await _pressByKeyboard(tester, _replyOf('Jane Cooper'));
      await _pressByKeyboard(tester, _replyOf('Leslie Alexander'));
      expect(find.byType(StratumCommentForm), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StratumCommentsBlock),
          matching: find.text('Reply'),
        ),
        findsWidgets,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(find.byType(StratumCommentForm), findsNothing);
      expect(_focusIn(tester, _replyOf('Leslie Alexander')), isTrue);
    });

    _test('closing a form that holds no focus leaves focus alone', (
      tester,
    ) async {
      Widget host(String? replying) => _keyboardHost(
        _block(
          replyingToPath: replying == null ? null : [replying],
          commentBuilder: _wired,
          replyFormBuilder: (context, comment) =>
              const SizedBox(key: ValueKey('reply'), height: 60),
        ),
      );
      await tester.pumpWidget(host('jane'));
      final before = FocusManager.instance.primaryFocus;
      await tester.pumpWidget(host(null));
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, same(before));
    });
  });

  group('StratumCommentsBlock labels', () {
    final english = builtInLabelsFor(const Locale('en'));
    final thai = builtInLabelsFor(const Locale('th'));

    _test('the count, empty text, and buttons read in English and in '
        'Thai', (tester) async {
      final comments = [
        _data('jane', 'Jane Cooper', hiddenReplyCount: 2),
        _kristin,
      ];
      Widget block(List<StratumCommentData> list) =>
          _block(comments: list, onLoadMore: _noop, onLoadMoreReplies: (_) {});
      await tester.pumpWidget(_host(block(comments)));
      expect(find.text(english.commentCountLabel(4)), findsOneWidget);
      expect(find.text(english.loadMoreCommentsLabel), findsOneWidget);
      expect(find.text(english.showMoreRepliesLabel(2)), findsOneWidget);
      await tester.pumpWidget(_host(block([])));
      expect(find.text(english.noCommentsLabel), findsOneWidget);
      await tester.pumpWidget(_inLocale('th', _host(block(comments))));
      expect(find.text(thai.commentCountLabel(4)), findsOneWidget);
      expect(find.text(thai.loadMoreCommentsLabel), findsOneWidget);
      expect(find.text(thai.showMoreRepliesLabel(2)), findsOneWidget);
      await tester.pumpWidget(_inLocale('th', _host(block([]))));
      expect(find.text(thai.noCommentsLabel), findsOneWidget);
      expect(thai.noCommentsLabel, isNot(english.noCommentsLabel));
    });

    _test('each label prop replaces its built-in text', (tester) async {
      final handle = tester.ensureSemantics();
      final comments = [
        _data('jane', 'Jane Cooper', hiddenReplyCount: 4),
        _kristin,
      ];
      await tester.pumpWidget(
        _host(
          _block(
            comments: comments,
            countLabel: (count) => '$count notes',
            loadMoreLabel: 'More notes',
            showMoreRepliesLabel: (hidden) => '$hidden more answers',
            onLoadMore: _noop,
            onLoadMoreReplies: (_) {},
          ),
        ),
      );
      expect(find.text('6 notes'), findsOneWidget);
      expect(find.text('More notes'), findsOneWidget);
      expect(find.text('4 more answers'), findsOneWidget);
      expect(find.bySemanticsLabel('More notes'), findsOneWidget);
      expect(find.bySemanticsLabel('4 more answers'), findsOneWidget);
      expect(find.text('6 comments'), findsNothing);
      expect(find.text('Load more comments'), findsNothing);
      await tester.pumpWidget(
        _host(_block(comments: [], emptyLabel: 'Nothing here')),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('No comments yet'), findsNothing);
      handle.dispose();
    });
  });

  group('StratumCommentsBlock motion', () {
    _test('a comment present at the first build draws at once', (tester) async {
      await tester.pumpWidget(_host(_block()));
      final first = tester.getSize(_subject);
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject), first);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      _test('reduced motion: with $source reduced motion a new comment '
          '${reduced ? 'shows at' : 'starts shorter than'} its settled size '
          'one frame after it appears', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(List<StratumCommentData> comments) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_block(comments: comments)),
        );
        await tester.pumpWidget(host([_kristin]));
        final before = tester.getSize(_subject);
        await tester.pumpWidget(host([_kristin, _data('new', 'Ann Lee')]));
        await tester.pump();
        final frame = tester.getSize(_subject);
        final opacity = _opacityOf(tester, 'Ann Lee');
        await tester.pumpAndSettle();
        final settled = tester.getSize(_subject);
        expect(settled.height, greaterThan(before.height));
        expect(frame.width, settled.width);
        if (reduced) {
          expect(frame.height, moreOrLessEquals(settled.height));
        } else {
          expect(frame.height, lessThan(settled.height));
        }
        expect(opacity, reduced ? 1 : lessThan(1));
      });
    }

    _test('a new comment fades in on the comment-insert motion, and the '
        'comments before it stay opaque', (tester) async {
      Widget host(List<StratumCommentData> comments) =>
          _host(_block(comments: comments));
      await tester.pumpWidget(host([_kristin]));
      await tester.pumpWidget(host([_kristin, _data('new', 'Ann Lee')]));
      await tester.pump(const Duration(milliseconds: 1));
      expect(_opacityOf(tester, 'Kristin Watson'), 1);
      expect(_opacityOf(tester, 'Ann Lee'), lessThan(1));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, 'Ann Lee'), 1);
    });

    _test('a comment that is removed and then added back fades in again', (
      tester,
    ) async {
      final back = _data('back', 'Ann Lee');
      Widget host(List<StratumCommentData> comments) =>
          _host(_block(comments: comments));
      await tester.pumpWidget(host([_kristin, back]));
      await tester.pumpWidget(host([_kristin]));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host([_kristin, back]));
      await tester.pump(const Duration(milliseconds: 1));
      expect(_opacityOf(tester, 'Ann Lee'), lessThan(1));
      expect(_opacityOf(tester, 'Kristin Watson'), 1);
    });

    _test('a comment that keeps its place while another is added does not '
        'fade again', (tester) async {
      Widget host(List<StratumCommentData> comments) =>
          _host(_block(comments: comments));
      await tester.pumpWidget(host([_kristin]));
      await tester.pumpWidget(host([_kristin, _data('a', 'Ann Lee')]));
      await tester.pumpAndSettle();
      await tester.pumpWidget(host([_kristin, _data('a', 'Ann Lee')]));
      await tester.pump(const Duration(milliseconds: 1));
      expect(_opacityOf(tester, 'Ann Lee'), 1);
    });
  });

  group('StratumCommentsBlock layout', () {
    _test('fills the width its parent gives and holds no scroll view', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Overlay.wrap(
            child: Align(child: _block(onLoadMore: _noop)),
          ),
        ),
      );
      expect(tester.getSize(_subject).width, _hostWidth);
      expect(
        find.descendant(of: _subject, matching: find.byType(Scrollable)),
        findsNothing,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey(_formKeyName))).width,
        _hostWidth,
      );
    });

    _test('RTL mirrors the reply indent', (tester) async {
      Future<double> indent(TextDirection direction) async {
        await tester.pumpWidget(_host(_block(), textDirection: direction));
        final avatars = find.byType(StratumCircleAvatar);
        final first = tester.getRect(avatars.at(0));
        final second = tester.getRect(avatars.at(1));
        return direction == TextDirection.ltr
            ? second.left - first.left
            : first.right - second.right;
      }

      expect(await indent(TextDirection.ltr), _indentStep);
      expect(await indent(TextDirection.rtl), _indentStep);
    });
  });

  group('StratumCommentsBlock in a list', () {
    _test('a box block scrolled far off screen of an app list is not kept '
        'built', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        themedHost(
          Overlay.wrap(
            child: SizedBox(
              height: 600,
              child: ListView(
                controller: controller,
                children: [
                  _block(form: const StratumCommentForm()),
                  const SizedBox(height: 5000),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(StratumCommentsBlock), findsOneWidget);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(
        find.byType(StratumCommentsBlock, skipOffstage: false),
        findsNothing,
      );
    });
  });

  group('StratumCommentsBlock custom style', () {
    Color? countColor(WidgetTester tester) =>
        tester.widget<Text>(find.text('5 comments')).style?.color;

    _test('custom style: countColor recolors the count header and keeps '
        'the empty text themed', (tester) async {
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(_pageHost(_block()));
      final themedCount = countColor(tester);
      await tester.pumpWidget(
        _pageHost(
          _block(
            customStyle: const StratumCommentsBlockCustomStyle(countColor: red),
          ),
        ),
      );
      expect(countColor(tester), isSameColorAs(red));
      expect(themedCount, isNot(isSameColorAs(red)));
      Color? emptyColor() =>
          tester.widget<Text>(find.text('No comments yet')).style?.color;
      await tester.pumpWidget(_pageHost(_block(comments: [])));
      final themedEmpty = emptyColor();
      await tester.pumpWidget(
        _pageHost(
          _block(
            comments: [],
            customStyle: const StratumCommentsBlockCustomStyle(countColor: red),
          ),
        ),
      );
      expect(emptyColor(), isSameColorAs(themedEmpty!));
    });

    _test('custom style: emptyColor recolors the empty text and keeps '
        'the count header themed', (tester) async {
      const blue = Color(0xFF0000FF);
      Color? emptyColor() =>
          tester.widget<Text>(find.text('No comments yet')).style?.color;
      await tester.pumpWidget(_pageHost(_block(comments: [])));
      final themedEmpty = emptyColor();
      await tester.pumpWidget(
        _pageHost(
          _block(
            comments: [],
            customStyle: const StratumCommentsBlockCustomStyle(
              emptyColor: blue,
            ),
          ),
        ),
      );
      expect(emptyColor(), isSameColorAs(blue));
      expect(themedEmpty, isNot(isSameColorAs(blue)));
      await tester.pumpWidget(_pageHost(_block()));
      final themedCount = countColor(tester);
      await tester.pumpWidget(
        _pageHost(
          _block(
            customStyle: const StratumCommentsBlockCustomStyle(
              emptyColor: blue,
            ),
          ),
        ),
      );
      expect(countColor(tester), isSameColorAs(themedCount!));
    });
  });

  group('StratumCommentsBlock accessibility gate', () {
    _test('contrast and labels: text contrast and labeled tap targets pass', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          _block(
            comments: _hiddenThread,
            commentBuilder: _wired,
            onLoadMore: _noop,
            onLoadMoreReplies: (_) {},
          ),
        ),
      );
      await _expectTextContrast(tester, 'light');
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    _test(
      'keyboard and focus: Tab follows each comment and its replies, then the '
      'form',
      (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _block(
              comments: [
                _data(
                  'jane',
                  'Jane Cooper',
                  replies: [_data('leslie', 'Leslie Alexander')],
                ),
                _kristin,
              ],
              commentBuilder: _wired,
              form: const StratumCommentForm(),
            ),
          ),
        );
        final stops = [
          for (final author in [
            'Jane Cooper',
            'Leslie Alexander',
            'Kristin Watson',
          ]) ...[
            find
                .descendant(
                  of: _commentOf(author),
                  matching: find.byType(StratumIconButton),
                )
                .at(0),
            find
                .descendant(
                  of: _commentOf(author),
                  matching: find.byType(StratumIconButton),
                )
                .at(1),
            find.descendant(
              of: _commentOf(author),
              matching: find.byType(StratumButton),
            ),
          ],
          find.byType(StratumTextArea),
        ];
        for (final stop in stops) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focusIn(tester, stop), isTrue);
        }
      },
    );

    _test('keyboard and focus: Tab reaches Load more comments after the '
        'last comment', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(
          _block(
            comments: [_kristin],
            commentBuilder: _wired,
            onLoadMore: _noop,
          ),
        ),
      );
      for (var stop = 0; stop < 3; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        _focusIn(
          tester,
          find.widgetWithText(StratumButton, 'Load more comments'),
        ),
        isTrue,
      );
    });

    _test('keyboard and focus: the focused Load more comments button draws a '
        'ring that idle lacks', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(_block(comments: [_kristin], onLoadMore: _noop)),
      );
      final button = find.widgetWithText(StratumButton, 'Load more comments');
      final idle = _ring(tester, button);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focusIn(tester, button), isTrue);
      expect(_ring(tester, button), isNot(isSameColorAs(idle)));
    });

    _test('text scale: twice the text size wraps with no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            _block(
              comments: _hiddenThread,
              commentBuilder: _wired,
              onLoadMore: _noop,
              onLoadMoreReplies: (_) {},
              sortControlBuilder: (context, current, onPick) =>
                  const StratumButton(
                    label: 'Sort by newest',
                    onPressed: _noop,
                  ),
              onSortChanged: (_) {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    _test('target size: every target meets the platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _block(
            commentBuilder: _wired,
            onLoadMore: _noop,
            onLoadMoreReplies: (_) {},
            comments: [
              _data('jane', 'Jane Cooper', hiddenReplyCount: 2),
              _kristin,
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(44, 44), link: ''),
        ),
      );
      handle.dispose();
    });

    _test('screen reader: each author reads as a heading and a reply '
        'reads whom it answers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_block()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Jane Cooper')),
        matchesSemantics(label: 'Jane Cooper', isHeader: true),
      );
      final english = builtInLabelsFor(const Locale('en'));
      final answer = 'Leslie Alexander, ${english.replyToLabel('Jane Cooper')}';
      expect(
        tester.getSemantics(find.bySemanticsLabel(answer)),
        matchesSemantics(label: answer, isHeader: true),
      );
      handle.dispose();
    });

    _test('screen reader: the count header and the empty text read as '
        'plain text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_block()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('5 comments')),
        matchesSemantics(label: '5 comments'),
      );
      await tester.pumpWidget(_host(_block(comments: [])));
      expect(
        tester.getSemantics(find.bySemanticsLabel('No comments yet')),
        matchesSemantics(label: 'No comments yet'),
      );
      handle.dispose();
    });

    _test(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final name in [
          'light',
          'dark',
          'highContrastLight',
          'highContrastDark',
        ]) {
          for (final comments in [<StratumCommentData>[], _hiddenThread]) {
            await tester.pumpWidget(
              _namedThemeHost(
                _block(
                  comments: comments,
                  commentBuilder: _wired,
                  onLoadMore: _noop,
                  onLoadMoreReplies: (_) {},
                ),
                name,
              ),
            );
            await tester.pumpAndSettle();
            await _expectTextContrast(tester, name);
          }
        }
        handle.dispose();
      },
    );

    _test('theme look: the count header color follows the theme', (
      tester,
    ) async {
      Color count() =>
          tester.widget<Text>(find.text('5 comments')).style!.color!;
      await tester.pumpWidget(
        _pageHost(_block(), theme: defaultThemeSet.light),
      );
      final light = count();
      await tester.pumpWidget(_pageHost(_block(), theme: defaultThemeSet.dark));
      expect(count(), isNot(isSameColorAs(light)));
    });

    _test('color-only meaning: the count and the empty state read as '
        'text under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_block(onLoadMore: _noop)));
      expect(find.text('5 comments'), findsOneWidget);
      expect(find.text('Load more comments'), findsOneWidget);
      await tester.pumpWidget(_highContrastHost(_block(comments: [])));
      expect(find.text('No comments yet'), findsOneWidget);
    });

    _test('pointer and drag: every control completes by a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          _block(
            comments: [
              _data('jane', 'Jane Cooper', hiddenReplyCount: 2),
              _kristin,
            ],
            onLoadMore: () => taps++,
            onLoadMoreReplies: (_) => taps++,
            sortControlBuilder: (context, current, onPick) => StratumButton(
              label: 'Sort by newest',
              onPressed: () => onPick(StratumCommentSort.newest),
            ),
            onSortChanged: (_) => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Load more comments'));
      await tester.tap(find.text('Show 2 more replies'));
      await tester.tap(find.text('Sort by newest'));
      expect(taps, 3);
    });

    _test('mouse cursor: a mouse on Load more comments, Show more replies, '
        'and the sort slot shows the basic cursor on a native desktop', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _block(
              comments: [
                _data('jane', 'Jane Cooper', hiddenReplyCount: 2),
                _kristin,
              ],
              onLoadMore: _noop,
              onLoadMoreReplies: (_) {},
              sortControlBuilder: (context, current, onPick) => StratumButton(
                label: 'Sort by newest',
                onPressed: () => onPick(StratumCommentSort.newest),
              ),
              onSortChanged: (_) {},
            ),
          ),
        ),
      );
      for (final label in [
        'Load more comments',
        'Show 2 more replies',
        'Sort by newest',
      ]) {
        expect(
          await cursorAt(tester, tester.getCenter(find.text(label))),
          SystemMouseCursors.basic,
          reason: label,
        );
      }
    });
  });

  group('StratumSliverCommentsBlock', () {
    Widget scrolling(
      Widget sliver, {
      double height = 600,
      ScrollController? controller,
    }) => themedHost(
      Overlay.wrap(
        child: Align(
          child: SizedBox(
            width: _hostWidth,
            height: height,
            child: CustomScrollView(controller: controller, slivers: [sliver]),
          ),
        ),
      ),
    );

    StratumSliverCommentsBlock sliverBlock({
      required List<StratumCommentData> comments,
      List<String>? replyingToPath,
      int? totalCount,
    }) => StratumSliverCommentsBlock(
      comments: comments,
      form: _form,
      totalCount: totalCount,
      replyingToPath: replyingToPath,
      replyFormBuilder: (context, comment) =>
          const SizedBox(key: ValueKey('reply'), height: 60),
      onLoadMore: _noop,
      onLoadMoreReplies: (_) {},
    );

    _test('Load more comments hides at the totalCount of every comment and '
        'hidden reply and shows above it', (tester) async {
      await tester.pumpWidget(
        scrolling(sliverBlock(comments: _hiddenThread, totalCount: 6)),
      );
      expect(find.text('Load more comments'), findsNothing);
      await tester.pumpWidget(
        scrolling(sliverBlock(comments: _hiddenThread, totalCount: 7)),
      );
      expect(find.text('Load more comments'), findsOneWidget);
    });

    _test('a thread of 500 comments builds only the rows on screen', (
      tester,
    ) async {
      final comments = [
        for (var index = 0; index < 500; index++)
          _data('c$index', 'Author $index'),
      ];
      await tester.pumpWidget(scrolling(sliverBlock(comments: comments)));
      expect(find.byType(StratumComment), findsWidgets);
      expect(find.byType(StratumComment).evaluate().length, lessThan(40));
      expect(find.text('Author 0'), findsOneWidget);
      expect(find.text('Author 499'), findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -20000));
      await tester.pump();
      expect(find.text('Author 0'), findsNothing);
      expect(find.byType(StratumComment).evaluate().length, lessThan(40));
    });

    _test('draws the same rows as the box form for a small thread', (
      tester,
    ) async {
      List<String?> texts() => [
        for (final text in tester.widgetList<Text>(find.byType(Text)))
          text.data,
      ];
      final comments = _hiddenThread;
      await tester.pumpWidget(
        scrolling(
          sliverBlock(comments: comments, replyingToPath: const ['jane']),
          height: 3000,
        ),
      );
      final sliver = texts();
      expect(find.byKey(const ValueKey('reply')), findsOneWidget);
      await tester.pumpWidget(
        _host(
          _block(
            comments: comments,
            replyingToPath: const ['jane'],
            replyFormBuilder: (context, comment) =>
                const SizedBox(key: ValueKey('reply'), height: 60),
            onLoadMore: _noop,
            onLoadMoreReplies: (_) {},
          ),
        ),
      );
      expect(texts(), sliver);
      expect(sliver, contains('Show 3 more replies'));
      expect(sliver, contains('Load more comments'));
    });

    _test('a draft typed in the bottom form survives scrolling it off '
        'screen and back', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final comments = [
        for (var index = 0; index < 200; index++)
          _data('c$index', 'Author $index'),
      ];
      await tester.pumpWidget(
        scrolling(
          StratumSliverCommentsBlock(
            comments: comments,
            form: const StratumCommentForm(),
          ),
          controller: controller,
        ),
      );
      final editable = find.descendant(
        of: find.byType(StratumTextArea),
        matching: find.byType(EditableText),
      );
      Future<void> toEnd() async {
        for (var step = 0; step < 10 && editable.evaluate().isEmpty; step++) {
          controller.jumpTo(controller.position.maxScrollExtent);
          await tester.pump();
        }
      }

      await toEnd();
      await tester.showKeyboard(editable);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'My draft',
          selection: TextSelection.collapsed(offset: 8),
        ),
      );
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      controller.jumpTo(0);
      await tester.pump();
      await toEnd();
      expect(find.text('My draft'), findsOneWidget);
    });

    _test('a comment the list gains fades in, and shows at once under '
        'reduced motion', (tester) async {
      for (final reduced in [false, true]) {
        Widget host(List<StratumCommentData> comments) => MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: scrolling(sliverBlock(comments: comments), height: 3000),
        );
        await tester.pumpWidget(host([_kristin]));
        await tester.pumpWidget(host([_kristin, _data('new', 'Ann Lee')]));
        await tester.pump();
        expect(_opacityOf(tester, 'Ann Lee'), reduced ? 1 : lessThan(1));
        expect(_opacityOf(tester, 'Kristin Watson'), 1);
        await tester.pumpAndSettle();
      }
    });

    _test('draws the rows of the box form at the same places', (tester) async {
      List<Rect> rects(Rect origin) => [
        for (final finder in [
          find.byType(StratumComment),
          find.byType(StratumButton),
          find.byKey(const ValueKey('reply')),
          find.byKey(const ValueKey(_formKeyName)),
        ])
          for (final element in finder.evaluate())
            tester
                .getRect(find.byElementPredicate((e) => e == element))
                .shift(-origin.topLeft),
      ];
      final comments = _hiddenThread;
      await tester.pumpWidget(
        scrolling(
          sliverBlock(comments: comments, replyingToPath: const ['jane']),
          height: 3000,
        ),
      );
      final sliver = rects(tester.getRect(find.byType(CustomScrollView)));
      await tester.pumpWidget(
        _host(
          _block(
            comments: comments,
            replyingToPath: const ['jane'],
            replyFormBuilder: (context, comment) =>
                const SizedBox(key: ValueKey('reply'), height: 60),
            onLoadMore: _noop,
            onLoadMoreReplies: (_) {},
          ),
        ),
      );
      final box = rects(tester.getRect(_subject));
      expect(box, hasLength(sliver.length));
      expect(sliver, isNotEmpty);
      for (var index = 0; index < box.length; index++) {
        expect(sliver[index], rectMoreOrLessEquals(box[index]));
      }
    });
  });
}
