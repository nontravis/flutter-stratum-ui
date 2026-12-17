import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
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

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Members';
const List<WidgetSize> _drawnSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

Finder get _subject => find.byType(StratumVerticalButton);
Finder get _text => find.text(_label);
Finder get _icon => find.byIcon(PhosphorIconsRegular.check);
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
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  String? loadingLabel,
  double? progress,
  double? customWidth,
  double? customHeight,
  VoidCallback? onPressed,
  StratumVerticalButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumVerticalButtonMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
  StratumProgressBarMetrics? progressBarMetrics,
}) => StratumVerticalButton(
  icon: PhosphorIconsRegular.check,
  label: label,
  semanticLabel: semanticLabel,
  style: style,
  size: size,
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

Color _labelColor(WidgetTester tester) =>
    tester.widget<Text>(_text).style!.color!;

Color _iconColor(WidgetTester tester) => tester.widget<Icon>(_icon).color!;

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
/// the idle button, from the Figma VerticalButton frames.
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
      icon: color.icon.color.negativeOnColor,
    ),
  };
}

/// The label color of the busy frames: the secondary text, and for the
/// destructive style its on-color red at half opacity.
Color _busyLabel(StratumButtonStyle style, StratumThemeData theme) =>
    style == StratumButtonStyle.destructive
    ? theme.color.text.color.negativeOnColor.withValues(alpha: 0.5)
    : theme.color.text.defaults.secondary;

/// The hover and press tiers each Figma VerticalButton style binds over its
/// idle fill, whether the button paints them itself (else its tap surface's
/// overlay does), and the hover bevel level.
({Color hover, Color press, bool paintsOwn, List<BoxShadow> bevel}) _tiers(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final state = theme.color.state;
  final shadow = theme.shadow;
  return switch (style) {
    StratumButtonStyle.filledBrand => (
      hover: state.hover,
      press: state.press,
      paintsOwn: false,
      bevel: shadow.hover,
    ),
    StratumButtonStyle.outline => (
      hover: state.hoverLight,
      press: state.pressLight,
      paintsOwn: true,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.ghost => (
      hover: state.hoverLight,
      press: state.pressLight,
      paintsOwn: true,
      bevel: const [],
    ),
    StratumButtonStyle.shaded => (
      hover: state.hoverLight,
      press: state.pressLight,
      paintsOwn: true,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.filled => (
      hover: state.hoverReverse,
      press: state.pressReverse,
      paintsOwn: true,
      bevel: shadow.hover,
    ),
    StratumButtonStyle.destructive => (
      hover: state.hoverDestructive,
      press: state.pressDestructive,
      paintsOwn: true,
      bevel: shadow.hoverDestructive,
    ),
  };
}

/// [tier] laid over [idle], or alone over no fill.
Color _laid(Color tier, Color? idle) =>
    idle == null ? tier : Color.alphaBlend(tier, idle);

/// The padding each drawn size gives the box, from the Figma VerticalButton
/// rows, read from the theme the mounted button sits under.
EdgeInsets _padding(WidgetTester tester, WidgetSize size) {
  final space = StratumTheme.of(tester.element(_subject)).space;
  return switch (size) {
    WidgetSize.small => EdgeInsets.fromLTRB(
      space.sm,
      space.xs2,
      space.sm,
      space.xs3,
    ),
    WidgetSize.medium => EdgeInsets.fromLTRB(
      space.sm,
      space.xs2,
      space.sm,
      space.xs4,
    ),
    _ => EdgeInsets.fromLTRB(space.md, space.sm, space.md, space.xs),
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

/// A Thai label long enough to wrap at twice the text size.
const _longThaiLabel =
    'กำลังบันทึกข้อมูลการตั้งค่าทั้งหมด'
    'ของบัญชีผู้ใช้งานอย่างปลอดภัยโปรดรอสักครู่';

/// The type size the label of the step [size] draws at.
double? _stepLabelSize(WidgetTester tester, WidgetSize size) => StratumTextStyle
    .body
    .size(StratumVerticalButtonMetrics.of(size).labelSize.value)
    .semiBold
    .build(tester.element(_text))
    .fontSize;

/// The type size the label draws at.
double? _labelSize(WidgetTester tester) =>
    tester.widget<Text>(_text).style!.fontSize;

void main() {
  group('StratumVerticalButton accessibility gate', () {
    testWidgets(
      'mouse cursor: a mouse on the button shows the basic cursor on a native '
      'desktop, enabled or loading, and the forbidden cursor while disabled',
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

          expect(await cursor(), SystemMouseCursors.basic);
          expect(await cursor(loading: true), SystemMouseCursors.basic);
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
          expect(tester.getSize(_subject).height, greaterThan(68));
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
      for (final size in _drawnSizes) {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
      }
      handle.dispose();
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets(
        'target size: on ${platform.name} a narrow label grows the target '
        'while the fill and border stay the drawn size',
        (tester) async {
          final handle = tester.ensureSemantics();
          await _withTargetPlatform(platform, () async {
            await tester.pumpWidget(
              themedHost(_widget(label: 'I', size: WidgetSize.small)),
            );
            await expectLater(
              tester,
              meetsGuideline(
                platform == TargetPlatform.android
                    ? androidTapTargetGuideline
                    : iOSTapTargetGuideline,
              ),
            );
            final drawn = tester.getRect(
              find
                  .descendant(of: _subject, matching: find.byType(DecoratedBox))
                  .first,
            );
            final step = StratumVerticalButtonMetrics.of(WidgetSize.small);
            expect(drawn.height, step.height);
            expect(drawn.width, lessThan(48));
            expect(
              drawn.width,
              moreOrLessEquals(
                step.iconSide + _padding(tester, WidgetSize.small).horizontal,
              ),
            );
            expect(tester.getSize(_subject).width, greaterThan(drawn.width));
          });
          handle.dispose();
        },
      );
    }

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
      'contrast in every theme: the busy label passes in the dark themes for '
      'every style, and exception, the Figma busy label colors fall under the '
      'ratio in the light themes where a custom foreground replaces them',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final style in StratumButtonStyle.values) {
          for (final (name, theme) in [
            ('dark', defaultThemeSet.dark!),
            ('high contrast dark', defaultThemeSet.highContrastDark!),
          ]) {
            for (final progress in [null, 0.4]) {
              await tester.pumpWidget(
                _pageHost(
                  _widget(style: style, loading: true, progress: progress),
                  theme: theme,
                ),
              );
              await tester.pump(const Duration(seconds: 1));
              await expectLater(
                tester,
                meetsGuideline(textContrastGuideline),
                reason: '${style.name} busy in $name',
              );
            }
          }
          await tester.pumpWidget(
            _pageHost(
              _widget(
                style: style,
                loading: true,
                customStyle: const StratumVerticalButtonCustomStyle(
                  foreground: Color(0xFF000000),
                ),
              ),
              theme: defaultThemeSet.light,
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          await expectLater(
            tester,
            meetsGuideline(textContrastGuideline),
            reason: '${style.name} busy with a custom foreground',
          );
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
                customStyle: const StratumVerticalButtonCustomStyle(
                  foreground: accessible,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_labelColor(tester), isSameColorAs(accessible));
          expect(_iconColor(tester), isSameColorAs(accessible));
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
                customStyle: const StratumVerticalButtonCustomStyle(height: 80),
              ),
            ),
          );
          expect(tester.getSize(_subject).height, 80);
          expect(tester.getSize(_icon), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumVerticalButtonCustomStyle(
                  iconSide: 12,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(_icon), const Size.square(12));
          expect(tester.getSize(_subject).height, 56);
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumVerticalButtonCustomStyle(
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
          expect(_iconColor(tester), isSameColorAs(const Color(0xFF654321)));
          expect(_borderColor(tester), isSameColorAs(const Color(0xFF111111)));
          expect(_boxStyle(tester).borderRadius, BorderRadius.zero);
          expect(_boxStyle(tester).padding, const EdgeInsets.all(3));
        });
      },
    );
  });

  group('StratumVerticalButton look and sizes', () {
    for (final style in StratumButtonStyle.values) {
      for (final size in _drawnSizes) {
        testWidgets('${style.name} at ${size.name} draws its Figma fill, '
            'border, foreground, height, padding, and icon side', (
          tester,
        ) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(
              themedHost(_widget(style: style, size: size)),
            );
            await tester.pumpAndSettle();
            final look = _contract(style, fakeTheme);
            final step = StratumVerticalButtonMetrics.of(size);
            expect(_fills(tester), [
              if (look.fill != null) isSameColorAs(look.fill!),
            ]);
            expect(
              _borderColor(tester),
              look.border == null ? isNull : isSameColorAs(look.border!),
            );
            expect(_labelColor(tester), isSameColorAs(look.label));
            expect(_iconColor(tester), isSameColorAs(look.icon));
            expect(tester.getSize(_subject).height, step.height);
            expect(_boxStyle(tester).padding, _padding(tester, size));
            expect(tester.getSize(_icon), Size.square(step.iconSide));
            final box = tester.getRect(_subject);
            final padding = _padding(tester, size);
            expect(
              tester.getRect(_icon).top - box.top,
              moreOrLessEquals(padding.top),
            );
            expect(
              box.bottom - tester.getRect(_text).bottom,
              moreOrLessEquals(padding.bottom),
            );
            expect(
              tester.getRect(_text).top - tester.getRect(_icon).bottom,
              moreOrLessEquals(step.gap),
            );
          });
        });
      }
    }

    for (final (size, step) in [
      (WidgetSize.extraTiny, WidgetSize.small),
      (WidgetSize.tiny, WidgetSize.small),
      (WidgetSize.huge, WidgetSize.large),
      (WidgetSize.extraHuge, WidgetSize.large),
    ]) {
      testWidgets('the undrawn ${size.name} size draws the ${step.name} step '
          'through the widget', (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          final metrics = StratumVerticalButtonMetrics.of(step);
          expect(tester.getSize(_subject).height, metrics.height);
          expect(tester.getSize(_icon), Size.square(metrics.iconSide));
          expect(_boxStyle(tester).padding, _padding(tester, step));
        });
      });
    }

    testWidgets('an unset style draws the filled brand look', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumVerticalButton(
            icon: PhosphorIconsRegular.check,
            label: _label,
            onPressed: () {},
          ),
        ),
      );
      expect(_fills(tester), [
        isSameColorAs(fakeTheme.color.button.primary.normal),
      ]);
    });

    testWidgets('an unset size draws the theme default size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        expect(tester.getSize(_subject).height, 56);
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        await tester.pumpAndSettle();
        expect(tester.getSize(_subject).height, 68);
      });
    });

    for (final (size, radius) in [
      (WidgetSize.small, 'sm'),
      (WidgetSize.medium, 'md'),
      (WidgetSize.large, 'md'),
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
            .size(StratumVerticalButtonMetrics.of(size).labelSize.value)
            .semiBold
            .build(tester.element(_text));
        expect(style.fontSize, expected.fontSize);
        expect(style.fontWeight, FontWeight.w600);
      });
    }

    testWidgets('the label centers under the icon', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        tester.getCenter(_text).dx,
        moreOrLessEquals(tester.getCenter(_icon).dx),
      );
      expect(
        tester.getCenter(_text).dy,
        greaterThan(tester.getCenter(_icon).dy),
      );
    });

    for (final (state, blurs) in [
      (FullWidgetState.normal, false),
      (FullWidgetState.hovered, true),
      (FullWidgetState.pressed, true),
    ]) {
      testWidgets('a ghost button blurs what sits behind it with the theme '
          'blur level 3 only while it paints a fill: ${state.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(style: StratumButtonStyle.ghost, state: state)),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          _backdropFilters(tester),
          blurs ? [fakeTheme.blur.level3.blur] : isEmpty,
        );
      });
    }

    for (final style in StratumButtonStyle.values.where(
      (style) => style != StratumButtonStyle.ghost,
    )) {
      testWidgets('${style.name} draws no blur behind it', (tester) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pump();
        expect(_backdropFilters(tester), isEmpty);
      });
    }

    testWidgets('no style draws a text shadow under the label', (tester) async {
      for (final style in StratumButtonStyle.values) {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        expect(
          tester.widget<Text>(_text).style!.shadows,
          anyOf(isNull, isEmpty),
          reason: style.name,
        );
      }
    });

    testWidgets('metrics replace the step lengths and a custom style wins over '
        'them', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              metrics: StratumVerticalButtonMetrics.of(WidgetSize.medium)
                  .copyWith(iconSide: 30, height: 90),
            ),
          ),
        );
        expect(tester.getSize(_icon), const Size.square(30));
        expect(tester.getSize(_subject).height, 90);
        await tester.pumpWidget(
          themedHost(
            _widget(
              metrics: StratumVerticalButtonMetrics.of(WidgetSize.medium)
                  .copyWith(iconSide: 30),
              customStyle: const StratumVerticalButtonCustomStyle(iconSide: 14),
            ),
          ),
        );
        expect(tester.getSize(_icon), const Size.square(14));
      });
    });

    testWidgets('a metrics padding replaces the theme space token', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            metrics: StratumVerticalButtonMetrics.of(
              WidgetSize.medium,
            ).copyWith(topPadding: 1, bottomPadding: 2, horizontalPadding: 3),
          ),
        ),
      );
      expect(_boxStyle(tester).padding, const EdgeInsets.fromLTRB(3, 1, 3, 2));
    });
  });

  group('StratumVerticalButton hover and press', () {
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
            if (tiers.paintsOwn) {
              expect(_fills(tester), [isSameColorAs(_laid(tiers.hover, idle))]);
            } else {
              expect(_overlay(tester), isSameColorAs(tiers.hover));
            }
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
        if (tiers.paintsOwn) {
          expect(_fills(tester), [isSameColorAs(_laid(tiers.press, idle))]);
        } else {
          expect(_overlay(tester), isSameColorAs(tiers.press));
        }
      });

      testWidgets('${style.name} with no onPressed keeps its look and shows '
          'no hover or press under a pointer, takes no Tab stop, and reads as '
          'no activatable node', (tester) async {
        final handle = tester.ensureSemantics();
        final idle = _contract(style, fakeTheme).fill;
        await tester.pumpWidget(
          themedHost(
            StratumVerticalButton(
              icon: PhosphorIconsRegular.check,
              label: _label,
              style: style,
            ),
          ),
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
        expect(_overlay(tester), isNull);
        expect(_fills(tester), [if (idle != null) isSameColorAs(idle)]);
        await gesture.up();
        final data = tester
            .getSemantics(find.bySemanticsLabel(_label))
            .getSemanticsData();
        expect(data.hasAction(SemanticsAction.focus), isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
        expect(data.flagsCollection.isButton, isFalse);
        handle.dispose();
      });
    }

    testWidgets('a button with no onPressed takes no Tab stop', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StratumVerticalButton(
                icon: PhosphorIconsRegular.check,
                label: _label,
              ),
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
    });

    testWidgets('the bevel stays off under a press', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final gesture = await _hover(tester);
      await tester.pumpAndSettle();
      expect(_bevel(tester), fakeTheme.shadow.hover);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump();
      expect(_boxStyle(tester).dropShadow, isEmpty);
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
        expect(_boxStyle(tester).dropShadow, isEmpty);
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
            customStyle: const StratumVerticalButtonCustomStyle(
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

  group('StratumVerticalButton activation', () {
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

    for (final (name, build) in <(String, Widget Function())>[
      ('label', () => _widget(label: '')),
      ('semanticLabel', () => _widget(semanticLabel: '')),
      ('loadingLabel', () => _widget(loadingLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumVerticalButton.$name'));
      });
    }
  });

  group('StratumVerticalButton busy and progress', () {
    testWidgets('a busy button keeps its size and its label', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        final idle = tester.getSize(_subject);
        final label = tester.getRect(_text);
        for (final busy in [
          _widget(loading: true),
          _widget(loading: true, progress: 0.4),
        ]) {
          await tester.pumpWidget(themedHost(busy));
          expect(tester.getSize(_subject), idle);
          expect(tester.getRect(_text), label);
          expect(_text, findsOneWidget);
        }
      });
    });

    testWidgets('a busy button hides the icon from the eye and the screen '
        'reader and reads the label through the button node only', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      final hidden = find.ancestor(of: _icon, matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(hidden.first).opacity, 0);
      expect(
        find.ancestor(of: _icon, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
      expect(
        find.ancestor(of: _text, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      handle.dispose();
    });

    for (final (style, token) in [
      (StratumButtonStyle.filledBrand, 'gray'),
      (StratumButtonStyle.outline, 'input'),
      (StratumButtonStyle.shaded, 'gray'),
      (StratumButtonStyle.filled, 'gray'),
      (StratumButtonStyle.destructive, 'negative'),
    ]) {
      testWidgets('a busy ${style.name} button swaps its fill for the busy '
          'fill and its label for the busy label color', (tester) async {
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
        expect(
          _labelColor(tester),
          isSameColorAs(_busyLabel(style, fakeTheme)),
        );
      });
    }

    testWidgets('a busy ghost button draws no fill and the busy label color', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost, loading: true)),
      );
      final gesture = await _hover(tester);
      await gesture.down(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_fills(tester), isEmpty);
      expect(
        _labelColor(tester),
        isSameColorAs(_busyLabel(StratumButtonStyle.ghost, fakeTheme)),
      );
      await gesture.up();
    });

    testWidgets('a custom foreground keeps the label color while busy', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            loading: true,
            customStyle: const StratumVerticalButtonCustomStyle(
              foreground: Color(0xFF654321),
            ),
          ),
        ),
      );
      expect(_labelColor(tester), isSameColorAs(const Color(0xFF654321)));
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

    for (final size in _drawnSizes) {
      testWidgets('the ${size.name} spinner draws in the icon box, the arc '
          'inside a 4 px inset', (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(_widget(size: size, loading: true)),
          );
          final side = StratumVerticalButtonMetrics.of(size).iconSide;
          expect(tester.getSize(_spinner), Size.square(side));
          expect(tester.getRect(_spinner), tester.getRect(_icon));
          final indicator = tester.widget<CircularProgressIndicator>(
            find.descendant(
              of: _spinner,
              matching: find.byType(CircularProgressIndicator),
            ),
          );
          expect(indicator.padding, const EdgeInsets.all(4));
          expect(indicator.constraints?.maxWidth, side - 8);
        });
      });
    }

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

    testWidgets('a progress value draws the bar at that fraction in the '
        'icon box row, as wide as the label', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: 0.4)),
        );
        expect(_bar, findsOneWidget);
        expect(_spinner, findsNothing);
        expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.4);
        expect(tester.getSize(_bar).height, 2);
        expect(
          tester.getCenter(_bar).dy,
          moreOrLessEquals(tester.getCenter(_icon).dy),
        );
        expect(
          tester.getCenter(_bar).dx,
          moreOrLessEquals(tester.getCenter(_icon).dx),
        );
        expect(
          tester.getSize(_bar).width,
          moreOrLessEquals(tester.getSize(_text).width),
        );
      });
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
        themedHost(
          const StratumVerticalButton(
            icon: PhosphorIconsRegular.check,
            label: _label,
            loading: true,
          ),
        ),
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
      expect(_icon, findsOneWidget);
      expect(
        _labelColor(tester),
        isSameColorAs(
          _contract(StratumButtonStyle.filledBrand, fakeTheme).label,
        ),
      );
      expect(_fills(tester), [
        isSameColorAs(
          _contract(StratumButtonStyle.filledBrand, fakeTheme).fill!,
        ),
      ]);
      await tester.tap(_subject);
      expect(presses, 1);
    });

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

  group('StratumVerticalButton width and label wrapping', () {
    testWidgets('a loose parent gives a button as wide as its content', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.large)));
        final expected =
            tester.getSize(_text).width +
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
        expect(tester.getSize(_subject).height, 68);
        expect(
          tester.getCenter(_text).dx,
          moreOrLessEquals(tester.getCenter(_subject).dx),
        );
        expect(
          tester.getCenter(_icon).dx,
          moreOrLessEquals(tester.getCenter(_subject).dx),
        );
      });
    });

    testWidgets('a busy bar in a tight parent spans the content, not the '
        'button', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 320, child: _widget(loading: true, progress: 0.4)),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_bar).width, lessThan(320));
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
            .widgetList<StratumVerticalButton>(_subject)
            .map((button) => tester.getSize(find.byWidget(button)).width)
            .toSet();
        expect(sizes, hasLength(1));
      });
    });

    testWidgets('a label that does not fit a tight width wraps and the button '
        'grows taller', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 110,
              child: _widget(
                size: WidgetSize.large,
                label: 'Invite all of the members',
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final text = find.text('Invite all of the members');
        expect(_lineCount(tester, text), greaterThan(1));
        expect(tester.getSize(_subject).width, 110);
        expect(tester.getSize(_subject).height, greaterThan(68));
      });
    });

    testWidgets('a label that does not fit a loose bounded parent wraps and '
        'the button stays inside the bound', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: _widget(
                  size: WidgetSize.large,
                  label: 'Invite all of the members',
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          _lineCount(tester, find.text('Invite all of the members')),
          greaterThan(1),
        );
        expect(tester.getSize(_subject).width, lessThanOrEqualTo(110));
        expect(tester.getSize(_subject).height, greaterThan(68));
      });
    });

    testWidgets('twice the text size wraps the label in a narrow parent and '
        'grows the button taller', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SizedBox(width: 100, child: _widget(size: WidgetSize.large)),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(68));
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
            width: 90,
            child: _widget(label: 'Invite all of the members'),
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
      const label = 'Invite all of the members';
      await tester.pumpWidget(
        themedHost(
          DefaultTextStyle(
            style: const TextStyle(),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            child: SizedBox(width: 90, child: _widget(label: label)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_lineCount(tester, find.text(label)), greaterThan(1));
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.maxLines, isNull);
      expect(paragraph.softWrap, isTrue);
      expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
    });

    for (final width in [10.0, 20.0]) {
      testWidgets('a custom width of $width, narrower than the icon, clips the '
          'content at its edge with no overflow and keeps the name whole', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(customWidth: width)));
        expect(tester.takeException(), isNull);
        expect(_buttonNodes(tester).single.getSemanticsData().label, _label);
        expect(tester.renderObject(_subject), paints..clipRect());
        handle.dispose();
      });
    }

    testWidgets('text scale: three times the text size wraps the label and '
        'grows the button with no overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3)),
          child: themedHost(SizedBox(width: 72, child: _widget())),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_lineCount(tester, _text), greaterThan(1));
      expect(
        tester.getSize(_subject).height,
        greaterThan(StratumVerticalButtonMetrics.of(WidgetSize.medium).height),
      );
    });
  });

  group('StratumVerticalButton naming', () {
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
        themedHost(_widget(semanticLabel: 'Invite members')),
      );
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, 'Invite members');
      expect(find.bySemanticsLabel(_label), findsNothing);
      handle.dispose();
    });

    testWidgets('the semantic label names a loading button and the busy node '
        'reads after it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(semanticLabel: 'Invite members', loading: true)),
      );
      expect(_buttonNodes(tester).single.label, 'Invite members');
      expect(_busyNodes(tester).single.label, _loadingLabel(tester));
      handle.dispose();
    });
  });

  group('StratumVerticalButton custom size', () {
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
        expect(_lineCount(tester, _text), lessThanOrEqualTo(1));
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
              Align(child: _widget(customWidth: 72, customHeight: 60)),
            ),
          ),
        );
        expect(
          StratumVerticalButtonMetrics.of(WidgetSize.medium).height,
          lessThan(60),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(60));
        final paragraph = tester.renderObject<RenderParagraph>(_text);
        expect(paragraph.maxLines, isNull);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
      });
    });
    testWidgets('a custom height between two steps draws that height with '
        'the icon and label of the lower step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.large, customHeight: 62)),
        );
        expect(tester.getSize(_subject).height, 62);
        expect(
          tester.getSize(_icon),
          Size.square(
            StratumVerticalButtonMetrics.of(WidgetSize.medium).iconSide,
          ),
        );
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.medium));
      });
    });

    testWidgets('a custom width draws that width and keeps the height of '
        'the size step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(child: _widget(size: WidgetSize.medium, customWidth: 240)),
          ),
        );
        expect(tester.getSize(_subject), const Size(240, 56));
        expect(
          tester.getCenter(_icon).dx,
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
                customWidth: 240,
                customHeight: 52,
              ),
            ),
          ),
        );
        expect(tester.getSize(_subject), const Size(240, 52));
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.small));
      });
    });

    testWidgets('a custom height below the smallest step keeps the small '
        'step icon and label', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.large, customHeight: 40)),
        );
        expect(
          tester.getSize(_icon),
          Size.square(
            StratumVerticalButtonMetrics.of(WidgetSize.small).iconSide,
          ),
        );
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.small));
        expect(tester.getSize(_subject).height, 40);
      });
    });

    testWidgets('a custom height above the largest step keeps the large '
        'step icon', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customHeight: 90)));
        expect(tester.getSize(_subject).height, 90);
        expect(
          tester.getSize(_icon),
          Size.square(
            StratumVerticalButtonMetrics.of(WidgetSize.large).iconSide,
          ),
        );
      });
    });

    testWidgets('target size: a custom height of 40 keeps the platform tap '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(customHeight: 40)));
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
              customHeight: 62,
              customStyle: const StratumVerticalButtonCustomStyle(height: 80),
            ),
          ),
        );
        expect(tester.getSize(_subject).height, 80);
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
          themedHost(_widget(customHeight: 62, loading: true)),
        );
        expect(tester.getSize(_subject).height, 62);
      });
    });
  });
}
