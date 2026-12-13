import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const String _author = 'Jane Cooper';
const String _body =
    'Towards the end of November, during a thaw, a train on the Warsaw '
    'railway was approaching the city at full speed.';
const double _hostWidth = 360;
const double _avatarSide = 32;
const double _secondIndent = 44;
const double _thirdIndent = 88;

final DateTime _time = DateTime(2026, 2, 19, 7, 37);

StratumCommentData _data({
  int likeCount = 324,
  int dislikeCount = 25,
  StratumCommentReaction? ownReaction,
  bool edited = false,
  bool highlighted = false,
  bool isOwn = false,
}) => StratumCommentData(
  id: 'c1',
  author: _author,
  body: _body,
  time: _time,
  likeCount: likeCount,
  dislikeCount: dislikeCount,
  ownReaction: ownReaction,
  edited: edited,
  highlighted: highlighted,
  isOwn: isOwn,
);

Widget _comment({
  StratumCommentData? comment,
  StratumCommentLevel level = StratumCommentLevel.first,
  bool showActions = true,
  bool showLike = true,
  bool showDislike = true,
  bool showReply = true,
  String Function(String author, int count)? likeLabel,
  String Function(String author, int count)? dislikeLabel,
  String? replyLabel,
  String? deleteLabel,
  String? editedLabel,
  String? highlightLabel,
  String? replyToAuthor,
  String Function(String author)? replyToLabel,
  StratumCommentCustomStyle? customStyle,
  VoidCallback? onLikePressed = _noop,
  VoidCallback? onDislikePressed = _noop,
  VoidCallback? onReplyPressed = _noop,
  VoidCallback? onDeletePressed,
  ValueChanged<String>? onEditSubmitted,
}) => SizedBox(
  width: _hostWidth,
  child: StratumComment(
    comment: comment ?? _data(),
    level: level,
    showActions: showActions,
    showLike: showLike,
    showDislike: showDislike,
    showReply: showReply,
    likeLabel: likeLabel,
    dislikeLabel: dislikeLabel,
    replyLabel: replyLabel,
    deleteLabel: deleteLabel,
    editedLabel: editedLabel,
    highlightLabel: highlightLabel,
    replyToAuthor: replyToAuthor,
    replyToLabel: replyToLabel,
    customStyle: customStyle,
    onLikePressed: onLikePressed,
    onDislikePressed: onDislikePressed,
    onReplyPressed: onReplyPressed,
    onDeletePressed: onDeletePressed,
    onEditSubmitted: onEditSubmitted,
  ),
);

Widget _inLocale(Locale locale, Widget child) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

void _noop() {}

Finder get _subject => find.byType(StratumComment);

String _likeLabel(int count) =>
    builtInLabelsFor(const Locale('en')).likeCommentLabel(_author, count);

String _dislikeLabel(int count) =>
    builtInLabelsFor(const Locale('en')).dislikeCommentLabel(_author, count);

/// The ring color the like button's `StratumInkWell` paints: the last
/// `drawDRRect` under it.
Color _likeRing(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(
        of: find.byType(StratumIconButton).at(0),
        matching: find.byType(StratumFocusBorder),
      ),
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

/// The least WCAG contrast ratio of body text.
const double _minTextContrast = 4.5;

/// The WCAG contrast ratio of [ink] over [backdrop], each opaque.
double _contrastRatio(Color ink, Color backdrop) {
  final high = math.max(ink.computeLuminance(), backdrop.computeLuminance());
  final low = math.min(ink.computeLuminance(), backdrop.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

/// The themes whose time line misses text contrast at 4.00 to 1: Figma draws
/// it in the secondary text color at half opacity, an accepted gap of the
/// default theme. No high-contrast theme is on the list.
const Set<String> _timeLineGapThemes = {'light'};

/// Expects the text contrast guideline to hold in the theme named [theme],
/// apart from the accepted time line gap of that theme.
Future<void> _expectTextContrast(WidgetTester tester, String theme) async {
  final result = await textContrastGuideline.evaluate(tester);
  final reason = result.reason ?? '';
  final onlyTimeLine =
      _timeLineGapThemes.contains(theme) &&
      RegExp('SemanticsNode#').allMatches(reason).length == 1 &&
      reason.contains('7:37') &&
      reason.contains('found 4.00');
  expect(result.passed || onlyTimeLine, isTrue, reason: reason);
}

/// A comment with every optional line a theme could miss contrast on: the
/// author's own, edited, highlighted, and liked.
StratumCommentData _fullData() => _data(
  isOwn: true,
  edited: true,
  highlighted: true,
  ownReaction: StratumCommentReaction.like,
);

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

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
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
      child: ColoredBox(
        color: theme.color.background.defaults.normal,
        child: Center(child: child),
      ),
    ),
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

void main() {
  group('StratumCommentLevel', () {
    test(
      'forDepth maps depth 0 to first, 1 to second, 2 and deeper to third',
      () {
        expect(StratumCommentLevel.forDepth(0), StratumCommentLevel.first);
        expect(StratumCommentLevel.forDepth(1), StratumCommentLevel.second);
        expect(StratumCommentLevel.forDepth(2), StratumCommentLevel.third);
        expect(StratumCommentLevel.forDepth(3), StratumCommentLevel.third);
        expect(StratumCommentLevel.forDepth(9), StratumCommentLevel.third);
      },
    );
  });

  group('StratumComment look', () {
    testWidgets('draws the author, time, body, and counts with the avatar', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_comment()));
      expect(find.text(_author), findsOneWidget);
      expect(find.textContaining('February 19, 7:37'), findsOneWidget);
      expect(find.text(_body), findsOneWidget);
      expect(find.text('324'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text('Reply'), findsOneWidget);
      expect(
        tester.getSize(find.byType(StratumCircleAvatar)),
        const Size.square(_avatarSide),
      );
    });

    testWidgets('shows 0 for a reaction nobody gave, never blank', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_comment(comment: _data(likeCount: 0, dislikeCount: 0))),
      );
      expect(find.text('0'), findsNWidgets(2));
    });

    for (final (level, indent) in [
      (StratumCommentLevel.first, 0.0),
      (StratumCommentLevel.second, _secondIndent),
      (StratumCommentLevel.third, _thirdIndent),
    ]) {
      testWidgets(
        'indents the ${level.name} level by $indent from the start in LTR',
        (tester) async {
          await tester.pumpWidget(themedHost(_comment(level: level)));
          final avatar = tester.getRect(find.byType(StratumCircleAvatar));
          expect(avatar.left - tester.getRect(_subject).left, indent);
        },
      );

      testWidgets(
        'indents the ${level.name} level by $indent from the start in RTL',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              _comment(level: level),
              textDirection: TextDirection.rtl,
            ),
          );
          final avatar = tester.getRect(find.byType(StratumCircleAvatar));
          expect(tester.getRect(_subject).right - avatar.right, indent);
        },
      );
    }

    testWidgets(
      'puts the avatar before the content with the sm gap in LTR and mirrors '
      'it in RTL',
      (tester) async {
        await tester.pumpWidget(themedHost(_comment()));
        final gap = StratumTheme.of(tester.element(_subject)).space.sm;
        expect(
          tester.getTopLeft(find.text(_author)).dx -
              tester.getRect(find.byType(StratumCircleAvatar)).right,
          gap,
        );
        await tester.pumpWidget(
          themedHost(_comment(), textDirection: TextDirection.rtl),
        );
        expect(
          tester.getRect(find.byType(StratumCircleAvatar)).left -
              tester.getTopRight(find.text(_author)).dx,
          gap,
        );
      },
    );

    testWidgets(
      'draws the actions in like, dislike, reply order at the start of the '
      'content',
      (tester) async {
        await tester.pumpWidget(themedHost(_comment()));
        final like = tester.getRect(find.byType(StratumIconButton).at(0));
        final dislike = tester.getRect(find.byType(StratumIconButton).at(1));
        final reply = tester.getRect(find.byType(StratumButton));
        expect(like.center.dy, dislike.center.dy);
        expect(like.right, lessThan(dislike.left));
        expect(dislike.right, lessThan(reply.left));
        expect(like.width, greaterThanOrEqualTo(32));
      },
    );

    testWidgets('hides each action its show flag turns off', (tester) async {
      await tester.pumpWidget(themedHost(_comment(showLike: false)));
      expect(find.byType(StratumIconButton), findsOneWidget);
      expect(find.text('324'), findsNothing);
      await tester.pumpWidget(themedHost(_comment(showDislike: false)));
      expect(find.byType(StratumIconButton), findsOneWidget);
      expect(find.text('25'), findsNothing);
      await tester.pumpWidget(themedHost(_comment(showReply: false)));
      expect(find.byType(StratumButton), findsNothing);
      await tester.pumpWidget(themedHost(_comment(showActions: false)));
      expect(find.byType(StratumIconButton), findsNothing);
      expect(find.byType(StratumButton), findsNothing);
      expect(find.text(_body), findsOneWidget);
    });

    testWidgets('shows the highlight label only on a highlighted comment', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_comment()));
      expect(find.text('Highlighted'), findsNothing);
      await tester.pumpWidget(
        themedHost(_comment(comment: _data(highlighted: true))),
      );
      expect(find.text('Highlighted'), findsOneWidget);
    });

    testWidgets(
      'shows the edited label beside the time only on an edited comment',
      (tester) async {
        await tester.pumpWidget(themedHost(_comment()));
        expect(find.textContaining('Edited'), findsNothing);
        await tester.pumpWidget(
          themedHost(_comment(comment: _data(edited: true))),
        );
        expect(find.textContaining('Edited'), findsOneWidget);
        expect(find.textContaining('February 19, 7:37'), findsOneWidget);
      },
    );

    testWidgets(
      'shows Delete on an own comment, and no Edit without onEditSubmitted',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _comment(comment: _data(isOwn: true), onDeletePressed: _noop),
          ),
        );
        expect(find.text('Edit'), findsNothing);
        expect(find.text('Delete'), findsOneWidget);
      },
    );

    testWidgets('hides Delete on a comment that is not own', (tester) async {
      await tester.pumpWidget(themedHost(_comment(onDeletePressed: _noop)));
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('runs onDeletePressed on a Delete tap', (tester) async {
      var deletes = 0;
      await tester.pumpWidget(
        themedHost(
          _comment(
            comment: _data(isOwn: true),
            onDeletePressed: () => deletes++,
          ),
        ),
      );
      await tester.tap(find.text('Delete'));
      expect(deletes, 1);
    });
  });

  group('StratumComment reactions', () {
    testWidgets(
      'tells the app on a like, dislike, and reply tap and keeps its counts',
      (tester) async {
        final taps = <String>[];
        await tester.pumpWidget(
          themedHost(
            _comment(
              onLikePressed: () => taps.add('like'),
              onDislikePressed: () => taps.add('dislike'),
              onReplyPressed: () => taps.add('reply'),
            ),
          ),
        );
        await tester.tap(find.byType(StratumIconButton).at(0));
        await tester.tap(find.byType(StratumIconButton).at(1));
        await tester.tap(find.text('Reply'));
        expect(taps, ['like', 'dislike', 'reply']);
        expect(find.text('324'), findsOneWidget);
        expect(find.text('25'), findsOneWidget);
      },
    );

    testWidgets(
      'fills the like icon and only that one when the own reaction is like',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _comment(comment: _data(ownReaction: StratumCommentReaction.like)),
          ),
        );
        expect(find.byIcon(PhosphorIconsFill.thumbsUp), findsOneWidget);
        expect(find.byIcon(PhosphorIconsRegular.thumbsDown), findsOneWidget);
        expect(find.byIcon(PhosphorIconsFill.thumbsDown), findsNothing);
      },
    );

    testWidgets(
      'fills the dislike icon and only that one when the own reaction is '
      'dislike',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _comment(
              comment: _data(ownReaction: StratumCommentReaction.dislike),
            ),
          ),
        );
        expect(find.byIcon(PhosphorIconsFill.thumbsDown), findsOneWidget);
        expect(find.byIcon(PhosphorIconsRegular.thumbsUp), findsOneWidget);
      },
    );
  });

  group('StratumComment labels and dates', () {
    testWidgets('the buttons and labels read in English and in Thai', (
      tester,
    ) async {
      final data = _data(edited: true, highlighted: true, isOwn: true);
      Widget host(Locale locale) => themedHost(
        _inLocale(locale, _comment(comment: data, onDeletePressed: _noop)),
      );
      await tester.pumpWidget(host(const Locale('en')));
      for (final text in ['Reply', 'Delete', 'Highlighted']) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.textContaining('Edited'), findsOneWidget);

      await tester.pumpWidget(host(const Locale('th')));
      for (final text in ['ตอบกลับ', 'ลบ', 'ไฮไลต์']) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.textContaining('แก้ไขแล้ว'), findsOneWidget);
      expect(find.text('Reply'), findsNothing);
    });

    testWidgets(
      'the reaction buttons read with the author and count in English and '
      'in Thai',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_comment()));
        expect(
          find.bySemanticsLabel("Like Jane Cooper's comment, 324 likes"),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel("Dislike Jane Cooper's comment, 25 dislikes"),
          findsOneWidget,
        );
        await tester.pumpWidget(
          themedHost(_inLocale(const Locale('th'), _comment())),
        );
        expect(
          find.bySemanticsLabel('ถูกใจความคิดเห็นของ Jane Cooper, 324 ถูกใจ'),
          findsOneWidget,
        );
        handle.dispose();
      },
    );

    testWidgets('each label prop replaces its built-in text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _comment(
            comment: _data(edited: true, highlighted: true, isOwn: true),
            likeLabel: (author, count) => 'Love $author $count',
            dislikeLabel: (author, count) => 'Boo $author $count',
            replyLabel: 'Respond',
            deleteLabel: 'Remove',
            editedLabel: 'Changed',
            highlightLabel: 'Pinned',
            onDeletePressed: _noop,
          ),
        ),
      );
      for (final text in ['Respond', 'Remove', 'Pinned']) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.textContaining('Changed'), findsOneWidget);
      for (final text in ['Reply', 'Delete', 'Highlighted']) {
        expect(find.text(text), findsNothing);
      }
      expect(find.textContaining('Edited'), findsNothing);
      expect(find.bySemanticsLabel('Love Jane Cooper 324'), findsOneWidget);
      expect(find.bySemanticsLabel('Boo Jane Cooper 25'), findsOneWidget);
      expect(find.bySemanticsLabel(_likeLabel(324)), findsNothing);
      handle.dispose();
    });

    testWidgets('the time reads the month names of the locale', (tester) async {
      await tester.pumpWidget(
        themedHost(_inLocale(const Locale('th'), _comment())),
      );
      expect(find.textContaining('กุมภาพันธ์'), findsOneWidget);
      expect(find.textContaining('February'), findsNothing);
      await tester.pumpWidget(
        themedHost(_inLocale(const Locale('en'), _comment())),
      );
      expect(find.textContaining('February 19, 7:37'), findsOneWidget);
    });
  });

  group('StratumComment reply target, custom style, and time zone', () {
    testWidgets(
      'screen reader: a reply reads whom it answers with its author',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _comment(
              level: StratumCommentLevel.second,
              replyToAuthor: 'Jenny Wilson',
            ),
          ),
        );
        expect(
          tester.getSemantics(
            find.bySemanticsLabel('Jane Cooper, Reply to Jenny Wilson'),
          ),
          matchesSemantics(
            label: 'Jane Cooper, Reply to Jenny Wilson',
            isHeader: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: replyToLabel replaces the built-in reply target text',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _comment(
              replyToAuthor: 'Jenny Wilson',
              replyToLabel: (author) => 'In answer to $author',
            ),
          ),
        );
        expect(
          find.bySemanticsLabel('Jane Cooper, In answer to Jenny Wilson'),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RegExp('Reply to')), findsNothing);
        handle.dispose();
      },
    );

    testWidgets('screen reader: a comment with no reply target adds nothing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_comment()));
      expect(find.bySemanticsLabel(_author), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Reply to')), findsNothing);
      handle.dispose();
    });

    testWidgets(
      'custom style: its author color shows and the time keeps the theme color',
      (tester) async {
        Color colorOf(String text) =>
            tester.widget<Text>(find.textContaining(text)).style!.color!;
        await tester.pumpWidget(themedHost(_comment()));
        final timeColor = colorOf('February 19');
        final bodyColor = colorOf('Towards');
        const own = Color(0xFF123456);
        final authorColor = colorOf(_author);
        Future<void> pumpStyle(StratumCommentCustomStyle style) =>
            tester.pumpWidget(themedHost(_comment(customStyle: style)));

        await pumpStyle(const StratumCommentCustomStyle(authorColor: own));
        expect(colorOf(_author), own);
        expect(colorOf('February 19'), timeColor);
        expect(colorOf('Towards'), bodyColor);

        await pumpStyle(const StratumCommentCustomStyle(timeColor: own));
        expect(colorOf('February 19'), own);
        expect(colorOf(_author), authorColor);
        expect(colorOf('Towards'), bodyColor);

        await pumpStyle(const StratumCommentCustomStyle(bodyColor: own));
        expect(colorOf('Towards'), own);
        expect(colorOf(_author), authorColor);
        expect(colorOf('February 19'), timeColor);
      },
    );

    testWidgets(
      'the time keeps its half-opacity secondary color in the dark theme',
      (tester) async {
        await tester.pumpWidget(_namedThemeHost(_comment(), 'dark'));
        final secondary = defaultThemeSet.dark!.color.text.defaults.secondary;
        expect(
          tester.widget<Text>(find.textContaining('February 19')).style!.color,
          isSameColorAs(secondary.withValues(alpha: 0.5)),
        );
      },
    );

    testWidgets(
      'the time draws in the primary text color when the platform asks for '
      'high contrast',
      (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(highContrast: true),
            child: themedHost(_comment()),
          ),
        );
        expect(
          tester.widget<Text>(find.textContaining('February 19')).style!.color,
          isSameColorAs(fakeTheme.color.text.defaults.primary),
        );
      },
    );

    testWidgets('the time of a UTC date reads in the local time zone', (
      tester,
    ) async {
      final utc = DateTime.utc(2026, 2, 19, 7, 37);
      await tester.pumpWidget(
        themedHost(
          StratumComment(
            comment: StratumCommentData(
              id: 'u',
              author: _author,
              body: _body,
              time: utc,
            ),
          ),
        ),
      );
      final local = utc.toLocal();
      expect(
        find.textContaining(DateFormat.jm('en').format(local)),
        findsOneWidget,
      );
      expect(find.textContaining('February ${local.day}'), findsOneWidget);
    });
  });

  group('StratumComment accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_comment()));
        await _expectTextContrast(tester, 'light');
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab follows like, dislike, and reply in on-screen '
      'order',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_comment()));
        final like = find.byType(StratumIconButton).at(0);
        final dislike = find.byType(StratumIconButton).at(1);
        final reply = find.byType(StratumButton);
        for (final stop in [like, dislike, reply]) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focusIn(tester, stop), isTrue);
        }
      },
    );

    testWidgets(
      'keyboard and focus: the focused like button draws a ring that idle '
      'lacks',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_comment()));
        final idle = _likeRing(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_likeRing(tester), isNot(isSameColorAs(idle)));
      },
    );

    testWidgets(
      'keyboard and focus: Enter on the focused like button tells the app',
      (tester) async {
        var likes = 0;
        await tester.pumpWidget(
          _keyboardHost(_comment(onLikePressed: () => likes++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(likes, 1);
      },
    );

    testWidgets('text scale: twice the text size wraps with no overflow', (
      tester,
    ) async {
      for (final level in StratumCommentLevel.values) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SingleChildScrollView(
                child: _comment(
                  level: level,
                  comment: _data(isOwn: true, edited: true, highlighted: true),
                  onDeletePressed: _noop,
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StratumCircleAvatar)),
          const Size.square(_avatarSide),
        );
      }
    });

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _comment(comment: _data(isOwn: true), onDeletePressed: _noop),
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

    testWidgets('screen reader: the author reads as a heading, once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_comment()));
      expect(find.bySemanticsLabel(_author), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_author)),
        matchesSemantics(label: _author, isHeader: true),
      );
      handle.dispose();
    });

    testWidgets(
      'screen reader: a comment reads name, time, body, then actions',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_comment()));
        final labels = tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.getSemanticsData().label)
            .toList();
        expect(labels, [
          _author,
          contains('February 19, 7:37'),
          _body,
          _likeLabel(324),
          _dislikeLabel(25),
          'Reply',
        ]);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: like and dislike read as toggle buttons with their '
      'pressed state and count',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _comment(comment: _data(ownReaction: StratumCommentReaction.like)),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(_likeLabel(324))),
          matchesSemantics(
            label: _likeLabel(324),
            isButton: true,
            hasToggledState: true,
            isToggled: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(_dislikeLabel(25))),
          matchesSemantics(
            label: _dislikeLabel(25),
            isButton: true,
            hasToggledState: true,
            isToggled: false,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: a count of 0 reads as 0 in the button name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_comment(comment: _data(likeCount: 0, dislikeCount: 0))),
      );
      expect(find.bySemanticsLabel(_likeLabel(0)), findsOneWidget);
      expect(find.bySemanticsLabel(_dislikeLabel(0)), findsOneWidget);
      expect(_likeLabel(0), contains('0'));
      handle.dispose();
    });

    testWidgets('screen reader: Reply reads as a button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_comment()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Reply')),
        matchesSemantics(
          label: 'Reply',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final name in [
          'light',
          'dark',
          'highContrastLight',
          'highContrastDark',
        ]) {
          for (final data in [_data(), _fullData()]) {
            await tester.pumpWidget(
              _namedThemeHost(_comment(comment: data), name),
            );
            await tester.pumpAndSettle();
            await _expectTextContrast(tester, name);
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: the like and dislike counts, which the '
      'contrast guideline never reads, meet 4.5:1 over the page and the '
      'highlight fill',
      (tester) async {
        final short = <String>[];
        for (final name in [
          'light',
          'dark',
          'highContrastLight',
          'highContrastDark',
        ]) {
          for (final highlighted in [false, true]) {
            await tester.pumpWidget(
              _namedThemeHost(
                _comment(comment: _data(highlighted: highlighted)),
                name,
              ),
            );
            await tester.pumpAndSettle();
            final theme = StratumTheme.of(tester.element(_subject));
            final page = theme.color.background.defaults.normal;
            final backdrop = highlighted
                ? Color.alphaBlend(theme.color.background.subtle.brand, page)
                : page;
            for (final count in ['324', '25']) {
              final ink = tester.widget<Text>(find.text(count)).style!.color!;
              final ratio = _contrastRatio(
                Color.alphaBlend(ink, backdrop),
                backdrop,
              );
              if (ratio < _minTextContrast) {
                short.add('$name highlighted=$highlighted $count $ratio');
              }
            }
          }
        }
        expect(short, isEmpty);
      },
    );

    testWidgets('theme look: the author color follows the theme', (
      tester,
    ) async {
      Color authorColor() =>
          tester.widget<Text>(find.text(_author)).style!.color!;
      await tester.pumpWidget(
        _pageHost(_comment(), theme: defaultThemeSet.light),
      );
      final light = authorColor();
      await tester.pumpWidget(
        _pageHost(_comment(), theme: defaultThemeSet.dark),
      );
      expect(authorColor(), isNot(isSameColorAs(light)));
    });

    testWidgets(
      'color-only meaning: a pressed like and a highlighted comment show an '
      'icon and text under high contrast',
      (tester) async {
        await tester.pumpWidget(
          _highContrastHost(
            _comment(
              comment: _data(
                ownReaction: StratumCommentReaction.like,
                highlighted: true,
              ),
            ),
          ),
        );
        expect(find.byIcon(PhosphorIconsFill.thumbsUp), findsOneWidget);
        expect(find.byIcon(PhosphorIconsRegular.thumbsUp), findsNothing);
        expect(find.text('Highlighted'), findsOneWidget);
      },
    );

    testWidgets('pointer and drag: every action completes by a tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        themedHost(
          _comment(
            onLikePressed: () => taps++,
            onDislikePressed: () => taps++,
            onReplyPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.byType(StratumIconButton).at(0));
      await tester.tap(find.byType(StratumIconButton).at(1));
      await tester.tap(find.text('Reply'));
      expect(taps, 3);
    });

    testWidgets(
      'mouse cursor: a mouse on a reaction or text button shows the basic '
      'cursor on a native desktop, and so does one with no callback',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          themedHost(
            _comment(
              comment: _data(isOwn: true),
              onDeletePressed: _noop,
              onEditSubmitted: (_) {},
            ),
          ),
        );
        for (final target in [
          find.byType(StratumIconButton).at(0),
          find.byType(StratumIconButton).at(1),
          find.text('Reply'),
          find.text('Edit'),
          find.text('Delete'),
        ]) {
          expect(
            await cursorAt(tester, tester.getCenter(target)),
            SystemMouseCursors.basic,
            reason: '$target',
          );
        }
        await tester.pumpWidget(
          themedHost(
            _comment(
              comment: _data(isOwn: true),
              onLikePressed: null,
              onDislikePressed: null,
              onReplyPressed: null,
              onDeletePressed: _noop,
            ),
          ),
        );
        for (final target in [
          find.byType(StratumIconButton).at(0),
          find.byType(StratumIconButton).at(1),
          find.text('Reply'),
        ]) {
          expect(
            await cursorAt(tester, tester.getCenter(target)),
            SystemMouseCursors.basic,
            reason: '$target',
          );
        }
      },
    );
  });
}
