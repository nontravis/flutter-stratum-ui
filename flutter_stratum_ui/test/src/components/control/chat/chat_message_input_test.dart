import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message_input/stratum_chat_message_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_tools.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const double _hostWidth = 560;
const String _thread = 'Support team';

/// Long enough for the grow and the send and stop morph to end.
const Duration _settle = Duration(seconds: 1);

void _noop() {}

void _noopSend(String text) {}

void _noopRemove(StratumChatUpload upload) {}

const _done = StratumChatUpload(id: 'a', name: 'receipt.png');
const _busy = StratumChatUpload(id: 'b', name: 'photo.png', uploading: true);

/// The composer with the tools wired unless a callback is passed.
Widget _input({
  TextEditingController? controller,
  FocusNode? focusNode,
  String thread = _thread,
  List<StratumChatUpload> uploads = const [],
  Widget? above,
  String? placeholder,
  String? fieldLabel,
  String? errorText,
  String? attachFileLabel,
  String? takePhotoLabel,
  String? addMediaLabel,
  String? addEmojiLabel,
  String? sendLabel,
  String? stopLabel,
  String Function(String name)? removeUploadLabel,
  String Function(String name)? uploadingLabel,
  bool streaming = false,
  bool disabled = false,
  ValueChanged<String>? onSend = _noopSend,
  VoidCallback? onStopPressed = _noop,
  VoidCallback? onCancelled,
  ValueChanged<StratumChatUpload>? onUploadRemoved = _noopRemove,
  VoidCallback? onAttachFilePressed = _noop,
  VoidCallback? onTakePhotoPressed = _noop,
  VoidCallback? onAddMediaPressed = _noop,
  VoidCallback? onAddEmojiPressed = _noop,
  StratumChatMessageInputCustomStyle? customStyle,
}) => SizedBox(
  width: _hostWidth,
  child: StratumChatMessageInput(
    controller: controller,
    focusNode: focusNode,
    thread: thread,
    uploads: uploads,
    above: above,
    placeholder: placeholder,
    fieldLabel: fieldLabel,
    errorText: errorText,
    attachFileLabel: attachFileLabel,
    takePhotoLabel: takePhotoLabel,
    addMediaLabel: addMediaLabel,
    addEmojiLabel: addEmojiLabel,
    sendLabel: sendLabel,
    stopLabel: stopLabel,
    removeUploadLabel: removeUploadLabel,
    uploadingLabel: uploadingLabel,
    streaming: streaming,
    disabled: disabled,
    onSend: onSend,
    onStopPressed: onStopPressed,
    onCancelled: onCancelled,
    onUploadRemoved: onUploadRemoved,
    onAttachFilePressed: onAttachFilePressed,
    onTakePhotoPressed: onTakePhotoPressed,
    onAddMediaPressed: onAddMediaPressed,
    onAddEmojiPressed: onAddEmojiPressed,
    customStyle: customStyle,
  ),
);

/// [child] under a theme, a text direction, and the overlay an editable text
/// asks for.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Overlay.wrap(
    child: Align(alignment: Alignment.topCenter, child: child),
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
          child: Align(alignment: Alignment.topCenter, child: child),
        ),
      ),
    ),
  );
}

/// [child] in the language [code], with the built-in labels of that language.
Widget _inLocale(String code, Widget child) => Localizations(
  locale: Locale(code),
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// The WCAG contrast ratio of [a] on [b].
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

/// The ratio of [text] painted over [fill] over [page], as the eye sees it.
double _paintedRatio(Color text, Color fill, Color page) {
  final back = Color.alphaBlend(fill, page);
  return _contrast(Color.alphaBlend(text, back), back);
}

TextEditingController _controller([String text = '']) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

Finder get _subject => find.byType(StratumChatMessageInput);
Finder get _area => find.byType(StratumTextAreaEditor);
Finder get _editable =>
    find.descendant(of: _area, matching: find.byType(EditableText));

/// The one bordered box of the composer.
Finder get _box => find.byType(ContainerLayout).first;
Finder get _tools => find.byType(StratumChatTools);
Finder get _chips => find.byType(StratumImage);
final Finder _file = find.byIcon(PhosphorIconsRegular.paperclip);
final Finder _camera = find.byIcon(PhosphorIconsRegular.camera);
final Finder _media = find.byIcon(PhosphorIconsRegular.imageSquare);
final Finder _emoji = find.byIcon(PhosphorIconsRegular.smiley);
final Finder _send = find.byIcon(PhosphorIconsFill.paperPlaneRight);
final Finder _stop = find.byIcon(PhosphorIconsFill.stop);
final Finder _remove = find.byIcon(PhosphorIconsRegular.x);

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

/// Presses and releases Enter, with [modifier] held when it is given.
Future<void> _pressEnter(
  WidgetTester tester, {
  LogicalKeyboardKey? modifier,
  LogicalKeyboardKey key = LogicalKeyboardKey.enter,
}) async {
  if (modifier != null) await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyDownEvent(key);
  await tester.sendKeyUpEvent(key);
  if (modifier != null) await tester.sendKeyUpEvent(modifier);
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

/// The icon of the button that holds primary focus.
IconData? _focusedIcon() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context?.findAncestorWidgetOfExactType<StratumIconButton>()?.icon;
}

/// Whether the send button of the tools row can run.
bool _canSend(WidgetTester tester) {
  final button = tester.widget<StratumIconButton>(
    find.ancestor(of: _send, matching: find.byType(StratumIconButton)),
  );
  return !button.disabled;
}

/// The border color the field's box paints.
Color _borderColor(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is BoxDecoration && decoration.border is Border) {
      return (decoration.border! as Border).top.color;
    }
  }
  throw StateError('the field paints no border');
}

/// The fill the field's box paints.
Color _fillColor(WidgetTester tester) {
  Color? fill;
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is StyleDecoration && decoration.color != null) {
      fill = decoration.color;
    }
  }
  return fill!;
}

Color _iconColor(WidgetTester tester, Finder icon) =>
    tester.widget<Icon>(icon).color!;

/// One ring-like stroke the composer paints: its outer and inner edge and its
/// color, in the composer's own coordinates.
typedef _Stroke = ({RRect outer, RRect inner, Color color});

/// Every rounded stroke painted under the composer, in paint order; the last
/// is the focus ring, which paints over everything else.
List<_Stroke> _strokes(WidgetTester tester) {
  final strokes = <_Stroke>[];
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        strokes.add((
          outer: arguments[0] as RRect,
          inner: arguments[1] as RRect,
          color: (arguments[2] as Paint).color,
        ));
      }
      return true;
    }),
  );
  return strokes;
}

/// The focus ring the composer paints now.
_Stroke _ring(WidgetTester tester) => _strokes(tester).last;

/// A host that holds [initial] uploads and drops one when its remove runs.
class _StatefulUploads extends StatefulWidget {
  const new({required this.initial, required this.builder});

  final List<StratumChatUpload> initial;
  final Widget Function(
    List<StratumChatUpload> uploads,
    ValueChanged<StratumChatUpload> remove,
  )
  builder;

  @override
  State<_StatefulUploads> createState() => _StatefulUploadsState();
}

class _StatefulUploadsState extends State<_StatefulUploads> {
  late List<StratumChatUpload> _uploads = widget.initial;

  @override
  Widget build(BuildContext context) => widget.builder(
    _uploads,
    (upload) => setState(
      () => _uploads = [
        for (final other in _uploads)
          if (other.id != upload.id) other,
      ],
    ),
  );
}

void main() {
  group('StratumChatMessageInput states', () {
    testWidgets('screen reader: the message field node states it is '
        'enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input()));
      final field = find.byWidgetPredicate((widget) => widget is EditableText);
      expect(
        tester.getSemantics(field).flagsCollection.isEnabled,
        Tristate.isTrue,
      );
      handle.dispose();
    });

    testWidgets('an empty field shows the placeholder and a disabled send', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input()));
      expect(find.text('Send a message…'), findsOneWidget);
      expect(_canSend(tester), isFalse);
      await _type(tester, 'Hi');
      expect(find.text('Send a message…'), findsNothing);
    });

    testWidgets('one box holds the chips, the field, and the tools, with one '
        'border', (tester) async {
      await tester.pumpWidget(_host(_input(uploads: const [_done])));
      final box = tester.getRect(_box);
      for (final inside in [_chips, _area, _tools]) {
        expect(box.contains(tester.getTopLeft(inside)), isTrue);
        expect(
          box.contains(tester.getBottomRight(inside) - const Offset(1, 1)),
          isTrue,
        );
      }
      var borders = 0;
      for (final decorated in tester.widgetList<DecoratedBox>(
        find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
      )) {
        final decoration = decorated.decoration;
        if (decoration is BoxDecoration && decoration.border is Border) {
          if (tester.getSize(find.byWidget(decorated)).width >= box.width) {
            borders++;
          }
        }
      }
      expect(borders, 1);
    });

    testWidgets('the border stays inside the box, on a normal and an errored '
        'composer', (tester) async {
      for (final error in [null, 'Message too long']) {
        await tester.pumpWidget(_host(_input(errorText: error)));
        await tester.pumpAndSettle();
        final box = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _subject,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((decoration) => decoration.border is Border);
        expect(
          (box.border! as Border).top.strokeAlign,
          BorderSide.strokeAlignInside,
        );
      }
    });

    testWidgets('an error keeps the outlined fill', (tester) async {
      await tester.pumpWidget(_host(_input()));
      final normal = _fillColor(tester);
      await tester.pumpWidget(_host(_input(errorText: 'Message too long')));
      await tester.pumpAndSettle();
      expect(_fillColor(tester), isSameColorAs(normal));
    });

    testWidgets('the caret keeps the default 2 point width', (tester) async {
      await tester.pumpWidget(_host(_input()));
      expect(
        tester.state<EditableTextState>(_editable).renderEditable.cursorWidth,
        2,
      );
    });

    testWidgets('the field text is 16 px', (tester) async {
      await tester.pumpWidget(_host(_input(controller: _controller('Hi'))));
      expect(
        tester.widget<EditableText>(_editable).style.fontSize,
        inInclusiveRange(16, 17),
      );
    });

    testWidgets('a hovered field draws a different border than a normal one', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input()));
      final normal = _borderColor(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(_editable));
      await tester.pumpAndSettle();
      expect(_borderColor(tester), isNot(isSameColorAs(normal)));
      await mouse.removePointer();
    });

    testWidgets('a focused field draws a different border than a normal one', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input()));
      final normal = _borderColor(tester);
      await tester.showKeyboard(_editable);
      await tester.pumpAndSettle();
      expect(_borderColor(tester), isNot(isSameColorAs(normal)));
    });

    testWidgets('a disabled composer draws the disabled fill and takes no '
        'focus or typing', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(_host(_input(controller: controller)));
      final normal = _fillColor(tester);
      await tester.pumpWidget(
        _host(_input(controller: controller, disabled: true)),
      );
      await tester.pumpAndSettle();
      expect(_fillColor(tester), isNot(isSameColorAs(normal)));
      await tester.tap(_editable, warnIfMissed: false);
      await tester.pump();
      expect(_focusIn(tester, _editable), isFalse);
      expect(_canSend(tester), isFalse);
    });

    testWidgets('a disabled composer runs no tool and shows no chip remove', (
      tester,
    ) async {
      var presses = 0;
      void press() => presses++;
      await tester.pumpWidget(
        _host(
          _input(
            controller: _controller('Hello'),
            uploads: const [_done],
            disabled: true,
            onSend: (_) => presses++,
            onAttachFilePressed: press,
          ),
        ),
      );
      await tester.tap(_file, warnIfMissed: false);
      await tester.tap(_send, warnIfMissed: false);
      expect(presses, 0);
      expect(_remove, findsNothing);
    });

    testWidgets('an error shows its text with a glyph under the field and a '
        'negative border', (tester) async {
      await tester.pumpWidget(_host(_input()));
      final normal = _borderColor(tester);
      await tester.pumpWidget(_host(_input(errorText: 'Message too long')));
      await tester.pumpAndSettle();
      final text = find.text('Message too long');
      expect(text, findsOneWidget);
      expect(find.text('⚠'), findsOneWidget);
      expect(
        tester.getTopLeft(text).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(_editable).dy),
      );
      expect(_borderColor(tester), isNot(isSameColorAs(normal)));
    });

    testWidgets('placeholder replaces the built-in placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input(placeholder: 'Say hello')));
      expect(find.text('Say hello'), findsOneWidget);
      expect(find.text('Send a message…'), findsNothing);
    });

    testWidgets('the wording reads in Thai', (tester) async {
      final th = builtInLabelsFor(const Locale('th'));
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_inLocale('th', _input())));
      expect(find.text(th.messagePlaceholder), findsOneWidget);
      expect(
        find.bySemanticsLabel(th.messageFieldLabel(_thread)),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('each label prop replaces its built-in name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _input(
            controller: _controller('Hi'),
            uploads: const [_done, _busy],
            attachFileLabel: 'A1',
            takePhotoLabel: 'A2',
            addMediaLabel: 'A3',
            addEmojiLabel: 'A4',
            sendLabel: 'A5',
            removeUploadLabel: (name) => 'Drop $name',
            uploadingLabel: (name) => '$name is on its way',
          ),
        ),
      );
      for (final label in [
        'A1',
        'A2',
        'A3',
        'A4',
        'A5',
        'Drop receipt.png',
        'photo.png is on its way',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      await tester.pumpWidget(_host(_input(streaming: true, stopLabel: 'A6')));
      await tester.pump(_settle);
      expect(find.bySemanticsLabel('A6'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the tool and chip names read in Thai', (tester) async {
      final th = builtInLabelsFor(const Locale('th'));
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_inLocale('th', _input(uploads: const [_done]))),
      );
      expect(find.bySemanticsLabel(th.attachFileLabel), findsOneWidget);
      expect(
        find.bySemanticsLabel(th.removeItemLabel('receipt.png')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('fieldLabel replaces the built-in field name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(fieldLabel: 'Write to Support')));
      expect(find.bySemanticsLabel('Write to Support'), findsOneWidget);
      expect(find.bySemanticsLabel('Message $_thread'), findsNothing);
      handle.dispose();
    });
  });

  group('StratumChatMessageInput when to send', () {
    testWidgets('send enables for non-blank text and stays off for blank '
        'text', (tester) async {
      await tester.pumpWidget(_host(_input()));
      expect(_canSend(tester), isFalse);
      await _type(tester, '   \n ');
      expect(_canSend(tester), isFalse);
      await _type(tester, 'Hello');
      expect(_canSend(tester), isTrue);
    });

    testWidgets('an empty composer draws the send glyph in the tertiary icon '
        'color and a sendable one in the brand color', (tester) async {
      await tester.pumpWidget(_host(_input()));
      final icons = fakeTheme.color.icon;
      expect(_iconColor(tester, _send), isSameColorAs(icons.defaults.tertiary));
      await _type(tester, 'Hello');
      expect(_iconColor(tester, _send), isSameColorAs(icons.color.brand));
      await _type(tester, '   ');
      expect(_iconColor(tester, _send), isSameColorAs(icons.defaults.tertiary));
    });

    testWidgets('blank text with one finished attachment enables send', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input(uploads: const [_done])));
      expect(_canSend(tester), isTrue);
    });

    testWidgets('an uploading chip keeps send off even with text, until it '
        'ends or is removed', (tester) async {
      final controller = _controller('Hello');
      await tester.pumpWidget(
        _host(_input(controller: controller, uploads: const [_done, _busy])),
      );
      expect(_canSend(tester), isFalse);
      await tester.pumpWidget(
        _host(_input(controller: controller, uploads: const [_done])),
      );
      expect(_canSend(tester), isTrue);
      await tester.pumpWidget(
        _host(
          _input(
            controller: controller,
            uploads: [_done, _busy.copyWith(uploading: false)],
          ),
        ),
      );
      expect(_canSend(tester), isTrue);
    });

    testWidgets('tapping the remove of the uploading chip drops it and lets '
        'send run again', (tester) async {
      final controller = _controller('Hello');
      final sent = <String>[];
      await tester.pumpWidget(
        _host(
          _StatefulUploads(
            initial: const [_done, _busy],
            builder: (uploads, remove) => _input(
              controller: controller,
              uploads: uploads,
              onUploadRemoved: remove,
              onSend: sent.add,
            ),
          ),
        ),
      );
      expect(_chips, findsNWidgets(2));
      expect(_canSend(tester), isFalse);
      await tester.tap(_remove.last);
      await tester.pump();
      expect(_chips, findsOneWidget);
      expect(find.text('receipt.png'), findsOneWidget);
      expect(find.text('photo.png'), findsNothing);
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
      expect(_canSend(tester), isTrue);
      await tester.tap(_send);
      expect(sent, ['Hello']);
    });

    testWidgets('send with no onSend stays disabled', (tester) async {
      await tester.pumpWidget(
        _host(_input(controller: _controller('Hello'), onSend: null)),
      );
      expect(_canSend(tester), isFalse);
    });

    testWidgets('tapping send passes the typed text, clears the field, and '
        'keeps focus in it', (tester) async {
      final sent = <String>[];
      final controller = _controller();
      await tester.pumpWidget(
        _host(_input(controller: controller, onSend: sent.add)),
      );
      await _type(tester, 'Hello there');
      await tester.tap(_send);
      await tester.pump();
      expect(sent, ['Hello there']);
      expect(controller.text, isEmpty);
      expect(_focusIn(tester, _editable), isTrue);
    });

    testWidgets('a finished attachment alone sends an empty text', (
      tester,
    ) async {
      final sent = <String>[];
      await tester.pumpWidget(
        _host(_input(uploads: const [_done], onSend: sent.add)),
      );
      await tester.tap(_send);
      expect(sent, ['']);
    });

    testWidgets('streaming swaps send for stop, which calls onStopPressed', (
      tester,
    ) async {
      var stops = 0;
      await tester.pumpWidget(
        _host(_input(streaming: true, onStopPressed: () => stops++)),
      );
      await tester.pump(_settle);
      expect(_stop, findsOneWidget);
      expect(_send, findsNothing);
      await tester.tap(_stop);
      expect(stops, 1);
    });

    testWidgets('each tool fires its own callback and a missing callback '
        'hides its tool', (tester) async {
      final fired = <String>[];
      await tester.pumpWidget(
        _host(
          _input(
            onAttachFilePressed: () => fired.add('file'),
            onTakePhotoPressed: () => fired.add('camera'),
            onAddMediaPressed: null,
            onAddEmojiPressed: () => fired.add('emoji'),
          ),
        ),
      );
      expect(_media, findsNothing);
      for (final icon in [_file, _camera, _emoji]) {
        await tester.tap(icon);
      }
      expect(fired, ['file', 'camera', 'emoji']);
    });
  });

  group('StratumChatMessageInput keyboard', () {
    testWidgets('Enter on a hardware keyboard sends, clears the field, and '
        'keeps focus', (tester) async {
      final sent = <String>[];
      final controller = _controller();
      await tester.pumpWidget(
        _keyboardHost(_input(controller: controller, onSend: sent.add)),
      );
      await _type(tester, 'Hello');
      await _pressEnter(tester);
      expect(sent, ['Hello']);
      expect(controller.text, isEmpty);
      expect(_focusIn(tester, _editable), isTrue);
      await _type(tester, 'Next');
      await _pressEnter(tester);
      expect(sent, ['Hello', 'Next']);
    });

    testWidgets('the numeric keypad Enter sends too', (tester) async {
      final sent = <String>[];
      await tester.pumpWidget(_keyboardHost(_input(onSend: sent.add)));
      await _type(tester, 'Hello');
      await _pressEnter(tester, key: LogicalKeyboardKey.numpadEnter);
      expect(sent, ['Hello']);
    });

    testWidgets('Shift with Enter adds a line and sends nothing', (
      tester,
    ) async {
      final sent = <String>[];
      final controller = _controller();
      await tester.pumpWidget(
        _keyboardHost(_input(controller: controller, onSend: sent.add)),
      );
      await _type(tester, 'one');
      await _pressEnter(tester, modifier: LogicalKeyboardKey.shift);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'one\n',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      await tester.pump();
      expect(controller.text, 'one\n');
      expect(sent, isEmpty);
    });

    testWidgets('a touch keyboard Enter arrives as text input, adds a line, '
        'and sends nothing', (tester) async {
      final sent = <String>[];
      final controller = _controller();
      await tester.pumpWidget(
        _keyboardHost(_input(controller: controller, onSend: sent.add)),
      );
      await _type(tester, 'one');
      expect(
        tester.widget<EditableText>(_editable).textInputAction,
        TextInputAction.newline,
      );
      await tester.testTextInput.receiveAction(TextInputAction.newline);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'one\n',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      await tester.pump();
      expect(controller.text, 'one\n');
      expect(sent, isEmpty);
    });

    testWidgets('Enter on a blank field sends nothing and adds no line', (
      tester,
    ) async {
      final sent = <String>[];
      await tester.pumpWidget(_keyboardHost(_input(onSend: sent.add)));
      await tester.showKeyboard(_editable);
      await _pressEnter(tester);
      expect(sent, isEmpty);
    });

    testWidgets('Enter while a file uploads or a response streams sends '
        'nothing', (tester) async {
      final sent = <String>[];
      final controller = _controller('Hello');
      await tester.pumpWidget(
        _keyboardHost(
          _input(
            controller: controller,
            uploads: const [_busy],
            onSend: sent.add,
          ),
        ),
      );
      await tester.showKeyboard(_editable);
      await _pressEnter(tester);
      await tester.pumpWidget(
        _keyboardHost(
          _input(controller: controller, streaming: true, onSend: sent.add),
        ),
      );
      await tester.showKeyboard(_editable);
      await _pressEnter(tester);
      expect(sent, isEmpty);
      expect(controller.text, 'Hello');
    });

    testWidgets('Enter while the input method composes text is left to it', (
      tester,
    ) async {
      final sent = <String>[];
      await tester.pumpWidget(_keyboardHost(_input(onSend: sent.add)));
      await tester.showKeyboard(_editable);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'ก',
          selection: TextSelection.collapsed(offset: 1),
          composing: TextRange(start: 0, end: 1),
        ),
      );
      await tester.pump();
      await _pressEnter(tester);
      expect(sent, isEmpty);
    });

    testWidgets('Esc calls onCancelled, and does nothing when it is not '
        'set', (tester) async {
      var cancelled = 0;
      await tester.pumpWidget(
        _keyboardHost(_input(onCancelled: () => cancelled++)),
      );
      await tester.showKeyboard(_editable);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(cancelled, 1);
      await tester.pumpWidget(_keyboardHost(_input()));
      await tester.showKeyboard(_editable);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(cancelled, 1);
    });

    testWidgets('a supplied focus node keeps its focus across a send', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _keyboardHost(_input(focusNode: focusNode, onSend: _noopSend)),
      );
      await _type(tester, 'Hello');
      expect(focusNode.hasPrimaryFocus, isTrue);
      await _pressEnter(tester);
      expect(focusNode.hasPrimaryFocus, isTrue);
    });
  });

  group('StratumChatMessageInput growth', () {
    testWidgets('the field grows line by line up to five, then scrolls '
        'inside', (tester) async {
      await tester.pumpWidget(_host(_input()));
      await tester.pumpAndSettle();
      final heights = <double>[];
      for (final lines in [1, 2, 5, 6, 12]) {
        await _type(tester, List.generate(lines, (i) => 'line $i').join('\n'));
        await tester.pumpAndSettle();
        heights.add(_areaHeight(tester));
      }
      expect(heights[1], greaterThan(heights[0]));
      expect(heights[2], greaterThan(heights[1]));
      expect(heights[3], heights[2]);
      expect(heights[4], heights[2]);
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: _editable, matching: find.byType(Scrollable)),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('flipping reduced motion while typing keeps focus and text', (
      tester,
    ) async {
      final controller = _controller();
      Widget host({required bool reduced}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: _host(
          _input(controller: controller),
          theme: defaultThemeSet.light,
        ),
      );
      await tester.pumpWidget(host(reduced: false));
      await _type(tester, 'Hello');
      final editor = tester.state(_area);
      await tester.pumpWidget(host(reduced: true));
      await tester.pump();
      expect(controller.text, 'Hello');
      expect(_focusIn(tester, _editable), isTrue);
      expect(tester.state(_area), same(editor));
      await tester.pumpWidget(host(reduced: false));
      await tester.pump();
      expect(_focusIn(tester, _editable), isTrue);
      expect(tester.state(_area), same(editor));
    });

    testWidgets('the grown field pushes the tools down and not the width', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input()));
      final tools = tester.getTopLeft(_tools).dy;
      final width = tester.getSize(_box).width;
      await _type(tester, 'a\nb\nc');
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_tools).dy, greaterThan(tools));
      expect(tester.getSize(_box).width, width);
    });
  });

  group('StratumChatMessageInput attachments', () {
    testWidgets('each chip names its file and an uploading chip shows a '
        'spinner, a finished one none', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(uploads: const [_done, _busy])));
      expect(_chips, findsNWidgets(2));
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      expect(
        find.descendant(
          of: _chips.last,
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('receipt.png'), findsOneWidget);
      expect(find.bySemanticsLabel('photo.png, Loading'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('each chip is a 100 px square', (tester) async {
      await tester.pumpWidget(_host(_input(uploads: const [_done, _busy])));
      for (final index in [0, 1]) {
        expect(tester.getSize(_chips.at(index)), const Size.square(100));
      }
    });

    testWidgets('the remove of a chip says what it removes and passes that '
        'upload', (tester) async {
      final handle = tester.ensureSemantics();
      final removed = <StratumChatUpload>[];
      await tester.pumpWidget(
        _host(
          _input(uploads: const [_done, _busy], onUploadRemoved: removed.add),
        ),
      );
      expect(find.bySemanticsLabel('Remove receipt.png'), findsOneWidget);
      expect(find.bySemanticsLabel('Remove photo.png'), findsOneWidget);
      await tester.tap(_remove.last);
      expect(removed, [_busy]);
      handle.dispose();
    });

    testWidgets('no onUploadRemoved shows no remove, so no control is dead', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_input(uploads: const [_done], onUploadRemoved: null)),
      );
      expect(_remove, findsNothing);
    });

    testWidgets('no uploads draws no chip row', (tester) async {
      await tester.pumpWidget(_host(_input()));
      expect(_chips, findsNothing);
    });

    testWidgets('the above slot draws over the chips and the field', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _input(
            uploads: const [_done],
            above: const SizedBox(key: Key('above'), height: 20),
          ),
        ),
      );
      final above = tester.getBottomLeft(find.byKey(const Key('above'))).dy;
      expect(tester.getTopLeft(_chips).dy, greaterThanOrEqualTo(above));
      expect(tester.getTopLeft(_area).dy, greaterThanOrEqualTo(above));
    });

    testWidgets('the chip row scrolls sideways when the chips outgrow the '
        'width', (tester) async {
      final uploads = [
        for (var i = 0; i < 8; i++) StratumChatUpload(id: '$i', name: 'f$i'),
      ];
      await tester.pumpWidget(_host(_input(uploads: uploads)));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, _hostWidth);
    });
  });

  group('StratumChatMessageInput layout as Figma draws it', () {
    const uploads = [
      _done,
      StratumChatUpload(id: 'c', name: 'menu.png'),
      StratumChatUpload(id: 'd', name: 'plan.png'),
    ];

    /// The composer 340 px wide, the width Figma draws it at.
    Future<void> pumpFigmaWidth(
      WidgetTester tester, {
      List<StratumChatUpload> uploads = const [],
    }) => tester.pumpWidget(
      _host(SizedBox(width: 340, child: _input(uploads: uploads))),
    );

    Rect rectOf(WidgetTester tester, Finder finder) => tester.getRect(finder);

    Finder button(Finder icon) =>
        find.ancestor(of: icon, matching: find.byType(StratumIconButton));

    testWidgets('frame padding: the field and the tools fill the box to its '
        'edge, and the border takes no room', (tester) async {
      await pumpFigmaWidth(tester);
      final box = rectOf(tester, _box);
      expect(rectOf(tester, _area).topLeft, box.topLeft);
      expect(rectOf(tester, _area).width, box.width);
      expect(rectOf(tester, _tools).left, box.left);
      expect(rectOf(tester, _tools).right, box.right);
      expect(rectOf(tester, _tools).bottom, box.bottom);
    });

    testWidgets('border: the 1 px border is drawn on the edge of the box', (
      tester,
    ) async {
      await pumpFigmaWidth(tester);
      final box = rectOf(tester, _box);
      final bordered = <Rect>[];
      for (final decorated in tester.widgetList<DecoratedBox>(
        find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
      )) {
        final decoration = decorated.decoration;
        if (decoration is BoxDecoration && decoration.border is Border) {
          expect((decoration.border! as Border).top.width, 1);
          bordered.add(rectOf(tester, find.byWidget(decorated)));
        }
      }
      expect(bordered, [box]);
    });

    testWidgets('order: the field sits over the tools and the tools over the '
        'attachments', (tester) async {
      await pumpFigmaWidth(tester, uploads: uploads);
      final field = rectOf(tester, _area);
      final tools = rectOf(tester, _tools);
      final chips = rectOf(tester, _chips.first);
      expect(field.bottom, tools.top);
      expect(tools.bottom, lessThan(chips.top));
    });

    testWidgets('attachments row: 8 over, 12 at the sides, 10 under, and 8 '
        'between the tiles', (tester) async {
      await pumpFigmaWidth(tester, uploads: uploads);
      final box = rectOf(tester, _box);
      final tools = rectOf(tester, _tools);
      final first = rectOf(tester, _chips.first);
      final second = rectOf(tester, _chips.at(1));
      final last = rectOf(tester, _chips.last);
      expect(first.top - tools.bottom, 8);
      expect(first.left - box.left, 12);
      expect(second.left - first.right, 8);
      expect(box.right - last.right, 12);
      expect(box.bottom - last.bottom, 10);
    });

    testWidgets('editor text: with one line the editor is 40 tall and the line '
        'sits centered under the 6 px top padding, 16 in from the side', (
      tester,
    ) async {
      await pumpFigmaWidth(tester);
      final box = rectOf(tester, _box);
      final line = tester.getSize(_editable).height;
      final top = 6 + (34 - line) / 2;
      final hint = tester.getTopLeft(find.text('Send a message…'));
      expect(hint - box.topLeft, Offset(16, top));
      expect(tester.getTopLeft(_editable) - box.topLeft, Offset(16, top));
      expect(top, greaterThan(6));
      expect(_areaHeight(tester), 40);
    });

    testWidgets('editor text: three lines grow the editor and the first line '
        'sits 6 down from the top', (tester) async {
      await pumpFigmaWidth(tester);
      await _type(tester, 'one\ntwo\nthree');
      await tester.pump(_settle);
      final box = rectOf(tester, _box);
      expect(tester.getTopLeft(_editable) - box.topLeft, const Offset(16, 6));
      expect(_areaHeight(tester), greaterThan(40));
    });

    testWidgets('editor text: at text scale 2 nothing clips', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(SizedBox(width: 340, child: _input())),
        ),
      );
      await tester.pump(_settle);
      expect(tester.takeException(), isNull);
      final editable = tester.getRect(_editable);
      final area = tester.getRect(_area);
      expect(area.top, lessThanOrEqualTo(editable.top));
      expect(area.bottom, greaterThanOrEqualTo(editable.bottom));
    });

    testWidgets('tools row: 8 in at the start and 4 in at the end', (
      tester,
    ) async {
      await pumpFigmaWidth(tester);
      final box = rectOf(tester, _box);
      expect(rectOf(tester, button(_file)).left - box.left, 8);
      expect(box.right - rectOf(tester, button(_send)).right, 4);
    });

    testWidgets('height: three attachments at 340 wide make 206, none make '
        '88', (tester) async {
      await pumpFigmaWidth(tester, uploads: uploads);
      expect(tester.getSize(_subject), const Size(340, 206));
      expect(tester.takeException(), isNull);
      await pumpFigmaWidth(tester);
      expect(tester.getSize(_subject), const Size(340, 88));
    });
  });

  group('StratumChatMessageInput focus ring as Figma draws it', () {
    Future<void> pumpFigmaWidth(WidgetTester tester) => tester.pumpWidget(
      _host(SizedBox(width: 340, child: _input(uploads: const [_done]))),
    );

    testWidgets('focused: a 2 px ring in the normal border color sits on the '
        'inside edge of the box', (tester) async {
      await pumpFigmaWidth(tester);
      await tester.showKeyboard(_editable);
      await tester.pumpAndSettle();
      final ring = _ring(tester);
      final box = Offset.zero & tester.getSize(_box);
      final theme = StratumTheme.of(tester.element(_subject));
      expect(ring.outer.outerRect, box);
      expect(ring.inner.outerRect, box.deflate(2));
      expect(ring.color, isSameColorAs(theme.color.border.defaults.normal));
    });

    testWidgets('idle: the box paints no ring', (tester) async {
      await pumpFigmaWidth(tester);
      await tester.pumpAndSettle();
      expect(_ring(tester).color.a, 0);
    });

    testWidgets('hovered: the box paints no ring', (tester) async {
      await pumpFigmaWidth(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(_editable));
      await tester.pumpAndSettle();
      expect(_ring(tester).color.a, 0);
      await mouse.removePointer();
    });

    // The Figma look: the ring is border.default.normal, a low-contrast ink,
    // and no code makes it stronger or weaker; the ratios are what the two
    // themes draw today, under the 3:1 of non-text contrast.
    for (final (name, dark, recorded) in [
      ('light', false, 1.25),
      ('dark', true, 1.32),
    ]) {
      testWidgets('focused: the Figma look of the ring, the normal border '
          'color on the input fill, keeps its recorded $recorded:1 in the '
          '$name theme, under the 3:1 of non-text contrast', (tester) async {
        await tester.pumpWidget(
          _namedThemeHost(SizedBox(width: 340, child: _input()), name),
        );
        await tester.showKeyboard(_editable);
        await tester.pumpAndSettle();
        final theme = defaultThemeSet.pick(dark: dark, highContrast: false);
        final fill = Color.alphaBlend(
          theme.color.background.control.inputOutlined,
          theme.color.background.defaults.normal,
        );
        final ratio = _contrast(
          Color.alphaBlend(_ring(tester).color, fill),
          fill,
        );
        expect(ratio, closeTo(recorded, 0.01));
        expect(ratio, lessThan(3));
      });
    }
  });

  group('StratumChatMessageInput right to left', () {
    testWidgets('the chips start at the end edge and the tools mirror', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _input(
            controller: _controller('Hello'),
            uploads: const [_done, _busy],
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(_chips.first).dx,
        greaterThan(tester.getCenter(_chips.last).dx),
      );
      expect(
        tester.getCenter(_file).dx,
        greaterThan(tester.getCenter(_send).dx),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumChatMessageInput custom style', () {
    testWidgets('custom style: its tool colors show on the tools row and the '
        'chip side keeps the theme size', (tester) async {
      await tester.pumpWidget(_host(_input(uploads: const [_done])));
      final themedTool = _iconColor(tester, _file);
      final themedSide = tester.getSize(_chips).width;
      const own = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          _input(
            uploads: const [_done],
            customStyle: const StratumChatMessageInputCustomStyle(
              tools: StratumChatToolsCustomStyle(toolColor: own),
            ),
          ),
        ),
      );
      expect(_iconColor(tester, _file), own);
      expect(_iconColor(tester, _file), isNot(isSameColorAs(themedTool)));
      expect(tester.getSize(_chips).width, themedSide);
    });

    testWidgets('custom style: its chip side sets the chip size and the tools '
        'keep the theme color', (tester) async {
      await tester.pumpWidget(_host(_input(uploads: const [_done])));
      final themedTool = _iconColor(tester, _file);
      await tester.pumpWidget(
        _host(
          _input(
            uploads: const [_done],
            customStyle: const StratumChatMessageInputCustomStyle(chipSide: 64),
          ),
        ),
      );
      expect(tester.getSize(_chips), const Size.square(64));
      expect(_iconColor(tester, _file), isSameColorAs(themedTool));
    });
  });

  group('StratumChatMessageInput accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      for (final input in [
        _input(),
        _input(controller: _controller('Hello'), uploads: const [_done]),
        _input(errorText: 'Message too long'),
        _input(disabled: true),
        _input(streaming: true),
      ]) {
        await tester.pumpWidget(
          _host(
            ColoredBox(
              color: fakeTheme.color.background.defaults.normal,
              child: input,
            ),
          ),
        );
        await tester.pump(_settle);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab moves from the field to the tools, '
        'then to the chips', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(
          _input(controller: _controller('Hello'), uploads: const [_done]),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusIn(tester, _area), isTrue);
      for (final icon in [
        PhosphorIconsRegular.paperclip,
        PhosphorIconsRegular.camera,
        PhosphorIconsRegular.imageSquare,
        PhosphorIconsRegular.smiley,
        PhosphorIconsFill.paperPlaneRight,
        PhosphorIconsRegular.x,
      ]) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusedIcon(), icon);
      }
    });

    testWidgets('keyboard and focus: the focused field draws a ring the idle '
        'one does not', (tester) async {
      await tester.pumpWidget(_keyboardHost(_input()));
      final idle = _borderColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_borderColor(tester), isNot(isSameColorAs(idle)));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion the field '
          '${reduced ? 'is at' : 'still moves to'} its settled height one '
          'frame after a typed line', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: _host(_input(), theme: defaultThemeSet.light),
          ),
        );
        await tester.pumpAndSettle();
        await _type(tester, 'a\nb\nc\nd');
        final next = tester.getSize(_subject).height;
        await tester.pumpAndSettle();
        final settled = tester.getSize(_subject).height;
        if (reduced) {
          expect(next, settled);
        } else {
          expect(next, isNot(settled));
        }
      });
    }

    testWidgets('text scale: at twice the text size the field grows to five '
        'scaled lines, then scrolls', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(SingleChildScrollView(child: _input())),
        ),
      );
      await tester.pumpAndSettle();
      final heights = <double>[];
      for (final lines in [1, 3, 5, 12]) {
        await _type(tester, List.generate(lines, (i) => 'line $i').join('\n'));
        await tester.pumpAndSettle();
        heights.add(_areaHeight(tester));
      }
      final lineHeight = tester
          .state<EditableTextState>(_editable)
          .renderEditable
          .preferredLineHeight;
      expect(heights[1], greaterThan(heights[0]));
      expect(heights[2], greaterThan(heights[1]));
      expect(heights[3], heights[2]);
      expect(heights[2], greaterThanOrEqualTo(5 * lineHeight));
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: _editable, matching: find.byType(Scrollable)),
      );
      expect(scroll.position.maxScrollExtent, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('text scale: twice the text size shows no overflow and the '
        'field still stops at five lines', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            SingleChildScrollView(
              child: _input(
                uploads: const [_done, _busy],
                errorText: 'A long error that wraps onto several lines',
              ),
            ),
          ),
        ),
      );
      await _type(tester, List.generate(12, (i) => 'line $i').join('\n'));
      await tester.pump(_settle);
      final capped = _areaHeight(tester);
      await _type(tester, List.generate(40, (i) => 'line $i').join('\n'));
      await tester.pump(_settle);
      expect(tester.takeException(), isNull);
      expect(_areaHeight(tester), capped);
    });

    testWidgets('target size: every control meets the platform target size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_input(controller: _controller('Hello'), uploads: const [_done])),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('target size: on $platform the remove of a chip is at '
          'least 44 by 44', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(_host(_input(uploads: const [_done])));
        final size = tester.getSize(
          find.ancestor(of: _remove, matching: find.byType(StratumIconButton)),
        );
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      });
    }

    testWidgets('screen reader: the field is a multiline text field named by '
        'the thread', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input()));
      expect(
        tester.getSemantics(_editable),
        matchesSemantics(
          label: 'Message $_thread',
          hint: 'Send a message…',
          isTextField: true,
          isMultiline: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the error text is announced when it appears', (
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
      await tester.pumpWidget(_host(_input()));
      await tester.pumpWidget(_host(_input(errorText: 'Message too long')));
      await tester.pump();
      expect(announced, ['Message too long']);
      handle.dispose();
    });

    testWidgets('screen reader: each chip is an image named by its file and '
        'its remove is a button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(uploads: const [_done])));
      expect(
        tester.getSemantics(find.bySemanticsLabel('receipt.png')),
        matchesSemantics(label: 'receipt.png', isImage: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Remove receipt.png')),
        matchesSemantics(
          label: 'Remove receipt.png',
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
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        await tester.pumpWidget(
          _namedThemeHost(
            _input(controller: _controller('Hello'), uploads: const [_done]),
            name,
          ),
        );
        await tester.pumpAndSettle();
        final result = await textContrastGuideline.evaluate(tester);
        expect(result.passed, isTrue, reason: '$name: ${result.reason}');
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: the painted placeholder, typed '
        'text, and error text read at 4.5 to 1 in every bundled theme but the '
        'placeholder of the light one, which keeps the design color', (
      tester,
    ) async {
      // The text-contrast guideline skips text-field nodes, so the colors the
      // field paints are read from the painted text itself.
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
        final fill = theme.color.background.control.inputOutlined;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_namedThemeHost(_input(), name));
        await tester.pumpAndSettle();
        final placeholder = tester
            .widget<Text>(find.text('Send a message…'))
            .style!
            .color!;
        expect(
          placeholder,
          isSameColorAs(theme.color.text.defaults.secondary),
          reason: '$name placeholder color',
        );
        if (name != 'light') {
          expect(
            _paintedRatio(placeholder, fill, page),
            greaterThanOrEqualTo(4.5),
            reason: '$name placeholder',
          );
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _namedThemeHost(_input(controller: _controller('Hello')), name),
        );
        await tester.pumpAndSettle();
        final typed = tester.widget<EditableText>(_editable).style.color!;
        expect(
          _paintedRatio(typed, fill, page),
          greaterThanOrEqualTo(4.5),
          reason: '$name typed text',
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _namedThemeHost(_input(errorText: 'Message too long'), name),
        );
        await tester.pumpAndSettle();
        final error = tester
            .widget<Text>(find.text('Message too long'))
            .style!
            .color!;
        expect(
          _paintedRatio(error, const Color(0x00000000), page),
          greaterThanOrEqualTo(4.5),
          reason: '$name error text',
        );
      }
    });

    testWidgets('color-only meaning: the error look shows its text and a '
        'glyph, and an uploading chip a spinner, under high contrast', (
      tester,
    ) async {
      await tester.pumpWidget(
        _namedThemeHost(
          _input(uploads: const [_busy], errorText: 'Message too long'),
          'highContrastLight',
        ),
      );
      expect(find.text('Message too long'), findsOneWidget);
      expect(find.text('⚠'), findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    });

    testWidgets('pointer and drag: every action completes by a tap', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        _host(
          _input(
            controller: _controller('Hello'),
            uploads: const [_done],
            onSend: (text) => calls.add('send $text'),
            onAttachFilePressed: () => calls.add('file'),
            onTakePhotoPressed: () => calls.add('camera'),
            onAddMediaPressed: () => calls.add('media'),
            onAddEmojiPressed: () => calls.add('emoji'),
            onUploadRemoved: (upload) => calls.add('remove ${upload.name}'),
          ),
        ),
      );
      for (final target in [_file, _camera, _media, _emoji, _remove, _send]) {
        await tester.tap(target);
      }
      expect(calls, [
        'file',
        'camera',
        'media',
        'emoji',
        'remove receipt.png',
        'send Hello',
      ]);
    });

    testWidgets('mouse cursor: the field shows the text cursor, the controls '
        'the clickable one, and a disabled composer none of its own', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _input(controller: _controller('Hello'), uploads: const [_done]),
          ),
        ),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_editable)),
        SystemMouseCursors.text,
      );
      final clickable = WidgetStateMouseCursor.adaptiveClickable.resolve({});
      for (final icon in [_file, _remove, _send]) {
        expect(await cursorAt(tester, tester.getCenter(icon)), clickable);
      }
      await tester.pumpWidget(
        _host(withCursorSentinel(_input(disabled: true))),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_editable)),
        sentinelCursor,
      );
    });

    testWidgets('theme look: the placeholder color follows the theme', (
      tester,
    ) async {
      Color placeholder() =>
          tester.widget<Text>(find.text('Send a message…')).style!.color!;
      await tester.pumpWidget(_host(_input(), theme: defaultThemeSet.light));
      final light = placeholder();
      await tester.pumpWidget(_host(_input(), theme: defaultThemeSet.dark));
      expect(placeholder(), isNot(isSameColorAs(light)));
    });
  });

  testWidgets('the row of chips draws a scrollbar on desktop once it is wider '
      'than the composer', (tester) async {
    await tester.pumpWidget(
      Theme(
        data: ThemeData(platform: defaultTargetPlatform),
        child: _host(
          _input(
            uploads: [
              for (var i = 0; i < 20; i++)
                StratumChatUpload(id: '$i', name: 'photo$i.png'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.ancestor(of: _chips.first, matching: find.byType(StratumScrollbar)),
      findsOneWidget,
    );
  }, variant: TargetPlatformVariant.desktop());

  for (final look in StratumScrollbarLook.values) {
    testWidgets('the shown ${look.name} scrollbar lies below the chips', (
      tester,
    ) async {
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: defaultTargetPlatform),
          child: _host(
            StratumComponentDefaults(
              styles: const {},
              parts: {
                StratumScrollbar: StratumScrollbarStyle(
                  look: look,
                  visibility: StratumScrollbarVisibility.always,
                ),
              },
              child: _input(
                uploads: [
                  for (var i = 0; i < 20; i++)
                    StratumChatUpload(id: '$i', name: 'photo$i.png'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bar = tester.getRect(
        find.ancestor(
          of: _chips.first,
          matching: find.byType(StratumScrollbar),
        ),
      );
      expect(
        tester.getRect(_chips.first).bottom,
        lessThanOrEqualTo(
          bar.bottom - StratumScrollbarMetrics.of(look).barThickness,
        ),
      );
    }, variant: TargetPlatformVariant.desktop());
  }
}
