import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/semantics.dart' show SemanticsNode, SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show enabledTapCursor, sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const _title = 'Share a view';
const _description = 'Send a read-only link.';
const _primary = 'Copy link';
const _secondary = 'Not now';
const _figmaWidth = 180.0;

/// A share shortcut that counts its runs in [runs].
StratumKeyboardShortcut _share({List<int>? runs, bool disabled = false}) =>
    StratumKeyboardShortcut(
      id: 'share',
      keys: const [StratumKey.primary(), StratumKey.character('K')],
      disabled: disabled,
      onInvoked: () => runs?.add(1),
    );

/// Any label that reads a key name.
final _keyNames = RegExp('Command|Control');

Finder get _subject => find.byType(StratumRichTooltip);

Finder get _shape => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is ShapeDecoration &&
        (widget.decoration as ShapeDecoration).shape is OverlayBubbleBorder,
  ),
);

Finder get _titleText =>
    find.descendant(of: _subject, matching: find.text(_title));

Finder get _descriptionText =>
    find.descendant(of: _subject, matching: find.text(_description));

Finder get _image =>
    find.descendant(of: _subject, matching: find.byType(StratumMediaPreview));

Finder get _shortcut =>
    find.descendant(of: _subject, matching: find.byType(StratumShortcutGroup));

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _subject, matching: find.text(label)),
  matching: find.byType(StratumButton),
);

Finder get _primaryButton => _button(_primary);

Finder get _secondaryButton => _button(_secondary);

/// The picture of the preview fixture, decoded once.
late final ImageProvider _picture;

Widget _widget({
  String? title = _title,
  String? description = _description,
  bool image = true,
  StratumKeyboardShortcut? shortcut,
  bool noShortcut = false,
  String? primaryActionLabel = _primary,
  String? secondaryActionLabel = _secondary,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  double? customWidth,
  ThemeMode? themeMode,
  VoidCallback? onPrimaryPressed,
  VoidCallback? onSecondaryPressed,
}) => StratumRichTooltip(
  title: title,
  description: description,
  image: image
      ? StratumMediaPreview(
          item: MediaViewerItem.image(_picture),
          semanticLabel: 'A shared view',
          opensViewer: false,
          ratio: StratumMediaRatio.r16x10,
        )
      : null,
  shortcut: noShortcut ? null : (shortcut ?? _share()),
  primaryActionLabel: primaryActionLabel,
  secondaryActionLabel: secondaryActionLabel,
  tailSide: tailSide,
  tailOffset: tailOffset,
  customWidth: customWidth,
  themeMode: themeMode,
  onPrimaryPressed: onPrimaryPressed ?? _noop,
  onSecondaryPressed: onSecondaryPressed ?? _noop,
);

void _noop() {}

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says.
Widget _declared(
  Widget child, {
  List<StratumKeyboardShortcut>? declared,
  StratumShortcutHintVisibility visibility = .always,
}) => ShortcutSetup(
  overrides: const {},
  hintVisibility: visibility,
  child: StratumShortcutScope(shortcuts: declared ?? [_share()], child: child),
);

/// [child] under the package default themes, in [mode] and [direction].
Widget _themeHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection direction = TextDirection.ltr,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  StratumShortcutHintVisibility visibility = .always,
  List<StratumKeyboardShortcut>? declared,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: direction,
    child: Center(
      child: _declared(child, declared: declared, visibility: visibility),
    ),
  ),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _themeHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] on the page background of the bundled theme of [mode] and
/// [highContrast], so text contrast reads against the surface an app paints
/// behind the bubble.
Widget _pageHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => _themeHost(
  Builder(
    builder: (context) => ColoredBox(
      color: StratumTheme.of(context).color.background.defaults.normal,
      child: child,
    ),
  ),
  mode: mode,
  highContrast: highContrast,
);

ShapeDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_shape).decoration as ShapeDecoration;

OverlayBubbleBorder _border(WidgetTester tester) =>
    _decoration(tester).shape as OverlayBubbleBorder;

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject));

/// The color of the ring [button]'s tap surface paints, the last `drawDRRect`
/// under it.
Color _ringColor(WidgetTester tester, Finder button) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: button, matching: find.byType(StratumFocusBorder)),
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

void main() {
  setUpAll(() async {
    _picture = ReadyPicture(
      await createTestImage(width: 4, height: 4, cache: false),
    );
  });

  group('StratumRichTooltip', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('draws the bubble fill, stroke, radius, padding, gap, '
          'shadow, and text styles from the ${mode.name} theme', (
        tester,
      ) async {
        await tester.pumpWidget(_themeHost(_widget(image: false), mode: mode));
        final theme = _theme(tester);
        final decoration = _decoration(tester);
        final border = _border(tester);
        expect(
          decoration.color,
          isSameColorAs(theme.color.background.control.tooltip),
        );
        expect(
          border.side.color,
          isSameColorAs(
            theme.color.border.defaults.normal.withValues(alpha: 0.1),
          ),
        );
        expect(border.radius, BorderRadius.circular(theme.radius.xl2));
        expect(decoration.shadows, theme.shadow.level3);

        final bubble = tester.getRect(_subject);
        final title = tester.getRect(_titleText);
        final description = tester.getRect(_descriptionText);
        final shortcut = tester.getRect(_shortcut);
        final action = tester.getRect(_primaryButton);
        expect(title.left - bubble.left, theme.space.sm);
        expect(title.top - bubble.top, theme.space.sm);
        expect(description.top - title.bottom, theme.space.xs4);
        expect(shortcut.top - description.bottom, theme.space.sm);
        expect(action.top - shortcut.bottom, theme.space.sm);
        expect(
          bubble.bottom - tester.getRect(_secondaryButton).bottom,
          theme.space.sm,
        );

        final context = tester.element(_subject);
        final titleStyle = tester.widget<Text>(_titleText).style!;
        final expectedTitle = StratumTextStyle
            .body
            .s12
            .semiBold
            .colorPrimaryOnColor
            .build(context);
        expect(titleStyle.fontSize, expectedTitle.fontSize);
        expect(titleStyle.fontWeight, expectedTitle.fontWeight);
        expect(titleStyle.color, isSameColorAs(expectedTitle.color!));

        final descriptionStyle = tester.widget<Text>(_descriptionText).style!;
        final expectedDescription = StratumTextStyle
            .body
            .s12
            .regular
            .colorPrimaryOnColor
            .build(context);
        expect(descriptionStyle.fontSize, expectedDescription.fontSize);
        expect(descriptionStyle.fontWeight, expectedDescription.fontWeight);
        expect(
          descriptionStyle.color,
          isSameColorAs(expectedDescription.color!),
        );
      });
    }

    final parts = <String, (Widget Function(bool shown), Finder Function())>{
      'title': (
        (shown) => _widget(title: shown ? _title : null),
        () => _titleText,
      ),
      'description': (
        (shown) => _widget(description: shown ? _description : null),
        () => _descriptionText,
      ),
      'image': ((shown) => _widget(image: shown), () => _image),
      'shortcut': ((shown) => _widget(noShortcut: !shown), () => _shortcut),
      'primary action': (
        (shown) => _widget(primaryActionLabel: shown ? _primary : null),
        () => _primaryButton,
      ),
      'secondary action': (
        (shown) => _widget(secondaryActionLabel: shown ? _secondary : null),
        () => _secondaryButton,
      ),
    };
    for (final MapEntry(key: name, value: (build, finder)) in parts.entries) {
      testWidgets('shows the $name only when it is given', (tester) async {
        await tester.pumpWidget(_themeHost(build(true)));
        expect(finder(), findsOneWidget);
        await tester.pumpWidget(_themeHost(build(false)));
        expect(finder(), findsNothing);
      });
    }

    testWidgets('shows no text part or action for an empty string', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(
            title: '',
            description: '',
            noShortcut: true,
            primaryActionLabel: '',
            secondaryActionLabel: '',
          ),
        ),
      );
      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsNothing,
      );
      expect(_shortcut, findsNothing);
      expect(
        find.descendant(of: _subject, matching: find.byType(StratumButton)),
        findsNothing,
      );
    });

    testWidgets('takes the theme mode it is given over the ambient one', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget(themeMode: ThemeMode.dark)));
      final dark = StratumTheme.of(
        tester.element(_subject),
        themeMode: ThemeMode.dark,
      );
      expect(
        _border(tester).side.color,
        isSameColorAs(dark.color.border.defaults.normal.withValues(alpha: 0.1)),
      );
    });

    testWidgets('shows no action row when neither action is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(primaryActionLabel: null, secondaryActionLabel: null),
        ),
      );
      expect(
        find.descendant(of: _subject, matching: find.byType(StratumButton)),
        findsNothing,
      );
      final theme = _theme(tester);
      final bubble = tester.getRect(_subject);
      expect(bubble.bottom - tester.getRect(_shortcut).bottom, theme.space.sm);
    });

    for (final (platform, name, key) in [
      (TargetPlatform.macOS, 'command', const StratumKey.command()),
      (TargetPlatform.windows, 'control', const StratumKey.control()),
    ]) {
      testWidgets('a primary shortcut draws $name on ${platform.name} in the '
          'on-color look', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(_themeHost(_widget()));
        final group = tester.widget<StratumShortcutGroup>(_shortcut);
        expect(group.onColor, isTrue);
        expect(group.keys, [key, const StratumKey.character('K')]);
      });
    }

    testWidgets('hint visibility never draws no group and keeps the gap under '
        'the text above the actions', (tester) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(image: false),
          visibility: StratumShortcutHintVisibility.never,
        ),
      );
      expect(_shortcut, findsNothing);
      final theme = _theme(tester);
      expect(
        tester.getRect(_primaryButton).top -
            tester.getRect(_descriptionText).bottom,
        theme.space.sm,
      );
    });

    testWidgets('hint visibility never measures as a bubble with no shortcut', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(primaryActionLabel: null, secondaryActionLabel: null),
          visibility: StratumShortcutHintVisibility.never,
        ),
      );
      final size = tester.getSize(_subject);
      await tester.pumpWidget(
        _themeHost(
          _widget(
            noShortcut: true,
            primaryActionLabel: null,
            secondaryActionLabel: null,
          ),
        ),
      );
      expect(tester.getSize(_subject), size);
    });

    testWidgets('a disabled shortcut draws its caps in the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget()));
      expect(StratumDisabled.fadesOf(tester.element(_shortcut)), isFalse);
      await tester.pumpWidget(
        _themeHost(
          _widget(shortcut: _share(disabled: true)),
          declared: [_share(disabled: true)],
        ),
      );
      expect(StratumDisabled.fadesOf(tester.element(_shortcut)), isTrue);
    });

    testWidgets('a tap on the bubble or its caps runs nothing', (tester) async {
      final runs = <int>[];
      await tester.pumpWidget(
        _themeHost(
          _widget(
            shortcut: _share(runs: runs),
            primaryActionLabel: null,
            secondaryActionLabel: null,
          ),
          declared: [_share(runs: runs)],
        ),
      );
      await tester.tap(_shortcut);
      await tester.tap(_titleText);
      await tester.tap(_subject);
      await tester.pump();
      expect(runs, isEmpty);
    });

    testWidgets('lays out the actions in one start-aligned row that wraps', (
      tester,
    ) async {
      Widget host(double? width, TextDirection direction) =>
          _themeHost(_widget(customWidth: width), direction: direction);

      await tester.pumpWidget(host(null, TextDirection.ltr));
      final theme = _theme(tester);
      final first = tester.getRect(_primaryButton);
      final second = tester.getRect(_secondaryButton);
      expect(second.top, greaterThan(first.top));
      expect(first.left, tester.getRect(_subject).left + theme.space.sm);
      expect(second.left, first.left);

      await tester.pumpWidget(host(400, TextDirection.ltr));
      final row = tester.getRect(_primaryButton);
      final beside = tester.getRect(_secondaryButton);
      expect(beside.top, row.top);
      expect(beside.left - row.right, theme.space.sm);

      await tester.pumpWidget(host(400, TextDirection.rtl));
      final bubble = tester.getRect(_subject);
      final start = tester.getRect(_primaryButton);
      final end = tester.getRect(_secondaryButton);
      expect(start.right, bubble.right - theme.space.sm);
      expect(end.right, lessThan(start.left));
    });

    testWidgets('runs the handler of the pressed action', (tester) async {
      var primary = 0;
      var secondary = 0;
      await tester.pumpWidget(
        _themeHost(
          _widget(
            onPrimaryPressed: () => primary++,
            onSecondaryPressed: () => secondary++,
          ),
        ),
      );
      await tester.tap(_primaryButton);
      expect((primary, secondary), (1, 0));
      await tester.tap(_secondaryButton);
      expect((primary, secondary), (1, 1));
    });

    testWidgets('asks the scope around it to close, then runs the handler of a '
        'pressed action', (tester) async {
      final order = <String>[];
      await tester.pumpWidget(
        _themeHost(
          TooltipActionScope(
            onClose: () => order.add('close'),
            triggerLabel: 'Share',
            child: _widget(onPrimaryPressed: () => order.add('primary')),
          ),
        ),
      );

      await tester.tap(_primaryButton);

      expect(order, ['close', 'primary']);
    });

    testWidgets('does not close an action that has no handler', (tester) async {
      var closed = false;
      await tester.pumpWidget(
        _themeHost(
          TooltipActionScope(
            onClose: () => closed = true,
            triggerLabel: 'Share',
            child: const StratumRichTooltip(
              primaryActionLabel: _primary,
              onPrimaryPressed: null,
            ),
          ),
        ),
      );

      await tester.tap(_primaryButton, warnIfMissed: false);

      expect(closed, isFalse);
    });

    testWidgets('takes no more height than its parent allows and scrolls its '
        'content', (tester) async {
      final long = List.filled(30, 'A long sentence.').join(' ');
      await tester.pumpWidget(
        _themeHost(
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 150),
            child: _widget(description: long),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, 150);
      final scrollable = find.descendant(
        of: _subject,
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(
        tester.getRect(_primaryButton).bottom,
        lessThanOrEqualTo(tester.getRect(_subject).bottom),
      );
    });

    testWidgets('on desktop, a scrolling bubble with no action takes no Tab '
        'stop', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final long = List.filled(30, 'A long sentence.').join(' ');
      await tester.pumpWidget(
        _themeHost(
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 150),
            child: _widget(
              description: long,
              primaryActionLabel: null,
              secondaryActionLabel: null,
            ),
          ),
        ),
      );
      await tester.pump();

      final stops = FocusManager.instance.rootScope.traversalDescendants.where(
        (node) =>
            node.context != null &&
            find
                .descendant(
                  of: _subject,
                  matching: find.byElementPredicate((e) => e == node.context),
                )
                .evaluate()
                .isNotEmpty,
      );
      expect(stops, isEmpty);
    });

    testWidgets('takes the custom width, else the Figma width', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      expect(tester.getSize(_subject).width, _figmaWidth);
      await tester.pumpWidget(_themeHost(_widget(customWidth: 260)));
      expect(tester.getSize(_subject).width, 260);
    });

    for (final side in [StratumOverlaySide.start, StratumOverlaySide.end]) {
      testWidgets('a custom width is the body width with the ${side.name} '
          'tail outside it', (tester) async {
        await tester.pumpWidget(
          _themeHost(_widget(tailSide: side, customWidth: 240)),
        );
        final size = tester.getSize(_subject);
        final path = _border(tester)
            .getOuterPath(Offset.zero & size, textDirection: TextDirection.ltr);
        final row = size.height / 4;
        final body = [
          for (var x = 0.0; x <= size.width; x += 0.25)
            if (path.contains(Offset(x, row))) x,
        ];
        expect(size.width, 240 + 6);
        expect(body.last - body.first, closeTo(240, 0.5));
      });
    }

    testWidgets('a custom width with a top tail adds only height', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget(customWidth: 240)));
      final bare = tester.getSize(_subject);
      await tester.pumpWidget(
        _themeHost(_widget(tailSide: StratumOverlaySide.top, customWidth: 240)),
      );
      expect(tester.getSize(_subject), Size(240, bare.height + 6));
    });

    testWidgets('the action row keeps 12 px between buttons and 8 px '
        'between wrapped rows', (tester) async {
      await tester.pumpWidget(
        _themeHost(_widget(image: false, customWidth: 400)),
      );
      final theme = _theme(tester);
      final first = tester.getRect(_primaryButton);
      final second = tester.getRect(_secondaryButton);
      expect(second.top, first.top);
      expect(second.left - first.right, theme.space.sm);

      await tester.pumpWidget(_themeHost(_widget(image: false)));
      final wrappedFirst = tester.getRect(_primaryButton);
      final wrappedSecond = tester.getRect(_secondaryButton);
      expect(wrappedSecond.top, greaterThan(wrappedFirst.top));
      expect(wrappedSecond.top - wrappedFirst.bottom, theme.space.xs2);
    });

    for (final side in StratumOverlaySide.values) {
      testWidgets('draws the tail 6 px out of the body on the ${side.name} '
          'side', (tester) async {
        await tester.pumpWidget(_themeHost(_widget()));
        final bare = tester.getSize(_subject);
        await tester.pumpWidget(_themeHost(_widget(tailSide: side)));
        final size = tester.getSize(_subject);
        final horizontal =
            side == StratumOverlaySide.start || side == StratumOverlaySide.end;
        expect(
          horizontal ? size.width - bare.width : size.height - bare.height,
          6,
        );
        final border = _border(tester);
        expect(border.tailWidth, 14);
        expect(border.tailHeight, 6);
      });
    }

    testWidgets(
      'draws the primary action shaded and the secondary action ghost',
      (tester) async {
        await tester.pumpWidget(_themeHost(_widget()));
        expect(
          tester.widget<StratumButton>(_primaryButton).style,
          StratumButtonStyle.shaded,
        );
        expect(
          tester.widget<StratumButton>(_secondaryButton).style,
          StratumButtonStyle.ghost,
        );
      },
    );

    testWidgets('draws the actions in the dark theme on a light bubble theme', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final dark = StratumTheme.of(
        tester.element(_subject),
        themeMode: ThemeMode.dark,
      );
      final label = tester.widget<Text>(
        find.descendant(of: _primaryButton, matching: find.text(_primary)),
      );
      expect(
        label.style!.color,
        isSameColorAs(dark.color.text.defaults.primary),
      );
    });
  });

  // The bubble moves and resizes nothing itself and has no custom style, so
  // the reduced motion and custom style rows have no test.
  group('StratumRichTooltip accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: Tab lands on the actions in order and '
        'shows the ring', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester, _primaryButton);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final primaryFocus = FocusManager.instance.primaryFocus!;
      expect(
        find.descendant(
          of: _primaryButton,
          matching: find.byWidgetPredicate(
            (widget) => widget is Focus && widget.focusNode == primaryFocus,
          ),
        ),
        findsWidgets,
      );
      expect(_ringColor(tester, _primaryButton), isNot(isSameColorAs(idle)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final secondaryFocus = FocusManager.instance.primaryFocus!;
      expect(secondaryFocus, isNot(primaryFocus));
      expect(
        find.descendant(
          of: _secondaryButton,
          matching: find.byWidgetPredicate(
            (widget) => widget is Focus && widget.focusNode == secondaryFocus,
          ),
        ),
        findsWidgets,
      );
      expect(_ringColor(tester, _secondaryButton), isNot(isSameColorAs(idle)));
    });

    testWidgets(
      'text scale: twice the text size shows no overflow and grows the bubble',
      (tester) async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _themeHost(_widget(image: false)),
        );
        await tester.pumpWidget(host(1));
        final normal = tester.getSize(_subject).height;
        await tester.pumpWidget(host(2));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, greaterThan(normal));
        expect(tester.getSize(_subject).width, _figmaWidth);
      },
    );

    testWidgets('target size: each action meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('screen reader: each action reads as a button with its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      for (final label in [_primary, _secondary]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: a bubble with actions reads as a region named '
        'by its title, holding the actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));

      final region = tester.getSemantics(find.bySemanticsLabel(_title));
      expect(region.getSemanticsData().role, SemanticsRole.region);
      for (final label in [_primary, _secondary]) {
        SemanticsNode? node = tester.getSemantics(find.bySemanticsLabel(label));
        while (node != null && !identical(node, region)) {
          node = node.parent;
        }
        expect(node, same(region));
      }
      handle.dispose();
    });

    testWidgets('screen reader: a title-less bubble takes the name of the '
        'trigger it sits in', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _themeHost(
          TooltipActionScope(
            onClose: () {},
            triggerLabel: 'Share',
            child: _widget(title: null),
          ),
        ),
      );

      final region = tester.getSemantics(find.bySemanticsLabel('Share'));
      expect(region.getSemanticsData().role, SemanticsRole.region);
      handle.dispose();
    });

    testWidgets('screen reader: a bubble with no action stays hidden from it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _themeHost(
          _widget(primaryActionLabel: null, secondaryActionLabel: null),
        ),
      );
      expect(find.bySemanticsLabel(_title), findsNothing);
      expect(find.bySemanticsLabel(_description), findsNothing);
      expect(find.bySemanticsLabel(_keyNames), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a bubble with actions leaves the key names to '
        'its trigger', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      expect(_shortcut, findsOneWidget);
      expect(find.bySemanticsLabel(_keyNames), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a disabled shortcut adds no node to a bubble '
        'with actions', (tester) async {
      final handle = tester.ensureSemantics();
      int regionNodes() {
        var count = 0;
        void visit(SemanticsNode node) {
          count++;
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(tester.getSemantics(find.bySemanticsLabel(_title)));
        return count;
      }

      await tester.pumpWidget(_themeHost(_widget()));
      final enabled = regionNodes();
      await tester.pumpWidget(
        _themeHost(
          _widget(shortcut: _share(disabled: true)),
          declared: [_share(disabled: true)],
        ),
      );

      expect(regionNodes(), enabled);
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final mode in ThemeMode.values.where(
          (mode) => mode != ThemeMode.system,
        )) {
          for (final highContrast in StratumHighContrastMode.values) {
            await tester.pumpWidget(
              _pageHost(_widget(), mode: mode, highContrast: highContrast),
            );
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: the bubble outline and the focus ring '
        'show as drawn strokes under high contrast', (tester) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(tailSide: StratumOverlaySide.bottom),
          highContrast: StratumHighContrastMode.on,
        ),
      );
      final side = _border(tester).side;
      expect(side.width, greaterThan(0));
      expect(side.color.a, greaterThan(0));
      expect(
        tester.renderObject(_shape),
        paints..something((method, arguments) {
          if (method != #drawPath) return false;
          final paint = arguments.whereType<Paint>().single;
          return paint.style == PaintingStyle.stroke &&
              paint.color.toARGB32() == side.color.toARGB32();
        }),
      );
      expect(
        find.descendant(
          of: _primaryButton,
          matching: find.byType(StratumFocusBorder),
        ),
        findsOneWidget,
      );
    });

    testWidgets('pointer and drag: each action completes by one tap', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _themeHost(
          _widget(
            onPrimaryPressed: () => presses++,
            onSecondaryPressed: () => presses++,
          ),
        ),
      );
      await tester.tap(_primaryButton);
      await tester.tap(_secondaryButton);
      expect(presses, 2);
    });

    testWidgets('mouse cursor: the actions show their button cursor and the '
        'bubble none of its own', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_themeHost(withCursorSentinel(_widget())));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      Future<MouseCursor> cursorAt(Offset location) async {
        await gesture.moveTo(location);
        await tester.pump();
        return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
          1,
        )!;
      }

      final bubble = tester.getRect(_subject);
      final basic = await cursorAt(bubble.topLeft + const Offset(2, 2));
      expect(basic, sentinelCursor);

      expect(
        await cursorAt(tester.getCenter(_primaryButton)),
        enabledTapCursor,
      );
      expect(
        await cursorAt(tester.getCenter(_secondaryButton)),
        enabledTapCursor,
      );
    });

    testWidgets('theme look: the stroke follows the theme', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final light = _border(tester).side.color;
      await tester.pumpWidget(_themeHost(_widget(), mode: ThemeMode.dark));
      expect(_border(tester).side.color, isNot(isSameColorAs(light)));
    });

    testWidgets('the caps sink while their keys are down', (tester) async {
      await tester.pumpWidget(_themeHost(_widget(image: false)));
      await tester.pumpAndSettle();
      final glyph = find.descendant(of: _shortcut, matching: find.text('K'));
      final rest = tester.getTopLeft(glyph).dy;

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK);
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(glyph).dy, greaterThan(rest));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    });
  });
}
