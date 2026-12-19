import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const double hostWidth = 400;
const double hostHeight = 700;

final DateTime hostNow = DateTime(2026, 12, 12, 10);

const StratumChatUser me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser anna = StratumChatUser(id: 'anna', name: 'Anna');
const StratumChatUser ben = StratumChatUser(id: 'ben', name: 'Ben');

/// Message number [number]: Anna's by default, sent [number] minutes into a
/// run that ends at [hostNow].
StratumChatMessageData message(
  int number, {
  StratumChatUser author = anna,
  String? text,
  String? replyTo,
  List<StratumChatReaction> reactions = const [],
  DateTime? editedAt,
  bool deleted = false,
}) => StratumChatMessageData(
  id: 'm$number',
  author: author,
  time: hostNow.subtract(Duration(minutes: 600 - number)),
  text: text ?? 'Message $number',
  replyTo: replyTo,
  reactions: reactions,
  editedAt: editedAt,
  deleted: deleted,
);

/// A chat view on [messages] with the conversation inputs a test passes.
StratumChatView conversationView(
  List<StratumChatMessageData> messages, {
  List<StratumChatUser> typingUsers = const [],
  StratumChatMessageData? editing,
  String Function(String names)? typingLabel,
  String? replyLabel,
  String? editedLabel,
  String? deletedLabel,
  String Function(String author)? replyToLabel,
  String? closeLabel,
  String? originalMessageLabel,
  String? messageOptionsLabel,
  ValueChanged<String>? onSend,
  ValueChanged<StratumChatMessageData>? onReply,
  void Function(StratumChatMessageData, StratumChatReaction)? onReactionPressed,
  ValueChanged<String>? onEditSubmitted,
  VoidCallback? onEditCancelled,
  ValueChanged<String>? onQuotedMessageRequested,
  void Function(StratumChatMessageData, Offset)? onLongPress,
  void Function(StratumChatMessageData, Offset)? onSecondaryTap,
}) => StratumChatView(
  messages: messages,
  currentUser: me,
  thread: 'Support',
  now: hostNow,
  typingUsers: typingUsers,
  editing: editing,
  typingLabel: typingLabel,
  replyLabel: replyLabel,
  editedLabel: editedLabel,
  deletedLabel: deletedLabel,
  replyToLabel: replyToLabel,
  closeLabel: closeLabel,
  originalMessageLabel: originalMessageLabel,
  messageOptionsLabel: messageOptionsLabel,
  onSend: onSend,
  onReply: onReply,
  onReactionPressed: onReactionPressed,
  onEditSubmitted: onEditSubmitted,
  onEditCancelled: onEditCancelled,
  onQuotedMessageRequested: onQuotedMessageRequested,
  onLongPress: onLongPress,
  onSecondaryTap: onSecondaryTap,
);

/// Hosts [child] in a themed, keyboard-ready box of [hostWidth] by
/// [hostHeight], mirrored when [direction] is right to left, under [theme]
/// when one is given.
Widget conversationHost(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  MediaQueryData media = const MediaQueryData(),
  StratumThemeData? theme,
}) => MediaQuery(
  data: media,
  child: themedHost(
    theme: theme,
    Directionality(
      textDirection: direction,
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
              child: Overlay.wrap(
                child: ColoredBox(
                  color: fakeTheme.color.background.defaults.normal,
                  child: SizedBox(
                    width: hostWidth,
                    height: hostHeight,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// The text the composer's field holds.
String composerText(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byType(StratumTextAreaEditor),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Types [text] into the composer.
Future<void> typeInComposer(WidgetTester tester, String text) async {
  final field = find.descendant(
    of: find.byType(StratumTextAreaEditor),
    matching: find.byType(EditableText),
  );
  await tester.showKeyboard(field);
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    ),
  );
  await tester.pump();
}

/// Hosts [child] under one bundled theme by [name]: `light`, `dark`,
/// `highContrastLight`, or `highContrastDark`.
Widget namedThemeHost(Widget child, String name) {
  final dark = name.endsWith('Dark') || name == 'dark';
  final highContrast = name.startsWith('highContrast');
  final theme = defaultThemeSet.pick(dark: dark, highContrast: highContrast);
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: MediaQuery(
      data: const MediaQueryData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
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
                child: Overlay.wrap(
                  child: ColoredBox(
                    color: theme.color.background.defaults.normal,
                    child: SizedBox(
                      width: hostWidth,
                      height: hostHeight,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
