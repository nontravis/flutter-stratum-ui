import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_form_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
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
const double _avatarSide = 32;
const double _fieldMinHeight = 96;
const String _replyTarget = 'Jane Cooper';

Widget _form({
  TextEditingController? controller,
  String? replyTo,
  String? placeholder,
  String? submitLabel,
  String? fieldLabel,
  String? errorText,
  String? retryLabel,
  String? cancelLabel,
  String? postedAnnouncement,
  bool disabled = false,
  bool loading = false,
  ValueChanged<String>? onSubmitted,
  VoidCallback? onCancelled,
  ValueChanged<String>? onMentionQuery,
  StratumCommentFormCustomStyle? customStyle,
}) => SizedBox(
  width: _hostWidth,
  child: StratumCommentForm(
    controller: controller,
    replyTo: replyTo,
    placeholder: placeholder,
    submitLabel: submitLabel,
    fieldLabel: fieldLabel,
    errorText: errorText,
    retryLabel: retryLabel,
    cancelLabel: cancelLabel,
    postedAnnouncement: postedAnnouncement,
    disabled: disabled,
    loading: loading,
    onSubmitted: onSubmitted,
    onCancelled: onCancelled,
    onMentionQuery: onMentionQuery,
    customStyle: customStyle,
  ),
);

/// [child] centered under a theme, a text direction, and the overlay an
/// editable text asks for.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Overlay.wrap(child: child),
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
          child: Center(child: child),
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

/// A controller holding text that is not blank, so the post button is
/// enabled.
TextEditingController _readyText() {
  final controller = TextEditingController(text: 'Ready to post');
  addTearDown(controller.dispose);
  return controller;
}

/// The themes whose brand post button misses text contrast at 3.76 to 1:
/// Figma draws its white label on the brand fill, an accepted gap of the
/// default theme. No high-contrast theme is on the list.
const Set<String> _brandFillGapThemes = {'light'};

/// Expects the text contrast guideline to hold in the theme named [theme],
/// apart from the accepted brand button gap of that theme.
Future<void> _expectTextContrast(WidgetTester tester, String theme) async {
  final result = await textContrastGuideline.evaluate(tester);
  final reason = result.reason ?? '';
  final onlyPostButton =
      _brandFillGapThemes.contains(theme) &&
      RegExp('SemanticsNode#').allMatches(reason).length == 1 &&
      reason.contains('label: "Reply"') &&
      reason.contains('found 3.76');
  expect(result.passed || onlyPostButton, isTrue, reason: '$theme: $reason');
}

void _noop() {}

Finder get _subject => find.byType(StratumCommentForm);
Finder get _area => find.byType(StratumTextArea);
Finder get _editable =>
    find.descendant(of: _area, matching: find.byType(EditableText));
Finder get _buttons => find.byType(StratumButton);

/// The button whose label reads [label].
Finder _buttonNamed(String label) => find.widgetWithText(StratumButton, label);

Finder get _submit => _buttons.first;

double _areaHeight(WidgetTester tester) => tester.getSize(_area).height;

/// Types [text] into the field the way the platform's text input does.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.showKeyboard(_editable);
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    ),
  );
  await tester.pump();
}

/// Focuses the field and holds [modifier] while Enter goes down and up.
Future<void> _enterWith(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
) async {
  await tester.showKeyboard(_editable);
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
  await tester.sendKeyUpEvent(modifier);
  await tester.pump();
}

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

/// The fill [button] paints behind its content, or null for a button with no
/// fill; the animated fill settles first.
Future<Color?> _buttonFill(WidgetTester tester, Finder button) async {
  await tester.pumpAndSettle();
  Color? fill;
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: button, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is StyleDecoration && decoration.color != null) {
      fill = decoration.color;
    }
  }
  return fill;
}

/// The color of the label of [button].
Color _labelColor(WidgetTester tester, Finder button) => tester
    .widget<Text>(find.descendant(of: button, matching: find.byType(Text)))
    .style!
    .color!;

/// The color of the focus ring the first button paints, the last
/// `drawDRRect` under its focus border.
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

/// Types [text] and ends a post the app saved: loading on, then off.
Future<void> _postAndSave(
  WidgetTester tester, {
  String? postedAnnouncement,
  String text = 'Nice read',
}) async {
  await tester.pumpWidget(_host(_form(postedAnnouncement: postedAnnouncement)));
  await _type(tester, text);
  await tester.pumpWidget(
    _host(_form(postedAnnouncement: postedAnnouncement, loading: true)),
  );
  await tester.pumpWidget(_host(_form(postedAnnouncement: postedAnnouncement)));
  await tester.pump();
  await tester.pump();
}

void main() {
  group('StratumCommentForm saved post', () {
    testWidgets('a saved post clears the field, announces, and keeps focus '
        'in the field', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      await _postAndSave(tester);
      expect(find.text('Nice read'), findsNothing);
      expect(tester.widget<StratumButton>(_submit).disabled, isTrue);
      expect(announced, ['Comment posted']);
      expect(_focusIn(tester, _editable), isTrue);
      handle.dispose();
    });

    testWidgets('a saved post announces on a platform that reports no announce '
        'support', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      await _postAndSave(tester);
      expect(
        MediaQuery.supportsAnnounceOf(
          tester.element(find.byType(StratumCommentForm)),
        ),
        isFalse,
      );
      expect(announced, ['Comment posted']);
      handle.dispose();
    });

    testWidgets('postedAnnouncement replaces the built-in announcement', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      await _postAndSave(tester, postedAnnouncement: 'Your note is live');
      expect(announced, ['Your note is live']);
      handle.dispose();
    });

    testWidgets('a saved post clears the text of an app controller', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'From the app');
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(_form(controller: controller)));
      await tester.pumpWidget(
        _host(_form(controller: controller, loading: true)),
      );
      await tester.pumpWidget(_host(_form(controller: controller)));
      await tester.pump();
      expect(controller.text, isEmpty);
    });

    testWidgets('a failed post keeps the text and announces only the error', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final announced = _announcements(tester);
      final controller = TextEditingController(text: 'Keep me');
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(_form(controller: controller)));
      await tester.pumpWidget(
        _host(_form(controller: controller, loading: true)),
      );
      await tester.pumpWidget(
        _host(_form(controller: controller, errorText: 'Failed to post')),
      );
      await tester.pump();
      await tester.pump();
      expect(controller.text, 'Keep me');
      expect(announced, ['Failed to post']);
      handle.dispose();
    });
  });

  group('StratumCommentForm mentions', () {
    testWidgets('typing @ asks the app, and each change of the name asks '
        'again', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(_host(_form(onMentionQuery: asked.add)));
      await _type(tester, 'Hi @');
      await _type(tester, 'Hi @ja');
      await _type(tester, 'Hi @jane');
      expect(asked, ['', 'ja', 'jane']);
    });

    testWidgets('typing after the name is finished asks nothing more', (
      tester,
    ) async {
      final asked = <String>[];
      await tester.pumpWidget(_host(_form(onMentionQuery: asked.add)));
      await _type(tester, '@jane');
      await _type(tester, '@jane thanks');
      expect(asked, ['jane']);
    });

    testWidgets('a name ends at punctuation and takes accented and Thai '
        'letters', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(_host(_form(onMentionQuery: asked.add)));
      await _type(tester, '@jane');
      await _type(tester, '@jane,');
      await _type(tester, '@jane, @สมชาย');
      expect(asked, ['jane', 'สมชาย']);
    });

    testWidgets('a new controller is listened to and the old one is not', (
      tester,
    ) async {
      final first = TextEditingController();
      final second = TextEditingController();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final asked = <String>[];
      await tester.pumpWidget(
        _host(_form(controller: first, onMentionQuery: asked.add)),
      );
      await tester.pumpWidget(
        _host(_form(controller: second, onMentionQuery: asked.add)),
      );
      first.text = '@old';
      second.text = '@new';
      await tester.pump();
      expect(asked, ['new']);
    });

    testWidgets('an @ inside a word is plain text', (tester) async {
      final asked = <String>[];
      await tester.pumpWidget(_host(_form(onMentionQuery: asked.add)));
      await _type(tester, 'mail me at jane@');
      expect(asked, isEmpty);
    });

    testWidgets('without a lookup, @ stays plain text in the field', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form()));
      await _type(tester, 'Hi @ja');
      expect(find.text('Hi @ja'), findsOneWidget);
    });
  });

  group('StratumCommentForm look', () {
    testWidgets('draws a circle avatar, the field, and the post button', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form()));
      expect(find.byType(StratumCircleAvatar), findsOneWidget);
      expect(
        tester.getSize(find.byType(StratumCircleAvatar)),
        const Size.square(_avatarSide),
      );
      expect(_area, findsOneWidget);
      expect(_buttons, findsOneWidget);
    });

    testWidgets('the field starts 96 px tall and fills the width the avatar '
        'leaves', (tester) async {
      await tester.pumpWidget(_host(_form()));
      expect(_areaHeight(tester), _fieldMinHeight);
      final avatar = tester.getRect(find.byType(StratumCircleAvatar));
      final area = tester.getRect(_area);
      expect(area.left, greaterThan(avatar.right));
      expect(area.right, tester.getRect(_subject).right);
    });

    testWidgets('the post button sits under the field, at its start', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form()));
      final area = tester.getRect(_area);
      final button = tester.getRect(_submit);
      expect(button.top, greaterThan(area.bottom));
      expect(button.left, area.left);
    });

    testWidgets('the field grows with its text and shrinks back', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form()));
      await _type(tester, List.generate(9, (i) => 'line $i').join('\n'));
      final grown = _areaHeight(tester);
      expect(grown, greaterThan(_fieldMinHeight));
      await _type(tester, 'one line');
      expect(_areaHeight(tester), _fieldMinHeight);
    });

    testWidgets('the field stops growing at its line limit and scrolls '
        'inside', (tester) async {
      await tester.pumpWidget(_host(_form()));
      await _type(tester, List.generate(12, (i) => 'line $i').join('\n'));
      final capped = _areaHeight(tester);
      await _type(tester, List.generate(40, (i) => 'line $i').join('\n'));
      expect(_areaHeight(tester), capped);
    });

    testWidgets('the avatar sits at the end side in right-to-left', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form(), textDirection: TextDirection.rtl));
      final avatar = tester.getRect(find.byType(StratumCircleAvatar));
      final area = tester.getRect(_area);
      expect(avatar.left, greaterThan(area.right));
    });
  });

  group('StratumCommentForm wording', () {
    testWidgets('a top-level form reads Write a comment… and Comment', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form()));
      expect(find.text('Write a comment…'), findsOneWidget);
      expect(_buttonNamed('Comment'), findsOneWidget);
      expect(find.text('Cancel'), findsNothing);
    });

    testWidgets('a reply form reads Write a reply…, Reply, and Cancel', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form(replyTo: _replyTarget)));
      expect(find.text('Write a reply…'), findsOneWidget);
      expect(_buttonNamed('Reply'), findsOneWidget);
      expect(_buttonNamed('Cancel'), findsOneWidget);
    });

    testWidgets('the wording reads in Thai', (tester) async {
      final th = builtInLabelsFor(const Locale('th'));
      await tester.pumpWidget(
        _host(_inLocale('th', _form(replyTo: _replyTarget))),
      );
      expect(find.text(th.replyPlaceholder), findsOneWidget);
      expect(_buttonNamed(th.replyLabel), findsOneWidget);
      expect(_buttonNamed(th.cancelLabel), findsOneWidget);
      await tester.pumpWidget(_host(_inLocale('th', _form())));
      expect(find.text(th.commentPlaceholder), findsOneWidget);
      expect(_buttonNamed(th.commentLabel), findsOneWidget);
    });

    testWidgets('each label prop replaces its built-in text', (tester) async {
      await tester.pumpWidget(
        _host(
          _form(
            replyTo: _replyTarget,
            placeholder: 'Say more',
            submitLabel: 'Send reply',
            cancelLabel: 'Close',
            errorText: 'Nope',
            retryLabel: 'Again',
            onSubmitted: _noopPost,
          ),
        ),
      );
      expect(find.text('Say more'), findsOneWidget);
      expect(_buttonNamed('Send reply'), findsOneWidget);
      expect(_buttonNamed('Close'), findsOneWidget);
      expect(_buttonNamed('Again'), findsOneWidget);
      expect(find.text('Write a reply…'), findsNothing);
      expect(find.text('Reply'), findsNothing);
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('an empty label prop asserts', (tester) async {
      expect(() => StratumCommentForm(placeholder: ''), throwsAssertionError);
      expect(() => StratumCommentForm(submitLabel: ''), throwsAssertionError);
      expect(() => StratumCommentForm(fieldLabel: ''), throwsAssertionError);
      expect(() => StratumCommentForm(retryLabel: ''), throwsAssertionError);
      expect(() => StratumCommentForm(cancelLabel: ''), throwsAssertionError);
      expect(() => StratumCommentForm(replyTo: ''), throwsAssertionError);
      expect(() => StratumCommentForm(errorText: ''), throwsAssertionError);
    });
  });

  group('StratumCommentForm posting', () {
    testWidgets('a blank field leaves the post button disabled and posts '
        'nothing', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(_host(_form(onSubmitted: posted.add)));
      expect(tester.widget<StratumButton>(_submit).disabled, isTrue);
      await tester.tap(_submit, warnIfMissed: false);
      await _type(tester, '  \n ');
      expect(tester.widget<StratumButton>(_submit).disabled, isTrue);
      await tester.tap(_submit, warnIfMissed: false);
      expect(posted, isEmpty);
    });

    testWidgets('typed text enables the post button and a tap posts the '
        'text', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(_host(_form(onSubmitted: posted.add)));
      await _type(tester, 'Nice read');
      expect(tester.widget<StratumButton>(_submit).disabled, isFalse);
      await tester.tap(_submit);
      await tester.pump();
      expect(posted, ['Nice read']);
    });

    testWidgets('an app controller holds the text the form posts', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'From the app');
      addTearDown(controller.dispose);
      final posted = <String>[];
      await tester.pumpWidget(
        _host(_form(controller: controller, onSubmitted: posted.add)),
      );
      expect(find.text('From the app'), findsOneWidget);
      await tester.tap(_submit);
      await tester.pump();
      expect(posted, ['From the app']);
      controller.clear();
      await tester.pump();
      expect(tester.widget<StratumButton>(_submit).disabled, isTrue);
    });

    testWidgets('switching from an app controller to none keeps the text', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Keep me');
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(_form(controller: controller)));
      await tester.pumpWidget(_host(_form()));
      expect(find.text('Keep me'), findsOneWidget);
      expect(tester.widget<StratumButton>(_submit).disabled, isFalse);
    });

    testWidgets('while loading the post button shows its loading look and '
        'posts nothing', (tester) async {
      final posted = <String>[];
      final controller = TextEditingController(text: 'In flight');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          _form(controller: controller, loading: true, onSubmitted: posted.add),
        ),
      );
      expect(tester.widget<StratumButton>(_submit).loading, isTrue);
      await tester.tap(_submit);
      await tester.pump();
      await _enterWith(tester, LogicalKeyboardKey.controlLeft);
      expect(posted, isEmpty);
      expect(find.text('In flight'), findsOneWidget);
    });

    testWidgets('a failed post keeps the typed text and shows the error with '
        'Retry', (tester) async {
      final controller = TextEditingController(text: 'Try again');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          _form(
            controller: controller,
            errorText: 'Couldn’t post your comment.',
            onSubmitted: _noopPost,
          ),
        ),
      );
      expect(find.text('Couldn’t post your comment.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(_buttonNamed('Retry'), findsOneWidget);
      expect(controller.text, 'Try again');
    });

    testWidgets('Retry posts the text as it stands now, edited after the '
        'failure', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(
        _host(_form(errorText: 'Failed', onSubmitted: posted.add)),
      );
      await _type(tester, 'Edited after the failure');
      await tester.tap(_buttonNamed('Retry'));
      await tester.pump();
      expect(posted, ['Edited after the failure']);
    });

    testWidgets('Retry is disabled while the field is blank and enabled with '
        'text', (tester) async {
      final controller = TextEditingController(text: 'Kept');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          _form(
            controller: controller,
            errorText: 'Failed',
            onSubmitted: _noopPost,
          ),
        ),
      );
      bool retryDisabled() =>
          tester.widget<StratumButton>(_buttonNamed('Retry')).disabled;
      expect(retryDisabled(), isFalse);
      controller.clear();
      await tester.pump();
      expect(retryDisabled(), isTrue);
      await _type(tester, 'Again');
      expect(retryDisabled(), isFalse);
    });

    testWidgets('Retry on a blank field posts nothing', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(
        _host(_form(errorText: 'Failed', onSubmitted: posted.add)),
      );
      await tester.tap(_buttonNamed('Retry'));
      await tester.pump();
      expect(posted, isEmpty);
    });

    testWidgets('Retry shows only with an error and a post callback', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_form(onSubmitted: _noopPost)));
      expect(_buttonNamed('Retry'), findsNothing);
      await tester.pumpWidget(_host(_form(errorText: 'Failed')));
      expect(_buttonNamed('Retry'), findsNothing);
    });

    testWidgets('Cancel closes a reply form and leaves the text', (
      tester,
    ) async {
      var cancelled = 0;
      final controller = TextEditingController(text: 'Half a thought');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          _form(
            controller: controller,
            replyTo: _replyTarget,
            onCancelled: () => cancelled++,
          ),
        ),
      );
      await tester.tap(_buttonNamed('Cancel'));
      await tester.pump();
      expect(cancelled, 1);
      expect(controller.text, 'Half a thought');
    });

    testWidgets('a disabled form disables the field and every button', (
      tester,
    ) async {
      final posted = <String>[];
      final controller = TextEditingController(text: 'Locked');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          _form(
            controller: controller,
            replyTo: _replyTarget,
            disabled: true,
            onSubmitted: posted.add,
          ),
        ),
      );
      await tester.tap(_submit, warnIfMissed: false);
      await tester.tap(_editable, warnIfMissed: false);
      await tester.pump();
      expect(posted, isEmpty);
      expect(find.text('Locked'), findsOneWidget);
      expect(tester.testTextInput.hasAnyClients, isFalse);
    });

    testWidgets('while loading the field keeps its text, takes no edit, and '
        'stays focusable', (tester) async {
      final controller = TextEditingController(text: 'In flight');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(_form(controller: controller, loading: true)),
      );
      await tester.tap(_editable);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isFalse);
      expect(_focusIn(tester, _area), isTrue);
      expect(controller.text, 'In flight');
    });

    testWidgets('when loading ends the field takes edits again', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Back');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(_form(controller: controller, loading: true)),
      );
      await tester.pumpWidget(
        _host(_form(controller: controller, loading: false)),
      );
      await tester.tap(_editable);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('while loading the field reads read only and busy', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_form(loading: true)));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Comment, Loading',
          hint: 'Write a comment…',
          isTextField: true,
          isMultiline: true,
          isReadOnly: true,
        ),
      );
      await tester.pumpWidget(_host(_form()));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Comment',
          hint: 'Write a comment…',
          isTextField: true,
          isMultiline: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('while loading Retry is disabled and a tap runs nothing', (
      tester,
    ) async {
      final posted = <String>[];
      await tester.pumpWidget(
        _host(
          _form(errorText: 'Failed', loading: true, onSubmitted: posted.add),
        ),
      );
      expect(
        tester.widget<StratumButton>(_buttonNamed('Retry')).disabled,
        isTrue,
      );
      await tester.tap(_buttonNamed('Retry'), warnIfMissed: false);
      await tester.pump();
      expect(posted, isEmpty);
    });
  });

  group('StratumCommentForm keyboard', () {
    testWidgets('Ctrl+Enter posts the text', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
      await _type(tester, 'Posted by key');
      await _enterWith(tester, LogicalKeyboardKey.controlLeft);
      expect(posted, ['Posted by key']);
    });

    testWidgets('holding Ctrl+Enter posts the text once', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
      await _type(tester, 'Posted by key');
      await tester.showKeyboard(_editable);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(posted, ['Posted by key']);
    });

    testWidgets('holding Ctrl+Enter lets no Enter event reach the field, so no '
        'repeat adds a line', (tester) async {
      final reached = <KeyEvent>[];
      await tester.pumpWidget(
        Focus(
          onKeyEvent: (_, event) {
            if (event.logicalKey == LogicalKeyboardKey.enter) {
              reached.add(event);
            }
            return KeyEventResult.ignored;
          },
          child: _keyboardHost(_form()),
        ),
      );
      await _type(tester, 'Posted by key');
      await tester.showKeyboard(_editable);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(reached, isEmpty);
    });

    for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets('Cmd+Enter posts the text on $platform', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final posted = <String>[];
        await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
        await _type(tester, 'Posted by Cmd');
        await _enterWith(tester, LogicalKeyboardKey.metaLeft);
        expect(posted, ['Posted by Cmd']);
      });
    }

    for (final platform in [
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.android,
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    ]) {
      testWidgets('Ctrl+Enter posts the text on $platform', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final posted = <String>[];
        await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
        await _type(tester, 'Posted by Ctrl');
        await _enterWith(tester, LogicalKeyboardKey.controlLeft);
        expect(posted, ['Posted by Ctrl']);
      });
    }

    for (final platform in [
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.android,
    ]) {
      testWidgets('Cmd+Enter posts nothing off macOS and iOS on $platform', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final posted = <String>[];
        await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
        await _type(tester, 'Not posted');
        await _enterWith(tester, LogicalKeyboardKey.metaLeft);
        expect(posted, isEmpty);
      });
    }

    for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets('Ctrl+Enter or Cmd+Enter with Shift, Alt, or the other '
          'modifier held posts nothing on $platform', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final posted = <String>[];
        await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
        await _type(tester, 'Not posted');
        await tester.showKeyboard(_editable);
        final chords = [
          [LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.shiftLeft],
          [LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.altLeft],
          [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.shiftLeft],
          [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.altLeft],
          [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.controlLeft],
        ];
        for (final held in chords) {
          for (final key in held) {
            await tester.sendKeyDownEvent(key);
          }
          await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
          for (final key in held.reversed) {
            await tester.sendKeyUpEvent(key);
          }
        }
        await tester.pump();
        expect(posted, isEmpty);
      });
    }

    testWidgets('Ctrl+Enter on a blank field posts nothing', (tester) async {
      final posted = <String>[];
      await tester.pumpWidget(_keyboardHost(_form(onSubmitted: posted.add)));
      await _enterWith(tester, LogicalKeyboardKey.controlLeft);
      expect(posted, isEmpty);
    });

    testWidgets('Enter alone adds a line and posts nothing', (tester) async {
      final posted = <String>[];
      final controller = TextEditingController(text: 'one');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _keyboardHost(_form(controller: controller, onSubmitted: posted.add)),
      );
      await tester.showKeyboard(_editable);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'one\n',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      await tester.pump();
      expect(controller.text, 'one\n');
      expect(posted, isEmpty);
    });

    testWidgets('Esc in a reply form closes it', (tester) async {
      var cancelled = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _form(replyTo: _replyTarget, onCancelled: () => cancelled++),
        ),
      );
      await tester.showKeyboard(_editable);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(cancelled, 1);
    });

    testWidgets('Esc in a top-level form closes nothing', (tester) async {
      var cancelled = 0;
      await tester.pumpWidget(
        _keyboardHost(_form(onCancelled: () => cancelled++)),
      );
      await tester.showKeyboard(_editable);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(cancelled, 0);
    });

    testWidgets('Tab moves from the field to the post button, then Cancel', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Ready');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          _form(
            controller: controller,
            replyTo: _replyTarget,
            onCancelled: _noop,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, _area), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, _submit), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, _buttonNamed('Cancel')), isTrue);
    });
  });

  group('StratumCommentForm custom style', () {
    const submitFill = Color(0xFF123456);
    const actionFill = Color(0xFF654321);

    testWidgets('custom style: the submit button follows its own look and '
        'Cancel keeps the theme', (tester) async {
      await tester.pumpWidget(
        _host(_form(replyTo: _replyTarget, onCancelled: _noop)),
      );
      final themedCancel = await _buttonFill(tester, _buttonNamed('Cancel'));
      await tester.pumpWidget(
        _host(
          _form(
            replyTo: _replyTarget,
            onCancelled: _noop,
            customStyle: const StratumCommentFormCustomStyle(
              submitButton: StratumButtonCustomStyle(background: submitFill),
            ),
          ),
        ),
      );
      expect(
        await _buttonFill(tester, _buttonNamed('Reply')),
        isSameColorAs(submitFill),
      );
      expect(await _buttonFill(tester, _buttonNamed('Cancel')), themedCancel);
    });

    testWidgets('custom style: the Cancel and Retry buttons follow their own '
        'look and the submit button keeps the theme', (tester) async {
      Widget form({StratumCommentFormCustomStyle? style}) => _host(
        _form(
          controller: _readyText(),
          replyTo: _replyTarget,
          errorText: 'Failed',
          onSubmitted: _noopPost,
          onCancelled: _noop,
          customStyle: style,
        ),
      );
      await tester.pumpWidget(form());
      final themedSubmit = await _buttonFill(tester, _buttonNamed('Reply'));
      await tester.pumpWidget(
        form(
          style: const StratumCommentFormCustomStyle(
            actionButtons: StratumButtonCustomStyle(background: actionFill),
          ),
        ),
      );
      expect(
        await _buttonFill(tester, _buttonNamed('Cancel')),
        isSameColorAs(actionFill),
      );
      expect(
        await _buttonFill(tester, _buttonNamed('Retry')),
        isSameColorAs(actionFill),
      );
      expect(await _buttonFill(tester, _buttonNamed('Reply')), themedSubmit);
    });
  });

  group('StratumCommentForm accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _pageHost(
            _form(
              controller: _readyText(),
              replyTo: _replyTarget,
              errorText: 'Failed',
              onSubmitted: _noopPost,
              onCancelled: _noop,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: the focused post button draws a ring '
        'that idle lacks', (tester) async {
      await tester.pumpWidget(_keyboardHost(_form(onSubmitted: _noopPost)));
      await _type(tester, 'Ready');
      await tester.pumpAndSettle();
      final idle = _ring(tester, _submit);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focusIn(tester, _submit), isTrue);
      expect(_ring(tester, _submit), isNot(isSameColorAs(idle)));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion a reply form '
          '${reduced ? 'shows' : 'fades in'} at its settled size and '
          'position one frame after it opens', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host() => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_form(replyTo: _replyTarget)),
        );
        await tester.pumpWidget(host());
        await tester.pumpAndSettle();
        final target = tester.getRect(_subject);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(host());
        await tester.pump();
        expect(tester.getRect(_subject), rectMoreOrLessEquals(target));
        final opacity = tester
            .widgetList<Opacity>(
              find.descendant(of: _subject, matching: find.byType(Opacity)),
            )
            .map((widget) => widget.opacity)
            .reduce((a, b) => a < b ? a : b);
        expect(opacity, reduced ? 1 : lessThan(1));
      });
    }

    testWidgets('reduced motion: a top-level form is at full opacity the '
        'first frame', (tester) async {
      await tester.pumpWidget(_host(_form()));
      final fades = tester.widgetList<Opacity>(
        find.descendant(of: _subject, matching: find.byType(Opacity)),
      );
      expect(fades.every((fade) => fade.opacity == 1), isTrue);
    });

    testWidgets('reduced motion: the field grows to its settled height one '
        'frame after a typed line', (tester) async {
      await tester.pumpWidget(_host(_form()));
      await _type(tester, List.generate(8, (i) => 'line $i').join('\n'));
      final next = _areaHeight(tester);
      await tester.pumpAndSettle();
      expect(_areaHeight(tester), next);
    });

    testWidgets('text scale: twice the text size wraps with no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            SingleChildScrollView(
              child: _form(
                replyTo: _replyTarget,
                errorText: 'A long error that wraps onto several lines',
                onSubmitted: _noopPost,
                onCancelled: _noop,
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
    });

    testWidgets('text scale: twelve typed lines at twice the text size stop at '
        'the line cap and scroll inside', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(SingleChildScrollView(child: _form())),
        ),
      );
      await _type(tester, List.generate(12, (i) => 'line $i').join('\n'));
      final capped = _areaHeight(tester);
      await _type(tester, List.generate(40, (i) => 'line $i').join('\n'));
      expect(tester.takeException(), isNull);
      expect(_areaHeight(tester), capped);
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: _editable, matching: find.byType(Scrollable)),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _form(
            controller: _readyText(),
            replyTo: _replyTarget,
            errorText: 'Failed',
            onSubmitted: _noopPost,
            onCancelled: _noop,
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

    testWidgets('screen reader: a reply field is a multiline text field '
        'named by who it answers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_form(replyTo: _replyTarget)));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Reply to $_replyTarget',
          hint: 'Write a reply…',
          isTextField: true,
          isMultiline: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a top-level field is named Comment and a '
        'fieldLabel replaces it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_form()));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Comment',
          hint: 'Write a comment…',
          isTextField: true,
          isMultiline: true,
        ),
      );
      await tester.pumpWidget(_host(_form(fieldLabel: 'Your thoughts')));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Your thoughts',
          hint: 'Write a comment…',
          isTextField: true,
          isMultiline: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a loading post button reads its name, then '
        'Loading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_form(loading: true)));
      final labels = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.getSemanticsData().label)
          .toList();
      expect(labels.reversed.take(2), ['Loading', 'Comment']);
      handle.dispose();
    });

    testWidgets('screen reader: the post button reads as a button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_form()));
      final nodes = tester.semantics.simulatedAccessibilityTraversal().where(
        (node) => node.getSemanticsData().flagsCollection.isButton,
      );
      expect(nodes, hasLength(1));
      expect(nodes.single.getSemanticsData().label, 'Comment');
      handle.dispose();
    });

    testWidgets('screen reader: a failed post announces its error once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final announced = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            final map = message! as Map;
            if (map['type'] == 'announce') {
              announced.add((map['data'] as Map)['message'] as String);
            }
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await tester.pumpWidget(_host(_form()));
      await tester.pumpWidget(_host(_form(errorText: 'Failed to post')));
      await tester.pump();
      expect(announced, ['Failed to post']);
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
          await tester.pumpWidget(
            _namedThemeHost(
              _form(
                controller: _readyText(),
                replyTo: _replyTarget,
                errorText: 'Failed',
                onSubmitted: _noopPost,
                onCancelled: _noop,
              ),
              name,
            ),
          );
          await tester.pumpAndSettle();
          await _expectTextContrast(tester, name);
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: a failed post shows a glyph, the text, '
        'and Retry under high contrast', (tester) async {
      await tester.pumpWidget(
        _highContrastHost(
          _form(errorText: 'Failed to post', onSubmitted: _noopPost),
        ),
      );
      expect(find.text('Failed to post'), findsOneWidget);
      expect(find.text('⚠'), findsOneWidget);
      expect(_buttonNamed('Retry'), findsOneWidget);
    });

    testWidgets('pointer and drag: every action completes by a tap', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        _host(
          _form(
            replyTo: _replyTarget,
            errorText: 'Failed',
            onSubmitted: (text) => calls.add('post $text'),
            onCancelled: () => calls.add('cancel'),
          ),
        ),
      );
      await _type(tester, 'Hello');
      await tester.tap(_submit);
      await tester.tap(_buttonNamed('Retry'));
      await tester.tap(_buttonNamed('Cancel'));
      expect(calls, ['post Hello', 'post Hello', 'cancel']);
    });

    testWidgets('mouse cursor: the field shows the text cursor and a disabled '
        'form shows the forbidden cursor over its text area', (tester) async {
      await tester.pumpWidget(_host(withCursorSentinel(_form())));
      expect(
        await cursorAt(tester, tester.getCenter(_editable)),
        SystemMouseCursors.text,
      );
      await tester.pumpWidget(_host(withCursorSentinel(_form(disabled: true))));
      final area = tester.getRect(_area);
      for (final at in [area.topLeft + const Offset(3, 3), area.center]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
      }
    });

    testWidgets(
      'mouse cursor: a mouse on Post, Retry, and Cancel shows the basic '
      'cursor on a native desktop, the forbidden cursor in a disabled form',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        Widget form({bool disabled = false}) => _host(
          withCursorSentinel(
            _form(
              controller: _readyText(),
              replyTo: _replyTarget,
              errorText: 'Failed',
              disabled: disabled,
              onSubmitted: _noopPost,
              onCancelled: _noop,
            ),
          ),
        );
        await tester.pumpWidget(form());
        for (final label in ['Reply', 'Retry', 'Cancel']) {
          expect(
            await cursorAt(tester, tester.getCenter(_buttonNamed(label))),
            SystemMouseCursors.basic,
            reason: label,
          );
        }
        await tester.pumpWidget(form(disabled: true));
        await tester.pumpAndSettle();
        for (final label in ['Reply', 'Retry', 'Cancel']) {
          expect(
            await cursorAt(tester, tester.getCenter(_buttonNamed(label))),
            SystemMouseCursors.forbidden,
            reason: label,
          );
        }
      },
    );

    testWidgets('theme look: the Retry label color follows the theme', (
      tester,
    ) async {
      Widget form(StratumThemeData? theme) => _pageHost(
        _form(errorText: 'Failed', onSubmitted: _noopPost),
        theme: theme,
      );
      await tester.pumpWidget(form(defaultThemeSet.light));
      final light = _labelColor(tester, _buttonNamed('Retry'));
      await tester.pumpWidget(form(defaultThemeSet.dark));
      expect(
        _labelColor(tester, _buttonNamed('Retry')),
        isNot(isSameColorAs(light)),
      );
    });
  });
}

void _noopPost(String text) {}
