import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_glyph_colors.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_cap.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Save changes';
const List<WidgetSize> _drawnSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

/// One part's color under a scope mode, an explicit dark mode, and no mode.
class _ModeColors {
  const new({required this.scoped, required this.dark, required this.light});

  final Color scoped;
  final Color dark;
  final Color light;
}

Finder get _subject => find.byType(StratumButton);
Finder get _text => find.text(_label);
Finder get _leading => find.byIcon(PhosphorIconsRegular.check);
Finder get _trailing => find.byIcon(PhosphorIconsRegular.arrowRight);
Finder get _badge => find.byType(StratumBadge);
Finder get _shortcut => find.byType(StratumShortcutGroup);

const _primaryS = [StratumKey.primary(), StratumKey.character('S')];

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

/// A "save" shortcut that counts its runs in [runs].
StratumKeyboardShortcut _saveShortcut({
  List<int>? runs,
  bool disabled = false,
  List<StratumKey> keys = _primaryS,
}) => StratumKeyboardShortcut(
  id: 'save',
  keys: keys,
  disabled: disabled,
  onInvoked: () => runs?.add(1),
);

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says.
Widget _declared(
  Widget child, {
  List<StratumKeyboardShortcut>? declared,
  StratumShortcutHintVisibility visibility = .always,
  Map<String, StratumShortcutOverride> overrides = const {},
}) => ShortcutSetup(
  overrides: overrides,
  hintVisibility: visibility,
  child: StratumShortcutScope(
    shortcuts: declared ?? [_saveShortcut()],
    child: child,
  ),
);

/// [child] beside a focused box inside [_declared], so the shortcut's keys
/// reach the scope.
Widget _focusedInScope(
  Widget child, {
  required List<StratumKeyboardShortcut> declared,
}) => _declared(
  declared: declared,
  Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Focus(autofocus: true, child: SizedBox.square(dimension: 10)),
      child,
    ],
  ),
);

Future<void> _pressPrimaryS(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await tester.pump();
}

/// Whether the part [finder] finds draws in the disabled look.
bool _dims(WidgetTester tester, Finder finder) =>
    StratumDisabled.fadesOf(tester.element(finder.first));
Finder get _spinner => find.byType(StratumSpinnerIndeterminate);

Finder get _bar => find.descendant(
  of: _subject,
  matching: find.byType(LinearProgressIndicator),
);

Widget _widget({
  String label = _label,
  String? semanticLabel,
  StratumButtonStyle style = StratumButtonStyle.filledBrand,
  WidgetSize? size,
  IconData? leadingIcon,
  IconData? trailingIcon,
  String? badgeText,
  IconData? badgeIcon,
  StratumKeyboardShortcut? shortcut,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  String? loadingLabel,
  double? progress,
  double? customWidth,
  double? customHeight,
  VoidCallback? onPressed,
  StratumButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumButtonMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
  StratumProgressBarMetrics? progressBarMetrics,
}) => StratumButton(
  label: label,
  semanticLabel: semanticLabel,
  style: style,
  size: size,
  leadingIcon: leadingIcon,
  trailingIcon: trailingIcon,
  badgeText: badgeText,
  badgeIcon: badgeIcon,
  shortcut: shortcut,
  state: state,
  disabled: disabled,
  loading: loading,
  loadingLabel: loadingLabel,
  progress: progress,
  customWidth: customWidth,
  customHeight: customHeight,
  onPressed: onPressed ?? () {},
  customStyle: customStyle,
  themeMode: themeMode,
  metrics: metrics,
  spinnerMetrics: spinnerMetrics,
  progressBarMetrics: progressBarMetrics,
);

/// The package default theme data of [mode].
StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// [child] on the page background of [theme], else [fakeTheme]: contrast
/// reads against the surface an app paints behind the widget.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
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

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns.
Future<void> _withTargetPlatform(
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

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    );

/// The fills the button paints behind its content, outermost first.
List<Color> _fills(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

/// The color of the border the button paints, or null with no border.
Color? _borderColor(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The hover or press overlay over the button, or null while none shows.
Color? _overlay(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.position != DecorationPosition.foreground) continue;
    if (box.decoration case BoxDecoration(border: null, :final color?)) {
      return color;
    }
  }
  return null;
}

/// The style the button hands its box.
WidgetStyle _boxStyle(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(of: _subject, matching: find.byType(ContainerLayout)),
    )
    .style!;

/// The drop layers the box paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final dropShadow?)) ...dropShadow,
];

/// The filters of the backdrop blurs the button paints behind itself.
List<ui.ImageFilter?> _backdropFilters(WidgetTester tester) => [
  for (final blur in tester.widgetList<BackdropFilter>(
    find.descendant(of: _subject, matching: find.byType(BackdropFilter)),
  ))
    blur.filter,
];

Color _labelColor(WidgetTester tester, [Finder? finder]) =>
    tester.widget<Text>(finder ?? _text).style!.color!;

Color _iconColor(WidgetTester tester, Finder icon) =>
    tester.widget<Icon>(icon).color!;

String _loadingLabel(WidgetTester tester) =>
    builtInLabelsOf(tester.element(_subject)).loadingLabel;

/// Every node of the semantics tree, parents first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isButton);

Iterable<SemanticsNode> _busyNodes(WidgetTester tester) => _semanticsNodes(
  tester,
).where((node) => node.getSemanticsData().role == SemanticsRole.loadingSpinner);

/// The color of the ring the button's tap surface paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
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

/// The look [style] has in [theme]: fill, border, label, and icon colors of
/// the idle button, from the Figma Button frames.
({Color? fill, Color? border, Color label, Color icon}) _contract(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final color = theme.color;
  return switch (style) {
    StratumButtonStyle.filledBrand => (
      fill: color.button.primary.normal,
      border: color.border.control.solid,
      label: color.text.defaults.primaryOnColor,
      icon: color.icon.defaults.primaryOnColor,
    ),
    StratumButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      label: color.text.defaults.primary,
      icon: color.icon.defaults.primary,
    ),
    StratumButtonStyle.ghost => (
      fill: null,
      border: null,
      label: color.text.defaults.primary,
      icon: color.icon.defaults.primary,
    ),
    StratumButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      label: color.text.defaults.primary,
      icon: color.icon.defaults.primary,
    ),
    StratumButtonStyle.filled => (
      fill: color.button.filled.normal,
      border: color.border.control.solid,
      label: color.text.defaults.primaryInverse,
      icon: color.icon.defaults.primaryInverse,
    ),
    StratumButtonStyle.destructive => (
      fill: color.button.destructive.normal,
      border: color.border.control.destructive,
      label: color.text.color.negativeOnColor,
      icon: color.icon.color.negative,
    ),
  };
}

/// The hover and press tiers each Figma Button style binds over its idle
/// fill, and its hover bevel level. The Button's brand fill binds the strong
/// tiers where the icon button binds the plain ones.
({Color hover, Color press, List<BoxShadow> bevel}) _tiers(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final state = theme.color.state;
  final shadow = theme.shadow;
  return switch (style) {
    StratumButtonStyle.filledBrand => (
      hover: state.hoverStrong,
      press: state.pressStrong,
      bevel: shadow.hover,
    ),
    StratumButtonStyle.outline => (
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.ghost => (
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: const [],
    ),
    StratumButtonStyle.shaded => (
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.filled => (
      hover: state.hoverReverse,
      press: state.pressReverse,
      bevel: shadow.hover,
    ),
    StratumButtonStyle.destructive => (
      hover: state.hoverDestructive,
      press: state.pressDestructive,
      bevel: shadow.hoverDestructive,
    ),
  };
}

/// [tier] laid over [idle], or alone over no fill.
Color _laid(Color tier, Color? idle) =>
    idle == null ? tier : Color.alphaBlend(tier, idle);

/// The padding each drawn size gives the box, from the Figma Button rows,
/// read from the theme the mounted button sits under.
EdgeInsets _padding(WidgetTester tester, WidgetSize size) {
  final space = StratumTheme.of(tester.element(_subject)).space;
  return switch (size) {
    WidgetSize.small => EdgeInsets.symmetric(
      horizontal: space.xs,
      vertical: space.xs2,
    ),
    WidgetSize.medium => EdgeInsets.symmetric(
      horizontal: space.sm,
      vertical: space.xs2,
    ),
    WidgetSize.large => EdgeInsets.symmetric(
      horizontal: space.md,
      vertical: space.sm,
    ),
    _ => EdgeInsets.symmetric(horizontal: space.lg, vertical: 14),
  };
}

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_subject));
  return gesture;
}

/// The number of lines the paragraph of [text] lays out.
int _lineCount(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  return {for (final box in boxes) box.top.round()}.length;
}

/// The type size the label of the step [size] draws at.
double? _stepLabelSize(WidgetTester tester, WidgetSize size) => StratumTextStyle
    .body
    .size(StratumButtonMetrics.of(size).labelSize.value)
    .semiBold
    .build(tester.element(_text))
    .fontSize;

/// The type size the label draws at.
double? _labelSize(WidgetTester tester) =>
    tester.widget<Text>(_text).style!.fontSize;

/// A Thai label long enough to wrap at twice the text size.
const _longThaiLabel =
    'กำลังบันทึกข้อมูลการตั้งค่าทั้งหมด'
    'ของบัญชีผู้ใช้งานอย่างปลอดภัยโปรดรอสักครู่';

void main() {
  group('StratumButton accessibility gate', () {
    testWidgets(
      'mouse cursor: a mouse on the button shows the enabled tap cursor, '
      'the arrow while loading, and the forbidden cursor while '
      'disabled',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<SystemMouseCursor> cursor({
            bool disabled = false,
            bool loading = false,
          }) async {
            await tester.pumpWidget(
              themedHost(
                withCursorSentinel(
                  _widget(disabled: disabled, loading: loading),
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            return cursorAt(tester, tester.getCenter(_subject));
          }

          expect(await cursor(), enabledTapCursor);
          expect(await cursor(loading: true), SystemMouseCursors.basic);
          expect(
            tester
                .widget<InkWell>(
                  find.descendant(of: _subject, matching: find.byType(InkWell)),
                )
                .mouseCursor,
            SystemMouseCursors.basic,
          );
          expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
        });
      },
    );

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

    testWidgets(
      'keyboard and focus: Tab reaches the button and shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idle = _ringColor(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        expect(_ringColor(tester), isSameColorAs(fakeTheme.focus.outsideColor));
      },
    );

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets(
        'reduced motion: with $source reduced motion one frame after the '
        'pointer arrives the hovered look '
        "${reduced ? 'shows' : 'is still fading in'}",
        (tester) async {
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
              child: themedHost(_widget(style: StratumButtonStyle.outline)),
            ),
          );
          await _hover(tester);
          await tester.pump();
          final hovered = _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          );
          expect(
            _fills(tester),
            reduced
                ? [isSameColorAs(hovered)]
                : [isNot(isSameColorAs(hovered))],
          );
        },
      );
    }

    testWidgets(
      'text scale: twice the text size grows the button taller with no '
      'overflow',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: themedHost(_widget(size: WidgetSize.large)),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_subject).height, greaterThan(48));
        });
      },
    );

    testWidgets('text scale: a long Thai loading label keeps the size at '
        'twice the text size', (tester) async {
      final handle = tester.ensureSemantics();
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        MediaQuery host({required bool loading}) => MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _widget(loading: loading, loadingLabel: _longThaiLabel),
          ),
        );
        await tester.pumpWidget(host(loading: false));
        final idle = tester.getSize(_subject);
        await tester.pumpWidget(host(loading: true));
        expect(tester.takeException(), isNull);
        expect(_busyNodes(tester).single.label, _longThaiLabel);
        expect(tester.getSize(_subject), idle);
      });
      handle.dispose();
    });

    testWidgets('target size: the target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'screen reader: one button node reads the label with its enabled state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget()));
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            isButton: true,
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

    testWidgets('screen reader: the focused button reads focused', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the disabled button reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme '
      'for every style but the brand and destructive fills of the light themes',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = {
          'light': defaultThemeSet.light,
          'dark': defaultThemeSet.dark,
          'high contrast light': defaultThemeSet.highContrastLight,
          'high contrast dark': defaultThemeSet.highContrastDark,
        };
        const lightFills = {
          StratumButtonStyle.filledBrand,
          StratumButtonStyle.destructive,
        };
        for (final style in StratumButtonStyle.values) {
          for (final MapEntry(key: name, value: theme) in themes.entries) {
            if (lightFills.contains(style) && name.contains('light')) continue;
            await tester.pumpWidget(
              _pageHost(_widget(style: style), theme: theme),
            );
            await tester.pumpAndSettle();
            await expectLater(
              tester,
              meetsGuideline(textContrastGuideline),
              reason: '${style.name} in $name',
            );
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: exception, a custom foreground replaces the '
      'label and icon color of the brand and destructive fills whose Figma '
      'colors fall under the ratio in the light themes',
      (tester) async {
        const accessible = Color(0xFF000000);
        for (final style in [
          StratumButtonStyle.filledBrand,
          StratumButtonStyle.destructive,
        ]) {
          await tester.pumpWidget(
            themedHost(
              _widget(
                style: style,
                leadingIcon: PhosphorIconsRegular.check,
                customStyle: const StratumButtonCustomStyle(
                  foreground: accessible,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_labelColor(tester), isSameColorAs(accessible));
          expect(_iconColor(tester, _leading), isSameColorAs(accessible));
        }
      },
    );

    testWidgets(
      'color-only meaning: the destructive button shows its label and the '
      'busy button its spinner under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _highContrastHost(_widget(style: StratumButtonStyle.destructive)),
        );
        expect(_text, findsOneWidget);
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        await tester.pumpWidget(_highContrastHost(_widget(loading: true)));
        expect(_spinner, findsOneWidget);
        await tester.pumpWidget(
          _highContrastHost(_widget(loading: true, progress: 0.25)),
        );
        expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.25);
        handle.dispose();
      },
    );

    testWidgets('pointer and drag: a tap and Enter run the same action', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);
    });

    testWidgets(
      'theme look: the fill differs between the light and dark themes',
      (tester) async {
        Future<Color> fill(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(
              _widget(style: StratumButtonStyle.filled),
              theme: _themeOf(mode),
            ),
          );
          await tester.pumpAndSettle();
          return _fills(tester).single;
        }

        final light = await fill(ThemeMode.light);
        expect(await fill(ThemeMode.dark), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: one set field shows and the others keep the theme default',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                leadingIcon: PhosphorIconsRegular.check,
                customStyle: const StratumButtonCustomStyle(height: 64),
              ),
            ),
          );
          expect(tester.getSize(_subject).height, 64);
          expect(tester.getSize(_leading), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
                leadingIcon: PhosphorIconsRegular.check,
                customStyle: const StratumButtonCustomStyle(iconSide: 12),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(_leading), const Size.square(12));
          expect(tester.getSize(_subject).height, 40);
          await tester.pumpWidget(
            themedHost(
              _widget(
                leadingIcon: PhosphorIconsRegular.check,
                customStyle: const StratumButtonCustomStyle(
                  background: Color(0xFF123456),
                  foreground: Color(0xFF654321),
                  borderColor: Color(0xFF111111),
                  borderRadius: BorderRadius.zero,
                  padding: EdgeInsets.all(3),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_fills(tester), [isSameColorAs(const Color(0xFF123456))]);
          expect(_labelColor(tester), isSameColorAs(const Color(0xFF654321)));
          expect(
            _iconColor(tester, _leading),
            isSameColorAs(const Color(0xFF654321)),
          );
          expect(_borderColor(tester), isSameColorAs(const Color(0xFF111111)));
          expect(_boxStyle(tester).borderRadius, BorderRadius.zero);
          expect(_boxStyle(tester).padding, const EdgeInsets.all(3));
        });
      },
    );
  });

  group('StratumButton look', () {
    for (final style in StratumButtonStyle.values) {
      for (final size in _drawnSizes) {
        testWidgets('${style.name} at ${size.name} draws its Figma fill, '
            'border, foreground, height, and padding', (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(
              themedHost(
                _widget(
                  style: style,
                  size: size,
                  leadingIcon: PhosphorIconsRegular.check,
                ),
              ),
            );
            await tester.pumpAndSettle();
            final look = _contract(style, fakeTheme);
            expect(_fills(tester), [
              if (look.fill != null) isSameColorAs(look.fill!),
            ]);
            expect(
              _borderColor(tester),
              look.border == null ? isNull : isSameColorAs(look.border!),
            );
            expect(_labelColor(tester), isSameColorAs(look.label));
            expect(_iconColor(tester, _leading), isSameColorAs(look.icon));
            expect(
              tester.getSize(_subject).height,
              StratumButtonMetrics.of(size).height,
            );
            expect(_boxStyle(tester).padding, _padding(tester, size));
          });
        });
      }
    }

    testWidgets('an unset style draws the filled brand look', (tester) async {
      await tester.pumpWidget(
        themedHost(StratumButton(label: _label, onPressed: () {})),
      );
      expect(_fills(tester), [
        isSameColorAs(fakeTheme.color.button.primary.normal),
      ]);
    });

    testWidgets('an unset size draws the theme default size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        expect(tester.getSize(_subject).height, 40);
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.huge),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        await tester.pumpAndSettle();
        expect(tester.getSize(_subject).height, 56);
      });
    });

    for (final (size, height) in [
      (WidgetSize.extraTiny, 24.0),
      (WidgetSize.extraHuge, 56.0),
    ]) {
      testWidgets('the undrawn ${size.name} size takes the nearest drawn '
          'step', (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          expect(tester.getSize(_subject).height, height);
        });
      });
    }

    testWidgets('the extra tiny size takes the padding and corner radius of '
        'the tiny step', (tester) async {
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.extraTiny)));
      final tokens = StratumTheme.of(tester.element(_subject));
      final style = _boxStyle(tester);
      expect(style.borderRadius, BorderRadius.circular(tokens.radius.xs));
      expect(
        style.padding,
        EdgeInsets.symmetric(
          horizontal: tokens.space.xs3,
          vertical: tokens.space.xs4,
        ),
      );
    });

    for (final (size, radius) in [
      (WidgetSize.small, 'sm'),
      (WidgetSize.medium, 'md'),
      (WidgetSize.large, 'md'),
      (WidgetSize.huge, 'md'),
    ]) {
      testWidgets("the ${size.name} corner radius takes the theme's "
          'radius.$radius', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final tokens = StratumTheme.of(tester.element(_subject)).radius;
        expect(
          _boxStyle(tester).borderRadius,
          BorderRadius.circular(radius == 'sm' ? tokens.sm : tokens.md),
        );
      });
    }

    for (final size in _drawnSizes) {
      testWidgets('the ${size.name} label draws the Figma type size', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final style = tester.widget<Text>(_text).style!;
        final expected = StratumTextStyle.body
            .size(StratumButtonMetrics.of(size).labelSize.value)
            .semiBold
            .build(tester.element(_text));
        expect(style.fontSize, expected.fontSize);
        expect(style.fontWeight, FontWeight.w600);
      });
    }

    for (final (state, blurs) in [
      (FullWidgetState.normal, false),
      (FullWidgetState.hovered, false),
      (FullWidgetState.pressed, true),
    ]) {
      testWidgets('a ghost button blurs what sits behind it with the theme '
          'blur level 2 only while it paints a fill that is not its own hover '
          'fill: '
          '${state.name}', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: StratumButtonStyle.ghost, state: state)),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          _backdropFilters(tester),
          blurs ? [fakeTheme.blur.level2.blur] : isEmpty,
        );
      });
    }

    testWidgets('a hovered ghost button with a custom background keeps the '
        'theme blur level 2 behind its fill', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: StratumButtonStyle.ghost,
            state: FullWidgetState.hovered,
            customStyle: const StratumButtonCustomStyle(
              background: Color(0x33123456),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(_backdropFilters(tester), [fakeTheme.blur.level2.blur]);
    });

    for (final style in StratumButtonStyle.values.where(
      (style) => style != StratumButtonStyle.ghost,
    )) {
      testWidgets('${style.name} draws no blur behind it', (tester) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pump();
        expect(_backdropFilters(tester), isEmpty);
      });
    }

    testWidgets('a destructive label draws the theme text shadow and the '
        'other styles draw none', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.destructive)),
      );
      expect(tester.widget<Text>(_text).style!.shadows, isNotEmpty);
      await tester.pumpWidget(themedHost(_widget()));
      expect(tester.widget<Text>(_text).style!.shadows, anyOf(isNull, isEmpty));
    });

    testWidgets('metrics replace the step lengths and a custom style wins over '
        'them', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              leadingIcon: PhosphorIconsRegular.check,
              metrics: StratumButtonMetrics.of(WidgetSize.medium)
                  .copyWith(iconSide: 30, height: 60),
            ),
          ),
        );
        expect(tester.getSize(_leading), const Size.square(30));
        expect(tester.getSize(_subject).height, 60);
        await tester.pumpWidget(
          themedHost(
            _widget(
              leadingIcon: PhosphorIconsRegular.check,
              metrics: StratumButtonMetrics.of(WidgetSize.medium)
                  .copyWith(iconSide: 30),
              customStyle: const StratumButtonCustomStyle(iconSide: 14),
            ),
          ),
        );
        expect(tester.getSize(_leading), const Size.square(14));
      });
    });
  });

  group('StratumButton parts', () {
    testWidgets('a leading icon draws before the label at the step icon side', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(leadingIcon: PhosphorIconsRegular.check)),
        );
        expect(_leading, findsOneWidget);
        expect(_trailing, findsNothing);
        expect(tester.getSize(_leading), const Size.square(20));
        expect(
          tester.getCenter(_leading).dx,
          lessThan(tester.getCenter(_text).dx),
        );
      });
    });

    testWidgets('a trailing icon draws after the label at the step icon side', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: WidgetSize.large,
              trailingIcon: PhosphorIconsRegular.arrowRight,
            ),
          ),
        );
        expect(_trailing, findsOneWidget);
        expect(_leading, findsNothing);
        expect(tester.getSize(_trailing), const Size.square(24));
        expect(
          tester.getCenter(_trailing).dx,
          greaterThan(tester.getCenter(_text).dx),
        );
      });
    });

    for (final (style, variant, color) in [
      (
        StratumButtonStyle.filledBrand,
        StratumBadgeVariant.subtle,
        StratumBadgeColor.brand,
      ),
      (
        StratumButtonStyle.outline,
        StratumBadgeVariant.subtle,
        StratumBadgeColor.black,
      ),
      (
        StratumButtonStyle.ghost,
        StratumBadgeVariant.subtle,
        StratumBadgeColor.black,
      ),
      (
        StratumButtonStyle.shaded,
        StratumBadgeVariant.subtle,
        StratumBadgeColor.black,
      ),
      (
        StratumButtonStyle.filled,
        StratumBadgeVariant.filled,
        StratumBadgeColor.black,
      ),
      (
        StratumButtonStyle.destructive,
        StratumBadgeVariant.filled,
        StratumBadgeColor.red,
      ),
    ]) {
      testWidgets('${style.name} draws the small badge in the look its Figma '
          'frame binds', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, badgeText: '233')),
        );
        final badge = tester.widget<StratumBadge>(_badge);
        expect(badge.label, '233');
        expect(badge.variant, variant);
        expect(badge.badgeColor, color);
        expect(badge.size, WidgetSize.small);
        expect(
          tester.getCenter(_badge).dx,
          greaterThan(tester.getCenter(_text).dx),
        );
      });
    }

    testWidgets('no badge text draws no badge', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(_badge, findsNothing);
    });

    testWidgets('draws the badge icon before the badge text', (tester) async {
      final icon = find.descendant(
        of: _badge,
        matching: find.byIcon(PhosphorIconsRegular.checkCircle),
      );
      final text = find.descendant(of: _badge, matching: find.text('233'));
      await tester.pumpWidget(
        themedHost(
          _widget(
            badgeText: '233',
            badgeIcon: PhosphorIconsRegular.checkCircle,
          ),
        ),
      );
      expect(icon, findsOneWidget);
      expect(tester.getRect(icon).left, lessThan(tester.getRect(text).left));
      await tester.pumpWidget(
        themedHost(
          _widget(
            badgeText: '233',
            badgeIcon: PhosphorIconsRegular.checkCircle,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getRect(icon).right,
        greaterThan(tester.getRect(text).right),
      );
    });

    testWidgets('ignores the badge icon when no badge text is set', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(badgeIcon: PhosphorIconsRegular.checkCircle)),
      );
      expect(_badge, findsNothing);
      expect(find.byIcon(PhosphorIconsRegular.checkCircle), findsNothing);
    });

    testWidgets('text scale: a badge with an icon renders with no overflow at '
        'twice the text size', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            _widget(
              badgeText: '233',
              badgeIcon: PhosphorIconsRegular.checkCircle,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(PhosphorIconsRegular.checkCircle), findsOneWidget);
    });

    for (final (style, onColor) in [
      (StratumButtonStyle.filledBrand, true),
      (StratumButtonStyle.outline, false),
      (StratumButtonStyle.filled, true),
      (StratumButtonStyle.destructive, false),
    ]) {
      testWidgets('${style.name} draws a subtle small shortcut group with '
          'onColor $onColor', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _declared(_widget(style: style, shortcut: _saveShortcut())),
          ),
        );
        final group = tester.widget<StratumShortcutGroup>(_shortcut);
        expect(group.keys, const [
          StratumKey.command(),
          StratumKey.character('S'),
        ]);
        expect(group.style, StratumShortcutStyle.subtle);
        expect(group.size, WidgetSize.small);
        expect(group.onColor, onColor);
      }, variant: _macOS);
    }

    testWidgets('no shortcut keys draw no shortcut group', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(_shortcut, findsNothing);
    });

    testWidgets('the shortcut keys run the scope action and never onPressed', (
      tester,
    ) async {
      final runs = <int>[];
      var presses = 0;
      final save = _saveShortcut(runs: runs);
      await tester.pumpWidget(
        themedHost(
          _focusedInScope(
            _widget(shortcut: save, onPressed: () => presses++),
            declared: [save],
          ),
        ),
      );
      await _pressPrimaryS(tester);
      expect(runs, hasLength(1));
      expect(presses, 0);
      expect(tester.takeException(), isNull);
    }, variant: _macOS);

    testWidgets('every part draws at once without overflow', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _declared(
            _widget(
              leadingIcon: PhosphorIconsRegular.check,
              trailingIcon: PhosphorIconsRegular.arrowRight,
              badgeText: '3',
              shortcut: _saveShortcut(),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_leading, findsOneWidget);
      expect(_trailing, findsOneWidget);
      expect(_badge, findsOneWidget);
      expect(_shortcut, findsOneWidget);
    });
  });

  group('StratumButton hover and press', () {
    for (final style in StratumButtonStyle.values) {
      for (final forced in [false, true]) {
        testWidgets(
          '${style.name} draws its hover fill and the bevel of its Figma '
          'hovered frame under ${forced ? 'a forced state' : 'a pointer'}',
          (tester) async {
            final tiers = _tiers(style, fakeTheme);
            final idle = _contract(style, fakeTheme).fill;
            await tester.pumpWidget(
              themedHost(
                _widget(
                  style: style,
                  state: forced
                      ? FullWidgetState.hovered
                      : FullWidgetState.normal,
                ),
              ),
            );
            if (!forced) {
              expect(_bevel(tester), isEmpty);
              await _hover(tester);
            }
            await tester.pumpAndSettle();
            expect(_bevel(tester), tiers.bevel);
            expect(_overlay(tester), isNull);
            expect(_fills(tester), [isSameColorAs(_laid(tiers.hover, idle))]);
          },
        );
      }

      testWidgets('${style.name} draws its press fill and no bevel under a '
          'press', (tester) async {
        final tiers = _tiers(style, fakeTheme);
        final idle = _contract(style, fakeTheme).fill;
        await tester.pumpWidget(
          themedHost(_widget(style: style, state: FullWidgetState.pressed)),
        );
        await tester.pumpAndSettle();
        expect(_bevel(tester), isEmpty);
        expect(_overlay(tester), isNull);
        expect(_fills(tester), [isSameColorAs(_laid(tiers.press, idle))]);
      });

      testWidgets('${style.name} with no onPressed keeps its look and shows '
          'no hover or press under a pointer', (tester) async {
        final idle = _contract(style, fakeTheme).fill;
        await tester.pumpWidget(
          themedHost(StratumButton(label: _label, style: style)),
        );
        final gesture = await _hover(tester);
        await tester.pump();
        expect(_boxStyle(tester).dropShadow, isEmpty);
        await tester.pumpAndSettle();
        expect(_bevel(tester), isEmpty);
        expect(_overlay(tester), isNull);
        expect(_fills(tester), [if (idle != null) isSameColorAs(idle)]);
        await gesture.down(tester.getCenter(_subject));
        await tester.pumpAndSettle();
        expect(_bevel(tester), isEmpty);
        expect(_fills(tester), [if (idle != null) isSameColorAs(idle)]);
        await gesture.up();
      });
    }

    testWidgets('the bevel stays off under a press', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_bevel(tester), fakeTheme.shadow.hover);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      await gesture.up();
    });

    for (final (label, disabled, loading) in [
      ('disabled', true, false),
      ('busy', false, true),
    ]) {
      testWidgets('the bevel stays off while $label', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              state: FullWidgetState.hovered,
              disabled: disabled,
              loading: loading,
            ),
          ),
        );
        await _hover(tester);
        await tester.pump(const Duration(milliseconds: 500));
        expect(_bevel(tester), isEmpty);
      });
    }

    testWidgets('a forced hovered state hands the theme hover level to the box '
        'as its drop shadow', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.hovered)),
      );
      expect(_boxStyle(tester).dropShadow, fakeTheme.shadow.hover);
    });

    testWidgets('the hover change runs on the theme fast level with the sine '
        'curve', (tester) async {
      final theme = motionTheme(standard: const StratumNamedCurve('easeIn'));
      expect(theme.animation.fast.curve, Curves.easeIn);
      await tester.pumpWidget(themedHost(_widget(), theme: theme));
      final animation = _boxStyle(tester).animationStyle!;
      expect(animation.duration, theme.animation.fast.duration);
      expect(animation.curve, Curves.easeInOutSine);
      expect(animation.reverseCurve, Curves.easeInOutSine);
    });

    testWidgets('reduced motion: the bevel and fill jump with motion '
        'reduced', (tester) async {
      Widget host(FullWidgetState state) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(
          _widget(style: StratumButtonStyle.outline, state: state),
        ),
      );
      await tester.pumpWidget(host(FullWidgetState.normal));
      expect(_boxStyle(tester).animationStyle, AnimationStyle.noAnimation);
      await tester.pumpWidget(host(FullWidgetState.hovered));
      await tester.pump();
      expect(_bevel(tester), fakeTheme.shadow.hoverLight);
      expect(_fills(tester), [
        isSameColorAs(
          _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          ),
        ),
      ]);
    });

    testWidgets('a custom background keeps its fill and gets the tap surface '
        'overlay on hover', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            customStyle: const StratumButtonCustomStyle(
              background: Color(0xFF123456),
            ),
          ),
        ),
      );
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(const Color(0xFF123456))]);
      expect(_overlay(tester), isSameColorAs(fakeTheme.color.state.hover));
    });

    testWidgets('the hover fill passes between the idle and hover fills '
        'half way through the change', (tester) async {
      final idle = fakeTheme.color.background.control.input;
      final hover = _laid(fakeTheme.color.state.hoverLight, idle);
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.outline)),
      );
      await _hover(tester);
      await tester.pump();
      await tester.pump(fakeTheme.animation.fast.duration! ~/ 2);
      final fill = _fills(tester).single;
      expect(fill, isNot(isSameColorAs(idle)));
      expect(fill, isNot(isSameColorAs(hover)));
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(hover)]);
    });

    testWidgets('turning disabled on mid-hover drops the bevel and hover '
        'fill on the next frame, a tap runs nothing, and enabled again after '
        'the pointer leaves the button shows its idle look', (tester) async {
      var presses = 0;
      Widget host({required bool disabled}) => themedHost(
        _widget(
          style: StratumButtonStyle.outline,
          disabled: disabled,
          onPressed: () => presses++,
        ),
      );
      await tester.pumpWidget(host(disabled: false));
      final pointer = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_boxStyle(tester).dropShadow, fakeTheme.shadow.hoverLight);
      await tester.pumpWidget(host(disabled: true));
      expect(_boxStyle(tester).dropShadow, isEmpty);
      expect(
        _boxStyle(tester).backgroundColor,
        isSameColorAs(fakeTheme.color.background.control.input),
      );
      await tester.tap(_subject, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(presses, 0);
      await pointer.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      expect(_fills(tester), [
        isSameColorAs(fakeTheme.color.background.control.input),
      ]);
    });

    testWidgets('turning disabled on mid-press drops the press fill on the '
        'next frame, the release runs nothing, and enabled again shows its '
        'idle look', (tester) async {
      var presses = 0;
      Widget host({required bool disabled}) => themedHost(
        _widget(
          style: StratumButtonStyle.outline,
          disabled: disabled,
          onPressed: () => presses++,
        ),
      );
      final idle = fakeTheme.color.background.control.input;
      await tester.pumpWidget(host(disabled: false));
      final gesture = await tester.startGesture(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(
        _boxStyle(tester).backgroundColor,
        isSameColorAs(_laid(fakeTheme.color.state.pressLight, idle)),
      );
      await tester.pumpWidget(host(disabled: true));
      expect(_boxStyle(tester).backgroundColor, isSameColorAs(idle));
      expect(_boxStyle(tester).dropShadow, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(presses, 0);
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      expect(_fills(tester), [isSameColorAs(idle)]);
    });
  });

  group('StratumButton activation', () {
    testWidgets('a disabled button dims and runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(_widget(disabled: true, onPressed: () => presses++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(_subject, warnIfMissed: false);
      expect(presses, 0);
      final dimming = find
          .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
          .first;
      expect(
        tester.widget<AnimatedOpacity>(dimming).opacity,
        fakeTheme.opacity.disabled,
      );
    });

    testWidgets('a tap runs onPressed once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.tap(_subject);
      expect(presses, 1);
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on the focused button runs onPressed', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: () => presses++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(presses, 1);
      });
    }

    testWidgets('a button with no onPressed takes no Tab stop and reads as no '
        'activatable button', (tester) async {
      final handle = tester.ensureSemantics();
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StratumButton(label: _label),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 10, height: 10),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(other.hasFocus, isTrue);
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isFalse);
      expect(data.flagsCollection.isEnabled.name, 'none');
      handle.dispose();
    });

    for (final (name, build) in <(String, Widget Function())>[
      ('label', () => _widget(label: '')),
      ('semanticLabel', () => _widget(semanticLabel: '')),
      ('loadingLabel', () => _widget(loadingLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumButton.$name'));
      });
    }
  });

  group('StratumButton busy and progress', () {
    for (final style in StratumButtonStyle.values) {
      testWidgets('the busy ${style.name} spinner draws the Figma arc color', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        final indicator = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: _spinner,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        final icon = fakeTheme.color.icon;
        final expected = style == StratumButtonStyle.destructive
            ? icon.color.negativeOnColor.withValues(alpha: 0.5)
            : icon.defaults.tertiary;
        expect(indicator.valueColor!.value, isSameColorAs(expected));
      });
    }
    testWidgets('a busy button keeps its width and height with every part '
        'given', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        Widget build({bool loading = false, double? progress}) => _declared(
          _widget(
            leadingIcon: PhosphorIconsRegular.check,
            trailingIcon: PhosphorIconsRegular.arrowRight,
            badgeText: '12',
            shortcut: _saveShortcut(),
            loading: loading,
            progress: progress,
          ),
        );
        await tester.pumpWidget(themedHost(build()));
        final idle = tester.getSize(_subject);
        await tester.pumpWidget(themedHost(build(loading: true)));
        expect(tester.getSize(_subject), idle);
        await tester.pumpWidget(
          themedHost(build(loading: true, progress: 0.4)),
        );
        expect(tester.getSize(_subject), idle);
      });
    });

    testWidgets('a busy button hides its label, icons, badge, and shortcut '
        'from the eye and the screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _declared(
            _widget(
              loading: true,
              leadingIcon: PhosphorIconsRegular.check,
              trailingIcon: PhosphorIconsRegular.arrowRight,
              badgeText: '12',
              shortcut: _saveShortcut(),
            ),
          ),
        ),
      );
      for (final part in [_text, _leading, _trailing, _badge, _shortcut]) {
        final hidden = find.ancestor(of: part, matching: find.byType(Opacity));
        expect(tester.widget<Opacity>(hidden.first).opacity, 0);
        expect(
          find.ancestor(of: part, matching: find.byType(ExcludeSemantics)),
          findsWidgets,
        );
      }
      expect(find.bySemanticsLabel(RegExp(r'^12$')), findsNothing);
      handle.dispose();
    });

    testWidgets('a busy button runs nothing on a tap, Enter, or Space and '
        'shows no press overlay', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 0);
      final gesture = await _hover(tester);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_overlay(tester), isNull);
      await gesture.up();
    });

    testWidgets('a busy ghost button shows no hover or press fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost, loading: true)),
      );
      final gesture = await _hover(tester);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_fills(tester), isEmpty);
      await gesture.up();
    });

    testWidgets('a button turned busy while focused keeps its focus, button '
        'role, and enabled flag, and Tab still stops on it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pumpWidget(_keyboardHost(_widget(loading: true)));
      await tester.pump();
      final focused = matchesSemantics(
        label: _label,
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        isFocused: true,
        hasTapAction: true,
        hasFocusAction: true,
      );
      expect(tester.getSemantics(find.bySemanticsLabel(_label)), focused);
      await tester.pumpWidget(_keyboardHost(_widget(loading: true)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(tester.getSemantics(find.bySemanticsLabel(_label)), focused);
      handle.dispose();
    });

    testWidgets('a busy button draws the spinner centered in place of its '
        'parts', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(leadingIcon: PhosphorIconsRegular.check, loading: true),
        ),
      );
      expect(_spinner, findsOneWidget);
      expect(_bar, findsNothing);
      expect(tester.getCenter(_spinner), tester.getCenter(_subject));
    });

    for (final (style, token) in [
      (StratumButtonStyle.filledBrand, 'gray'),
      (StratumButtonStyle.outline, 'input'),
      (StratumButtonStyle.shaded, 'gray'),
      (StratumButtonStyle.filled, 'gray'),
      (StratumButtonStyle.destructive, 'negative'),
    ]) {
      testWidgets('a busy ${style.name} button swaps its fill for the busy '
          'fill', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        final background = fakeTheme.color.background;
        final fill = switch (token) {
          'gray' => background.subtle.gray,
          'negative' => background.subtle.negative,
          _ => background.control.input,
        };
        expect(_fills(tester), [isSameColorAs(fill)]);
      });
    }

    testWidgets('a progress value draws the bar at that fraction in place of '
        'the spinner', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.4)),
      );
      expect(_bar, findsOneWidget);
      expect(_spinner, findsNothing);
      expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.4);
      expect(tester.getCenter(_bar), tester.getCenter(_subject));
      expect(tester.getSize(_bar).height, 2);
    });

    for (final style in StratumButtonStyle.values) {
      testWidgets('a progress bar on a busy ${style.name} button draws the '
          'Figma fill on the default border track', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true, progress: 0.4)),
        );
        final bar = tester.widget<LinearProgressIndicator>(_bar);
        final color = fakeTheme.color;
        final fill = style == StratumButtonStyle.destructive
            ? color.icon.color.negativeOnColor.withValues(alpha: 0.5)
            : color.background.defaults.normalInverse;
        expect(bar.color, isSameColorAs(fill));
        expect(
          bar.backgroundColor,
          isSameColorAs(color.border.defaults.normal),
        );
      });
    }

    testWidgets('a progress value draws nothing while the button is idle', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(progress: 0.4)));
      expect(_bar, findsNothing);
      expect(_spinner, findsNothing);
      expect(_text, findsOneWidget);
    });

    for (final (progress, bar, percent) in [
      (-0.5, 0.0, '0%'),
      (1.7, 1.0, '100%'),
      (double.infinity, 1.0, '100%'),
      (double.nan, null, null),
    ]) {
      testWidgets('a progress of $progress draws '
          '${bar == null ? 'the spinner with no bar' : 'a bar at $bar'} and '
          'reads ${percent ?? 'the loading label'}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: progress)),
        );
        expect(tester.takeException(), isNull);
        if (bar == null) {
          expect(_bar, findsNothing);
          expect(_spinner, findsOneWidget);
          expect(_busyNodes(tester).single.label, _loadingLabel(tester));
        } else {
          expect(tester.widget<LinearProgressIndicator>(_bar).value, bar);
          expect(_spinner, findsNothing);
          expect(_busyNodes(tester).single.value, percent);
        }
        handle.dispose();
      });
    }

    testWidgets('screen reader: the name, then the loading label, in one '
        'button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, contains(_label));
      final busy = _busyNodes(tester).single;
      expect(busy.label, _loadingLabel(tester));
      expect(busy.getSemanticsData().flagsCollection.isButton, isFalse);
      final reads = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.getSemanticsData().label)
          .where((label) => label.isNotEmpty)
          .toList();
      expect(
        reads.indexWhere((read) => read.contains(_label)),
        lessThan(reads.indexOf(_loadingLabel(tester))),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the name, then the percent while progress '
        'shows, in one button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.4)),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, contains(_label));
      final busy = _busyNodes(tester).single;
      expect(busy.value, '40%');
      expect(busy.label, isNot(contains(_loadingLabel(tester))));
      handle.dispose();
    });

    testWidgets('screen reader: a given loading label reads after the name '
        'and the percent replaces it while progress shows', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(loading: true, loadingLabel: 'Saving')),
      );
      expect(_busyNodes(tester).single.label, 'Saving');
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, loadingLabel: 'Saving', progress: 0.4),
        ),
      );
      final busy = _busyNodes(tester).single;
      expect(busy.value, '40%');
      expect(busy.label, isNot(contains('Saving')));
      handle.dispose();
    });

    testWidgets('screen reader: an idle button holds no busy node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_busyNodes(tester), isEmpty);
      handle.dispose();
    });

    testWidgets('a busy and disabled button reads disabled, shows the busy '
        'look, and runs nothing', (tester) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, disabled: true, onPressed: () => presses++),
        ),
      );
      await tester.tap(_subject, warnIfMissed: false);
      expect(presses, 0);
      expect(_spinner, findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('a busy button with no onPressed stays inert and out of the '
        'Tab order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(const StratumButton(label: _label, loading: true)),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('reduced motion: the spinner stops on a still frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_widget(loading: true)),
        ),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: _spinner,
          matching: find.byType(CircularProgressIndicator),
        ),
      );
      expect(indicator.value, isNotNull);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('turning loading off restores the idle look and the input', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      expect(presses, 0);
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.pumpAndSettle();
      expect(_spinner, findsNothing);
      expect(_text, findsOneWidget);
      expect(_fills(tester), [
        isSameColorAs(
          _contract(StratumButtonStyle.filledBrand, fakeTheme).fill!,
        ),
      ]);
      await tester.tap(_subject);
      expect(presses, 1);
    });

    for (final (size, arc) in [
      (WidgetSize.small, 8.0),
      (WidgetSize.medium, 16.0),
      (WidgetSize.large, 16.0),
      (WidgetSize.huge, 20.0),
    ]) {
      testWidgets('the busy arc of the ${size.name} step draws $arc px inside '
          'a 4 px inset', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size, loading: true)));
        final indicator = tester.widget<CircularProgressIndicator>(
          find.descendant(
            of: _spinner,
            matching: find.byType(CircularProgressIndicator),
          ),
        );
        expect(indicator.padding, const EdgeInsets.all(4));
        expect(indicator.constraints?.maxWidth, arc);
      });
    }

    testWidgets('spinnerMetrics and progressBarMetrics set the arc and the '
        'bar', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            loading: true,
            spinnerMetrics: StratumSpinnerMetrics.of(WidgetSize.medium)
                .copyWith(stroke: 4),
          ),
        ),
      );
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.descendant(
                of: _spinner,
                matching: find.byType(CircularProgressIndicator),
              ),
            )
            .strokeWidth,
        4,
      );
      await tester.pumpWidget(
        themedHost(
          _widget(
            loading: true,
            progress: 0.4,
            progressBarMetrics: StratumProgressBarMetrics.of(WidgetSize.small)
                .copyWith(thickness: 6),
          ),
        ),
      );
      expect(tester.getSize(_bar).height, 6);
    });
  });

  group('StratumButton width and label wrapping', () {
    testWidgets('a loose parent gives a button as wide as its content', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.large)));
        final metrics = StratumButtonMetrics.of(WidgetSize.large);
        final expected =
            tester.getSize(_text).width +
            2 * metrics.labelPadding +
            _padding(tester, WidgetSize.large).horizontal;
        expect(tester.getSize(_subject).width, moreOrLessEquals(expected));
        expect(_lineCount(tester, _text), 1);
      });
    });

    testWidgets('a tight parent fills its width with the content centered', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 320, child: _widget(size: WidgetSize.large)),
          ),
        );
        expect(tester.getSize(_subject).width, 320);
        expect(tester.getSize(_subject).height, 48);
        expect(
          tester.getCenter(_text).dx,
          moreOrLessEquals(tester.getCenter(_subject).dx),
        );
      });
    });

    testWidgets('a button in a row with unbounded width hugs its content', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [_widget(size: WidgetSize.large)],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, lessThan(400));
    });

    testWidgets('buttons in an intrinsic-width column share the wider width', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              crossAxisIntrinsic: true,
              children: [
                _widget(label: 'Save'),
                _widget(label: 'Save all of the changes'),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final sizes = tester
            .widgetList<StratumButton>(_subject)
            .map((button) => tester.getSize(find.byWidget(button)).width)
            .toSet();
        expect(sizes, hasLength(1));
      });
    });

    testWidgets('a label that does not fit the width wraps and the button '
        'grows taller', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 140,
              child: _widget(
                size: WidgetSize.large,
                label: 'Save all of the changes now',
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final text = find.text('Save all of the changes now');
        expect(_lineCount(tester, text), greaterThan(1));
        expect(tester.getSize(_subject).width, 140);
        expect(tester.getSize(_subject).height, greaterThan(48));
      });
    });

    testWidgets('twice the text size wraps the label in a narrow parent and '
        'grows the button taller', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SizedBox(width: 160, child: _widget(size: WidgetSize.large)),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(48));
      });
    });

    testWidgets('a long Thai label wraps with no overflow', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 200, child: _widget(label: _longThaiLabel))),
      );
      expect(tester.takeException(), isNull);
      expect(_lineCount(tester, find.text(_longThaiLabel)), greaterThan(1));
    });

    testWidgets('the label is never cut with an ellipsis or a line limit', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 120,
            child: _widget(
              label: 'Save all of the changes now',
              leadingIcon: PhosphorIconsRegular.check,
            ),
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.overflow == TextOverflow.ellipsis ||
                  widget.maxLines != null),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: _subject,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is RichText &&
                (widget.overflow == TextOverflow.ellipsis ||
                    widget.maxLines != null),
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('the label wraps with no ellipsis under an ancestor text '
        'style that keeps text to one cut line', (tester) async {
      const label = 'Save all of the changes now';
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            DefaultTextStyle(
              style: const TextStyle(),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: SizedBox(
                width: 140,
                child: _widget(size: WidgetSize.large, label: label),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, find.text(label)), greaterThan(1));
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        expect(paragraph.maxLines, isNull);
        expect(paragraph.softWrap, isTrue);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
      });
    });

    testWidgets('a width narrower than the icons, badge, and shortcut clips '
        'the content at its edge with no overflow and keeps the name whole', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final save = _saveShortcut(keys: const [StratumKey.character('S')]);
      for (final host in [
        (Widget child) => SizedBox(width: 40, child: child),
        (Widget child) => Align(child: child),
      ]) {
        await tester.pumpWidget(
          themedHost(
            host(
              _declared(
                declared: [save],
                _widget(
                  leadingIcon: PhosphorIconsRegular.check,
                  trailingIcon: PhosphorIconsRegular.arrowRight,
                  badgeText: '12',
                  shortcut: save,
                  customWidth: 20,
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          _buttonNodes(tester).single.getSemanticsData().label,
          '$_label 12, S',
        );
        expect(tester.renderObject(_subject), paints..clipRect());
      }
      handle.dispose();
    });

    testWidgets('under right-to-left text the leading icon sits at the right '
        'and the trailing icon, badge, and shortcut follow to the left', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _declared(
            _widget(
              leadingIcon: PhosphorIconsRegular.check,
              trailingIcon: PhosphorIconsRegular.arrowRight,
              badgeText: '12',
              shortcut: _saveShortcut(),
            ),
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(tester.takeException(), isNull);
      final order = [
        _leading,
        _text,
        _badge,
        _shortcut,
        _trailing,
      ].map((finder) => tester.getCenter(finder).dx).toList();
      expect(order, [...order]..sort((a, b) => b.compareTo(a)));
      final box = tester.getRect(_subject);
      final padding = _padding(tester, WidgetSize.medium);
      expect(
        tester.getRect(_leading).right,
        moreOrLessEquals(box.right - padding.right),
      );
      expect(
        tester.getRect(_trailing).left,
        moreOrLessEquals(box.left + padding.left),
      );
    });

    testWidgets('text scale: three times the text size wraps the label with '
        'every part on and grows the button with no overflow', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(3)),
            child: themedHost(
              SizedBox(
                width: 320,
                child: _declared(
                  _widget(
                    size: WidgetSize.large,
                    leadingIcon: PhosphorIconsRegular.check,
                    trailingIcon: PhosphorIconsRegular.arrowRight,
                    badgeText: '12',
                    shortcut: _saveShortcut(),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(48));
      });
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('target size: a one-letter small button on '
          '${platform.name} meets the platform tap target guideline', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(platform, () async {
          await tester.pumpWidget(
            themedHost(_widget(label: 'X', size: WidgetSize.small)),
          );
          await expectLater(
            tester,
            meetsGuideline(
              platform == TargetPlatform.iOS
                  ? iOSTapTargetGuideline
                  : androidTapTargetGuideline,
            ),
          );
        });
        handle.dispose();
      });
    }
  });

  group('StratumButton tiny size', () {
    testWidgets('the tiny size draws the Figma box, type, and icon', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: WidgetSize.tiny,
              leadingIcon: PhosphorIconsRegular.check,
            ),
          ),
        );
        final style = _boxStyle(tester);
        expect(tester.getSize(_subject).height, 24);
        expect(style.borderRadius, BorderRadius.circular(6));
        expect(
          style.padding,
          const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        );
        expect(tester.getSize(_leading), const Size.square(16));
        final label = tester.widget<Text>(_text).style!;
        final small = StratumTextStyle.body
            .size(StratumButtonMetrics.of(WidgetSize.small).labelSize.value)
            .semiBold
            .build(tester.element(_text));
        expect(label.fontSize, small.fontSize);
        expect(label.fontWeight, FontWeight.w600);
      });
    });

    testWidgets('a tiny button with a badge and shortcut caps stays 24 px '
        'high, idle and busy', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final (loading, progress) in [
          (false, null),
          (true, null),
          (true, 0.5),
        ]) {
          await tester.pumpWidget(
            themedHost(
              _declared(
                _widget(
                  size: WidgetSize.tiny,
                  badgeText: '3',
                  shortcut: _saveShortcut(),
                  loading: loading,
                  progress: progress,
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_subject).height, 24);
        }
      });
    });

    testWidgets('a tiny theme default with no size draws a 24 px button', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.tiny),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        expect(tester.getSize(_subject).height, 24);
      });
    });

    for (final (platform, reaches) in [
      (TargetPlatform.iOS, 1),
      (TargetPlatform.android, 1),
      (TargetPlatform.macOS, 0),
    ]) {
      testWidgets('target size: a press 20 px above the middle of a tiny '
          'button on ${platform.name} runs it $reaches times', (tester) async {
        var presses = 0;
        await _withTargetPlatform(platform, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(size: WidgetSize.tiny, onPressed: () => presses++),
            ),
          );
          final middle = tester.getCenter(_subject);
          await tester.tapAt(middle - const Offset(0, 20));
          expect(presses, reaches);
          await tester.tapAt(middle);
          expect(presses, reaches + 1);
        });
      });
    }

    testWidgets('target size: a tiny button drawn under 24 px keeps the '
        'platform tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: WidgetSize.tiny,
              customStyle: const StratumButtonCustomStyle(
                height: 16,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
      handle.dispose();
    });

    testWidgets('a custom height under 32 takes the tiny step and one of 32 '
        'stays small', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final (height, side, radius) in [
          (20.0, 6.0, 6.0),
          (32.0, 10.0, 8.0),
        ]) {
          await tester.pumpWidget(themedHost(_widget(customHeight: height)));
          final style = _boxStyle(tester);
          final padding = style.padding! as EdgeInsets;
          expect(padding.left, side);
          expect(style.borderRadius, BorderRadius.circular(radius));
        }
      });
    });

    testWidgets('text scale: a tiny button grows at twice the text size with '
        'no overflow', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.tiny)));
        expect(tester.getSize(_subject).height, 24);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget(size: WidgetSize.tiny)),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, greaterThan(24));
      });
    });
  });

  group('StratumButton naming', () {
    testWidgets('the label names the one button node when no semantic label '
        'is set', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, _label);
      handle.dispose();
    });

    testWidgets('the semantic label replaces the label as the name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Save address changes')),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, 'Save address changes');
      expect(find.bySemanticsLabel(_label), findsNothing);
      handle.dispose();
    });

    testWidgets('the badge text follows the name in the one button node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(badgeText: '233')));
      expect(_buttonNodes(tester), hasLength(1));
      final label = _buttonNodes(tester).single.label;
      expect(label, startsWith(_label));
      expect(label, endsWith('233'));
      handle.dispose();
    });

    testWidgets('screen reader: the badge icon adds nothing to the name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(badgeText: '233')));
      final plain = _buttonNodes(tester).single.label;
      await tester.pumpWidget(
        themedHost(
          _widget(
            badgeText: '233',
            badgeIcon: PhosphorIconsRegular.checkCircle,
          ),
        ),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, plain);
      handle.dispose();
    });

    testWidgets('the semantic label then the badge text name a loading '
        'button and the busy node reads after them', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(semanticLabel: 'Save address', badgeText: '3', loading: true),
        ),
      );
      final button = _buttonNodes(tester).single;
      expect(button.label, startsWith('Save address'));
      expect(button.label, endsWith('3'));
      expect(_busyNodes(tester).single.label, _loadingLabel(tester));
      handle.dispose();
    });

    testWidgets('screen reader: a badge and a declared shortcut read as one '
        'button: the name, the badge, then the key phrase after a comma', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _declared(_widget(badgeText: '3', shortcut: _saveShortcut())),
        ),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, '$_label 3, Command S');
      expect(_badge, findsOneWidget);
      expect(find.byType(ShortcutCap), findsNWidgets(2));
      handle.dispose();
    }, variant: _macOS);

    testWidgets('screen reader: a semantic label replaces the label and the '
        'badge and key names still follow', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _declared(
            _widget(
              semanticLabel: 'Save address',
              badgeText: '3',
              shortcut: _saveShortcut(),
            ),
          ),
        ),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, 'Save address 3, Command S');
      handle.dispose();
    }, variant: _macOS);

    testWidgets('screen reader: caps hidden by the hint visibility leave the '
        'name with no key names and take no width', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_declared(_widget(badgeText: '3'))));
      final bare = tester.getSize(_subject).width;
      await tester.pumpWidget(
        themedHost(
          _declared(
            _widget(badgeText: '3', shortcut: _saveShortcut()),
            visibility: .never,
          ),
        ),
      );
      expect(_buttonNodes(tester).single.label, '$_label 3');
      expect(_shortcut, findsNothing);
      expect(tester.getSize(_subject).width, bare);
      handle.dispose();
    }, variant: _macOS);
  });

  group('StratumButton custom size', () {
    testWidgets('in a table column sized to its intrinsic width under a '
        'width deficit the label breaks only between words', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 300,
              child: Table(
                columnWidths: const {
                  0: IntrinsicColumnWidth(),
                  1: FixedColumnWidth(260),
                },
                children: [
                  TableRow(children: [_widget(), const SizedBox(height: 8)]),
                ],
              ),
            ),
          ),
        );
        expect(_lineCount(tester, _text), lessThanOrEqualTo(2));
      });
    });

    testWidgets('text scale: twice the text size at a custom size between two '
        'steps wraps the label and grows the box taller with no ellipsis or '
        'overflow', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              Align(child: _widget(customWidth: 120, customHeight: 44)),
            ),
          ),
        );
        expect(StratumButtonMetrics.of(WidgetSize.medium).height, lessThan(44));
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(44));
        final paragraph = tester.renderObject<RenderParagraph>(_text);
        expect(paragraph.maxLines, isNull);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
      });
    });
    testWidgets('a custom height between two steps draws that height with '
        'the label and icon of the lower step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: WidgetSize.huge,
              leadingIcon: PhosphorIconsRegular.check,
              customHeight: 44,
            ),
          ),
        );
        final medium = StratumButtonMetrics.of(WidgetSize.medium);
        expect(tester.getSize(_subject).height, 44);
        expect(tester.getSize(_leading), Size.square(medium.iconSide));
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.medium));
      });
    });

    testWidgets('a custom height above the largest step draws that height '
        'with the label and icon of the largest step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              size: WidgetSize.small,
              leadingIcon: PhosphorIconsRegular.check,
              customHeight: 80,
            ),
          ),
        );
        final huge = StratumButtonMetrics.of(WidgetSize.huge);
        expect(huge.height, lessThan(80));
        expect(tester.getSize(_subject).height, 80);
        expect(tester.getSize(_leading), Size.square(huge.iconSide));
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.huge));
        expect(
          tester.getCenter(_text).dy,
          moreOrLessEquals(tester.getCenter(_subject).dy, epsilon: 1),
        );
      });
    });

    testWidgets('a custom width draws that width and keeps the height of '
        'the size step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(child: _widget(size: WidgetSize.large, customWidth: 320)),
          ),
        );
        expect(_lineCount(tester, _text), 1);
        expect(tester.getSize(_subject), const Size(320, 48));
        expect(
          tester.getCenter(_text).dx,
          moreOrLessEquals(tester.getCenter(_subject).dx),
        );
      });
    });

    testWidgets('a custom width and height set both axes over the size '
        'step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(
              child: _widget(
                size: WidgetSize.large,
                customWidth: 300,
                customHeight: 36,
              ),
            ),
          ),
        );
        expect(tester.getSize(_subject), const Size(300, 36));
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.small));
      });
    });

    testWidgets('a custom height of 28 draws the 12 px label of the tiny and '
        'small steps', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.large, customHeight: 28)),
        );
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.small));
        expect(tester.getSize(_subject).height, 28);
      });
    });

    testWidgets('target size: a custom height of 28 keeps the platform tap '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(customHeight: 28)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('the instance style height wins over a custom height', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              customHeight: 44,
              customStyle: const StratumButtonCustomStyle(height: 60),
            ),
          ),
        );
        expect(tester.getSize(_subject).height, 60);
      });
    });

    testWidgets('a tight parent width wins over a custom width', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(SizedBox(width: 320, child: _widget(customWidth: 200))),
        );
        expect(tester.getSize(_subject).width, 320);
      });
    });

    testWidgets('a loading button at a custom height keeps its box', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(customHeight: 44, loading: true)),
        );
        expect(tester.getSize(_subject).height, 44);
      });
    });
  });

  group('StratumButton glyph color scope', () {
    const rest = Color(0xFF112233);
    const active = Color(0xFF445566);
    const own = Color(0xFF654321);

    Widget scoped({
      FullWidgetState state = FullWidgetState.normal,
      StratumButtonCustomStyle? customStyle,
    }) => themedHost(
      ButtonGlyphColors(
        rest: rest,
        active: active,
        child: _widget(
          style: StratumButtonStyle.outline,
          leadingIcon: PhosphorIconsRegular.check,
          trailingIcon: PhosphorIconsRegular.arrowRight,
          state: state,
          customStyle: customStyle,
        ),
      ),
    );

    testWidgets(
      'a glyph color scope sets the icon color at rest and while hovered or '
      'pressed, and a custom foreground still wins',
      (tester) async {
        for (final (state, expected) in [
          (FullWidgetState.normal, rest),
          (FullWidgetState.hovered, active),
          (FullWidgetState.pressed, active),
        ]) {
          await tester.pumpWidget(scoped(state: state));
          await tester.pumpAndSettle();
          expect(_iconColor(tester, _leading), isSameColorAs(expected));
          expect(_iconColor(tester, _trailing), isSameColorAs(expected));
          expect(
            _labelColor(tester),
            isSameColorAs(fakeTheme.color.text.defaults.primary),
          );
        }
        for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
          await tester.pumpWidget(
            scoped(
              state: state,
              customStyle: const StratumButtonCustomStyle(foreground: own),
            ),
          );
          await tester.pumpAndSettle();
          expect(_iconColor(tester, _leading), isSameColorAs(own));
          expect(_labelColor(tester), isSameColorAs(own));
        }
      },
    );

    testWidgets('a glyph color scope follows a pointer hover', (tester) async {
      await tester.pumpWidget(scoped());
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(_iconColor(tester, _leading), isSameColorAs(active));
      await gesture.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_iconColor(tester, _leading), isSameColorAs(rest));
    });
  });

  group('StratumButton focus node scope', () {
    testWidgets('a focus node scope gives the tap surface its node', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _keyboardHost(ButtonFocusNode(focusNode: node, child: _widget())),
      );
      expect(node.hasFocus, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(node.hasPrimaryFocus, isTrue);
    });
  });

  group('StratumButton feedback slot scope', () {
    /// A host whose app mode is light and whose theme set holds a dark theme.
    Widget bothModesHost(Widget child) => StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );

    Widget unset({VoidCallback? onPressed, bool disabled = false}) =>
        StratumButton(label: _label, disabled: disabled, onPressed: onPressed);

    testWidgets('a button with no style outside any feedback surface draws '
        "filled brand at the theme's size", (tester) async {
      await tester.pumpWidget(themedHost(unset(onPressed: () {})));
      final unsetFills = _fills(tester);
      final unsetHeight = _boxStyle(tester).minHeight;
      final unsetLabel = _labelColor(tester);

      await tester.pumpWidget(themedHost(_widget()));

      expect(unsetFills, [
        isSameColorAs(fakeTheme.color.button.primary.normal),
      ]);
      expect(_fills(tester), [
        for (final fill in unsetFills) isSameColorAs(fill),
      ]);
      expect(_boxStyle(tester).minHeight, unsetHeight);
      expect(_labelColor(tester), isSameColorAs(unsetLabel));
    });

    testWidgets('a button with no style, size, or mode takes each from its '
        'slot scope', (tester) async {
      await tester.pumpWidget(
        bothModesHost(
          FeedbackSlotScope(
            buttonStyle: StratumButtonStyle.outline,
            buttonSize: WidgetSize.huge,
            buttonThemeMode: ThemeMode.dark,
            child: unset(onPressed: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dark = _contract(
        StratumButtonStyle.outline,
        _themeOf(ThemeMode.dark),
      );
      final light = _contract(
        StratumButtonStyle.outline,
        _themeOf(ThemeMode.light),
      );
      expect(dark.fill, isNot(light.fill));
      expect(_fills(tester), [isSameColorAs(dark.fill!)]);
      expect(_labelColor(tester), isSameColorAs(dark.label));
      expect(
        _boxStyle(tester).minHeight,
        StratumButtonMetrics.of(WidgetSize.huge).height,
      );
    });

    testWidgets('a style, size, or mode the button sets wins over its slot '
        'scope', (tester) async {
      await tester.pumpWidget(
        bothModesHost(
          FeedbackSlotScope(
            buttonStyle: StratumButtonStyle.outline,
            buttonSize: WidgetSize.huge,
            buttonThemeMode: ThemeMode.dark,
            child: StratumButton(
              label: _label,
              style: StratumButtonStyle.filledBrand,
              size: WidgetSize.small,
              themeMode: ThemeMode.light,
              onPressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final own = _contract(
        StratumButtonStyle.filledBrand,
        _themeOf(ThemeMode.light),
      );
      expect(_fills(tester), [isSameColorAs(own.fill!)]);
      expect(_labelColor(tester), isSameColorAs(own.label));
      expect(
        _boxStyle(tester).minHeight,
        StratumButtonMetrics.of(WidgetSize.small).height,
      );
    });

    testWidgets('a scope under another takes each default it leaves null '
        'from the scope above', (tester) async {
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            buttonStyle: StratumButtonStyle.outline,
            buttonSize: WidgetSize.huge,
            child: FeedbackSlotScope(
              buttonSize: WidgetSize.small,
              child: unset(onPressed: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final outline = _contract(StratumButtonStyle.outline, fakeTheme);
      expect(_fills(tester), [isSameColorAs(outline.fill!)]);
      expect(
        _boxStyle(tester).minHeight,
        StratumButtonMetrics.of(WidgetSize.small).height,
      );
    });

    testWidgets("a pressed button runs its own callback, then the scope's "
        'after-press hook, once each', (tester) async {
      final calls = <String>[];
      final slot = unset(onPressed: () => calls.add('press'));
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            slots: [slot],
            afterPress: () => calls.add('after'),
            child: slot,
          ),
        ),
      );

      await tester.tap(_subject);

      expect(calls, ['press', 'after']);
    });

    testWidgets('a disabled or inert button runs neither', (tester) async {
      final calls = <String>[];
      for (final (disabled, onPressed) in <(bool, VoidCallback?)>[
        (true, () => calls.add('press')),
        (false, null),
      ]) {
        final slot = unset(disabled: disabled, onPressed: onPressed);
        await tester.pumpWidget(
          themedHost(
            FeedbackSlotScope(
              slots: [slot],
              afterPress: () => calls.add('after'),
              child: slot,
            ),
          ),
        );
        await tester.tap(_subject, warnIfMissed: false);
      }

      expect(calls, isEmpty);
    });

    testWidgets("a button that is not one of the scope's slot widgets runs no "
        'after-press hook', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            slots: [unset(onPressed: () {})],
            afterPress: () => calls.add('after'),
            child: unset(onPressed: () => calls.add('press')),
          ),
        ),
      );

      await tester.tap(_subject);

      expect(calls, ['press']);
    });

    testWidgets('a button under a nested scope with its own slots and no '
        "after-press hook runs the outer scope's hook", (tester) async {
      final calls = <String>[];
      final slot = unset(onPressed: () => calls.add('press'));
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            slots: [slot],
            afterPress: () => calls.add('outer'),
            child: FeedbackSlotScope(slots: [slot], child: slot),
          ),
        ),
      );

      await tester.tap(_subject);

      expect(calls, ['press', 'outer']);
    });

    testWidgets('a button two scopes hold, each with a hook, runs only the '
        "nearer scope's hook", (tester) async {
      final calls = <String>[];
      final slot = unset(onPressed: () => calls.add('press'));
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            slots: [slot],
            afterPress: () => calls.add('outer'),
            child: FeedbackSlotScope(
              slots: [slot],
              afterPress: () => calls.add('inner'),
              child: slot,
            ),
          ),
        ),
      );

      await tester.tap(_subject);

      expect(calls, ['press', 'inner']);
    });

    testWidgets(
      "a button a nearer scope holds with no hook, and the outer one's "
      'slots do not hold, runs no hook',
      (tester) async {
        final calls = <String>[];
        final slot = unset(onPressed: () => calls.add('press'));
        final other = unset(onPressed: () {});
        await tester.pumpWidget(
          themedHost(
            FeedbackSlotScope(
              slots: [other],
              afterPress: () => calls.add('outer'),
              child: FeedbackSlotScope(slots: [slot], child: slot),
            ),
          ),
        );

        await tester.tap(_subject);

        expect(calls, ['press']);
      },
    );

    testWidgets('a loading slot button runs no after-press hook', (
      tester,
    ) async {
      final calls = <String>[];
      final slot = StratumButton(
        label: _label,
        loading: true,
        onPressed: () => calls.add('press'),
      );
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            slots: [slot],
            afterPress: () => calls.add('after'),
            child: slot,
          ),
        ),
      );

      await tester.tap(_subject, warnIfMissed: false);

      expect(calls, isEmpty);
    });

    testWidgets("a scope with no slots keeps the ancestor's slots and "
        'after-press hook', (tester) async {
      final calls = <String>[];
      final slot = unset(onPressed: () => calls.add('press'));
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            slots: [slot],
            afterPress: () => calls.add('after'),
            child: FeedbackSlotScope(
              buttonStyle: StratumButtonStyle.outline,
              child: slot,
            ),
          ),
        ),
      );

      await tester.tap(_subject);

      expect(calls, ['press', 'after']);
    });

    testWidgets('a button under a changed scope redraws with the new '
        'defaults', (tester) async {
      final button = unset(onPressed: () {});
      Widget under(StratumButtonStyle style) =>
          themedHost(FeedbackSlotScope(buttonStyle: style, child: button));

      await tester.pumpWidget(under(StratumButtonStyle.outline));
      expect(_fills(tester), [
        isSameColorAs(fakeTheme.color.background.control.input),
      ]);

      await tester.pumpWidget(under(StratumButtonStyle.filledBrand));
      await tester.pumpAndSettle();

      expect(_fills(tester), [
        isSameColorAs(fakeTheme.color.button.primary.normal),
      ]);
    });

    /// The color [read] gives for a part drawn in the button under a scope
    /// mode, an explicit mode, and no mode, in a light app.
    Future<_ModeColors> partColors(
      WidgetTester tester,
      Color Function() read,
    ) async {
      Widget button({ThemeMode? themeMode}) => _declared(
        StratumButton(
          label: _label,
          badgeText: '3',
          shortcut: _saveShortcut(),
          style: StratumButtonStyle.outline,
          themeMode: themeMode,
          onPressed: () {},
        ),
      );
      Future<Color> drawn(Widget host) async {
        await tester.pumpWidget(bothModesHost(host));
        await tester.pumpAndSettle();
        return read();
      }

      final scoped = await drawn(
        FeedbackSlotScope(buttonThemeMode: ThemeMode.dark, child: button()),
      );
      final dark = await drawn(button(themeMode: ThemeMode.dark));
      final light = await drawn(button());
      return _ModeColors(scoped: scoped, dark: dark, light: light);
    }

    testWidgets("a slot button's badge follows the scope's theme mode", (
      tester,
    ) async {
      final colors = await partColors(
        tester,
        () => tester
            .widget<Text>(find.descendant(of: _badge, matching: find.text('3')))
            .style!
            .color!,
      );

      expect(colors.dark, isNot(colors.light));
      expect(colors.scoped, isSameColorAs(colors.dark));
    });

    testWidgets("a slot shortcut group follows the scope's mode", (
      tester,
    ) async {
      final colors = await partColors(
        tester,
        () => tester
            .widget<Text>(
              find.descendant(of: _shortcut, matching: find.text('S')),
            )
            .style!
            .color!,
      );

      expect(colors.dark, isNot(colors.light));
      expect(colors.scoped, isSameColorAs(colors.dark));
    });
  });

  group('StratumButton shortcut', () {
    /// The semantics of the button, found by its name.
    SemanticsData button(WidgetTester tester) => tester
        .getSemantics(find.bySemanticsLabel(RegExp('^$_label')))
        .getSemanticsData();

    Widget withOther(Widget subject, FocusNode other) => _keyboardHost(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          subject,
          Focus(focusNode: other, child: const SizedBox(width: 10, height: 10)),
        ],
      ),
    );

    testWidgets('with no onPressed and a runnable shortcut a tap runs the '
        'shortcut once and the button keeps its Tab stop', (tester) async {
      final handle = tester.ensureSemantics();
      final runs = <int>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        withOther(
          _declared(
            StratumButton(label: _label, shortcut: _saveShortcut()),
            declared: [_saveShortcut(runs: runs)],
          ),
          other,
        ),
      );
      await tester.tap(_subject);
      expect(runs, hasLength(1));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(other.hasFocus, isFalse);
      expect(button(tester).hasAction(SemanticsAction.focus), isTrue);
      expect(button(tester).flagsCollection.isButton, isTrue);
      handle.dispose();
    }, variant: _macOS);

    for (final (name, declared, overrides)
        in <(String, bool, Map<String, StratumShortcutOverride>)>[
          ('disabled', true, const {}),
          ('off', false, {'save': const StratumShortcutOverride.off()}),
        ]) {
      testWidgets('with no onPressed and a $name shortcut the button dims, '
          'takes no Tab stop, and a tap runs nothing', (tester) async {
        final handle = tester.ensureSemantics();
        final runs = <int>[];
        final other = FocusNode();
        addTearDown(other.dispose);
        await tester.pumpWidget(
          withOther(
            _declared(
              StratumButton(
                label: _label,
                shortcut: _saveShortcut(runs: runs, disabled: declared),
              ),
              declared: [_saveShortcut(runs: runs, disabled: declared)],
              overrides: overrides,
            ),
            other,
          ),
        );
        await tester.tap(_subject, warnIfMissed: false);
        expect(runs, isEmpty);
        expect(_dims(tester, _text), isTrue);
        expect(
          await cursorAt(tester, tester.getCenter(_subject)),
          SystemMouseCursors.forbidden,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(other.hasFocus, isTrue);
        expect(button(tester).hasAction(SemanticsAction.focus), isFalse);
        expect(button(tester).hasAction(SemanticsAction.tap), isFalse);
        handle.dispose();
      }, variant: _macOS);
    }

    testWidgets('a disabled button with an enabled shortcut dims its caps, '
        'refuses the tap, and the keys still run', (tester) async {
      final runs = <int>[];
      var presses = 0;
      final save = _saveShortcut(runs: runs);
      await tester.pumpWidget(
        themedHost(
          _focusedInScope(
            _widget(disabled: true, shortcut: save, onPressed: () => presses++),
            declared: [save],
          ),
        ),
      );
      await tester.tap(_subject, warnIfMissed: false);
      expect(presses, 0);
      expect(runs, isEmpty);
      expect(_dims(tester, find.byType(ShortcutCap)), isTrue);
      await _pressPrimaryS(tester);
      expect(runs, hasLength(1));
      expect(presses, 0);
    }, variant: _macOS);

    testWidgets('a disabled button with a shortcut and no onPressed reads as '
        'a disabled button and shows the forbidden cursor', (tester) async {
      final handle = tester.ensureSemantics();
      final runs = <int>[];
      final save = _saveShortcut(runs: runs);
      await tester.pumpWidget(
        themedHost(
          _focusedInScope(
            StratumButton(label: _label, shortcut: save, disabled: true),
            declared: [save],
          ),
        ),
      );
      await tester.tap(_subject, warnIfMissed: false);

      expect(runs, isEmpty);
      expect(button(tester).flagsCollection.isButton, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^$_label'))),
        matchesSemantics(
          label: '$_label, Command S',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_subject)),
        SystemMouseCursors.forbidden,
      );
      handle.dispose();
    }, variant: _macOS);

    testWidgets('a slot button with no onPressed runs its shortcut on a tap, '
        "then the surface's after-press", (tester) async {
      final pressed = <String>[];
      final undo = StratumKeyboardShortcut(
        id: 'undo',
        keys: const [StratumKey.primary(), StratumKey.character('Z')],
        onInvoked: () => pressed.add('undo'),
      );
      final slot = StratumButton(label: 'Undo', shortcut: undo);
      await tester.pumpWidget(
        themedHost(
          _declared(
            declared: [undo],
            FeedbackSlotScope(
              slots: [slot],
              afterPress: () => pressed.add('close'),
              child: slot,
            ),
          ),
        ),
      );

      await tester.tap(_subject);

      expect(pressed, ['undo', 'close']);
    }, variant: _macOS);

    testWidgets('a disabled shortcut dims only the caps of an enabled button '
        'and a tap still runs onPressed', (tester) async {
      final runs = <int>[];
      var presses = 0;
      final save = _saveShortcut(runs: runs, disabled: true);
      await tester.pumpWidget(
        themedHost(
          _focusedInScope(
            _widget(shortcut: save, onPressed: () => presses++),
            declared: [save],
          ),
        ),
      );
      expect(_dims(tester, find.byType(ShortcutCap)), isTrue);
      expect(_dims(tester, _text), isFalse);
      await tester.tap(_subject);
      await _pressPrimaryS(tester);
      expect(presses, 1);
      expect(runs, isEmpty);
    }, variant: _macOS);

    testWidgets('a tap on a cap runs the action once and the cap adds no tap '
        'action of its own', (tester) async {
      final handle = tester.ensureSemantics();
      final runs = <int>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          _declared(
            _widget(
              shortcut: _saveShortcut(runs: runs),
              onPressed: () => presses++,
            ),
            declared: [_saveShortcut(runs: runs)],
          ),
        ),
      );
      await tester.tap(find.byType(ShortcutCap).first);
      expect(presses, 1);
      expect(runs, isEmpty);
      final tappable = _semanticsNodes(
        tester,
      ).where((node) => node.getSemanticsData().hasAction(SemanticsAction.tap));
      expect(tappable, hasLength(1));
      expect(
        tappable.single.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
      handle.dispose();
    }, variant: _macOS);

    testWidgets(
      'a busy button keeps its look and runs nothing on a tap when its '
      'shortcut cannot run or can, and only a runnable one keeps its Tab stop',
      (tester) async {
        final runs = <int>[];
        final other = FocusNode();
        addTearDown(other.dispose);
        for (final disabled in [true, false]) {
          await tester.pumpWidget(
            withOther(
              _declared(
                StratumButton(
                  label: _label,
                  loading: true,
                  shortcut: _saveShortcut(runs: runs, disabled: disabled),
                ),
                declared: [_saveShortcut(runs: runs, disabled: disabled)],
              ),
              other,
            ),
          );
          await tester.tap(_subject, warnIfMissed: false);
          expect(runs, isEmpty);
          expect(_dims(tester, _text), isFalse);
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(other.hasFocus, disabled);
        }
      },
      variant: _macOS,
    );

    testWidgets('a button flipping between inert and runnable keeps the '
        'state of its content', (tester) async {
      Widget host({required bool disabled}) => themedHost(
        _declared(
          StratumButton(label: _label, shortcut: _saveShortcut()),
          declared: [_saveShortcut(disabled: disabled)],
        ),
      );
      await tester.pumpWidget(host(disabled: false));
      final before = tester.state(find.byType(ShownShortcutReporter));
      await tester.pumpWidget(host(disabled: true));
      expect(_dims(tester, _text), isTrue);
      expect(tester.state(find.byType(ShownShortcutReporter)), same(before));
      await tester.pumpWidget(host(disabled: false));
      expect(_dims(tester, _text), isFalse);
      expect(tester.state(find.byType(ShownShortcutReporter)), same(before));
    }, variant: _macOS);

    testWidgets('the button reports its shown shortcut while it draws caps '
        'and none while they hide', (tester) async {
      final shown = ShownShortcuts();
      addTearDown(shown.dispose);
      Widget host(StratumShortcutHintVisibility visibility) => themedHost(
        ShownShortcutsScope(
          shortcuts: shown,
          child: _declared(
            _widget(shortcut: _saveShortcut()),
            visibility: visibility,
          ),
        ),
      );
      await tester.pumpWidget(host(.always));
      await tester.pump();
      expect(shown.shows('save'), isTrue);
      await tester.pumpWidget(host(.never));
      await tester.pump();
      expect(shown.shows('save'), isFalse);
    }, variant: _macOS);
  });

  group('StratumButton shortcut press', () {
    const customFill = StratumButtonCustomStyle(background: Color(0xFF123456));

    Widget host(
      Widget button, {
      StratumKeyboardShortcut? save,
      bool reducesMotion = true,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reducesMotion),
      child: themedHost(
        _focusedInScope(button, declared: [save ?? _saveShortcut()]),
      ),
    );

    /// What the button paints now: its fills, then its overlay.
    (List<Color>, Color?) paintOf(WidgetTester tester) =>
        (_fills(tester), _overlay(tester));

    Future<void> pumpMs(WidgetTester tester, int milliseconds) =>
        tester.pump(Duration(milliseconds: milliseconds));

    for (final (name, customStyle) in [
      ('an outline button', null),
      ('a button with a custom background', customFill),
    ]) {
      testWidgets('shortcut press: the keys show the look of a tap and let it '
          'go on $name', (tester) async {
        Widget button(FullWidgetState state) => _widget(
          style: StratumButtonStyle.outline,
          customStyle: customStyle,
          shortcut: _saveShortcut(),
          state: state,
        );
        await tester.pumpWidget(host(button(FullWidgetState.pressed)));
        await tester.pump();
        final tapped = paintOf(tester);
        await tester.pumpWidget(host(button(FullWidgetState.normal)));
        await tester.pump();
        final rest = paintOf(tester);
        expect(tapped.toString(), isNot(rest.toString()));

        await _pressPrimaryS(tester);
        expect(paintOf(tester).toString(), tapped.toString());

        await pumpMs(tester, 100);
        expect(paintOf(tester).toString(), rest.toString());
      }, variant: _macOS);
    }

    testWidgets('shortcut press: a button with its own action answers the keys '
        'too', (tester) async {
      final runs = <int>[];
      var presses = 0;
      final save = _saveShortcut(runs: runs);
      await tester.pumpWidget(
        host(
          _widget(shortcut: save, onPressed: () => presses++),
          save: save,
          reducesMotion: false,
        ),
      );
      await tester.pump();
      final rest = paintOf(tester);

      await _pressPrimaryS(tester);
      await pumpMs(tester, 50);

      expect(runs, hasLength(1));
      expect(presses, 0);
      expect(paintOf(tester).toString(), isNot(rest.toString()));
      await pumpMs(tester, 500);
    }, variant: _macOS);

    for (final (name, disabled, loading) in [
      ('loading', false, true),
      ('disabled', true, false),
    ]) {
      testWidgets('shortcut press: a $name button shows none, and the action '
          'still runs', (tester) async {
        final runs = <int>[];
        final save = _saveShortcut(runs: runs);
        await tester.pumpWidget(
          host(
            _widget(
              style: StratumButtonStyle.outline,
              shortcut: save,
              disabled: disabled,
              loading: loading,
            ),
            save: save,
          ),
        );
        await tester.pump();
        final rest = paintOf(tester);

        await _pressPrimaryS(tester);

        expect(runs, hasLength(1));
        expect(paintOf(tester).toString(), rest.toString());
        await pumpMs(tester, 100);
      }, variant: _macOS);
    }

    testWidgets('shortcut press: a pointer still down keeps the look after the '
        'key look ends', (tester) async {
      await tester.pumpWidget(
        host(_widget(customStyle: customFill, shortcut: _saveShortcut())),
      );
      await tester.pump();
      final rest = paintOf(tester);
      final gesture = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump();
      final held = paintOf(tester);
      expect(held.toString(), isNot(rest.toString()));

      await _pressPrimaryS(tester);
      await pumpMs(tester, 100);
      expect(paintOf(tester).toString(), held.toString());

      await gesture.up();
      await tester.pumpAndSettle();
      expect(paintOf(tester).toString(), rest.toString());
    }, variant: _macOS);

    testWidgets('shortcut press: a pointer that lifts during the key look '
        'leaves the look until its end', (tester) async {
      await tester.pumpWidget(
        host(_widget(customStyle: customFill, shortcut: _saveShortcut())),
      );
      await tester.pump();
      final rest = paintOf(tester);
      final gesture = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump();
      final held = paintOf(tester);

      await _pressPrimaryS(tester);
      await pumpMs(tester, 40);
      await gesture.up();
      await tester.pump();
      expect(paintOf(tester).toString(), held.toString(), reason: 'at 40 ms');

      await pumpMs(tester, 59);
      expect(paintOf(tester).toString(), held.toString(), reason: 'at 99 ms');

      await pumpMs(tester, 1);
      expect(paintOf(tester).toString(), rest.toString(), reason: 'at 100 ms');
    }, variant: _macOS);

    testWidgets('shortcut press: the look comes and goes at once when motion '
        'is reduced', (tester) async {
      await tester.pumpWidget(
        host(
          _widget(style: StratumButtonStyle.outline, shortcut: _saveShortcut()),
        ),
      );
      await tester.pump();
      final rest = paintOf(tester);

      await _pressPrimaryS(tester);
      final shown = paintOf(tester);
      expect(shown.toString(), isNot(rest.toString()));
      expect(tester.hasRunningAnimations, isFalse);

      await pumpMs(tester, 100);
      expect(paintOf(tester).toString(), rest.toString());
      expect(tester.hasRunningAnimations, isFalse);
    }, variant: _macOS);

    testWidgets('shortcut press: nothing is announced and the node reads the '
        'same', (tester) async {
      final handle = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      await tester.pumpWidget(
        host(
          _widget(style: StratumButtonStyle.outline, shortcut: _saveShortcut()),
        ),
      );
      await tester.pump();
      final before = tester.getSemantics(_subject).getSemanticsData();
      final rest = paintOf(tester);

      await _pressPrimaryS(tester);

      expect(paintOf(tester).toString(), isNot(rest.toString()));
      expect(tester.getSemantics(_subject).getSemanticsData(), before);
      expect(announced, isEmpty);
      await pumpMs(tester, 100);
      handle.dispose();
    }, variant: _macOS);
  });
}
