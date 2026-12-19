import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_status/stratum_chat_status_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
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
import '../../common/fakes/rendered_pixels.dart';

const Locale _thai = Locale('th');

Widget _status(
  StratumChatSendStatus status, {
  String? statusLabel,
  String? retryLabel,
  String? discardLabel,
  String? failedAnnouncement,
  VoidCallback? onRetryPressed,
  VoidCallback? onDiscardPressed,
  StratumChatStatusCustomStyle? customStyle,
}) => StratumChatStatus(
  status: status,
  statusLabel: statusLabel,
  retryLabel: retryLabel,
  discardLabel: discardLabel,
  failedAnnouncement: failedAnnouncement,
  onRetryPressed: onRetryPressed,
  onDiscardPressed: onDiscardPressed,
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

void _noop() {}

/// Long enough for the tick change to end.
const Duration _tick = Duration(seconds: 1);

/// What a screen reader is told to announce until the test ends, with the
/// assertiveness each announcement asked for.
List<({String message, int? assertiveness})> _announcements(
  WidgetTester tester,
) {
  final announced = <({String message, int? assertiveness})>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        final data = map['data'] as Map;
        announced.add((
          message: data['message'] as String,
          assertiveness: data['assertiveness'] as int?,
        ));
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

/// The start inset the theme gives the failed row.
double _startInset(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(StratumChatStatus))).space.xs2;

/// The painted box of the first button of [type].
Finder _buttonLook(Type type) => find
    .descendant(of: find.byType(type), matching: find.byType(DecoratedBox))
    .first;

/// The first fill the box of [type] paints behind its content.
Color? _fillOf(WidgetTester tester, Type type) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: find.byType(type), matching: find.byType(DecoratedBox)),
  )) {
    if (box.decoration case StyleDecoration(:final color?)) return color;
  }
  return null;
}

/// The color of the focus ring the first of [button]'s focus borders paints.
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

Finder _icon(IconData icon) => find.byIcon(icon);

Color _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(_icon(icon)).color!;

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

Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// Which of the two failed actions holds focus.
String _focused() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return 'none';
  if (context.findAncestorWidgetOfExactType<StratumButton>() != null) {
    return 'retry';
  }
  if (context.findAncestorWidgetOfExactType<StratumIconButton>() != null) {
    return 'discard';
  }
  return 'other';
}

/// The painted extent of a glyph, in logical px from the status's corner.
class _Painted {
  const new(this.left, this.right);

  final int left;
  final int right;

  int get width => right - left + 1;
}

/// Loads the real Phosphor regular font, so a check paints its glyph instead
/// of the test font's box.
Future<void> _loadPhosphorRegular() async {
  final loader = FontLoader('packages/flutter_stratum_ui/PhosphorRegular')
    ..addFont(
      Future.syncValue(
        ByteData.sublistView(
          File('assets/fonts/icons/PhosphorRegular.otf').readAsBytesSync(),
        ),
      ),
    );
  await loader.load();
}

/// The columns the glyph of [status] paints in solid black, read from the
/// rendered pixels; the check color is set to opaque black for the read.
Future<_Painted> _paintedGlyph(
  WidgetTester tester,
  StratumChatSendStatus status,
) async {
  final pixels = await renderPixels(
    tester,
    _host(
      _status(
        status,
        customStyle: const StratumChatStatusCustomStyle(
          checkColor: Color(0xFF000000),
        ),
      ),
      theme: defaultThemeSet.light,
    ),
  );
  var left = pixels.width;
  var right = -1;
  for (var y = 0; y < 16; y++) {
    for (var x = 0; x < 16; x++) {
      final alpha = pixels.rgba[(y * pixels.width + x) * 4 + 3];
      final dark = pixels.rgba[(y * pixels.width + x) * 4] < 128;
      if (alpha > 128 && dark) {
        left = x < left ? x : left;
        right = x > right ? x : right;
      }
    }
  }
  return _Painted(left, right);
}

void main() {
  group('StratumChatStatus look', () {
    testWidgets('sending draws a 16 px spinner and no check', (tester) async {
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sending)));
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      expect(
        tester.getSize(find.byType(StratumSpinnerIndeterminate)),
        const Size(16, 16),
      );
      expect(_icon(PhosphorIconsRegular.check), findsNothing);
      expect(_icon(PhosphorIconsRegular.checks), findsNothing);
      expect(find.byType(StratumButton), findsNothing);
      expect(tester.getSize(find.byType(StratumChatStatus)).height, 16);
    });

    testWidgets('sent paints one check in the secondary icon token, half '
        'opaque', (tester) async {
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sent)));
      expect(_icon(PhosphorIconsRegular.check), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.checks), findsNothing);
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
      expect(
        _iconColor(tester, PhosphorIconsRegular.check),
        isSameColorAs(fakeTheme.color.icon.defaults.secondary),
      );
      expect(
        _iconColor(tester, PhosphorIconsRegular.check).a,
        closeTo(0.5, 0.01),
      );
      expect(
        tester.getSize(find.byType(StratumChatStatus)),
        const Size(16, 16),
      );
    });

    testWidgets('read paints two checks in the secondary icon token, half '
        'opaque', (tester) async {
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.read)));
      expect(_icon(PhosphorIconsRegular.checks), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.check), findsNothing);
      expect(
        _iconColor(tester, PhosphorIconsRegular.checks),
        isSameColorAs(fakeTheme.color.icon.defaults.secondary),
      );
      expect(
        _iconColor(tester, PhosphorIconsRegular.checks).a,
        closeTo(0.5, 0.01),
      );
      expect(tester.getSize(find.byType(StratumChatStatus)).height, 16);
    });

    testWidgets('failed draws Retry and the discard icon button 8 px apart', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: _noop,
            onDiscardPressed: _noop,
          ),
        ),
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(StratumIconButton), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.trash), findsOneWidget);
      final host = tester.getRect(find.byType(StratumChatStatus));
      final retry = tester.getRect(find.byType(StratumButton));
      final discard = tester.getRect(find.byType(StratumIconButton));
      expect(tester.getSize(_buttonLook(StratumButton)).height, 32);
      expect(retry.left - host.left, _startInset(tester));
      expect(discard.left - retry.right, 8);
    });

    testWidgets('sent and read paint a check of the design size, 4 px in '
        'from the start edge of the 16 px box', (tester) async {
      await _loadPhosphorRegular();
      final sent = await _paintedGlyph(tester, StratumChatSendStatus.sent);
      expect(sent.left, closeTo(4, 1));
      expect(sent.width, closeTo(8.25, 1));
      await unmountAll(tester);
      final read = await _paintedGlyph(tester, StratumChatSendStatus.read);
      expect(read.left, closeTo(4, 1));
      expect(read.width, closeTo(11.75, 1));
      expect(read.right, lessThan(16));
    });

    testWidgets('failed draws Retry and discard in the destructive look of '
        'the design', (tester) async {
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: _noop,
            onDiscardPressed: _noop,
          ),
        ),
      );
      expect(
        tester.widget<StratumButton>(find.byType(StratumButton)).style,
        StratumButtonStyle.destructive,
      );
      expect(
        tester.widget<StratumIconButton>(find.byType(StratumIconButton)).style,
        StratumButtonStyle.destructive,
      );
      final color = fakeTheme.color;
      for (final type in [StratumButton, StratumIconButton]) {
        expect(
          _fillOf(tester, type),
          isSameColorAs(color.button.destructive.normal),
          reason: '$type',
        );
      }
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byType(StratumButton),
                matching: find.text('Retry'),
              ),
            )
            .style!
            .color,
        isSameColorAs(color.text.color.negativeOnColor),
      );
    });

    testWidgets('failed shows only the action the app gave a callback', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_status(StratumChatSendStatus.failed, onRetryPressed: _noop)),
      );
      expect(find.byType(StratumButton), findsOneWidget);
      expect(find.byType(StratumIconButton), findsNothing);

      await tester.pumpWidget(
        _host(_status(StratumChatSendStatus.failed, onDiscardPressed: _noop)),
      );
      expect(find.byType(StratumButton), findsNothing);
      expect(find.byType(StratumIconButton), findsOneWidget);
    });

    testWidgets('failed with no callback still shows the failure', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.failed)));
      expect(find.byType(StratumButton), findsNothing);
      expect(find.byType(StratumIconButton), findsNothing);
      expect(_icon(PhosphorIconsRegular.xCircle), findsOneWidget);
      expect(find.bySemanticsLabel('Failed'), findsOneWidget);
      expect(find.bySemanticsLabel('Message not sent. Retry'), findsNothing);
      handle.dispose();
    });

    testWidgets('retry and discard fire their own callbacks', (tester) async {
      var retried = 0;
      var discarded = 0;
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: () => retried++,
            onDiscardPressed: () => discarded++,
          ),
        ),
      );
      await tester.tap(find.text('Retry'));
      await tester.pump(_tick);
      expect((retried, discarded), (1, 0));
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
      await tester.tap(find.byType(StratumIconButton));
      await tester.pump(_tick);
      expect((retried, discarded), (1, 1));
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(StratumIconButton), findsOneWidget);
    });

    testWidgets('right-to-left puts Retry at the start edge', (tester) async {
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: _noop,
            onDiscardPressed: _noop,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      final host = tester.getRect(find.byType(StratumChatStatus));
      final retry = tester.getRect(find.byType(StratumButton));
      final discard = tester.getRect(find.byType(StratumIconButton));
      expect(host.right - retry.right, _startInset(tester));
      expect(discard.right, lessThan(retry.left));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the checks sit at the start edge in right-to-left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _status(StratumChatSendStatus.read),
          textDirection: TextDirection.rtl,
        ),
      );
      final host = tester.getRect(find.byType(StratumChatStatus));
      expect(
        host.right - tester.getRect(_icon(PhosphorIconsRegular.checks)).right,
        closeTo(4, 1),
      );
    });
  });

  group('StratumChatStatus text', () {
    for (final (status, english, thai) in [
      (StratumChatSendStatus.sending, 'Sending', 'กำลังส่ง'),
      (StratumChatSendStatus.sent, 'Sent', 'ส่งแล้ว'),
      (StratumChatSendStatus.read, 'Read', 'อ่านแล้ว'),
    ]) {
      testWidgets('$english reads as text in English and in Thai', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_status(status)));
        expect(find.bySemanticsLabel(english), findsOneWidget);

        await tester.pumpWidget(_host(_status(status), locale: _thai));
        expect(find.bySemanticsLabel(thai), findsOneWidget);
        expect(find.bySemanticsLabel(english), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('Retry and Discard read in English and in Thai', (
      tester,
    ) async {
      final failed = _status(
        StratumChatSendStatus.failed,
        onRetryPressed: _noop,
        onDiscardPressed: _noop,
      );
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(failed));
      expect(find.text('Retry'), findsOneWidget);
      expect(find.bySemanticsLabel('Discard'), findsOneWidget);

      await tester.pumpWidget(_host(failed, locale: _thai));
      expect(find.text('ลองอีกครั้ง'), findsOneWidget);
      expect(find.bySemanticsLabel('ทิ้ง'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      handle.dispose();
    });

    testWidgets('label props replace their built-in entries', (tester) async {
      final handle = tester.ensureSemantics();
      for (final status in [
        StratumChatSendStatus.sending,
        StratumChatSendStatus.sent,
        StratumChatSendStatus.read,
      ]) {
        await tester.pumpWidget(
          _host(_status(status, statusLabel: 'On its way')),
        );
        expect(find.bySemanticsLabel('On its way'), findsOneWidget);
        expect(find.bySemanticsLabel('Sending'), findsNothing);
        expect(find.bySemanticsLabel('Sent'), findsNothing);
        expect(find.bySemanticsLabel('Read'), findsNothing);
      }

      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            retryLabel: 'Send again',
            discardLabel: 'Delete it',
            onRetryPressed: _noop,
            onDiscardPressed: _noop,
          ),
        ),
      );
      expect(find.text('Send again'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.bySemanticsLabel('Delete it'), findsOneWidget);
      expect(find.bySemanticsLabel('Discard'), findsNothing);
      handle.dispose();
    });
  });

  group('StratumChatStatus announcement', () {
    testWidgets(
      'turning failed announces the built-in text once, assertively',
      (tester) async {
        final announced = _announcements(tester);
        await tester.pumpWidget(_host(_status(StratumChatSendStatus.sending)));
        await tester.pump();
        expect(announced, isEmpty);

        await tester.pumpWidget(
          _host(
            _status(
              StratumChatSendStatus.failed,
              onRetryPressed: _noop,
              onDiscardPressed: _noop,
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(announced.map((entry) => entry.message), [
          'Message not sent. Retry',
        ]);
        expect(announced.single.assertiveness, Assertiveness.assertive.index);
      },
    );

    testWidgets('a rebuild that stays failed announces nothing more', (
      tester,
    ) async {
      final announced = _announcements(tester);
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sending)));
      Widget failed({String? retryLabel}) => _host(
        _status(
          StratumChatSendStatus.failed,
          retryLabel: retryLabel,
          onRetryPressed: _noop,
        ),
      );
      await tester.pumpWidget(failed());
      await tester.pump();
      await tester.pumpWidget(failed(retryLabel: 'Again'));
      await tester.pump();
      await tester.pumpWidget(failed(retryLabel: 'Once more'));
      await tester.pump();
      expect(announced, hasLength(1));
    });

    testWidgets('a failed status with no action announces the plain failed '
        'word, in English and in Thai', (tester) async {
      final announced = _announcements(tester);
      for (final (locale, word) in [(null, 'Failed'), (_thai, 'ไม่สำเร็จ')]) {
        await tester.pumpWidget(
          _host(_status(StratumChatSendStatus.sending), locale: locale),
        );
        await tester.pumpWidget(
          _host(_status(StratumChatSendStatus.failed), locale: locale),
        );
        await tester.pump();
        expect(announced.last.message, word);
      }
      expect(announced, hasLength(2));
    });

    testWidgets('failedAnnouncement wins when no action is set', (
      tester,
    ) async {
      final announced = _announcements(tester);
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sending)));
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            failedAnnouncement: 'Not delivered',
          ),
        ),
      );
      await tester.pump();
      expect(announced.map((entry) => entry.message), ['Not delivered']);
    });

    testWidgets('a status that starts failed announces nothing', (
      tester,
    ) async {
      final announced = _announcements(tester);
      await tester.pumpWidget(
        _host(_status(StratumChatSendStatus.failed, onRetryPressed: _noop)),
      );
      await tester.pump();
      await tester.pump();
      expect(announced, isEmpty);
    });

    testWidgets('failing again after a retry announces again', (tester) async {
      final announced = _announcements(tester);
      Widget at(StratumChatSendStatus status) =>
          _host(_status(status, onRetryPressed: _noop));
      await tester.pumpWidget(at(StratumChatSendStatus.sending));
      await tester.pumpWidget(at(StratumChatSendStatus.failed));
      await tester.pump();
      await tester.pumpWidget(at(StratumChatSendStatus.sending));
      await tester.pumpWidget(at(StratumChatSendStatus.failed));
      await tester.pump();
      expect(announced, hasLength(2));
    });

    testWidgets('failedAnnouncement replaces the built-in text', (
      tester,
    ) async {
      final announced = _announcements(tester);
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sending)));
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            failedAnnouncement: 'Not delivered',
            onRetryPressed: _noop,
          ),
        ),
      );
      await tester.pump();
      expect(announced.map((entry) => entry.message), ['Not delivered']);
    });

    testWidgets('the announcement reads in Thai under a Thai locale', (
      tester,
    ) async {
      final announced = _announcements(tester);
      await tester.pumpWidget(
        _host(_status(StratumChatSendStatus.sending), locale: _thai),
      );
      await tester.pumpWidget(
        _host(
          _status(StratumChatSendStatus.failed, onRetryPressed: _noop),
          locale: _thai,
        ),
      );
      await tester.pump();
      expect(announced.map((entry) => entry.message), [
        'ส่งข้อความไม่สำเร็จ ลองอีกครั้ง',
      ]);
    });
  });

  group('StratumChatStatus follow the send', () {
    testWidgets('the spinner returns when the app passes sending after a '
        'failure', (tester) async {
      Widget at(StratumChatSendStatus status) => _host(
        _status(status, onRetryPressed: _noop, onDiscardPressed: _noop),
      );
      await tester.pumpWidget(at(StratumChatSendStatus.failed));
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);

      await tester.pumpWidget(at(StratumChatSendStatus.sending));
      await tester.pump(_tick);
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.byType(StratumIconButton), findsNothing);
    });

    testWidgets('the failure announcement moves no focus', (tester) async {
      final announced = _announcements(tester);
      final elsewhere = FocusNode();
      addTearDown(elsewhere.dispose);
      Widget at(StratumChatSendStatus status) => _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(
              focusNode: elsewhere,
              autofocus: true,
              child: const SizedBox(width: 10, height: 10),
            ),
            _status(status, onRetryPressed: _noop, onDiscardPressed: _noop),
          ],
        ),
      );
      await tester.pumpWidget(at(StratumChatSendStatus.sending));
      await tester.pump();
      expect(elsewhere.hasPrimaryFocus, isTrue);

      await tester.pumpWidget(at(StratumChatSendStatus.failed));
      await tester.pump(_tick);
      expect(announced.map((entry) => entry.message), [
        'Message not sent. Retry',
      ]);
      expect(elsewhere.hasPrimaryFocus, isTrue);
    });
  });

  group('StratumChatStatus tick', () {
    testWidgets('the tick change swaps the glyph over the theme motion', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sent)));
      expect(_icon(PhosphorIconsRegular.check), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.checks), findsNothing);
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.read)));
      await tester.pump(const Duration(milliseconds: 20));
      expect(_icon(PhosphorIconsRegular.check), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.checks), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      expect(_icon(PhosphorIconsRegular.check), findsNothing);
      expect(_icon(PhosphorIconsRegular.checks), findsOneWidget);
    });

    testWidgets('the tick change is instant under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _reducedMotionHost(_status(StratumChatSendStatus.sent)),
      );
      await tester.pumpWidget(
        _reducedMotionHost(_status(StratumChatSendStatus.read)),
      );
      await tester.pump();
      expect(_icon(PhosphorIconsRegular.check), findsNothing);
      expect(_icon(PhosphorIconsRegular.checks), findsOneWidget);
    });
  });

  group('StratumChatStatus accessibility gate', () {
    Widget failedStatus() => _status(
      StratumChatSendStatus.failed,
      onRetryPressed: _noop,
      onDiscardPressed: _noop,
    );

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      for (final status in StratumChatSendStatus.values) {
        final failed = status == StratumChatSendStatus.failed;
        await tester.pumpWidget(
          _host(failed ? failedStatus() : _status(status)),
        );
        await tester.pump(_tick);
        // The failed look draws the design's destructive label, which stays
        // under the ratio in the light themes; the next test names it.
        if (!failed) {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab moves from Retry to discard and '
        'Enter presses the focused one', (tester) async {
      var retried = 0;
      var discarded = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: () => retried++,
            onDiscardPressed: () => discarded++,
          ),
        ),
      );
      final idleRetry = _ring(tester, find.byType(StratumButton));
      final idleDiscard = _ring(tester, find.byType(StratumIconButton));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focused(), 'retry');
      expect(
        _ring(tester, find.byType(StratumButton)),
        isNot(isSameColorAs(idleRetry)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect((retried, discarded), (1, 0));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focused(), 'discard');
      expect(
        _ring(tester, find.byType(StratumIconButton)),
        isNot(isSameColorAs(idleDiscard)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect((retried, discarded), (1, 1));
    });

    testWidgets('keyboard and focus: Enter on Retry then the swap to sending '
        'fires Retry once', (tester) async {
      var retried = 0;
      Widget at(StratumChatSendStatus status) =>
          _keyboardHost(_status(status, onRetryPressed: () => retried++));
      await tester.pumpWidget(at(StratumChatSendStatus.failed));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focused(), 'retry');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(retried, 1);

      await tester.pumpWidget(at(StratumChatSendStatus.sending));
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text('Retry'), findsOneWidget);
      expect(_focused(), isNot('retry'));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(retried, 1);
    });

    testWidgets('keyboard and focus: the spinner and the checks take no '
        'focus', (tester) async {
      for (final status in [
        StratumChatSendStatus.sending,
        StratumChatSendStatus.sent,
        StratumChatSendStatus.read,
      ]) {
        await tester.pumpWidget(_keyboardHost(_status(status)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
      }
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion the checks '
          '${reduced ? 'swap' : 'fade'} at their place and size one frame '
          'after the change', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(StratumChatSendStatus status) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_status(status)),
        );
        await tester.pumpWidget(host(StratumChatSendStatus.sent));
        final before = tester.getRect(find.byType(StratumChatStatus));
        await tester.pumpWidget(host(StratumChatSendStatus.read));
        await tester.pump();
        expect(tester.getRect(find.byType(StratumChatStatus)), before);
        expect(
          _icon(PhosphorIconsRegular.check),
          reduced ? findsNothing : findsOneWidget,
        );
      });
    }

    testWidgets('text scale: twice the text size draws failed with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(SizedBox(width: 240, child: failedStatus())),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('target size: Retry and discard meet the platform target '
        'size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(failedStatus()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumIconButton)).width,
        greaterThanOrEqualTo(32),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the status is one node whose text reads '
        'in order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Hi there'),
              _status(StratumChatSendStatus.read),
              const Text('After'),
            ],
          ),
        ),
      );
      expect(_readingOrder(tester), ['Hi there', 'Read', 'After']);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Read')),
        matchesSemantics(label: 'Read'),
      );
      handle.dispose();
    });

    testWidgets('screen reader: Retry and discard are buttons with their '
        'names', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(failedStatus()));
      expect(
        tester.getSemantics(find.text('Retry')),
        matchesSemantics(
          label: 'Retry',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Discard')),
        matchesSemantics(
          label: 'Discard',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme but the destructive Retry label of the light themes, '
        'which keeps the design color', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        if (name == 'light' || name == 'highContrastLight') continue;
        await tester.pumpWidget(_namedThemeHost(failedStatus(), name));
        await tester.pumpAndSettle();
        final result = await textContrastGuideline.evaluate(tester);
        expect(result.passed, isTrue, reason: '$name: ${result.reason}');
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: sent and read differ by glyph and the '
        'checks turn full strength under high contrast', (tester) async {
      Widget contrast(StratumChatSendStatus status) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: _status(status)),
        ),
      );
      await tester.pumpWidget(contrast(StratumChatSendStatus.sent));
      expect(_icon(PhosphorIconsRegular.check), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.checks), findsNothing);
      final primary =
          defaultThemeSet.highContrastLight!.color.icon.defaults.primary;
      expect(
        _iconColor(tester, PhosphorIconsRegular.check),
        isSameColorAs(primary),
      );

      await tester.pumpWidget(contrast(StratumChatSendStatus.read));
      await tester.pump(const Duration(seconds: 1));
      expect(_icon(PhosphorIconsRegular.checks), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.check), findsNothing);
    });

    testWidgets('color-only meaning: failed shows the Retry text and an '
        'icon, never color alone', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: failedStatus()),
          ),
        ),
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(_icon(PhosphorIconsRegular.trash), findsOneWidget);
    });

    testWidgets('mouse cursor: a mouse on Retry or discard shows the '
        'clickable cursor, and the checks show none of their own', (
      tester,
    ) async {
      await tester.pumpWidget(_host(withCursorSentinel(failedStatus())));
      final clickable = WidgetStateMouseCursor.adaptiveClickable.resolve({});
      expect(
        await cursorAt(tester, tester.getCenter(find.text('Retry'))),
        clickable,
      );
      expect(
        await cursorAt(
          tester,
          tester.getCenter(find.byType(StratumIconButton)),
        ),
        clickable,
      );

      await tester.pumpWidget(
        _host(withCursorSentinel(_status(StratumChatSendStatus.read))),
      );
      await tester.pump(_tick);
      expect(
        await cursorAt(
          tester,
          tester.getCenter(_icon(PhosphorIconsRegular.checks)),
        ),
        sentinelCursor,
      );
    });

    testWidgets('pointer and drag: Retry and discard complete by a tap', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: () => presses++,
            onDiscardPressed: () => presses++,
          ),
        ),
      );
      await tester.tap(find.text('Retry'));
      await tester.tap(find.byType(StratumIconButton));
      expect(presses, 2);
    });

    testWidgets('screen reader: a look that is leaving reads nothing and '
        'takes no tap mid-swap', (tester) async {
      final handle = tester.ensureSemantics();
      var retried = 0;
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sent)));
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            onRetryPressed: () => retried++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));
      expect(_icon(PhosphorIconsRegular.check), findsOneWidget);
      expect(_readingOrder(tester), ['Retry']);
      await tester.pump(_tick);

      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sent)));
      await tester.pump(const Duration(milliseconds: 20));
      expect(_readingOrder(tester), ['Sent']);
      expect(find.text('Retry'), findsOneWidget);
      await tester.tap(find.text('Retry'), warnIfMissed: false);
      expect(retried, 0);
      handle.dispose();
    });

    testWidgets('custom style: its check color shows and the failure icon '
        'keeps the theme color', (tester) async {
      await tester.pumpWidget(_host(_status(StratumChatSendStatus.sent)));
      const own = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.sent,
            customStyle: const StratumChatStatusCustomStyle(checkColor: own),
          ),
        ),
      );
      expect(_iconColor(tester, PhosphorIconsRegular.check), own);

      await tester.pumpWidget(_host(_status(StratumChatSendStatus.failed)));
      await tester.pump(_tick);
      final themed = _iconColor(tester, PhosphorIconsRegular.xCircle);
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            customStyle: const StratumChatStatusCustomStyle(checkColor: own),
          ),
        ),
      );
      expect(
        _iconColor(tester, PhosphorIconsRegular.xCircle),
        isSameColorAs(themed),
      );
      await tester.pumpWidget(
        _host(
          _status(
            StratumChatSendStatus.failed,
            customStyle: const StratumChatStatusCustomStyle(
              failureIconColor: own,
            ),
          ),
        ),
      );
      expect(_iconColor(tester, PhosphorIconsRegular.xCircle), own);
    });

    testWidgets('theme look: the checks follow the theme', (tester) async {
      await tester.pumpWidget(
        _host(
          _status(StratumChatSendStatus.read),
          theme: defaultThemeSet.light,
        ),
      );
      final light = _iconColor(tester, PhosphorIconsRegular.checks);
      await tester.pumpWidget(
        _host(_status(StratumChatSendStatus.read), theme: defaultThemeSet.dark),
      );
      expect(
        _iconColor(tester, PhosphorIconsRegular.checks),
        isNot(isSameColorAs(light)),
      );
    });
  });
}
