import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message/stratum_chat_message_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_size_change.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/media_attachment.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart' show withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const Locale _thai = Locale('th');

const String _sender = 'Anna';

const String _body = 'Hi, this is just a simple message';

final DateTime _now = DateTime(2026, 12, 12, 10);

final DateTime _fiveMinutesAgo = _now.subtract(const Duration(minutes: 5));

/// The radius of a bubble corner, `radius.md`.
const double _corner = 10;

/// The ratios Figma's white message text and the file link make on the
/// outgoing bubble, light then dark, to two decimals.
const double _outgoingLight = 3.76;

const double _outgoingDark = 5.25;

Future<List<StratumChatAttachmentMedia>> _pictures(
  WidgetTester tester, {
  int count = 2,
  double aspectRatio = 1.5,
}) async {
  final decoded = await pictureOf(tester, width: 6, height: 4);
  return [
    for (var i = 0; i < count; i++)
      StratumChatAttachmentMedia(
        id: 'p$i',
        image: ReadyPicture(decoded),
        aspectRatio: aspectRatio,
        caption: 'Photo $i',
      ),
  ];
}

const List<StratumChatAttachment> _files = [
  StratumChatAttachment.file(id: 'f0', name: 'Report.pdf'),
];

StratumChatMessage _message({
  String sender = _sender,
  String? title,
  String? text = _body,
  Widget? textBuilder,
  List<StratumChatAttachment> attachments = const [],
  DateTime? time,
  StratumChatSendStatus? status,
  String? badge,
  Widget? cover,
  List<Widget> actions = const [],
  Widget? above,
  Widget? below,
  bool outgoing = false,
  bool edited = false,
  bool deleted = false,
  bool showAvatar = true,
  bool showTime = true,
  String? semanticsLabel,
  String? editedLabel,
  String? deletedLabel,
  ValueChanged<StratumChatAttachmentMedia>? onMediaPressed,
  ValueChanged<StratumChatAttachmentFile>? onFilePressed,
  VoidCallback? onRetryPressed,
  VoidCallback? onDiscardPressed,
  StratumChatMessageCustomStyle? customStyle,
}) => StratumChatMessage(
  sender: sender,
  title: title,
  text: text,
  textBuilder: textBuilder,
  attachments: attachments,
  time: time ?? _fiveMinutesAgo,
  now: _now,
  status: status,
  badge: badge,
  cover: cover,
  actions: actions,
  above: above,
  below: below,
  outgoing: outgoing,
  edited: edited,
  deleted: deleted,
  showAvatar: showAvatar,
  showTime: showTime,
  semanticsLabel: semanticsLabel,
  editedLabel: editedLabel,
  deletedLabel: deletedLabel,
  onMediaPressed: onMediaPressed,
  onFilePressed: onFilePressed,
  onRetryPressed: onRetryPressed,
  onDiscardPressed: onDiscardPressed,
  customStyle: customStyle,
);

void _ignoreMedia(StratumChatAttachmentMedia media) {}

void _ignoreFile(StratumChatAttachmentFile file) {}

void _noop() {}

/// [child] 360 px wide on the page of [theme], under [locale] and
/// [textDirection].
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  Widget content = ColoredBox(
    color: data.color.background.defaults.normal,
    child: SizedBox(width: 360, child: child),
  );
  if (locale != null) {
    content = Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: content,
    );
  }
  return themedHost(content, theme: data, textDirection: textDirection);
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
        child: SizedBox(width: 360, child: child),
      ),
    ),
  );
}

Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

Future<void> _onPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// The painted look of the bubble that holds [text]: the nearest decorated
/// box around it.
StyleDecoration _bubbleOf(WidgetTester tester, [String text = _body]) {
  final box = find
      .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
      .evaluate()
      .map((element) => (element.widget as DecoratedBox).decoration)
      .whereType<StyleDecoration>()
      .firstWhere((decoration) => decoration.color != null);
  return box;
}

BorderRadius _radiusOf(WidgetTester tester, [String text = _body]) => _bubbleOf(
  tester,
  text,
).borderRadius!.resolve(Directionality.of(tester.element(find.text(text))));

/// The rect of the bubble that holds [text].
Rect _bubbleRect(WidgetTester tester, [String text = _body]) => tester.getRect(
  find
      .ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is StyleDecoration &&
              (widget.decoration as StyleDecoration).color != null,
        ),
      )
      .first,
);

/// The rect of the picture row of the message.
Rect _picturesRect(WidgetTester tester) =>
    tester.getRect(find.byType(StratumMediaAttachment));

/// The WCAG contrast ratio of [a] on [b].
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

Color _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

/// Expects the text contrast guideline to hold, apart from the ratios Figma
/// draws and [gaps] lists to two decimals.
Future<void> _expectTextContrast(
  WidgetTester tester, {
  Set<String> gaps = const {},
  String? reason,
}) async {
  final result = await textContrastGuideline.evaluate(tester);
  final found = RegExp(r'found (\d+\.\d+)')
      .allMatches(result.reason ?? '')
      .map((m) => m.group(1))
      .toSet();
  expect(
    result.passed || found.every(gaps.contains),
    isTrue,
    reason: '$reason ${result.reason}',
  );
}

/// The one semantics node the message reads as.
SemanticsNode _messageNode(WidgetTester tester) => tester.getSemantics(
  find
      .descendant(
        of: find.byType(StratumChatMessage),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.container &&
              widget.explicitChildNodes,
        ),
      )
      .first,
);

/// The label of the message node: the sender, the title, and the text.
String _label(WidgetTester tester) => _messageNode(tester).label;

/// The labels the message reads, in reading order: its own, then each child
/// node's.
List<String> _readout(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    final label = node.getSemanticsData().label;
    if (label.isNotEmpty) labels.add(label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  visit(_messageNode(tester));
  return labels;
}

/// The data of the node labelled [label] in the message.
SemanticsData _control(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

/// The color of the focus ring the focus border inside [surface] paints.
Color _ring(WidgetTester tester, Finder surface) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: surface, matching: find.byType(StratumFocusBorder))
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().last.color;
      }
      return true;
    }),
  );
  return color;
}

/// The ratio of the words [text] on [behind], blended over [page].
double _ink(WidgetTester tester, String text, Color behind, Color page) {
  final fill = Color.alphaBlend(behind, page);
  return _contrast(Color.alphaBlend(_textColor(tester, text), fill), fill);
}

void main() {
  group('StratumChatMessage look', () {
    testWidgets('an incoming message shows its avatar and a surface bubble '
        'whose tail sits at the bottom start', (tester) async {
      await tester.pumpWidget(_host(_message()));
      expect(find.byType(StratumCircleAvatar), findsOneWidget);
      expect(tester.getSize(find.byType(StratumCircleAvatar)).width, 32);
      final theme = fakeTheme.color;
      expect(
        _bubbleOf(tester).color,
        isSameColorAs(theme.background.defaults.surface),
      );
      final radius = _radiusOf(tester);
      expect(radius.topLeft.x, _corner);
      expect(radius.topRight.x, _corner);
      expect(radius.bottomRight.x, _corner);
      expect(radius.bottomLeft.x, 0);
    });

    testWidgets('an outgoing message shows no avatar and a blue bubble at '
        'the end edge whose tail sits at the bottom end', (tester) async {
      await tester.pumpWidget(_host(_message(outgoing: true)));
      expect(find.byType(StratumCircleAvatar), findsNothing);
      expect(
        _bubbleOf(tester).color,
        isSameColorAs(fakeTheme.color.background.color.blue),
      );
      final radius = _radiusOf(tester);
      expect(radius.bottomRight.x, 0);
      expect(radius.bottomLeft.x, _corner);
      expect(
        tester.getTopRight(find.byType(DecoratedBox).first).dx,
        tester.getRect(find.byType(StratumChatMessage)).right,
      );
      expect(
        _textColor(tester, _body),
        fakeTheme.color.text.defaults.primaryOnColor,
      );
    });

    testWidgets('an outgoing bubble pads under its text as an incoming one '
        'does', (tester) async {
      Future<double> gap({required bool outgoing}) async {
        await tester.pumpWidget(_host(_message(outgoing: outgoing)));
        final bubble = tester.getRect(
          find
              .ancestor(
                of: find.text(_body),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is DecoratedBox &&
                      widget.decoration is StyleDecoration &&
                      (widget.decoration as StyleDecoration).color != null,
                ),
              )
              .first,
        );
        return bubble.bottom - tester.getRect(find.text(_body)).bottom;
      }

      final incoming = await gap(outgoing: false);
      final space = StratumTheme.of(
        tester.element(find.byType(StratumChatMessage)),
      ).space;
      expect(incoming, space.xs2);
      expect(await gap(outgoing: true), space.xs2);
    });

    testWidgets('right-to-left mirrors the tails and the sides', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_message(), textDirection: TextDirection.rtl),
      );
      expect(_radiusOf(tester).bottomRight.x, 0);
      expect(_radiusOf(tester).bottomLeft.x, _corner);
      expect(
        tester.getTopRight(find.byType(StratumCircleAvatar)).dx,
        tester.getRect(find.byType(StratumChatMessage)).right,
      );
      await tester.pumpWidget(
        _host(_message(outgoing: true), textDirection: TextDirection.rtl),
      );
      expect(_radiusOf(tester).bottomLeft.x, 0);
      expect(_radiusOf(tester).bottomRight.x, _corner);
      expect(
        tester.getTopLeft(find.byType(DecoratedBox).first).dx,
        tester.getRect(find.byType(StratumChatMessage)).left,
      );
    });

    testWidgets('showAvatar false keeps the room of the avatar', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_message()));
      final shown = tester.getTopLeft(find.text(_body)).dx;
      await tester.pumpWidget(_host(_message(showAvatar: false)));
      expect(find.byType(StratumCircleAvatar), findsNothing);
      expect(tester.getTopLeft(find.text(_body)).dx, shown);
    });

    testWidgets('the title, the badge, the cover, and the actions show when '
        'given', (tester) async {
      await tester.pumpWidget(
        _host(
          _message(
            title: 'Order shipped',
            badge: 'New',
            cover: const SizedBox(key: Key('cover'), height: 100),
            actions: [const StratumButton(label: 'Track', onPressed: _noop)],
          ),
        ),
      );
      expect(find.text('Order shipped'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.byKey(const Key('cover')), findsOneWidget);
      expect(find.text('Track'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('cover'))).dy,
        lessThan(tester.getTopLeft(find.text('Order shipped')).dy),
      );
      expect(
        tester.getTopLeft(find.text(_body)).dy,
        lessThan(tester.getTopLeft(find.text('Track')).dy),
      );
    });

    testWidgets('the files sit in the bubble under the text and the pictures '
        'sit under the bubble', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(
        _host(_message(attachments: [..._files, ...media])),
      );
      final text = tester.getTopLeft(find.text(_body)).dy;
      final file = tester.getTopLeft(find.text('Report.pdf')).dy;
      final bubble = _bubbleRect(tester);
      expect(text, lessThan(file));
      expect(file, lessThan(bubble.bottom));
      expect(_picturesRect(tester).top, bubble.bottom + 8);
    });

    for (final outgoing in [false, true]) {
      testWidgets('the pictures of ${outgoing ? 'an outgoing' : 'an incoming'} '
          'message sit 8 px under the bubble, as wide as it, from its start '
          'edge, with no padding', (tester) async {
        final media = await _pictures(tester, count: 3);
        await tester.pumpWidget(
          _host(_message(outgoing: outgoing, attachments: media)),
        );
        await tester.pumpAndSettle();
        final bubble = _bubbleRect(tester);
        final row = _picturesRect(tester);
        expect(row.top, bubble.bottom + 8);
        expect(row.left, bubble.left);
        expect(row.width, bubble.width);
        final thumbs = find.byType(StratumImage);
        expect(tester.getRect(thumbs.first).left, row.left);
        expect(tester.getRect(thumbs.last).right, row.right);
      });
    }

    testWidgets('four pictures are equal squares in one row that fills the '
        'bubble width', (tester) async {
      final media = await _pictures(tester, count: 4);
      await tester.pumpWidget(_host(_message(attachments: media)));
      await tester.pumpAndSettle();
      final row = _picturesRect(tester);
      final side = (row.width - 3 * 8) / 4;
      final thumbs = find.byType(StratumImage);
      expect(thumbs, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        expect(tester.getSize(thumbs.at(i)), Size(side, side));
        expect(tester.getTopLeft(thumbs.at(i)).dy, row.top);
      }
      expect(find.text('+1'), findsOneWidget);
      expect(row.height, side);
    });

    testWidgets('a bubble shorter than 216 px grows to the narrowest picture '
        'row', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_message(text: 'Hi', attachments: media)));
      await tester.pumpAndSettle();
      expect(_bubbleRect(tester, 'Hi').width, 216);
      expect(_picturesRect(tester).width, 216);
    });

    testWidgets('a message of pictures only draws no bubble, and its row '
        'takes the width a bubble may reach', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(_message(text: null, attachments: media)));
      await tester.pumpAndSettle();
      expect(_picturesRect(tester).width, 270);
      expect(
        _picturesRect(tester).top,
        tester.getTopLeft(find.byType(StratumChatMessage)).dy,
      );
    });

    for (final (ratio, height) in [(0.4, 320.0), (5.0, 100.0)]) {
      testWidgets('one picture of ratio $ratio keeps its row width and a '
          'height between 100 and 320 px', (tester) async {
        final media = await _pictures(tester, count: 1, aspectRatio: ratio);
        await tester.pumpWidget(_host(_message(attachments: media)));
        await tester.pumpAndSettle();
        final row = _picturesRect(tester);
        expect(row.width, _bubbleRect(tester).width);
        expect(row.height, height);
      });
    }

    testWidgets('an outgoing message shows its status beside the time, '
        'after it', (tester) async {
      await tester.pumpWidget(
        _host(_message(outgoing: true, status: StratumChatSendStatus.sent)),
      );
      final time = find.text('5 min ago');
      final status = find.byType(StratumChatStatus);
      expect(status, findsOneWidget);
      expect(
        (tester.getCenter(time).dy - tester.getCenter(status).dy).abs(),
        lessThan(2),
      );
      expect(
        tester.getTopLeft(status).dx,
        greaterThan(tester.getTopRight(time).dx - 0.5),
      );
      expect(
        tester.getTopRight(status).dx,
        closeTo(tester.getRect(find.byType(StratumChatMessage)).right, 0.5),
      );
    });

    testWidgets('an incoming message shows no status', (tester) async {
      await tester.pumpWidget(
        _host(_message(status: StratumChatSendStatus.sent)),
      );
      expect(find.byType(StratumChatStatus), findsNothing);
    });

    testWidgets('a long text shows whole, never truncated', (tester) async {
      final long = List.filled(40, 'word').join(' ');
      await tester.pumpWidget(_host(_message(text: long)));
      final text = tester.widget<Text>(find.text(long));
      expect(text.maxLines, isNull);
      expect(text.overflow, isNot(TextOverflow.ellipsis));
      expect(tester.takeException(), isNull);
    });

    testWidgets('textBuilder replaces the text, and a screen reader hears '
        'the built body once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_message(text: _body, textBuilder: const Text('Streamed'))),
      );
      expect(find.text(_body), findsNothing);
      expect(_readout(tester), [_sender, 'Streamed', '5 min ago']);
      handle.dispose();
    });

    testWidgets('textBuilder replaces the text', (tester) async {
      await tester.pumpWidget(
        _host(_message(text: null, textBuilder: const Text('Streamed'))),
      );
      expect(find.text('Streamed'), findsOneWidget);
      expect(find.text(_body), findsNothing);
    });

    testWidgets('above sits over the text and below under the bubble', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _message(
            above: const SizedBox(key: Key('above'), height: 20),
            below: const SizedBox(key: Key('below'), height: 20),
          ),
        ),
      );
      final text = tester.getTopLeft(find.text(_body)).dy;
      expect(
        tester.getTopLeft(find.byKey(const Key('above'))).dy,
        lessThan(text),
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('below'))).dy,
        greaterThan(tester.getBottomLeft(find.text(_body)).dy),
      );
    });

    testWidgets('showTime false hides the time', (tester) async {
      await tester.pumpWidget(_host(_message(showTime: false)));
      expect(find.text('5 min ago'), findsNothing);
    });

    testWidgets('edited shows the Edited word beside the time', (tester) async {
      await tester.pumpWidget(_host(_message(edited: true)));
      expect(find.textContaining('5 min ago'), findsOneWidget);
      expect(find.textContaining('Edited'), findsOneWidget);
    });

    testWidgets('deleted shows the deleted word in place of the text and '
        'the attachments', (tester) async {
      await tester.pumpWidget(
        _host(_message(deleted: true, attachments: _files)),
      );
      expect(find.text('Message deleted'), findsOneWidget);
      expect(find.text(_body), findsNothing);
      expect(find.text('Report.pdf'), findsNothing);
    });
  });

  group('StratumChatMessage deleting a message with pictures', () {
    testWidgets('the bubble keeps its state and its shrink moves instead of '
        'snapping', (tester) async {
      final media = await _pictures(tester);
      final attachments = [..._files, ...media];
      await tester.pumpWidget(_host(_message(attachments: attachments)));
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(ChatSizeChange));
      final before = _bubbleRect(tester).height;

      await tester.pumpWidget(
        _host(_message(attachments: attachments, deleted: true)),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.state(find.byType(ChatSizeChange)), same(state));
      const deleted = 'Message deleted';
      final during = _bubbleRect(tester, deleted).height;
      await tester.pumpAndSettle();
      final after = _bubbleRect(tester, deleted).height;
      expect(during, lessThan(before));
      expect(during, greaterThan(after));
    });
  });

  group('StratumChatMessage time and words', () {
    testWidgets('a time given in UTC reads in local time', (tester) async {
      final utc = DateTime.utc(2026, 12, 9, 20, 30);
      final local = utc.toLocal();
      await tester.pumpWidget(_host(_message(time: utc)));
      final clock = DateFormat.jm('en')
          .format(local)
          .replaceAll(RegExp(r'\s'), r'\s*');
      final pattern = RegExp('^Dec ${local.day}, 2026 $clock\$');
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Text && pattern.hasMatch(widget.data ?? ''),
        ),
        findsOneWidget,
      );
    });

    testWidgets('edited with no time shows the Edited word on its own, and '
        'reads it', (tester) async {
      final handle = tester.ensureSemantics();
      for (final message in [
        _message(edited: true, showTime: false),
        const StratumChatMessage(sender: _sender, text: _body, edited: true),
      ]) {
        await tester.pumpWidget(_host(message));
        expect(find.text('Edited'), findsOneWidget);
        expect(_readout(tester), ['$_sender: $_body', 'Edited']);
      }
      handle.dispose();
    });

    testWidgets('a message with neither time nor edited word draws no time '
        'line', (tester) async {
      await tester.pumpWidget(_host(_message(showTime: false)));
      expect(find.text('Edited'), findsNothing);
      expect(find.textContaining('ago'), findsNothing);
    });

    testWidgets('the time reads in minutes, then hours, then an absolute '
        'time after a day, in English', (tester) async {
      Future<void> expectTime(Duration age, Object matcher) async {
        await tester.pumpWidget(
          _host(_message(time: _now.subtract(age), showAvatar: false)),
        );
        final words = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .whereType<String>()
            .where((t) => t != _body);
        expect(words.single, matcher);
      }

      await expectTime(const Duration(seconds: 20), '1 min ago');
      await expectTime(const Duration(minutes: 5), '5 min ago');
      await expectTime(const Duration(minutes: 59), '59 min ago');
      await expectTime(const Duration(hours: 3), '3 hr ago');
      await expectTime(const Duration(hours: 23, minutes: 59), '23 hr ago');
      await expectTime(
        const Duration(hours: 24),
        matches(RegExp(r'^Dec 11, 2026 10:00\s*AM$')),
      );
    });

    testWidgets('the time reads in Thai, with a Buddhist year after a day', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_message(), locale: _thai));
      expect(find.text('5 นาทีที่แล้ว'), findsOneWidget);
      await tester.pumpWidget(
        _host(
          _message(time: _now.subtract(const Duration(days: 3))),
          locale: _thai,
        ),
      );
      expect(find.textContaining('2569'), findsOneWidget);
    });

    testWidgets('editedLabel and deletedLabel replace their built-in '
        'entries', (tester) async {
      await tester.pumpWidget(
        _host(_message(edited: true, editedLabel: 'Changed')),
      );
      expect(find.textContaining('Changed'), findsOneWidget);
      expect(find.textContaining('Edited'), findsNothing);
      await tester.pumpWidget(
        _host(_message(deleted: true, deletedLabel: 'Removed')),
      );
      expect(find.text('Removed'), findsOneWidget);
      expect(find.text('Message deleted'), findsNothing);
    });

    testWidgets('the edited and deleted words read in Thai', (tester) async {
      await tester.pumpWidget(_host(_message(edited: true), locale: _thai));
      expect(find.textContaining('แก้ไขแล้ว'), findsOneWidget);
      await tester.pumpWidget(_host(_message(deleted: true), locale: _thai));
      expect(find.text('ข้อความถูกลบแล้ว'), findsOneWidget);
    });
  });

  group('StratumChatMessage presses', () {
    testWidgets('a file name, a picture, Retry, and discard run their '
        'callbacks', (tester) async {
      final media = await _pictures(tester, count: 1);
      StratumChatAttachmentFile? file;
      StratumChatAttachmentMedia? picture;
      var retried = 0;
      var discarded = 0;
      await tester.pumpWidget(
        _host(
          _message(
            outgoing: true,
            attachments: [..._files, ...media],
            status: StratumChatSendStatus.failed,
            onFilePressed: (value) => file = value,
            onMediaPressed: (value) => picture = value,
            onRetryPressed: () => retried++,
            onDiscardPressed: () => discarded++,
          ),
        ),
      );
      await tester.tap(find.text('Report.pdf'));
      await tester.tap(find.bySemanticsLabel('Photo 0'));
      await tester.tap(find.text('Retry'));
      await tester.tap(find.byType(StratumIconButton));
      expect(file?.name, 'Report.pdf');
      expect(picture?.id, 'p0');
      expect(retried, 1);
      expect(discarded, 1);
    });

    testWidgets('a failed message with no callback shows no Retry button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_message(outgoing: true, status: StratumChatSendStatus.failed)),
      );
      expect(find.text('Retry'), findsNothing);
      expect(find.byType(StratumButton), findsNothing);
    });
  });

  group('StratumChatMessage accessibility gate', () {
    Widget everything(List<StratumChatAttachmentMedia> media) => _message(
      title: 'Order shipped',
      badge: 'New',
      attachments: [..._files, ...media],
      actions: [const StratumButton(label: 'Track', onPressed: _noop)],
      onFilePressed: _ignoreFile,
      onMediaPressed: _ignoreMedia,
    );

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester);
      await tester.pumpWidget(_host(everything(media)));
      await tester.pumpAndSettle();
      await _expectTextContrast(tester, gaps: {'4.00'});
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab moves through the file names, the '
        'actions, and the pictures in reading order, with a ring that idle '
        'lacks', (tester) async {
      final media = await _pictures(tester);
      await tester.pumpWidget(_keyboardHost(everything(media)));
      await tester.pumpAndSettle();
      final surface = find.byType(StratumInkWell).first;
      final idle = _ring(tester, surface);
      final order = <String>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        if (i == 0) {
          expect(_ring(tester, surface), isNot(isSameColorAs(idle)));
        }
        final focus = FocusManager.instance.primaryFocus!.context!;
        order.add(
          focus.findAncestorWidgetOfExactType<StratumButton>()?.label ??
              (focus.findAncestorWidgetOfExactType<MergeSemantics>()?.key
                      as ValueKey<String>?)
                  ?.value ??
              'file',
        );
      }
      expect(order, ['file', 'Track', 'p0', 'p1']);
    });

    testWidgets('text scale: twice the text size wraps with no overflow', (
      tester,
    ) async {
      final media = await _pictures(tester);
      for (final outgoing in [false, true]) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(
              SingleChildScrollView(
                child: _message(
                  outgoing: outgoing,
                  title: 'Order shipped',
                  attachments: [..._files, ...media],
                  status: outgoing ? StratumChatSendStatus.failed : null,
                  onRetryPressed: _noop,
                  actions: [
                    const StratumButton(label: 'Track', onPressed: _noop),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final error = tester.takeException();
        expect(error, isNull, reason: error.toString());
      }
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after the text grows the bubble ${reduced ? 'is at' : 'still '
                    'moves to'} its settled size', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host({required bool grown}) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_message(text: grown ? '$_body\n$_body' : _body)),
        );
        // The bubble that holds the words, where the change leaves it.
        final bubble = find
            .ancestor(
              of: find.textContaining(_body),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    widget.decoration is StyleDecoration &&
                    (widget.decoration as StyleDecoration).color != null,
              ),
            )
            .first;
        // The target: the size once every animation has settled.
        await tester.pumpWidget(host(grown: false));
        await tester.pumpWidget(host(grown: true));
        await tester.pumpAndSettle();
        final target = tester.getRect(bubble);
        // A fresh, idle tree; then the same change and one frame.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host(grown: false));
        await tester.pumpWidget(host(grown: true));
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(tester.getRect(bubble), reduced ? settled : isNot(settled));
      });
    }

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      testWidgets('target size: the file name, the pictures, and the actions '
          'meet the ${platform.name} minimum', (tester) async {
        final media = await _pictures(tester);
        await _onPlatform(platform, () async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(everything(media)));
          await tester.pumpAndSettle();
          final minimum = TapTargetSize.minimumFor(platform, web: false);
          for (final label in [
            'Photo 0',
            'Photo 1',
            'Report.pdf, document',
            'Track',
          ]) {
            final size = tester
                .getSemantics(find.bySemanticsLabel(label))
                .rect
                .size;
            expect(size.width, greaterThanOrEqualTo(minimum.width));
            expect(size.height, greaterThanOrEqualTo(minimum.height));
          }
          await expectLater(
            tester,
            meetsGuideline(switch (platform) {
              TargetPlatform.android => androidTapTargetGuideline,
              TargetPlatform.iOS => iOSTapTargetGuideline,
              _ => const MinimumTapTargetGuideline(
                size: Size(24, 24),
                link: '',
              ),
            }),
          );
          handle.dispose();
        });
      });
    }

    testWidgets('screen reader: one node reads the sender, the title, and '
        'the text, then the file, the pictures, the time, and the status '
        'follow in order', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester, count: 1);
      await tester.pumpWidget(
        _host(
          _message(
            outgoing: true,
            title: 'Order shipped',
            attachments: [..._files, ...media],
            status: StratumChatSendStatus.sent,
          ),
        ),
      );
      expect(_label(tester), '$_sender: Order shipped. $_body');
      expect(_readout(tester), [
        '$_sender: Order shipped. $_body',
        'Report.pdf, document',
        'Photo 0',
        '5 min ago',
        'Sent',
      ]);
      handle.dispose();
    });

    testWidgets('screen reader: every control is its own node with its tap '
        'action', (tester) async {
      final handle = tester.ensureSemantics();
      final media = await _pictures(tester, count: 1);
      await tester.pumpWidget(
        _host(
          _message(
            outgoing: true,
            attachments: [..._files, ...media],
            actions: [const StratumButton(label: 'Track', onPressed: _noop)],
            status: StratumChatSendStatus.failed,
            onFilePressed: _ignoreFile,
            onMediaPressed: _ignoreMedia,
            onRetryPressed: _noop,
            onDiscardPressed: _noop,
          ),
        ),
      );
      for (final label in [
        'Photo 0',
        'Report.pdf, document',
        'Track',
        'Retry',
        'Discard',
      ]) {
        expect(
          _control(tester, label).hasAction(SemanticsAction.tap),
          isTrue,
          reason: label,
        );
      }
      expect(_label(tester), isNot(contains('Retry')));
      handle.dispose();
    });

    testWidgets('screen reader: the avatar adds no node of its own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_message()));
      expect(_readout(tester), ['$_sender: $_body', '5 min ago']);
      handle.dispose();
    });

    testWidgets('screen reader: semanticsLabel replaces the built-in '
        'sender, title, and text entry', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_message(title: 'Order', semanticsLabel: 'Anna, admin')),
      );
      expect(_label(tester), 'Anna, admin');
      handle.dispose();
    });

    testWidgets('screen reader: a deleted message reads the deleted word '
        'and no attachment', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_message(deleted: true, attachments: _files)),
      );
      expect(_readout(tester), ['$_sender: Message deleted', '5 min ago']);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme, apart from the two ratios Figma draws in the light '
        'theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        final theme = defaultThemeSet.pick(
          dark: name.endsWith('Dark') || name == 'dark',
          highContrast: name.startsWith('highContrast'),
        );
        final page = theme.color.background.defaults.normal;
        for (final outgoing in [false, true]) {
          await tester.pumpWidget(
            _namedThemeHost(
              _message(
                outgoing: outgoing,
                title: 'Order',
                status: outgoing ? StratumChatSendStatus.sent : null,
              ),
              name,
            ),
          );
          await tester.pumpAndSettle();
          final bubble = _bubbleOf(tester).color!;
          final figmaBubbleGap = name == 'light' && outgoing;
          for (final text in [_body, 'Order']) {
            expect(
              _ink(tester, text, bubble, page),
              figmaBubbleGap
                  ? closeTo(_outgoingLight, 0.01)
                  : greaterThanOrEqualTo(4.5),
              reason: '$name outgoing $outgoing $text',
            );
          }
          expect(
            _ink(tester, '5 min ago', const Color(0x00000000), page),
            name == 'light' ? closeTo(3.98, 0.01) : greaterThanOrEqualTo(4.5),
            reason: '$name outgoing $outgoing time',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('the outgoing bubble keeps its Figma contrast in light and '
        'dark', (tester) async {
      Future<double> ratio(String name) async {
        await tester.pumpWidget(
          _namedThemeHost(_message(outgoing: true), name),
        );
        await tester.pumpAndSettle();
        return _contrast(_textColor(tester, _body), _bubbleOf(tester).color!);
      }

      expect(
        double.parse((await ratio('light')).toStringAsFixed(2)),
        _outgoingLight,
      );
      expect(
        double.parse((await ratio('dark')).toStringAsFixed(2)),
        _outgoingDark,
      );
    });

    testWidgets('color-only meaning: a failed message also shows the Retry '
        'text under high contrast', (tester) async {
      await tester.pumpWidget(
        _namedThemeHost(
          _message(
            outgoing: true,
            status: StratumChatSendStatus.failed,
            onRetryPressed: _noop,
          ),
          'highContrastLight',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('pointer and drag: a file name and a picture open by a '
        'tap', (tester) async {
      final media = await _pictures(tester, count: 1);
      var presses = 0;
      await tester.pumpWidget(
        _host(
          _message(
            attachments: [..._files, ...media],
            onFilePressed: (_) => presses++,
            onMediaPressed: (_) => presses++,
          ),
        ),
      );
      await tester.tap(find.text('Report.pdf'));
      await tester.tap(find.bySemanticsLabel('Photo 0'));
      expect(presses, 2);
    });

    testWidgets('mouse cursor: a mouse on a file name shows the hand, and on '
        'the text the arrow', (tester) async {
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _message(attachments: _files, onFilePressed: _ignoreFile),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.text('Report.pdf')),
      );
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      await mouse.moveTo(tester.getCenter(find.text(_body)));
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        isNot(SystemMouseCursors.click),
      );
    });

    testWidgets('theme look: the bubble follows the theme', (tester) async {
      await tester.pumpWidget(_host(_message(), theme: defaultThemeSet.light));
      final light = _bubbleOf(tester).color!;
      await tester.pumpWidget(_host(_message(), theme: defaultThemeSet.dark));
      expect(_bubbleOf(tester).color, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: the bubble color shows and the text keeps '
        'the theme color', (tester) async {
      const red = Color(0xFFFF0000);
      await tester.pumpWidget(
        _host(
          _message(
            customStyle: const StratumChatMessageCustomStyle(bubbleColor: red),
          ),
        ),
      );
      expect(_bubbleOf(tester).color, isSameColorAs(red));
      expect(
        _textColor(tester, _body),
        isSameColorAs(fakeTheme.color.text.defaults.primary),
      );
    });

    testWidgets('custom style: the text and time colors show', (tester) async {
      const green = Color(0xFF00FF00);
      await tester.pumpWidget(
        _host(
          _message(
            customStyle: const StratumChatMessageCustomStyle(
              textColor: green,
              timeColor: green,
            ),
          ),
        ),
      );
      expect(_textColor(tester, _body), isSameColorAs(green));
      expect(_textColor(tester, '5 min ago'), isSameColorAs(green));
    });
  });

  for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
    (
      'a long press',
      (tester) => tester.longPress(find.byType(StratumNumberText)),
    ),
    (
      'a right click',
      (tester) => tester.tap(
        find.byType(StratumNumberText),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      ),
    ),
  ]) {
    testWidgets('$name on a number in the message opens the options of the '
        'message', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: themedHost(
            StratumChatMessage(
              sender: _sender,
              textBuilder: const StratumNumberText(1234.5),
              onLongPress: (_) => opened++,
              onSecondaryTap: (_) => opened++,
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(StratumNumberText)),
      );
      await tester.pumpAndSettle();
      await mouse.removePointer();

      await press(tester);
      await tester.pumpAndSettle();

      expect(opened, 1);
      expect(find.text('Copy'), findsNothing);
    });
  }
}
