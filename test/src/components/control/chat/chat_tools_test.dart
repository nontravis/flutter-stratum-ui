import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_tools.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const Locale _thai = Locale('th');

void _noop() {}

/// The tools row with every control wired to [_noop] unless a callback is
/// passed.
Widget _tools({
  bool showFile = true,
  bool showCamera = true,
  bool showMedia = true,
  bool showEmoji = true,
  bool canSend = true,
  bool streaming = false,
  String? attachFileLabel,
  String? takePhotoLabel,
  String? addMediaLabel,
  String? addEmojiLabel,
  String? sendLabel,
  String? stopLabel,
  bool disabled = false,
  VoidCallback? onAttachFilePressed = _noop,
  VoidCallback? onTakePhotoPressed = _noop,
  VoidCallback? onAddMediaPressed = _noop,
  VoidCallback? onAddEmojiPressed = _noop,
  VoidCallback? onSendPressed = _noop,
  VoidCallback? onStopPressed = _noop,
  StratumChatToolsCustomStyle? customStyle,
}) => StratumChatTools(
  showFile: showFile,
  showCamera: showCamera,
  showMedia: showMedia,
  showEmoji: showEmoji,
  canSend: canSend,
  streaming: streaming,
  attachFileLabel: attachFileLabel,
  takePhotoLabel: takePhotoLabel,
  addMediaLabel: addMediaLabel,
  addEmojiLabel: addEmojiLabel,
  sendLabel: sendLabel,
  stopLabel: stopLabel,
  disabled: disabled,
  onAttachFilePressed: onAttachFilePressed,
  onTakePhotoPressed: onTakePhotoPressed,
  onAddMediaPressed: onAddMediaPressed,
  onAddEmojiPressed: onAddEmojiPressed,
  onSendPressed: onSendPressed,
  onStopPressed: onStopPressed,
  customStyle: customStyle,
);

/// [child] under [theme] and [locale], on the page background of [theme].
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  Locale? locale,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  Widget content = ColoredBox(
    color: data.color.background.defaults.normal,
    child: Align(alignment: AlignmentDirectional.topStart, child: child),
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
        child: Align(alignment: AlignmentDirectional.topStart, child: child),
      ),
    ),
  );
}

/// [child] with the app asking for no animation.
Widget _reducedMotionHost(Widget child) => MediaQuery(
  data: const MediaQueryData(disableAnimations: true),
  child: _host(child),
);

Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// Long enough for the morph between send and stop to end.
const Duration _morph = Duration(seconds: 1);

/// The opacity the fades above [icon] leave it, as the product of theirs.
double _fadeOver(WidgetTester tester, Finder icon) {
  var opacity = 1.0;
  for (final fade in tester.widgetList<AnimatedOpacity>(
    find.ancestor(of: icon, matching: find.byType(AnimatedOpacity)),
  )) {
    opacity *= fade.opacity;
  }
  for (final fade in tester.widgetList<Opacity>(
    find.ancestor(of: icon, matching: find.byType(Opacity)),
  )) {
    opacity *= fade.opacity;
  }
  return opacity;
}

final Finder _file = find.byIcon(PhosphorIconsRegular.paperclip);
final Finder _camera = find.byIcon(PhosphorIconsRegular.camera);
final Finder _media = find.byIcon(PhosphorIconsRegular.imageSquare);
final Finder _emoji = find.byIcon(PhosphorIconsRegular.smiley);
final Finder _send = find.byIcon(PhosphorIconsFill.paperPlaneRight);
final Finder _stop = find.byIcon(PhosphorIconsFill.stop);

Color _iconColor(WidgetTester tester, Finder icon) =>
    tester.widget<Icon>(icon).color!;

/// The labels of the labelled semantics nodes, in reading order.
List<String> _readingOrder(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

/// The color of the focus ring the button holding [icon] paints.
Color _ring(WidgetTester tester, Finder icon) {
  late Color color;
  final button = find.ancestor(
    of: icon,
    matching: find.byType(StratumIconButton),
  );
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

/// The icon of the button that holds primary focus.
IconData? _focusedIcon() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final button = context.findAncestorWidgetOfExactType<StratumIconButton>();
  return button?.icon;
}

void main() {
  group('StratumChatTools controls', () {
    testWidgets('every control shows by default, in the order file, camera, '
        'media, emoji, send', (tester) async {
      await tester.pumpWidget(_host(_tools()));
      final xs = [
        for (final icon in [_file, _camera, _media, _emoji, _send])
          tester.getCenter(icon).dx,
      ];
      expect(xs, orderedEquals([...xs]..sort()));
      expect(xs.toSet(), hasLength(5));
    });

    for (final (name, finder, flag) in [
      ('file', _file, (bool v) => _tools(showFile: v)),
      ('camera', _camera, (bool v) => _tools(showCamera: v)),
      ('media', _media, (bool v) => _tools(showMedia: v)),
      ('emoji', _emoji, (bool v) => _tools(showEmoji: v)),
    ]) {
      testWidgets('the $name control is absent when its show flag is off and '
          'the others stay', (tester) async {
        await tester.pumpWidget(_host(flag(false)));
        expect(finder, findsNothing);
        expect(find.byType(StratumIconButton), findsNWidgets(4));
        await tester.pumpWidget(_host(flag(true)));
        expect(finder, findsOneWidget);
        expect(find.byType(StratumIconButton), findsNWidgets(5));
      });
    }

    testWidgets('a tool with no callback is absent, so no control is dead', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _tools(
            onAttachFilePressed: null,
            onTakePhotoPressed: null,
            onAddMediaPressed: null,
            onAddEmojiPressed: null,
          ),
        ),
      );
      expect(find.byType(StratumIconButton), findsOneWidget);
      expect(_send, findsOneWidget);
    });

    testWidgets('send always shows, even with every tool hidden', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _tools(
            showFile: false,
            showCamera: false,
            showMedia: false,
            showEmoji: false,
          ),
        ),
      );
      expect(find.byType(StratumIconButton), findsOneWidget);
      expect(_send, findsOneWidget);
    });

    testWidgets('each tool fires its own callback', (tester) async {
      final fired = <String>[];
      await tester.pumpWidget(
        _host(
          _tools(
            onAttachFilePressed: () => fired.add('file'),
            onTakePhotoPressed: () => fired.add('camera'),
            onAddMediaPressed: () => fired.add('media'),
            onAddEmojiPressed: () => fired.add('emoji'),
            onSendPressed: () => fired.add('send'),
          ),
        ),
      );
      for (final icon in [_file, _camera, _media, _emoji, _send]) {
        await tester.tap(icon);
      }
      expect(fired, ['file', 'camera', 'media', 'emoji', 'send']);
    });

    testWidgets('send is disabled while canSend is false and fires nothing', (
      tester,
    ) async {
      var sent = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_tools(canSend: false, onSendPressed: () => sent++)),
      );
      await tester.tap(_send, warnIfMissed: false);
      expect(sent, 0);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Send')),
        matchesSemantics(
          label: 'Send',
          hasEnabledState: true,
          isEnabled: false,
          isButton: true,
        ),
      );
      await tester.pumpWidget(
        _host(_tools(canSend: true, onSendPressed: () => sent++)),
      );
      await tester.pump(_morph);
      await tester.tap(_send);
      expect(sent, 1);
      handle.dispose();
    });

    testWidgets('send with no callback stays disabled even when canSend is '
        'true', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tools(onSendPressed: null)));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Send')),
        matchesSemantics(
          label: 'Send',
          hasEnabledState: true,
          isEnabled: false,
          isButton: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('right-to-left puts the file control at the end edge and send '
        'at the start side of it', (tester) async {
      await tester.pumpWidget(
        _host(_tools(), textDirection: TextDirection.rtl),
      );
      expect(
        tester.getCenter(_file).dx,
        greaterThan(tester.getCenter(_camera).dx),
      );
      expect(
        tester.getCenter(_emoji).dx,
        greaterThan(tester.getCenter(_send).dx),
      );
    });

    testWidgets('the tools touch each other and sit one space.4xs before send, '
        'with space.2xs before the first tool and space.4xs after send', (
      tester,
    ) async {
      await tester.pumpWidget(_host(SizedBox(width: 320, child: _tools())));
      final space = StratumTheme.of(
        tester.element(find.byType(StratumChatTools)),
      ).space;
      final gap = space.xs4;
      final buttons = find.byType(StratumIconButton);
      final row = tester.getRect(find.byType(StratumChatTools));
      for (var index = 0; index < 3; index++) {
        expect(
          tester.getRect(buttons.at(index + 1)).left -
              tester.getRect(buttons.at(index)).right,
          0,
        );
      }
      final send = tester.getRect(buttons.at(4));
      final tools = tester.getRect(find.byType(RowLayout).at(1));
      expect(send.right, row.right - space.xs4);
      expect(send.left - tools.right, moreOrLessEquals(gap));
      expect(tester.getRect(buttons.at(0)).left, row.left + space.xs2);
    });

    testWidgets(
      'right-to-left puts send at the start edge of the row, inset by '
      'the padding',
      (tester) async {
        await tester.pumpWidget(
          _host(
            SizedBox(width: 320, child: _tools()),
            textDirection: TextDirection.rtl,
          ),
        );
        final space = StratumTheme.of(
          tester.element(find.byType(StratumChatTools)),
        ).space;
        final row = tester.getRect(find.byType(StratumChatTools));
        final buttons = find.byType(StratumIconButton);
        expect(tester.getRect(buttons.at(4)).left, row.left + space.xs4);
        expect(tester.getRect(buttons.at(0)).right, row.right - space.xs2);
      },
    );

    testWidgets('the row draws in an unbounded width with send last', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(Row(mainAxisSize: MainAxisSize.min, children: [_tools()])),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(_send).dx,
        greaterThan(tester.getCenter(_emoji).dx),
      );
    });

    testWidgets('tools draw the 40 px step and send the 48 px step', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_tools()));
      expect(tester.getSize(_file), const Size(20, 20));
      expect(tester.getSize(_send), const Size(24, 24));
      expect(
        tester.getSize(find.byType(StratumChatTools)).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('the controls take the full width the parent gives', (
      tester,
    ) async {
      await tester.pumpWidget(_host(SizedBox(width: 320, child: _tools())));
      expect(tester.getSize(find.byType(StratumChatTools)).width, 320);
    });
  });

  group('StratumChatTools send and stop', () {
    testWidgets('streaming shows the stop label in place of send and fires '
        'onStopPressed', (tester) async {
      var stopped = 0;
      var sent = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _tools(
            streaming: true,
            onSendPressed: () => sent++,
            onStopPressed: () => stopped++,
          ),
        ),
      );
      await tester.pump(_morph);
      expect(_send, findsNothing);
      expect(_stop, findsOneWidget);
      expect(find.bySemanticsLabel('Stop'), findsOneWidget);
      expect(find.bySemanticsLabel('Send'), findsNothing);
      await tester.tap(_stop);
      expect((stopped, sent), (1, 0));
      handle.dispose();
    });

    testWidgets('stop stays pressable while canSend is false', (tester) async {
      var stopped = 0;
      await tester.pumpWidget(
        _host(
          _tools(
            streaming: true,
            canSend: false,
            onStopPressed: () => stopped++,
          ),
        ),
      );
      await tester.pump(_morph);
      await tester.tap(_stop);
      expect(stopped, 1);
    });

    testWidgets('streaming with no stop callback keeps the send slot, '
        'disabled by canSend', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_tools(streaming: true, canSend: false, onStopPressed: null)),
      );
      await tester.pump(_morph);
      expect(_stop, findsNothing);
      expect(_send, findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Send')),
        matchesSemantics(
          label: 'Send',
          hasEnabledState: true,
          isEnabled: false,
          isButton: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the morph swaps send for stop over the theme motion', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_tools()));
      await tester.pumpWidget(_host(_tools(streaming: true)));
      await tester.pump();
      expect(_send, findsOneWidget);
      expect(_stop, findsOneWidget);
      await tester.pump(_morph);
      expect(_send, findsNothing);
      expect(_stop, findsOneWidget);
    });

    testWidgets('the morph is instant under reduced motion', (tester) async {
      await tester.pumpWidget(_reducedMotionHost(_tools()));
      await tester.pumpWidget(_reducedMotionHost(_tools(streaming: true)));
      await tester.pump();
      expect(_send, findsNothing);
      expect(_stop, findsOneWidget);
    });

    testWidgets('a send that is leaving reads nothing and takes no press', (
      tester,
    ) async {
      var sent = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tools(onSendPressed: () => sent++)));
      await tester.pumpWidget(
        _host(_tools(streaming: true, onSendPressed: () => sent++)),
      );
      await tester.pump();
      expect(_send, findsOneWidget);
      expect(find.bySemanticsLabel('Send'), findsNothing);
      await tester.tap(_send, warnIfMissed: false);
      expect(sent, 0);
      handle.dispose();
    });
  });

  group('StratumChatTools text', () {
    testWidgets('every control reads its name in English and in Thai', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tools()));
      expect(_readingOrder(tester), [
        'Attach file',
        'Take photo',
        'Add media',
        'Add emoji',
        'Send',
      ]);
      await tester.pumpWidget(_host(_tools(streaming: true)));
      await tester.pump(_morph);
      expect(find.bySemanticsLabel('Stop'), findsOneWidget);

      await tester.pumpWidget(_host(_tools(), locale: _thai));
      await tester.pump(_morph);
      expect(_readingOrder(tester), [
        'แนบไฟล์',
        'ถ่ายรูป',
        'เพิ่มสื่อ',
        'เพิ่มอีโมจิ',
        'ส่ง',
      ]);
      await tester.pumpWidget(_host(_tools(streaming: true), locale: _thai));
      await tester.pump(_morph);
      expect(find.bySemanticsLabel('หยุด'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('label props replace their built-in entries', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _tools(
            attachFileLabel: 'Add a document',
            takePhotoLabel: 'Snap',
            addMediaLabel: 'Add a picture',
            addEmojiLabel: 'Pick a smiley',
            sendLabel: 'Post it',
          ),
        ),
      );
      expect(_readingOrder(tester), [
        'Add a document',
        'Snap',
        'Add a picture',
        'Pick a smiley',
        'Post it',
      ]);
      await tester.pumpWidget(
        _host(_tools(streaming: true, stopLabel: 'Halt')),
      );
      await tester.pump(_morph);
      expect(find.bySemanticsLabel('Halt'), findsOneWidget);
      expect(find.bySemanticsLabel('Stop'), findsNothing);
      handle.dispose();
    });
  });

  group('StratumChatTools look', () {
    testWidgets('the media tool draws the square-framed picture at regular '
        'weight and send draws the paper plane at fill weight', (tester) async {
      await tester.pumpWidget(_host(_tools()));
      expect(find.byIcon(PhosphorIconsRegular.imageSquare), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.image), findsNothing);
      expect(find.byIcon(PhosphorIconsFill.paperPlaneRight), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.paperPlaneRight), findsNothing);
    });

    testWidgets('tools paint the secondary icon token as it stands, half '
        'opaque, and send draws the brand icon color', (tester) async {
      await tester.pumpWidget(_host(_tools()));
      final icons = fakeTheme.color.icon;
      for (final tool in [_file, _camera, _media, _emoji]) {
        expect(
          _iconColor(tester, tool),
          isSameColorAs(icons.defaults.secondary),
        );
        expect(_iconColor(tester, tool).a, closeTo(0.5, 0.01));
      }
      expect(_iconColor(tester, _send), isSameColorAs(icons.color.brand));
    });

    testWidgets('send draws the tertiary icon color while a message cannot go '
        'and the brand one once it can', (tester) async {
      final icons = fakeTheme.color.icon;
      await tester.pumpWidget(_host(_tools(canSend: false)));
      expect(_iconColor(tester, _send), isSameColorAs(icons.defaults.tertiary));
      await tester.pumpWidget(_host(_tools(onSendPressed: null)));
      expect(_iconColor(tester, _send), isSameColorAs(icons.defaults.tertiary));
      await tester.pumpWidget(_host(_tools()));
      expect(_iconColor(tester, _send), isSameColorAs(icons.color.brand));
    });

    testWidgets('the disabled row paints the primary icon token as it stands, '
        '0.8 opaque, keeps send brand, and runs no callback', (tester) async {
      final fired = <String>[];
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _tools(
            disabled: true,
            onAttachFilePressed: () => fired.add('file'),
            onSendPressed: () => fired.add('send'),
          ),
        ),
      );
      final icons = fakeTheme.color.icon;
      for (final tool in [_file, _camera, _media, _emoji]) {
        expect(_iconColor(tester, tool), isSameColorAs(icons.defaults.primary));
        expect(_iconColor(tester, tool).a, closeTo(0.8, 0.01));
      }
      expect(_iconColor(tester, _send), isSameColorAs(icons.color.brand));
      await tester.tap(_file, warnIfMissed: false);
      await tester.tap(_send, warnIfMissed: false);
      expect(fired, isEmpty);
      expect(
        _readingOrder(tester),
        containsAll(['Attach file', 'Take photo', 'Send']),
      );
      handle.dispose();
    });

    testWidgets('the disabled row fades every icon to half, send included, '
        'and fades an enabled row not at all', (tester) async {
      await tester.pumpWidget(_host(_tools(disabled: true)));
      await tester.pump(_morph);
      for (final icon in [_file, _camera, _media, _emoji, _send]) {
        expect(_fadeOver(tester, icon), closeTo(0.5, 0.001));
      }
      await tester.pumpWidget(_host(_tools()));
      await tester.pump(_morph);
      for (final icon in [_file, _camera, _media, _emoji, _send]) {
        expect(_fadeOver(tester, icon), 1);
      }
    });

    testWidgets('a disabled row takes no focus', (tester) async {
      await tester.pumpWidget(_keyboardHost(_tools(disabled: true)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusedIcon(), isNull);
    });
  });

  group('StratumChatTools accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      for (final tools in [
        _tools(),
        _tools(canSend: false),
        _tools(streaming: true),
        _tools(disabled: true),
      ]) {
        await tester.pumpWidget(_host(tools));
        await tester.pump(_morph);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab moves across file, camera, media, '
        'emoji, then send, and Enter or Space presses the focused one', (
      tester,
    ) async {
      final fired = <String>[];
      await tester.pumpWidget(
        _keyboardHost(
          _tools(
            onAttachFilePressed: () => fired.add('file'),
            onTakePhotoPressed: () => fired.add('camera'),
            onAddMediaPressed: () => fired.add('media'),
            onAddEmojiPressed: () => fired.add('emoji'),
            onSendPressed: () => fired.add('send'),
          ),
        ),
      );
      final order = [
        PhosphorIconsRegular.paperclip,
        PhosphorIconsRegular.camera,
        PhosphorIconsRegular.imageSquare,
        PhosphorIconsRegular.smiley,
        PhosphorIconsFill.paperPlaneRight,
      ];
      for (final (index, icon) in order.indexed) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_focusedIcon(), icon);
        await tester.sendKeyEvent(
          index.isEven ? LogicalKeyboardKey.enter : LogicalKeyboardKey.space,
        );
        await tester.pump();
      }
      expect(fired, ['file', 'camera', 'media', 'emoji', 'send']);
    });

    testWidgets('keyboard and focus: the focused control draws a ring the '
        'idle one does not', (tester) async {
      await tester.pumpWidget(_keyboardHost(_tools()));
      final idle = _ring(tester, _file);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ring(tester, _file), isNot(isSameColorAs(idle)));
      expect(_ring(tester, _camera), isSameColorAs(idle));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after the change the stop button ${reduced ? 'is at' : 'still '
                    'moves to'} its settled size', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host({required bool streaming}) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_tools(streaming: streaming)),
        );
        await tester.pumpWidget(host(streaming: true));
        await tester.pump(_morph);
        final target = tester.getRect(_stop);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host(streaming: false));
        await tester.pumpWidget(host(streaming: true));
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(tester.getRect(_stop), reduced ? settled : isNot(settled));
      });
    }

    testWidgets('keyboard and focus: pressing send with Enter then streaming '
        'leaves focus on stop', (tester) async {
      var streaming = false;
      await tester.pumpWidget(
        _keyboardHost(
          StatefulBuilder(
            builder: (context, set) {
              return _tools(
                streaming: streaming,
                onSendPressed: () => set(() => streaming = true),
              );
            },
          ),
        ),
      );
      for (var tab = 0; tab < 5; tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(_focusedIcon(), PhosphorIconsFill.paperPlaneRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(_morph);
      expect(_focusedIcon(), PhosphorIconsFill.stop);
    });

    testWidgets('keyboard and focus: when the response ends and send is '
        'disabled, the leaving stop holds no focus', (tester) async {
      Widget row({required bool streaming}) =>
          _keyboardHost(_tools(streaming: streaming, canSend: false));
      await tester.pumpWidget(row(streaming: true));
      await tester.pump(_morph);
      for (var tab = 0; tab < 5; tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(_focusedIcon(), PhosphorIconsFill.stop);
      await tester.pumpWidget(row(streaming: false));
      await tester.pump(_morph);
      expect(tester.takeException(), isNull);
      expect(_focusedIcon(), isNot(PhosphorIconsFill.stop));
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(SizedBox(width: 320, child: _tools())),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_send), const Size(24, 24));
    });

    testWidgets('target size: every control meets the platform target size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tools()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    for (final platform in TargetPlatform.values) {
      testWidgets('target size: on $platform every control grows to that '
          'platform own minimum', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(_host(_tools()));
        final minimum = TapTargetSize.minimumFor(platform, web: false);
        final buttons = find.byType(StratumIconButton);
        for (var index = 0; index < 5; index++) {
          final size = tester.getSize(buttons.at(index));
          expect(size.width, greaterThanOrEqualTo(minimum.width));
          expect(size.height, greaterThanOrEqualTo(minimum.height));
        }
      });
    }

    testWidgets('screen reader: a disabled row reads every control as a '
        'disabled button with its name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tools(disabled: true)));
      for (final label in [
        'Attach file',
        'Take photo',
        'Add media',
        'Add emoji',
        'Send',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: each control is a button with its name and '
        'enabled state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_tools()));
      for (final label in [
        'Attach file',
        'Take photo',
        'Add media',
        'Add emoji',
        'Send',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        await tester.pumpWidget(_namedThemeHost(_tools(), name));
        await tester.pumpAndSettle();
        final result = await textContrastGuideline.evaluate(tester);
        expect(result.passed, isTrue, reason: '$name: ${result.reason}');
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast the tools draw at '
        'full primary strength and send keeps its glyph and name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_namedThemeHost(_tools(), 'highContrastLight'));
      final theme = defaultThemeSet.pick(dark: false, highContrast: true);
      for (final tool in [_file, _camera, _media, _emoji, _send]) {
        expect(
          _iconColor(tester, tool),
          isSameColorAs(theme.color.icon.defaults.primary),
        );
      }
      expect(find.bySemanticsLabel('Send'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('pointer and drag: every control completes by a tap', (
      tester,
    ) async {
      var presses = 0;
      void press() => presses++;
      await tester.pumpWidget(
        _host(
          _tools(
            onAttachFilePressed: press,
            onTakePhotoPressed: press,
            onAddMediaPressed: press,
            onAddEmojiPressed: press,
            onSendPressed: press,
          ),
        ),
      );
      for (final icon in [_file, _camera, _media, _emoji, _send]) {
        await tester.tap(icon);
      }
      expect(presses, 5);
    });

    testWidgets('mouse cursor: a mouse on a control shows the clickable '
        'cursor and on a disabled send the forbidden one', (tester) async {
      await tester.pumpWidget(_host(withCursorSentinel(_tools())));
      final clickable = WidgetStateMouseCursor.adaptiveClickable.resolve({});
      for (final icon in [_file, _camera, _media, _emoji, _send]) {
        expect(await cursorAt(tester, tester.getCenter(icon)), clickable);
      }
      await tester.pumpWidget(
        _host(withCursorSentinel(_tools(canSend: false))),
      );
      await tester.pump(_morph);
      expect(
        await cursorAt(tester, tester.getCenter(_send)),
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('theme look: the tool icons follow the theme', (tester) async {
      await tester.pumpWidget(_host(_tools(), theme: defaultThemeSet.light));
      final light = _iconColor(tester, _file);
      await tester.pumpWidget(_host(_tools(), theme: defaultThemeSet.dark));
      expect(_iconColor(tester, _file), isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: its tool color shows and send keeps the theme '
        'color', (tester) async {
      await tester.pumpWidget(_host(_tools()));
      final themedSend = _iconColor(tester, _send);
      const own = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          _tools(
            customStyle: const StratumChatToolsCustomStyle(toolColor: own),
          ),
        ),
      );
      for (final tool in [_file, _camera, _media, _emoji]) {
        expect(_iconColor(tester, tool), own);
      }
      expect(_iconColor(tester, _send), isSameColorAs(themedSend));
      await tester.pumpWidget(
        _host(
          _tools(
            customStyle: const StratumChatToolsCustomStyle(sendColor: own),
          ),
        ),
      );
      expect(_iconColor(tester, _send), own);
    });
  });
}
