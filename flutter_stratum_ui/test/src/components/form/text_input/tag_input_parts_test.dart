import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, defaultTargetPlatform;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTarget, FieldTargetHost, RenderFieldTarget, fieldTargetExtent;
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input_look.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_rows.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../common/fakes/shortcut_keys.dart';

const _label = 'Emails';
const _requiredMark = '\u2731';

Finder get _input => find.descendant(
  of: find.byType(StratumTagInput),
  matching: find.byType(EditableText),
);

Finder get _spinner => find.byType(StratumSpinnerIndeterminate);

Finder get _caps => find.byType(StratumShortcutGroup);

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

/// A field whose app keeps the list it is handed, as an app does, and whose
/// loading the test turns on and off.
class _Holder extends StatefulWidget {
  const new({
    this.initial = const [],
    this.loading = false,
    this.loadingLabel,
    this.size,
    this.onChanged,
  });

  final List<String> initial;
  final bool loading;
  final String? loadingLabel;
  final WidgetSize? size;
  final ValueChanged<List<String>>? onChanged;

  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  late List<String> _value = widget.initial;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: StratumTagInput(
      label: _label,
      loading: widget.loading,
      loadingLabel: widget.loadingLabel,
      size: widget.size,
      value: _value,
      onChanged: (next) {
        widget.onChanged?.call(next);
        setState(() => _value = next);
      },
    ),
  );
}

Widget _host(Widget child, {double scale = 1}) => themedHost(
  DefaultTextEditingShortcuts(
    child: scale == 1
        ? child
        : MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: child,
          ),
  ),
);

List<String> _recordAnnouncements(WidgetTester tester) {
  final events = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        events.add((map['data'] as Map)['message'] as String);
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
  return events;
}

int _nodeCount(SemanticsNode node) {
  var count = 1;
  node.visitChildren((child) {
    count += _nodeCount(child);
    return true;
  });
  return count;
}

int _treeCount(WidgetTester tester) => _nodeCount(
  tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
);

SemanticsNode _fieldNode(WidgetTester tester) => tester.getSemantics(_input);

Future<void> _commit(WidgetTester tester, String text) async {
  await tester.showKeyboard(_input);
  await tester.enterText(_input, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

List<String> _tagLabels() => [
  for (final element in find.byType(StratumTag).evaluate())
    (element.widget as StratumTag).label,
];

/// The field's box, which the target host wraps.
Finder get _box => find.byType(FieldTargetHost);

/// [child] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches them.
Widget _tabHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: DefaultTextEditingShortcuts(child: child),
      ),
    ),
  ),
);

/// Six tags that wrap onto three rows in a field 260 px wide.
const _sixTags = ['alpha', 'bravo', 'charlie', 'delta', 'echo', 'foxtrot'];

/// A field with a fixed list, the items under test, and a [width] to wrap in.
Widget _itemField({
  StratumTextInputLeftItem? left,
  StratumTextInputRightItem? right,
  List<String> value = const ['alpha'],
  bool loading = false,
  WidgetSize? size,
  FocusNode? focusNode,
  double width = 320,
}) => SizedBox(
  width: width,
  child: StratumTagInput(
    label: _label,
    value: value,
    leftItem: left,
    rightItem: right,
    loading: loading,
    size: size,
    focusNode: focusNode,
    onChanged: (_) {},
  ),
);

/// The look of a large tag field, for its reserve.
TagInputLook _largeLook(WidgetTester tester) => TagInputLook.resolve(
  tester.element(find.byType(StratumTagInput)),
  style: StratumFieldStyle.outline,
  size: WidgetSize.large,
  state: TagInputLookState.normal,
  isFilled: true,
);

/// A "find" shortcut that runs [onInvoked] when its [keys] are pressed.
StratumKeyboardShortcut _findShortcut({
  List<StratumKey> keys = const [
    StratumKey.primary(),
    StratumKey.character('K'),
  ],
  VoidCallback? onInvoked,
}) => StratumKeyboardShortcut(
  id: 'find',
  keys: keys,
  onInvoked: onInvoked ?? () {},
);

/// A field with the required mark and the shortcut under test; a [shortcut]
/// is declared by a scope above the field, which [isScopeShown] false leaves
/// unable to run it.
Widget _markField({
  List<String> value = const [],
  bool isRequired = false,
  bool loading = false,
  StratumKeyboardShortcut? shortcut,
  FocusNode? focusNode,
  String? label = _label,
  String? semanticLabel,
  String? placeholder,
  WidgetSize? size,
  bool isScopeShown = true,
  bool disabled = false,
  bool readOnly = false,
  Widget? beside,
  StratumTextInputRightItem? rightItem,
}) {
  final field = SizedBox(
    width: 320,
    child: StratumTagInput(
      label: label,
      semanticLabel: semanticLabel,
      placeholder: placeholder,
      value: value,
      isRequired: isRequired,
      rightItem: rightItem,
      shortcut: shortcut,
      loading: loading,
      focusNode: focusNode,
      size: size,
      disabled: disabled,
      readOnly: readOnly,
      onChanged: (_) {},
    ),
  );
  if (shortcut == null) return field;
  return ShortcutSetup(
    overrides: const {},
    hintVisibility: .always,
    child: TickerMode(
      enabled: isScopeShown,
      child: StratumShortcutScope(
        shortcuts: [shortcut],
        child: beside == null ? field : Column(children: [field, beside]),
      ),
    ),
  );
}

/// Whether the primary focus sits inside [part].
bool _focusIsIn(Finder part) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  return find
      .descendant(
        of: part,
        matching: find.byElementPredicate(
          (element) => identical(element, focused),
        ),
      )
      .evaluate()
      .isNotEmpty;
}

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

void main() {
  group('StratumTagInput loading', () {
    testWidgets('loading keeps typing, commits, and removals open with the '
        "spinner in the mark's place", (tester) async {
      await tester.pumpWidget(
        _host(const _Holder(initial: ['a', 'b'], loading: true)),
      );

      expect(_spinner, findsOneWidget);
      final box = tester.getRect(find.byType(StratumFieldFrame));
      final arc = tester.getRect(_spinner);
      expect(arc.right, lessThanOrEqualTo(box.right));
      expect(arc.left, greaterThan(tester.getRect(_input).right - 1));

      await _commit(tester, 'c');
      expect(_tagLabels(), ['a', 'b', 'c']);

      await tester.tap(
        find.descendant(
          of: find.widgetWithText(StratumTag, 'a'),
          matching: find.byType(StratumBadgeCloseButton),
        ),
      );
      await tester.pump();
      expect(_tagLabels(), ['b', 'c']);
      expect(_spinner, findsOneWidget);
    });

    testWidgets('loading reads the label then the loading label and adds no '
        'spinner node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const _Holder()));
      final idle = _treeCount(tester);
      expect(_fieldNode(tester).label, _label);

      await tester.pumpWidget(_host(const _Holder(loading: true)));

      expect(_spinner, findsOneWidget);
      expect(_fieldNode(tester).label, '$_label\nLoading');
      expect(_treeCount(tester), idle);
      handle.dispose();
    });

    testWidgets('loading on and off announces nothing', (tester) async {
      final handle = tester.ensureSemantics();
      final events = _recordAnnouncements(tester);
      await tester.pumpWidget(_host(const _Holder()));

      await tester.pumpWidget(_host(const _Holder(loading: true)));
      await tester.pump();
      await tester.pumpWidget(_host(const _Holder()));
      await tester.pump();

      expect(events, isEmpty);
      expect(_spinner, findsNothing);
      handle.dispose();
    });

    testWidgets('loading keeps the arc through the first keystroke', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const _Holder(loading: true)));
      final before = tester.element(_spinner);

      await tester.showKeyboard(_input);
      await tester.enterText(_input, 'x');
      await tester.pump();

      expect(tester.element(_spinner), same(before));
    });

    testWidgets('loadingLabel replaces the built-in word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const _Holder(loading: true, loadingLabel: 'Checking')),
      );

      expect(_fieldNode(tester).label, '$_label\nChecking');
      handle.dispose();
    });

    testWidgets('the field holds no timer of its own', (tester) async {
      final changes = <List<String>>[];
      await tester.pumpWidget(
        _host(_Holder(loading: true, onChanged: changes.add)),
      );

      await tester.pump(const Duration(hours: 1));
      expect(_spinner, findsOneWidget);
      expect(changes, isEmpty);

      await tester.pumpWidget(_host(_Holder(onChanged: changes.add)));
      await tester.pump(const Duration(hours: 1));
      expect(_spinner, findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(changes, isEmpty);
    });

    for (final (size, side) in [
      (WidgetSize.small, 16.0),
      (WidgetSize.medium, 20.0),
      (WidgetSize.large, 20.0),
    ]) {
      testWidgets('loading: the ${size.name} spinner is $side px and sits at '
          "the look's end inset", (tester) async {
        await tester.pumpWidget(_host(_Holder(loading: true, size: size)));

        final look = TagInputLook.resolve(
          tester.element(find.byType(StratumTagInput)),
          style: StratumFieldStyle.outline,
          size: size,
          state: TagInputLookState.normal,
          isFilled: false,
        );
        final box = tester.getRect(find.byType(StratumFieldFrame));
        final arc = tester.getRect(_spinner);
        expect(arc.size, Size.square(side));
        expect(box.right - arc.right, look.spinnerPadding.end);
      });
    }
  });

  group('StratumTagInput required mark and shortcut', () {
    testWidgets('required mark shows only with no tag, no typed text, and no '
        'loading', (tester) async {
      await tester.pumpWidget(_host(_markField(isRequired: true)));
      expect(find.text(_requiredMark), findsOneWidget);

      await tester.showKeyboard(_input);
      await tester.enterText(_input, 'x');
      await tester.pump();
      expect(find.text(_requiredMark), findsNothing);

      await tester.enterText(_input, '');
      await tester.pump();
      expect(find.text(_requiredMark), findsOneWidget);

      await tester.pumpWidget(
        _host(_markField(isRequired: true, value: const ['a'])),
      );
      expect(find.text(_requiredMark), findsNothing);

      await tester.pumpWidget(
        _host(_markField(isRequired: true, loading: true)),
      );
      expect(find.text(_requiredMark), findsNothing);
      expect(_spinner, findsOneWidget);

      await tester.pumpWidget(_host(_markField()));
      expect(find.text(_requiredMark), findsNothing);
    });

    testWidgets('required field reads required whatever it holds', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final value in [
        const <String>[],
        const ['a'],
      ]) {
        await tester.pumpWidget(
          _host(_markField(isRequired: true, value: value)),
        );
        expect(
          _fieldNode(tester),
          isSemantics(hasRequiredState: true, isRequired: true),
        );
      }

      await tester.pumpWidget(_host(_markField(value: const ['a'])));
      expect(_fieldNode(tester), isNot(isSemantics(hasRequiredState: true)));
      handle.dispose();
    });

    testWidgets('shortcut keys show at rest and hide on focus or once filled', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(_markField(shortcut: _findShortcut(), focusNode: focusNode)),
      );
      expect(_caps, findsOneWidget);
      expect(tester.widget<StratumShortcutGroup>(_caps).keys, const [
        StratumKey.control(),
        StratumKey.character('K'),
      ]);

      focusNode.requestFocus();
      await tester.pump();
      expect(_caps, findsNothing);

      focusNode.unfocus();
      await tester.pump();
      expect(_caps, findsOneWidget);

      await tester.enterText(_input, 'x');
      focusNode.unfocus();
      await tester.pump();
      expect(_caps, findsNothing);

      await tester.pumpWidget(
        _host(
          _markField(
            shortcut: _findShortcut(),
            value: const ['a'],
            label: 'Tags',
          ),
        ),
      );
      expect(_caps, findsNothing);
    });

    testWidgets("the field's name ends with the key names while the keys "
        'show', (tester) async {
      final handle = tester.ensureSemantics();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(_markField(shortcut: _findShortcut(), focusNode: focusNode)),
      );
      expect(_caps, findsOneWidget);
      expect(_fieldNode(tester).label, '$_label, Command K');
      expect(
        tester.getSemantics(find.byType(StratumFieldFrame)).label,
        '$_label, Command K',
      );

      focusNode.requestFocus();
      await tester.pump();
      expect(_caps, findsNothing);
      expect(_fieldNode(tester).label, '$_label, Command K');

      await tester.pumpWidget(
        _host(
          _markField(
            shortcut: _findShortcut(),
            label: null,
            semanticLabel: 'Addresses',
          ),
        ),
      );
      expect(_fieldNode(tester).label, 'Addresses, Command K');
      handle.dispose();
    }, variant: _macOS);

    testWidgets('a tap on the shown caps focuses the input', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      var runs = 0;
      await tester.pumpWidget(
        _host(
          _markField(
            shortcut: _findShortcut(onInvoked: () => runs++),
            focusNode: focusNode,
          ),
        ),
      );

      await tester.tap(_caps, warnIfMissed: false);
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
      expect(runs, 0);
    }, variant: _macOS);

    for (final (name, isDisabled, isReadOnly, takesFocus) in [
      ('disabled', true, false, false),
      ('read only', false, true, true),
    ]) {
      testWidgets('a $name field names the keys and the scope still runs the '
          'chord, while a tap on the keys ${takesFocus ? '' : 'never '}'
          'focuses it', (tester) async {
        final handle = tester.ensureSemantics();
        final focusNode = FocusNode();
        final other = FocusNode();
        addTearDown(focusNode.dispose);
        addTearDown(other.dispose);
        var invoked = 0;
        await tester.pumpWidget(
          _host(
            _markField(
              shortcut: _findShortcut(onInvoked: () => invoked++),
              focusNode: focusNode,
              disabled: isDisabled,
              readOnly: isReadOnly,
              beside: Focus(
                focusNode: other,
                child: const SizedBox(width: 10, height: 10),
              ),
            ),
          ),
        );
        expect(_fieldNode(tester).label, '$_label, Command K');

        await tester.tap(_caps, warnIfMissed: false);
        await tester.pump();
        expect(focusNode.hasFocus, takesFocus);

        other.requestFocus();
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
        await tester.pump();
        expect(invoked, 1);
        handle.dispose();
      }, variant: _macOS);
    }

    testWidgets('pressing the shown keys with no scope runs nothing, and a '
        'typed printing key runs no shortcut', (tester) async {
      var runs = 0;
      final focusNode = FocusNode();
      final other = FocusNode();
      addTearDown(focusNode.dispose);
      addTearDown(other.dispose);
      Future<void> pressChord() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
        await tester.pump();
      }

      Widget field(
        StratumKeyboardShortcut shortcut, {
        bool isScopeShown = true,
      }) {
        return _host(
          _markField(
            shortcut: shortcut,
            focusNode: focusNode,
            isScopeShown: isScopeShown,
            beside: Focus(
              focusNode: other,
              child: const SizedBox(width: 10, height: 10),
            ),
          ),
        );
      }

      final chord = _findShortcut(onInvoked: () => runs++);
      await tester.pumpWidget(field(chord, isScopeShown: false));
      await pressChord();
      expect(runs, 0);
      expect(focusNode.hasFocus, isFalse);

      await tester.pumpWidget(field(chord));
      expect(PressedKeySource.instance.hasHandler, isFalse);
      other.requestFocus();
      await tester.pump();
      await pressChord();
      expect(runs, 1, reason: 'the scope alone runs the shortcut');
      expect(focusNode.hasFocus, isFalse);

      runs = 0;
      await tester.pumpWidget(
        field(
          _findShortcut(
            keys: const [StratumKey.character('K')],
            onInvoked: () => runs++,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      expect(runs, 1, reason: 'the scope runs a key no field holds');

      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      expect(runs, 1);
    }, variant: _macOS);

    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets("the spinner, the keys, and the mark sit at the look's end "
          'insets in that order: ${size.name}', (tester) async {
        await tester.pumpWidget(
          _host(
            _markField(isRequired: true, shortcut: _findShortcut(), size: size),
          ),
        );

        final look = TagInputLook.resolve(
          tester.element(find.byType(StratumTagInput)),
          style: StratumFieldStyle.outline,
          size: size,
          state: TagInputLookState.normal,
          isFilled: false,
        );
        final box = tester.getRect(find.byType(StratumFieldFrame));
        final mark = tester.getRect(find.text(_requiredMark));
        final caps = tester.getRect(_caps);
        expect(box.right - mark.right, look.requiredMarkPadding.end);
        expect(mark.left - caps.right, look.shortcutPadding.end);
        expect(caps.size.height, 16);

        await tester.pumpWidget(
          _host(_markField(shortcut: _findShortcut(), size: size)),
        );
        expect(
          box.right - tester.getRect(_caps).right,
          look.shortcutPadding.end,
        );

        await tester.pumpWidget(
          _host(
            _markField(shortcut: _findShortcut(), loading: true, size: size),
          ),
        );
        expect(
          tester.getRect(_caps).left - tester.getRect(_spinner).right,
          look.spinnerPadding.end,
        );
      });
    }

    testWidgets('Tab from the input to an acting right item keeps focus on it '
        'while the keys show', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _tabHost(
          _markField(
            shortcut: _findShortcut(),
            focusNode: focusNode,
            rightItem: StratumTextInputRightItem.button(
              label: 'Add',
              onPressed: () {},
            ),
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(_caps, findsNothing);

      await _tab(tester);

      expect(_caps, findsOneWidget);
      expect(_focusIsIn(find.byType(TextInputItem)), isTrue);
    });

    testWidgets('at twice the text size the required mark and the keys center '
        'on the input row', (tester) async {
      await tester.pumpWidget(
        _host(
          _markField(
            isRequired: true,
            shortcut: _findShortcut(),
            placeholder: 'Add emails',
          ),
          scale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      final row = tester.getCenter(_input).dy;
      expect(
        tester.getCenter(find.text(_requiredMark)).dy,
        moreOrLessEquals(row, epsilon: 1),
      );
      expect(tester.getCenter(_caps).dy, moreOrLessEquals(row, epsilon: 1));
    });

    testWidgets('the spinner keeps its state through the first keystroke with '
        'the keys and the mark in the same slot', (tester) async {
      await tester.pumpWidget(
        _host(
          _markField(
            isRequired: true,
            loading: true,
            shortcut: _findShortcut(),
          ),
        ),
      );
      final before = tester.element(_spinner);
      expect(_caps, findsOneWidget);
      expect(find.text(_requiredMark), findsNothing);

      await tester.showKeyboard(_input);
      await tester.enterText(_input, 'x');
      await tester.pump();

      expect(_caps, findsNothing);
      expect(tester.element(_spinner), same(before));
    });
  });

  group('StratumTagInput items', () {
    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets("one item draws on each side at the field's step: "
          '${size.name}', (tester) async {
        await tester.pumpWidget(
          _host(
            _itemField(
              left: const StratumTextInputLeftItem.icon(icon: Icons.search),
              right: StratumTextInputRightItem.button(
                label: 'Add',
                onPressed: () {},
              ),
              size: size,
            ),
          ),
        );

        final items = tester
            .widgetList<TextInputItem>(find.byType(TextInputItem))
            .toList();
        expect(items, hasLength(2));
        expect(items.map((item) => item.step), everyElement(size));
        final metrics = StratumTextInputMetrics.of(size);
        final icon = tester.getRect(find.byIcon(Icons.search));
        expect(icon.size, Size.square(metrics.iconSize));
        expect(
          tester.getSize(find.byType(StratumButton)).height,
          metrics.buttonHeight,
        );
        final box = tester.getRect(_box);
        expect(icon.left, greaterThan(box.left));
        expect(
          icon.right,
          lessThanOrEqualTo(tester.getRect(find.byType(StratumTag)).left),
        );
        expect(
          tester.getRect(find.byType(StratumButton)).left,
          greaterThanOrEqualTo(tester.getRect(_input).right),
        );
        expect(
          tester.getRect(find.byType(StratumButton)).right,
          lessThan(box.right),
        );
      });
    }

    testWidgets('no item draws on a side left unset', (tester) async {
      await tester.pumpWidget(_host(_itemField()));
      expect(find.byType(TextInputItem), findsNothing);

      await tester.pumpWidget(
        _host(
          _itemField(
            left: const StratumTextInputLeftItem.icon(icon: Icons.search),
          ),
        ),
      );
      expect(find.byType(TextInputItem), findsOneWidget);
      expect(find.byType(StratumButton), findsNothing);
      expect(
        tester.getRect(find.byType(TextInputItem)).right,
        lessThan(tester.getRect(_input).left),
      );

      await tester.pumpWidget(
        _host(_itemField(right: const StratumTextInputRightItem.suffix('USD'))),
      );
      expect(find.byType(TextInputItem), findsOneWidget);
      expect(
        tester.getRect(find.byType(TextInputItem)).left,
        greaterThan(tester.getRect(_input).right - 1),
      );
    });

    testWidgets('keyboard and focus: Tab runs the acting left item, the input, '
        'then the acting right item, skipping a decorative icon, prefix, and '
        'suffix', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _tabHost(
          _itemField(
            left: StratumTextInputLeftItem.icon(
              icon: Icons.search,
              semanticLabel: 'Search',
              onPressed: () {},
            ),
            right: StratumTextInputRightItem.button(
              label: 'Add',
              onPressed: () {},
            ),
            value: const ['alpha', 'beta'],
            focusNode: focusNode,
          ),
        ),
      );

      final left = find.byType(TextInputItem).first;
      final right = find.byType(TextInputItem).last;
      await _tab(tester);
      expect(_focusIsIn(left), isTrue);
      await _tab(tester);
      expect(focusNode.hasFocus, isTrue);
      await _tab(tester);
      expect(_focusIsIn(right), isTrue);

      for (final (left, right) in [
        (
          const StratumTextInputLeftItem.icon(icon: Icons.search),
          const StratumTextInputRightItem.suffix('USD'),
        ),
        (
          const StratumTextInputLeftItem.prefix('https://'),
          const StratumTextInputRightItem.icon(icon: Icons.info),
        ),
      ]) {
        await tester.pumpWidget(
          _tabHost(_itemField(left: left, right: right, focusNode: focusNode)),
        );
        for (var press = 0; press < 3; press++) {
          await _tab(tester);
          expect(focusNode.hasFocus, isTrue, reason: 'press $press');
        }
      }
    });

    testWidgets('right to left draws the left item at the start', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Directionality(
            textDirection: TextDirection.rtl,
            child: _itemField(
              left: const StratumTextInputLeftItem.icon(icon: Icons.search),
              right: const StratumTextInputRightItem.icon(icon: Icons.info),
            ),
          ),
        ),
      );

      final input = tester.getRect(_input);
      expect(
        tester.getRect(find.byIcon(Icons.search)).left,
        greaterThanOrEqualTo(input.right),
      );
      expect(
        tester.getRect(find.byIcon(Icons.info)).right,
        lessThanOrEqualTo(input.left),
      );
    });

    testWidgets('on several rows each item and the spinner keep their one-row '
        'alignment and each item spans the box height', (tester) async {
      Widget field(List<String> value, double width) => _host(
        _itemField(
          left: const StratumTextInputLeftItem.icon(icon: Icons.search),
          right: StratumTextInputRightItem.button(
            label: 'Add',
            onPressed: () {},
          ),
          value: value,
          loading: true,
          width: width,
        ),
      );
      final parts = [
        find.byIcon(Icons.search),
        find.byType(StratumButton),
        _spinner,
      ];
      await tester.pumpWidget(field(const ['a'], 400));
      final oneRowBox = tester.getRect(_box);
      final offsets = [
        for (final part in parts) tester.getCenter(part).dy - oneRowBox.top,
      ];

      await tester.pumpWidget(field(_sixTags, 260));

      final box = tester.getRect(_box);
      expect(box.height, greaterThan(oneRowBox.height * 1.5));
      for (final item in find.byType(TextInputItem).evaluate()) {
        final rect = tester.getRect(find.byElementPredicate((e) => e == item));
        expect(rect.top, moreOrLessEquals(box.top));
        expect(rect.height, moreOrLessEquals(box.height));
      }
      for (final (index, part) in parts.indexed) {
        expect(
          tester.getCenter(part).dy - box.top,
          moreOrLessEquals(offsets[index]),
          reason: '$index',
        );
      }
    });

    testWidgets('on several rows a prefix and a suffix surface and divider '
        'span the box height and the text keeps its one-row position', (
      tester,
    ) async {
      Widget field(List<String> value, double width) => _host(
        _itemField(
          left: const StratumTextInputLeftItem.prefix('https://'),
          right: const StratumTextInputRightItem.suffix('USD'),
          value: value,
          width: width,
        ),
      );
      final texts = [find.text('https://'), find.text('USD')];
      await tester.pumpWidget(field(const ['a'], 400));
      final oneRowBox = tester.getRect(_box);
      final offsets = [
        for (final text in texts) tester.getCenter(text).dy - oneRowBox.top,
      ];

      await tester.pumpWidget(field(_sixTags, 260));

      final box = tester.getRect(_box);
      expect(box.height, greaterThan(oneRowBox.height * 1.5));
      for (final (index, text) in texts.indexed) {
        final item = find.byType(TextInputItem).at(index);
        final surfaces = find.descendant(
          of: item,
          matching: find.byType(ContainerLayout),
        );
        expect(surfaces, findsWidgets);
        for (final surface in surfaces.evaluate()) {
          final rect = tester.getRect(
            find.byElementPredicate((element) => element == surface),
          );
          expect(rect.top, moreOrLessEquals(box.top), reason: '$index');
          expect(rect.height, moreOrLessEquals(box.height), reason: '$index');
        }
        expect(
          tester.getCenter(text).dy - box.top,
          moreOrLessEquals(offsets[index]),
          reason: '$index',
        );
      }
    });

    for (final rows in [1, 3]) {
      testWidgets('at twice the text size the items and the spinner center on '
          'the first tag: $rows rows', (tester) async {
        await tester.pumpWidget(
          _host(
            _itemField(
              left: const StratumTextInputLeftItem.icon(icon: Icons.search),
              right: StratumTextInputRightItem.button(
                label: 'Add',
                onPressed: () {},
              ),
              value: rows == 1 ? const ['alpha'] : _sixTags,
              loading: true,
              width: rows == 1 ? 400 : 260,
            ),
            scale: 2,
          ),
        );

        expect(tester.takeException(), isNull);
        final first = tester.getCenter(find.byType(StratumTag).first).dy;
        for (final part in [
          find.byIcon(Icons.search),
          find.byType(StratumButton),
          _spinner,
        ]) {
          expect(
            tester.getCenter(part).dy,
            moreOrLessEquals(first, epsilon: 0.5),
          );
        }
      });
    }

    testWidgets('a field too narrow for a tag clips the tag with no overflow '
        'and the tag keeps its whole label for a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_itemField(value: const ['alpha'], width: 32)),
      );

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(RegExp('alpha')), findsWidgets);
      handle.dispose();
    });

    testWidgets('in a narrow field a long suffix is cut short and the tags '
        'keep their reserve', (tester) async {
      await tester.pumpWidget(
        _host(
          _itemField(
            right: StratumTextInputRightItem.suffix('x' * 40),
            value: const ['alpha', 'bravo'],
            width: 140,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      expect(
        tester.getRect(find.byType(TextInputItem)).right,
        lessThanOrEqualTo(box.right),
      );
      final look = _largeLook(tester);
      final rows = tester.widget<TagRows>(find.byType(TagRows));
      expect(
        tester.getRect(find.byType(TagRows)).width -
            rows.padding.resolve(TextDirection.ltr).horizontal,
        closeTo(look.minInputWidth, 0.01),
      );
      final tag = tester.getRect(find.byType(StratumTag).first);
      expect(tag.width, greaterThan(0));
      expect(tag.left, greaterThanOrEqualTo(box.left));
      expect(tag.right, lessThanOrEqualTo(box.right));
    });

    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets('in a narrow field beside a long suffix the first tag and '
          'its remove button show whole at the ${size.name} step', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            _itemField(
              right: StratumTextInputRightItem.suffix('x' * 40),
              value: const ['alpha', 'bravo'],
              size: size,
              width: 140,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final tag = find.byType(StratumTag).first;
        final shown = tester.getRect(
          find.ancestor(of: tag, matching: find.byType(ClipBelow)).first,
        );
        expect(
          shown.width,
          greaterThanOrEqualTo(tester.getSize(tag).height + 24),
        );
        final remove = tester.getRect(
          find.descendant(
            of: tag,
            matching: find.byType(StratumBadgeCloseButton),
          ),
        );
        expect(remove.right, lessThanOrEqualTo(shown.right));
      });
    }

    testWidgets('right to left: in a narrow field a long prefix is cut at the '
        'start and the tags keep their reserve', (tester) async {
      await tester.pumpWidget(
        _host(
          Directionality(
            textDirection: TextDirection.rtl,
            child: _itemField(
              left: StratumTextInputLeftItem.prefix('x' * 40),
              value: const ['alpha', 'bravo'],
              width: 140,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      expect(
        tester.getRect(find.byType(TextInputItem)).left,
        greaterThanOrEqualTo(box.left),
      );
      final look = _largeLook(tester);
      final rows = tester.widget<TagRows>(find.byType(TagRows));
      expect(
        tester.getRect(find.byType(TagRows)).width -
            rows.padding.resolve(TextDirection.rtl).horizontal,
        closeTo(look.minInputWidth, 0.01),
      );
      final tag = tester.getRect(find.byType(StratumTag).first);
      expect(tag.width, greaterThan(0));
      expect(tag.right, lessThanOrEqualTo(box.right));
    });

    testWidgets('a narrowed suffix and prefix still read their whole text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final suffix = 's' * 40;
      final prefix = 'p' * 40;
      await tester.pumpWidget(
        _host(
          _itemField(
            left: StratumTextInputLeftItem.prefix(prefix),
            right: StratumTextInputRightItem.suffix(suffix),
            value: const ['alpha', 'bravo'],
            width: 140,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final items = find.byType(TextInputItem);
      expect(tester.getSize(items.first).width, greaterThan(0));
      expect(
        tester.getSize(items.first).width,
        moreOrLessEquals(tester.getSize(items.last).width, epsilon: 0.5),
      );
      expect(find.bySemanticsLabel(RegExp(suffix)), findsWidgets);
      expect(find.bySemanticsLabel(RegExp(prefix)), findsWidgets);
      handle.dispose();
    });

    group('a long button label', () {
      const label = 'Add one more skill to this list';

      Widget field({
        String text = label,
        VoidCallback? onPressed,
        WidgetSize? size,
        double width = 140,
      }) => _host(
        _itemField(
          right: StratumTextInputRightItem.button(
            label: text,
            onPressed: onPressed ?? () {},
          ),
          value: const ['alpha', 'bravo'],
          size: size,
          width: width,
        ),
      );

      testWidgets('in a narrow field a long button label wraps, the box '
          'grows, and a tag stays inside it', (tester) async {
        await tester.pumpWidget(field(text: 'Add'));
        final oneLineBox = tester.getRect(_box);
        final oneLine = tester
            .renderObject<RenderParagraph>(find.text('Add'))
            .size
            .height;

        await tester.pumpWidget(field());

        expect(tester.takeException(), isNull);
        final box = tester.getRect(_box);
        expect(
          tester.getRect(find.byType(StratumButton)).right,
          lessThanOrEqualTo(box.right),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        expect(paragraph.size.height, greaterThan(oneLine));
        expect(box.height, greaterThan(oneLineBox.height));
        final button = tester.getRect(find.byType(StratumButton));
        expect(button.top, greaterThanOrEqualTo(box.top));
        expect(button.bottom, lessThanOrEqualTo(box.bottom));
        final tag = tester.getRect(find.byType(StratumTag).first);
        expect(tag.width, greaterThan(0));
        expect(tag.left, greaterThanOrEqualTo(box.left));
        expect(tag.right, lessThanOrEqualTo(box.right));
      });

      testWidgets('in a narrow field one long word breaks inside the word, '
          'overflows nothing, and the first tag row still paints', (
        tester,
      ) async {
        await tester.pumpWidget(
          field(text: 'Supercalifragilisticexpialidocious'),
        );

        expect(tester.takeException(), isNull);
        final box = tester.getRect(_box);
        expect(
          tester.getRect(find.byType(StratumButton)).right,
          lessThanOrEqualTo(box.right),
        );
        final tag = tester.getRect(find.byType(StratumTag).first);
        expect(tag.width, greaterThan(0));
        expect(tag.right, lessThanOrEqualTo(box.right));
      });

      testWidgets('a one-line button keeps its capped height in a wide field '
          'at double text scale', (tester) async {
        await tester.pumpWidget(
          _host(
            _itemField(
              right: StratumTextInputRightItem.button(
                label: 'Add',
                onPressed: () {},
              ),
              width: 600,
            ),
            scale: 2,
          ),
        );
        final inTagField = tester.getSize(find.byType(StratumButton)).height;

        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 600,
              child: StratumTextInput(
                rightItem: StratumTextInputRightItem.button(
                  label: 'Add',
                  onPressed: () {},
                ),
              ),
            ),
            scale: 2,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          inTagField,
          moreOrLessEquals(tester.getSize(find.byType(StratumButton)).height),
        );
      });

      for (final size in [WidgetSize.medium, WidgetSize.large]) {
        for (final width in [100.0, 140.0]) {
          testWidgets('target size: a narrowed button in a $width px field at '
              'the ${size.name} step stays at least its tap target wide and '
              'acts', (tester) async {
            var presses = 0;
            await tester.pumpWidget(
              field(
                text: 'Add new tag',
                size: size,
                width: width,
                onPressed: () => presses++,
              ),
            );

            expect(tester.takeException(), isNull);
            final box = tester.getRect(_box);
            final button = tester.getRect(find.byType(StratumButton));
            expect(
              button.width,
              greaterThanOrEqualTo(
                fieldTargetExtent(
                  step: size,
                  platform: defaultTargetPlatform,
                  boxHeight: StratumTextInputMetrics.of(size).height,
                ),
              ),
            );
            expect(button.right, lessThanOrEqualTo(box.right));
            await tester.tapAt(button.center);
            expect(presses, 1);
          });
        }
      }

      testWidgets('screen reader: a wrapped button item still reads its '
          'whole label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(field());

        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel(RegExp('^$label\$')), findsWidgets);
        handle.dispose();
      });

      testWidgets('target size: a wrapped button item still acts across its '
          'in-field tap area', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          field(size: WidgetSize.small, onPressed: () => presses++),
        );

        expect(tester.takeException(), isNull);
        final center = tester.getCenter(find.byType(StratumButton));
        await tester.tapAt(center);
        expect(presses, 1);
        await tester.tapAt(center + const Offset(12, 12));
        expect(presses, 2);
        await tester.tapAt(center - const Offset(12, 12));
        expect(presses, 3);
      });
    });

    testWidgets('in a narrow field a dropdown item with a long value is cut '
        'to its least and the tags keep their reserve beside it', (
      tester,
    ) async {
      Widget field(double width) => _host(
        _itemField(
          left: StratumTextInputLeftItem.dropdown(
            StratumTextDropdown<int>(
              semanticLabel: 'Kind',
              value: 1,
              options: [StratumDropdownOption(value: 1, label: 'x' * 40)],
            ),
          ),
          value: const ['alpha', 'bravo'],
          size: WidgetSize.large,
          width: width,
        ),
      );
      await tester.pumpWidget(field(140));

      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      final dropdown = tester.getRect(find.byType(TextInputItem));
      final tags = tester.getRect(find.byType(TagRows));
      expect(dropdown.right, lessThanOrEqualTo(tags.left));
      expect(tags.right, lessThanOrEqualTo(box.right));

      // Where the dropdown can narrow far enough, the tags keep the least
      // width of the typed text, the look's reserve.
      await tester.pumpWidget(field(200));

      expect(tester.takeException(), isNull);
      final look = TagInputLook.resolve(
        tester.element(find.byType(StratumTagInput)),
        style: StratumFieldStyle.outline,
        size: WidgetSize.large,
        state: TagInputLookState.normal,
        isFilled: true,
      );
      final rows = tester.widget<TagRows>(find.byType(TagRows));
      expect(
        tester.getRect(find.byType(TagRows)).width -
            rows.padding.resolve(TextDirection.ltr).horizontal,
        closeTo(look.minInputWidth, 0.01),
      );
    });

    for (final (size, platform, extent) in [
      (WidgetSize.small, TargetPlatform.iOS, 24.0),
      (WidgetSize.small, TargetPlatform.android, 24.0),
      (WidgetSize.medium, TargetPlatform.iOS, 24.0),
      (WidgetSize.medium, TargetPlatform.android, 24.0),
      (WidgetSize.large, TargetPlatform.iOS, 44.0),
      (WidgetSize.large, TargetPlatform.android, 48.0),
    ]) {
      testWidgets('target size: an acting item takes a 24 px tap area at the '
          'small and medium steps and the platform target at large: '
          '${size.name} ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final handle = tester.ensureSemantics();
        var pressed = 0;
        await tester.pumpWidget(
          _host(
            _itemField(
              left: StratumTextInputLeftItem.icon(
                icon: Icons.search,
                semanticLabel: 'Search',
                onPressed: () => pressed++,
              ),
              size: size,
            ),
          ),
        );

        final box = tester.getRect(_box);
        final drawn = tester.getRect(find.byIcon(Icons.search));
        final host = tester.renderObject<RenderBox>(
          find.byType(FieldTargetHost),
        );
        final area = tester
            .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
            .hitRectIn(host)
            .shift(tester.getTopLeft(find.byType(FieldTargetHost)));
        expect(area.width, greaterThanOrEqualTo(extent));
        expect(area.height, greaterThanOrEqualTo(extent));
        expect(area.height, lessThanOrEqualTo(box.height));
        expect(area.center.dy, moreOrLessEquals(drawn.center.dy));
        for (final point in [
          area.topLeft + const Offset(1, 1),
          area.bottomRight - const Offset(1, 1),
        ]) {
          pressed = 0;
          await tester.tapAt(point);
          await tester.pump(const Duration(milliseconds: 500));
          expect(pressed, 1, reason: '$point');
        }
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        if (size == WidgetSize.large) {
          await expectLater(
            tester,
            meetsGuideline(
              platform == TargetPlatform.iOS
                  ? iOSTapTargetGuideline
                  : androidTapTargetGuideline,
            ),
          );
        }
        handle.dispose();
      });
    }
  });

  group('StratumTagInput shortcut press', () {
    /// The field under a scope whose shortcut runs [onInvoked].
    Widget host({
      required FocusNode focusNode,
      VoidCallback? onInvoked,
      bool loading = false,
      List<String> value = const [],
      bool reducesMotion = true,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reducesMotion),
      child: _host(
        ShortcutSetup(
          overrides: const {},
          hintVisibility: .always,
          child: StratumShortcutScope(
            shortcuts: [_findShortcut(onInvoked: onInvoked)],
            child: FocusScope(
              autofocus: true,
              child: SizedBox(
                width: 320,
                child: StratumTagInput(
                  label: _label,
                  value: value,
                  focusNode: focusNode,
                  loading: loading,
                  shortcut: _findShortcut(),
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    /// The border the box draws, then the alpha of its focus ring.
    List<Object?> lookOf(WidgetTester tester) => [
      tester
          .widget<ContainerLayout>(
            find
                .descendant(of: _box, matching: find.byType(ContainerLayout))
                .first,
          )
          .style!
          .border,
      focusRingAlpha(tester, find.byType(StratumTagInput)),
    ];

    testWidgets('shortcut press: the keys show the focused border and let it '
        'go', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(host(focusNode: focusNode));
      final rest = lookOf(tester);
      focusNode.requestFocus();
      await tester.pump();
      final focused = lookOf(tester);
      expect(focused, isNot(rest));
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(lookOf(tester), rest);

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isFalse);
      expect(lookOf(tester), focused);

      await tester.pump(const Duration(milliseconds: 100));
      expect(lookOf(tester), rest);
    }, variant: _macOS);

    testWidgets('shortcut press: an action that focuses the field leaves the '
        'border as it is', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        host(
          focusNode: focusNode,
          onInvoked: focusNode.requestFocus,
          reducesMotion: false,
        ),
      );

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isTrue);
      var [border, alpha as double] = lookOf(tester);
      for (var time = 10; time <= 250; time += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        final [nextBorder, nextAlpha as double] = lookOf(tester);
        expect(nextBorder, border, reason: 'the border at $time ms');
        expect(
          nextAlpha,
          greaterThanOrEqualTo(alpha),
          reason: 'the ring at $time ms',
        );
        alpha = nextAlpha;
      }
      expect(alpha, greaterThan(0));
    }, variant: _macOS);

    testWidgets('shortcut press: a loading field shows none', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      var runs = 0;
      await tester.pumpWidget(
        host(focusNode: focusNode, loading: true, onInvoked: () => runs++),
      );
      final rest = lookOf(tester);

      await pressCommandK(tester);

      expect(runs, 1);
      expect(lookOf(tester), rest);
      await tester.pump(const Duration(milliseconds: 100));
    }, variant: _macOS);

    testWidgets('shortcut press: the look moves nothing', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      for (final value in [
        const <String>[],
        const ['alpha'],
      ]) {
        await tester.pumpWidget(host(focusNode: focusNode, value: value));
        await tester.pump();
        expect(_caps, value.isEmpty ? findsOneWidget : findsNothing);
        List<Rect> places() => [
          tester.getRect(find.byType(StratumTagInput)),
          for (final part in [_box, _input, _caps, find.byType(StratumTag)])
            for (final element in part.evaluate())
              tester.getRect(find.byElementPredicate((e) => e == element)),
        ];
        final before = places();

        await pressCommandK(tester);

        expect(
          focusRingAlpha(tester, find.byType(StratumTagInput)),
          greaterThan(0),
        );
        expect(places(), before, reason: 'with the tags $value');
        expect(
          tester.state<EditableTextState>(_input).cursorCurrentlyVisible,
          isFalse,
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }, variant: _macOS);
  });
}
