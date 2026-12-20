import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Save changes';
const _menuLabel = 'More save options';
const List<WidgetSize> _drawnSizes = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

Finder get _subject => find.byType(StratumSplitButton);
Finder get _text => find.text(_label);

/// Whether the last frame painted the label [finder] found: a label a squeezed
/// or a wide main part does not show is laid out but never painted.
bool _isPainted(WidgetTester tester, Finder finder) =>
    !tester.renderObject(finder).debugNeedsPaint;

/// The one-line, ellipsized label a squeezed main part draws in place of the
/// wrapping one.
Finder _truncatedLabel(String label) => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is RichText &&
        widget.maxLines == 1 &&
        widget.overflow == TextOverflow.ellipsis &&
        widget.text.toPlainText() == label,
  ),
);
Finder get _caret => find.byType(StratumCaret);
Finder get _leading => find.byIcon(PhosphorIconsRegular.check);
Finder get _trailing => find.byIcon(PhosphorIconsRegular.arrowRight);
Finder get _badge => find.byType(StratumBadge);
Finder get _spinner => find.byType(StratumSpinnerIndeterminate);

Finder get _bar => find.descendant(
  of: _subject,
  matching: find.byType(LinearProgressIndicator),
);

/// The main part's box: the nearest layout box around the label.
Finder get _mainPart =>
    find.ancestor(of: _text, matching: find.byType(ContainerLayout)).first;

const _shortLabel = 'X';

/// The main part's box around [_shortLabel].
Finder get _shortPart => find
    .ancestor(
      of: find.text(_shortLabel),
      matching: find.byType(ContainerLayout),
    )
    .first;

/// The caret part's box: the nearest layout box around the caret glyph.
Finder get _caretPart =>
    find.ancestor(of: _caret, matching: find.byType(ContainerLayout)).first;

void _noop() {}

Widget _widget({
  String label = _label,
  String menuLabel = _menuLabel,
  String? semanticLabel,
  StratumButtonStyle style = StratumButtonStyle.filledBrand,
  WidgetSize? size,
  IconData? leadingIcon,
  IconData? trailingIcon,
  String? badgeText,
  IconData? badgeIcon,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  String? loadingLabel,
  double? progress,
  double? customWidth,
  double? customHeight,
  VoidCallback? onPressed = _noop,
  VoidCallback? onMenuPressed = _noop,
  StratumSplitButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumSplitButtonMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
  StratumProgressBarMetrics? progressBarMetrics,
}) => StratumSplitButton(
  label: label,
  menuLabel: menuLabel,
  semanticLabel: semanticLabel,
  style: style,
  size: size,
  leadingIcon: leadingIcon,
  trailingIcon: trailingIcon,
  badgeText: badgeText,
  badgeIcon: badgeIcon,
  state: state,
  disabled: disabled,
  loading: loading,
  loadingLabel: loadingLabel,
  progress: progress,
  customWidth: customWidth,
  customHeight: customHeight,
  onPressed: onPressed,
  onMenuPressed: onMenuPressed,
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

Iterable<DecoratedBox> _boxes(WidgetTester tester, Finder part) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: part, matching: find.byType(DecoratedBox)),
    );

/// The fills [part] paints behind its content, outermost first.
List<Color> _fills(WidgetTester tester, Finder part) => [
  for (final box in _boxes(tester, part))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

/// The color of the border around the whole button, or null with none.
Color? _borderColor(WidgetTester tester) {
  for (final box in _boxes(tester, _subject)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The hover or press overlay over [part], or null while none shows.
Color? _overlay(WidgetTester tester, Finder part) {
  for (final box in _boxes(tester, part)) {
    if (box.position != DecorationPosition.foreground) continue;
    if (box.decoration case BoxDecoration(border: null, :final color?)) {
      return color;
    }
  }
  return null;
}

/// The style [part] hands its box.
WidgetStyle _partStyle(WidgetTester tester, Finder part) =>
    tester.widget<ContainerLayout>(part).style!;

/// The drop layers [part] paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester, Finder part) => [
  for (final box in _boxes(tester, part))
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

Color _iconColor(WidgetTester tester, Finder icon) =>
    tester.widget<Icon>(icon).color!;

Color _caretColor(WidgetTester tester) =>
    tester.widget<StratumCaret>(_caret).customColor!;

/// The divider line on the seam between the parts.
Finder get _divider => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is ColoredBox && widget.color.a < 1,
  ),
);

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
    _semanticsNodes(tester).where(
      (node) =>
          !node.isMergedIntoParent &&
          node.getSemanticsData().flagsCollection.isButton,
    );

Iterable<SemanticsNode> _busyNodes(WidgetTester tester) => _semanticsNodes(
  tester,
).where((node) => node.getSemanticsData().role == SemanticsRole.loadingSpinner);

/// The color of the ring the tap surface inside [part] paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester, Finder part) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: part, matching: find.byType(StratumFocusBorder)),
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

/// The global rect, in logical pixels, of the button node named [label].
Rect _nodeRect(WidgetTester tester, String label) {
  final node = _buttonNodes(tester)
      .singleWhere((node) => node.getSemanticsData().label == label);
  var rect = node.rect;
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    if (at.transform case final transform?) {
      rect = MatrixUtils.transformRect(transform, rect);
    }
  }
  final ratio = tester.view.devicePixelRatio;
  return Rect.fromLTRB(
    rect.left / ratio,
    rect.top / ratio,
    rect.right / ratio,
    rect.bottom / ratio,
  );
}

/// Whether the focus sits on the tap surface inside [part].
bool _hasFocus(WidgetTester tester, Finder part) {
  final primary = FocusManager.instance.primaryFocus?.context;
  if (primary == null) return false;
  final partElement = tester.element(part);
  var inside = false;
  primary.visitAncestorElements((ancestor) {
    inside = ancestor == partElement;
    return !inside;
  });
  return inside;
}

/// The look [style] has in [theme]: fill, border, label, and icon colors of
/// the idle button, from the Figma SplitButton frames.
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

/// The divider color the Figma frame of [style] binds.
Color _dividerColor(StratumButtonStyle style, StratumThemeData theme) {
  final border = theme.color.border.defaults;
  return switch (style) {
    StratumButtonStyle.filledBrand ||
    StratumButtonStyle.destructive => border.onColor,
    StratumButtonStyle.filled => border.inverse,
    StratumButtonStyle.outline ||
    StratumButtonStyle.ghost ||
    StratumButtonStyle.shaded => border.normal,
  };
}

/// What [style] shows hovered and pressed in [theme]: the tiers laid over its
/// idle fill, whether the part paints them itself (else its tap surface's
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

/// The paddings each drawn size gives the main part and the caret glyph, from
/// the Figma SplitButton rows, read from the theme the mounted button sits
/// under.
({EdgeInsetsDirectional main, double caret}) _padding(
  WidgetTester tester,
  WidgetSize size,
) {
  final space = StratumTheme.of(tester.element(_subject)).space;
  return switch (size) {
    WidgetSize.small => (
      main: EdgeInsetsDirectional.fromSTEB(
        space.xs,
        space.xs2,
        space.xs2,
        space.xs2,
      ),
      caret: space.xs4,
    ),
    WidgetSize.medium => (
      main: EdgeInsetsDirectional.fromSTEB(
        space.sm,
        space.xs2,
        space.xs,
        space.xs2,
      ),
      caret: space.xs2,
    ),
    WidgetSize.large => (
      main: EdgeInsetsDirectional.fromSTEB(
        space.sm,
        space.sm,
        space.xs,
        space.sm,
      ),
      caret: space.sm,
    ),
    _ => (
      main: EdgeInsetsDirectional.fromSTEB(space.md, 14, space.xs, 14),
      caret: 12,
    ),
  };
}

/// The rect of the fill [part] paints, as opposed to the footprint its tap
/// surface grows around it.
Rect _fillRect(WidgetTester tester, Finder part) => tester.getRect(
  find
      .descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox && widget.decoration is StyleDecoration,
        ),
      )
      .first,
);

/// The rect of the border [part] paints.
Rect _borderRect(WidgetTester tester, Finder part) => tester.getRect(
  find
      .descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.position == DecorationPosition.foreground &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).border != null,
        ),
      )
      .first,
);

Future<TestGesture> _hover(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(target));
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

const _longLabel =
    'Save every change to this very long document name and close';

/// The width the two parts draw together, from the main part's start edge to
/// the caret part's end edge.
double _drawnWidth(WidgetTester tester) =>
    tester.getRect(_caretPart).right - tester.getRect(_mainPart).left;

/// The type size the label of the step [size] draws at.
double? _stepLabelSize(WidgetTester tester, WidgetSize size) => StratumTextStyle
    .body
    .size(StratumSplitButtonMetrics.of(size).labelSize.value)
    .semiBold
    .build(tester.element(_text))
    .fontSize;

/// The type size the label draws at.
double? _labelSize(WidgetTester tester) =>
    tester.widget<Text>(_text).style!.fontSize;

void main() {
  group('StratumSplitButton accessibility gate', () {
    testWidgets(
      'mouse cursor: a mouse on the main part and on the caret part shows the '
      'basic cursor on a native desktop, enabled or loading, and the '
      'forbidden cursor while disabled',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<List<SystemMouseCursor>> cursors({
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
            return [
              await cursorAt(tester, tester.getCenter(_mainPart)),
              await cursorAt(tester, tester.getCenter(_caretPart)),
            ];
          }

          expect(await cursors(), everyElement(SystemMouseCursors.basic));
          expect(
            await cursors(loading: true),
            everyElement(SystemMouseCursors.basic),
          );
          expect(
            await cursors(disabled: true),
            everyElement(SystemMouseCursors.forbidden),
          );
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
      'keyboard and focus: Tab reaches the main part, then the caret, and '
      'each shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idleMain = _ringColor(tester, _mainPart);
        final idleCaret = _ringColor(tester, _caretPart);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_hasFocus(tester, _mainPart), isTrue);
        expect(_hasFocus(tester, _caretPart), isFalse);
        expect(_ringColor(tester, _mainPart), isNot(isSameColorAs(idleMain)));
        expect(
          _ringColor(tester, _mainPart),
          isSameColorAs(fakeTheme.focus.outsideColor),
        );
        expect(_ringColor(tester, _caretPart), isSameColorAs(idleCaret));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_hasFocus(tester, _mainPart), isFalse);
        expect(_hasFocus(tester, _caretPart), isTrue);
        expect(
          _ringColor(tester, _caretPart),
          isSameColorAs(fakeTheme.focus.outsideColor),
        );
        expect(_ringColor(tester, _mainPart), isSameColorAs(idleMain));
      },
    );

    for (final (tabs, focused, other) in [
      (1, 'main', 'caret'),
      (2, 'caret', 'main'),
    ]) {
      testWidgets('keyboard and focus: the focused $focused part of a filled '
          'brand button paints its ring above the $other part fill, and the '
          'divider still paints above both fills', (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        for (var tab = 0; tab < tabs; tab++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pumpAndSettle();
        final otherPart = focused == 'main' ? _caretPart : _mainPart;
        final fill = _fills(tester, otherPart).first.toARGB32();
        final ringColor = fakeTheme.focus.outsideColor.toARGB32();
        final dividerColor = tester
            .widget<ColoredBox>(_divider)
            .color
            .toARGB32();
        var index = 0;
        var ring = -1;
        var divider = -1;
        var lastFill = -1;
        expect(
          tester.renderObject(_subject),
          paints..everything((method, arguments) {
            final color = arguments.whereType<Paint>().firstOrNull?.color;
            if (color?.toARGB32() == fill) lastFill = index;
            if (method == #drawDRRect && color?.toARGB32() == ringColor) {
              ring = index;
            }
            if (method == #drawRect && color?.toARGB32() == dividerColor) {
              divider = index;
            }
            index++;
            return true;
          }),
        );
        expect(ring, greaterThan(lastFill));
        expect(divider, greaterThan(lastFill));
      });
    }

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
          await _hover(tester, _text);
          await tester.pump();
          final hovered = _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          );
          expect(
            _fills(tester, _mainPart),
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

    testWidgets('target size: each part meets the platform size', (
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
      'target size: the small caret part, drawn 32 px wide, still takes a tap '
      'across the platform size',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          var menu = 0;
          await tester.pumpWidget(
            themedHost(
              _widget(size: WidgetSize.small, onMenuPressed: () => menu++),
            ),
          );
          final center = tester.getCenter(_caretPart);
          await tester.tapAt(center + const Offset(0, 15));
          expect(menu, 1);
        });
      },
    );

    testWidgets(
      'screen reader: two button nodes, the main named by the label and the '
      'caret by the menu label, each with its enabled state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget()));
        expect(_buttonNodes(tester), hasLength(2));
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
        expect(
          tester.getSemantics(find.bySemanticsLabel(_menuLabel)),
          matchesSemantics(
            label: _menuLabel,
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

    testWidgets(
      'screen reader: the main node reads the semantic label else the label, '
      'then the badge text, and the caret keeps the menu label',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_widget(semanticLabel: 'Save document', badgeText: '12')),
        );
        expect(find.bySemanticsLabel('Save document 12'), findsOneWidget);
        expect(find.bySemanticsLabel(_menuLabel), findsOneWidget);
        await tester.pumpWidget(themedHost(_widget(badgeText: '12')));
        expect(find.bySemanticsLabel('$_label 12'), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('screen reader: the focused part reads focused', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_menuLabel)),
        matchesSemantics(
          label: _menuLabel,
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

    testWidgets('screen reader: the disabled button reads disabled on both '
        'parts', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      for (final label in [_label, _menuLabel]) {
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
      'label, icon, and caret color of the brand and destructive fills whose '
      'Figma colors fall under the ratio in the light themes',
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
                customStyle: const StratumSplitButtonCustomStyle(
                  foreground: accessible,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_labelColor(tester), isSameColorAs(accessible));
          expect(_iconColor(tester, _leading), isSameColorAs(accessible));
          expect(_caretColor(tester), isSameColorAs(accessible));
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

    testWidgets('pointer and drag: a tap and Enter run the same action on '
        'each part', (tester) async {
      var presses = 0;
      var menu = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _widget(onPressed: () => presses++, onMenuPressed: () => menu++),
        ),
      );
      await tester.tap(_text);
      await tester.tap(_caret);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect((presses, menu), (2, 2));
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
          return _fills(tester, _mainPart).single;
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
                customStyle: const StratumSplitButtonCustomStyle(height: 64),
              ),
            ),
          );
          expect(tester.getSize(_subject).height, 64);
          expect(tester.getSize(_caretPart).height, 64);
          expect(tester.getSize(_leading), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
                leadingIcon: PhosphorIconsRegular.check,
                customStyle: const StratumSplitButtonCustomStyle(iconSide: 12),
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
                customStyle: const StratumSplitButtonCustomStyle(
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
          for (final part in [_mainPart, _caretPart]) {
            expect(_fills(tester, part), [
              isSameColorAs(const Color(0xFF123456)),
            ]);
            expect(_partStyle(tester, part).borderRadius, BorderRadius.zero);
          }
          expect(_labelColor(tester), isSameColorAs(const Color(0xFF654321)));
          expect(
            _iconColor(tester, _leading),
            isSameColorAs(const Color(0xFF654321)),
          );
          expect(_caretColor(tester), isSameColorAs(const Color(0xFF654321)));
          expect(_borderColor(tester), isSameColorAs(const Color(0xFF111111)));
          expect(
            _partStyle(tester, _mainPart).padding,
            const EdgeInsets.all(3),
          );
        });
      },
    );
  });

  group('StratumSplitButton look', () {
    testWidgets('destructive draws its caret in the on-color red and its '
        'side icons in the plain red, which differ in the dark theme', (
      tester,
    ) async {
      final dark = _themeOf(ThemeMode.dark);
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.dark,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: _widget(
                style: StratumButtonStyle.destructive,
                leadingIcon: PhosphorIconsRegular.check,
              ),
            ),
          ),
        ),
      );
      final icon = dark.color.icon.color;
      expect(icon.negativeOnColor, isNot(isSameColorAs(icon.negative)));
      expect(_caretColor(tester), isSameColorAs(icon.negativeOnColor));
      expect(_iconColor(tester, _leading), isSameColorAs(icon.negative));
    });

    for (final style in StratumButtonStyle.values) {
      for (final size in _drawnSizes) {
        testWidgets('${style.name} at ${size.name} draws its Figma fill, '
            'border, foreground, divider, and part sizes on both parts', (
          tester,
        ) async {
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
            final metrics = StratumSplitButtonMetrics.of(size);
            for (final part in [_mainPart, _caretPart]) {
              expect(_fills(tester, part), [
                if (look.fill != null) isSameColorAs(look.fill!),
              ]);
              expect(tester.getSize(part).height, metrics.height);
            }
            expect(tester.getSize(_subject).height, metrics.height);
            expect(
              _borderColor(tester),
              look.border == null ? isNull : isSameColorAs(look.border!),
            );
            expect(_labelColor(tester), isSameColorAs(look.label));
            expect(_iconColor(tester, _leading), isSameColorAs(look.icon));
            expect(
              _caretColor(tester),
              isSameColorAs(
                style == StratumButtonStyle.destructive
                    ? fakeTheme.color.icon.color.negativeOnColor
                    : look.icon,
              ),
            );
            expect(tester.getSize(_caret), Size.square(metrics.caretSide));
            final padding = _padding(tester, size);
            expect(
              tester.getSize(_caretPart).width,
              metrics.caretSide + 2 * padding.caret,
            );
            expect(_partStyle(tester, _mainPart).padding, padding.main);
            expect(
              tester.widget<ColoredBox>(_divider).color,
              isSameColorAs(_dividerColor(style, fakeTheme)),
            );
            expect(
              tester.getSize(
                find
                    .ancestor(of: _divider, matching: find.byType(SizedBox))
                    .first,
              ),
              Size(1, metrics.dividerHeight),
            );
          });
        });
      }
    }

    testWidgets('an unset style draws the filled brand look', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumSplitButton(label: _label, menuLabel: _menuLabel),
        ),
      );
      expect(_fills(tester, _mainPart), [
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
      (WidgetSize.extraTiny, 32.0),
      (WidgetSize.tiny, 32.0),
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

    for (final (size, radius) in [
      (WidgetSize.small, 'sm'),
      (WidgetSize.medium, 'md'),
      (WidgetSize.large, 'md'),
      (WidgetSize.huge, 'md'),
    ]) {
      testWidgets("the ${size.name} parts take the theme's radius.$radius on "
          'their outer corners only', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final tokens = StratumTheme.of(tester.element(_subject)).radius;
        final side = Radius.circular(radius == 'sm' ? tokens.sm : tokens.md);
        expect(
          _partStyle(tester, _mainPart).borderRadius,
          BorderRadius.horizontal(left: side),
        );
        expect(
          _partStyle(tester, _caretPart).borderRadius,
          BorderRadius.horizontal(right: side),
        );
      });
    }

    testWidgets('a right-to-left button gives the main part the right corners '
        'and puts the caret first on the left', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(), textDirection: TextDirection.rtl),
      );
      final tokens = StratumTheme.of(tester.element(_subject)).radius;
      expect(
        _partStyle(tester, _mainPart).borderRadius,
        BorderRadius.horizontal(right: Radius.circular(tokens.md)),
      );
      expect(tester.getCenter(_caret).dx, lessThan(tester.getCenter(_text).dx));
    });

    for (final size in _drawnSizes) {
      testWidgets('the ${size.name} label draws the Figma type size', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final style = tester.widget<Text>(_text).style!;
        final expected = StratumTextStyle.body
            .size(StratumSplitButtonMetrics.of(size).labelSize.value)
            .semiBold
            .build(tester.element(_text));
        expect(style.fontSize, expected.fontSize);
        expect(style.fontWeight, FontWeight.w600);
      });
    }

    for (final (state, blurs) in [
      (FullWidgetState.normal, false),
      (FullWidgetState.hovered, true),
      (FullWidgetState.pressed, true),
    ]) {
      testWidgets('a ghost button blurs what sits behind a part with the theme '
          'blur level 2 only while that part paints a fill: ${state.name}', (
        tester,
      ) async {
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
              metrics: StratumSplitButtonMetrics.of(WidgetSize.medium)
                  .copyWith(iconSide: 30, height: 60, caretSide: 30),
            ),
          ),
        );
        expect(tester.getSize(_leading), const Size.square(30));
        expect(tester.getSize(_subject).height, 60);
        expect(tester.getSize(_caret), const Size.square(30));
        await tester.pumpWidget(
          themedHost(
            _widget(
              leadingIcon: PhosphorIconsRegular.check,
              metrics: StratumSplitButtonMetrics.of(WidgetSize.medium)
                  .copyWith(iconSide: 30),
              customStyle: const StratumSplitButtonCustomStyle(iconSide: 14),
            ),
          ),
        );
        expect(tester.getSize(_leading), const Size.square(14));
      });
    });
  });

  group('StratumSplitButton paddings', () {
    testWidgets('metrics replace each padding of the step, 0 draws none, and a '
        'custom padding wins over them', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              metrics: StratumSplitButtonMetrics.of(WidgetSize.medium).copyWith(
                startPadding: 30,
                endPadding: 0,
                verticalPadding: 5,
                caretPadding: 2,
              ),
            ),
          ),
        );
        expect(
          _partStyle(tester, _mainPart).padding,
          const EdgeInsetsDirectional.fromSTEB(30, 5, 0, 5),
        );
        expect(tester.getSize(_caretPart).width, 28);
      });
    });
  });

  group('StratumSplitButton drawn size and target growth', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      for (final size in [WidgetSize.small, WidgetSize.medium]) {
        testWidgets('the ${size.name} outline button on ${platform.name} '
            'draws its border and fills at the drawn height with no gap '
            'between the parts, and each part meets its target size', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await _withTargetPlatform(platform, () async {
            await tester.pumpWidget(
              themedHost(
                _widget(style: StratumButtonStyle.outline, size: size),
              ),
            );
            await tester.pumpAndSettle();
            final drawn = StratumSplitButtonMetrics.of(size).height;
            final main = _fillRect(tester, _mainPart);
            final menu = _fillRect(tester, _caretPart);
            expect(main.height, drawn);
            expect(menu.height, drawn);
            expect(menu.top, main.top);
            expect(_borderRect(tester, _mainPart).height, drawn);
            expect(_borderRect(tester, _caretPart).height, drawn);
            expect(
              menu.left,
              moreOrLessEquals(main.right - fakeTheme.border.md),
            );
            expect(
              menu.width,
              StratumSplitButtonMetrics.of(size).caretSide +
                  2 * _padding(tester, size).caret,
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
    }

    testWidgets('on a touch platform a tap in the blank growth beside the '
        'caret still reaches it', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var menu = 0;
        await tester.pumpWidget(
          themedHost(
            _widget(size: WidgetSize.small, onMenuPressed: () => menu++),
          ),
        );
        await tester.pumpAndSettle();
        final fill = _fillRect(tester, _caretPart);
        await tester.tapAt(Offset(fill.right + 3, fill.center.dy));
        await tester.tapAt(Offset(fill.center.dx, fill.bottom + 6));
        expect(menu, 2);
      });
    });

    for (final direction in TextDirection.values) {
      testWidgets("a tap on a drawn fill reaches that fill's part under "
          '${direction.name}: 3 px on the main side of the seam runs the main '
          'action and 3 px on the caret side runs the menu', (tester) async {
        await _withTargetPlatform(TargetPlatform.android, () async {
          var presses = 0;
          var menu = 0;
          await tester.pumpWidget(
            themedHost(
              _widget(
                size: WidgetSize.small,
                onPressed: () => presses++,
                onMenuPressed: () => menu++,
              ),
              textDirection: direction,
            ),
          );
          final caret = _fillRect(tester, _caretPart);
          final ltr = direction == TextDirection.ltr;
          final seam = ltr ? caret.left : caret.right;
          final y = caret.center.dy;
          await tester.tapAt(Offset(ltr ? seam - 3 : seam + 3, y));
          expect((presses, menu), (1, 0));
          await tester.tapAt(Offset(ltr ? seam + 3 : seam - 3, y));
          expect((presses, menu), (1, 1));
          // In the blank growth above the fills, the part whose column holds
          // the tap takes it.
          await tester.tapAt(Offset(ltr ? seam - 3 : seam + 3, caret.top - 4));
          expect((presses, menu), (2, 1));
          await tester.tapAt(Offset(ltr ? seam + 3 : seam - 3, caret.top - 4));
          expect((presses, menu), (2, 2));
        });
      });
    }

    testWidgets('both fills share one drawn height on the first frame and '
        'after a text size change, before any settling', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(_widget(size: WidgetSize.small)),
        );
        void expectOneHeight({required bool taller}) {
          final main = _fillRect(tester, _mainPart);
          final menu = _fillRect(tester, _caretPart);
          expect(main.height, taller ? greaterThan(32) : 32);
          expect(main.height, lessThan(48));
          expect(menu.height, moreOrLessEquals(main.height));
          expect(menu.top, moreOrLessEquals(main.top));
        }

        await tester.pumpWidget(host(1.2));
        expectOneHeight(taller: true);
        await tester.pumpWidget(host(1));
        expectOneHeight(taller: false);
        await tester.pumpWidget(host(1.2));
        expectOneHeight(taller: true);
      });
    });

    testWidgets('a parent that fixes the height between the drawn height and '
        'the platform minimum sets both fills to that height', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(height: 40, child: _widget(size: WidgetSize.small)),
          ),
        );
        final main = _fillRect(tester, _mainPart);
        final menu = _fillRect(tester, _caretPart);
        expect(main.height, 40);
        expect(menu.height, 40);
        expect(menu.top, main.top);
        expect(
          _borderRect(tester, _caretPart).height,
          _borderRect(tester, _mainPart).height,
        );
      });
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      for (final (parent, wrap) in <(String, Widget Function(Widget))>[
        ('a tight width', (child) => SizedBox(width: 300, child: child)),
        (
          'a minimum width',
          (child) => Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 300),
              child: child,
            ),
          ),
        ),
      ]) {
        testWidgets('on ${platform.name} the fills span $parent the parent '
            'sets, from the start edge of the button', (tester) async {
          await _withTargetPlatform(platform, () async {
            await tester.pumpWidget(
              themedHost(wrap(_widget(size: WidgetSize.small))),
            );
            final main = _fillRect(tester, _mainPart);
            final menu = _fillRect(tester, _caretPart);
            expect(menu.right - main.left, 300);
            expect(main.left, tester.getRect(_subject).left);
          });
        });
      }
    }

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      for (final direction in TextDirection.values) {
        testWidgets('target size: on ${platform.name} under ${direction.name} '
            'a tight width with no room for the caret target widens the caret '
            'fill to the platform size, the fills meet at one seam across the '
            'width, and a tap each side of the seam reaches its part', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await _withTargetPlatform(platform, () async {
            var presses = 0;
            var menu = 0;
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: 300,
                  child: _widget(
                    size: WidgetSize.small,
                    onPressed: () => presses++,
                    onMenuPressed: () => menu++,
                  ),
                ),
                textDirection: direction,
              ),
            );
            final ltr = direction == TextDirection.ltr;
            final seam = fakeTheme.border.md;
            final main = _fillRect(tester, _mainPart);
            final caret = _fillRect(tester, _caretPart);
            final subject = tester.getRect(_subject);
            expect(caret.width, TapTargetSize.minimumFor(platform).width);
            final fills = main.expandToInclude(caret);
            expect(fills.left, subject.left);
            expect(fills.right, subject.right);
            final seamEdge = ltr ? caret.left : caret.right;
            expect(
              seamEdge,
              moreOrLessEquals(ltr ? main.right - seam : main.left + seam),
            );
            final divider = tester.getRect(_divider);
            expect(ltr ? divider.left : divider.right, seamEdge);
            await expectLater(
              tester,
              meetsGuideline(
                platform == TargetPlatform.iOS
                    ? iOSTapTargetGuideline
                    : androidTapTargetGuideline,
              ),
            );
            final y = caret.center.dy;
            await tester.tapAt(Offset(ltr ? seamEdge - 3 : seamEdge + 3, y));
            expect((presses, menu), (1, 0));
            await tester.tapAt(Offset(ltr ? seamEdge + 3 : seamEdge - 3, y));
            expect((presses, menu), (1, 1));
          });
          handle.dispose();
        });
      }
    }

    for (final direction in TextDirection.values) {
      testWidgets('target size: a short label on a touch platform keeps the '
          'fill as wide as its content and grows the target at the start '
          'edge under ${direction.name}', (tester) async {
        Widget button({VoidCallback? onPressed}) => themedHost(
          _widget(
            label: _shortLabel,
            size: WidgetSize.small,
            onPressed: onPressed,
          ),
          textDirection: direction,
        );
        late double drawnWidth;
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(button());
          drawnWidth = _fillRect(tester, _shortPart).width;
        });
        expect(drawnWidth, lessThan(48));
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(TargetPlatform.android, () async {
          var presses = 0;
          await tester.pumpWidget(button(onPressed: () => presses++));
          await tester.pumpAndSettle();
          final fill = _fillRect(tester, _shortPart);
          expect(fill.width, drawnWidth);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          final ltr = direction == TextDirection.ltr;
          await tester.tapAt(
            Offset(ltr ? fill.left - 3 : fill.right + 3, fill.center.dy),
          );
          expect(presses, 1);
        });
        handle.dispose();
      });

      testWidgets('screen reader: on a touch platform under ${direction.name} '
          "neither part's node covers the other part's fill, and each node "
          'meets the platform size', (tester) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(label: _shortLabel, size: WidgetSize.small),
              textDirection: direction,
            ),
          );
          final mainFill = _fillRect(tester, _shortPart);
          final caretFill = _fillRect(tester, _caretPart);
          final mainNode = _nodeRect(tester, _shortLabel);
          final caretNode = _nodeRect(tester, _menuLabel);
          final seam = fakeTheme.border.md;
          expect(
            caretNode.intersect(mainFill).width,
            lessThanOrEqualTo(seam + 0.01),
          );
          expect(
            mainNode.intersect(caretFill).width,
            lessThanOrEqualTo(seam + 0.01),
          );
          for (final node in [mainNode, caretNode]) {
            expect(node.width, greaterThanOrEqualTo(48));
            expect(node.height, greaterThanOrEqualTo(48));
          }
        });
        handle.dispose();
      });
    }

    testWidgets('a busy button on a touch platform centers its mark on the '
        'drawn fills', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.small, loading: true)),
        );
        final main = _fillRect(tester, _mainPart);
        final menu = _fillRect(tester, _caretPart);
        expect(
          tester.getCenter(_spinner),
          Rect.fromLTRB(main.left, main.top, menu.right, menu.bottom).center,
        );
      });
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      for (final (scale, direction) in [
        (1.0, TextDirection.ltr),
        (2.0, TextDirection.ltr),
        (1.0, TextDirection.rtl),
      ]) {
        testWidgets('target size: on ${platform.name} under ${direction.name} '
            'a tight 80 px width at ${scale * 100}% text keeps the caret tap '
            'target at the platform size and cuts the main label to one line '
            'with an ellipsis, while a screen reader still reads the whole '
            'label', (tester) async {
          final handle = tester.ensureSemantics();
          await _withTargetPlatform(platform, () async {
            var presses = 0;
            var menu = 0;
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: themedHost(
                  SizedBox(
                    width: 80,
                    child: _widget(
                      size: WidgetSize.small,
                      onPressed: () => presses++,
                      onMenuPressed: () => menu++,
                    ),
                  ),
                  textDirection: direction,
                ),
              ),
            );
            expect(tester.takeException(), isNull);
            final floor = TapTargetSize.minimumFor(platform);
            final caretNode = _nodeRect(tester, _menuLabel);
            expect(caretNode.width, greaterThanOrEqualTo(floor.width));
            expect(caretNode.height, greaterThanOrEqualTo(floor.height));
            final caret = _fillRect(tester, _caretPart);
            expect(caret.width, greaterThanOrEqualTo(floor.width));
            expect(tester.getRect(_subject).width, 80);
            final label = tester.renderObject<RenderParagraph>(
              _truncatedLabel(_label),
            );
            expect(label.didExceedMaxLines, isTrue);
            expect(
              label.size.height,
              label.getMaxIntrinsicHeight(double.infinity),
            );
            expect(_isPainted(tester, _truncatedLabel(_label)), isTrue);
            expect(_isPainted(tester, _text), isFalse);
            expect(_nodeRect(tester, _label).width, greaterThan(0));
            await tester.tapAt(_fillRect(tester, _mainPart).center);
            expect((presses, menu), (1, 0));
            await tester.tapAt(caret.center);
            expect((presses, menu), (1, 1));
          });
          handle.dispose();
        });
      }

      testWidgets('on ${platform.name} the same button squeezed, then wide, '
          'then squeezed again, and with a new label while squeezed, shows '
          'the one-line label only where it is squeezed', (tester) async {
        await _withTargetPlatform(platform, () async {
          for (final (width, label, squeezed) in <(double, String, bool)>[
            (80, _label, true),
            (300, _label, false),
            (80, _label, true),
            (80, 'Publish all', true),
            (300, 'Publish all', false),
          ]) {
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: width,
                  child: _widget(label: label, size: WidgetSize.small),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
            expect(tester.getSize(find.text(label)), isNotNull);
            expect(tester.getSize(_truncatedLabel(label)), isNotNull);
            expect(
              _isPainted(tester, _truncatedLabel(label)),
              squeezed,
              reason: '$label at $width',
            );
            expect(
              _isPainted(tester, find.text(label)),
              !squeezed,
              reason: '$label at $width',
            );
          }
        });
      });
    }

    testWidgets('target size: on android a tight 200 px width that holds the '
        'caret target and the longest word keeps the label wrapped, never '
        'cut', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 200, child: _widget(size: WidgetSize.small)),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_fillRect(tester, _caretPart).width, 48);
        expect(
          tester.renderObject<RenderParagraph>(_text).didExceedMaxLines,
          isFalse,
        );
      });
    });

    testWidgets('target size: on android a tight 40 px width, under the caret '
        'target, gives the caret the whole width with no overflow', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 40,
              child: _widget(
                label: 'Save',
                size: WidgetSize.small,
                leadingIcon: PhosphorIconsRegular.check,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final subject = tester.getRect(_subject);
        final caret = _fillRect(tester, _caretPart);
        expect(subject.width, 40);
        expect(caret.left, greaterThanOrEqualTo(subject.left));
        expect(caret.right, lessThanOrEqualTo(subject.right));
      });
    });
  });

  group('StratumSplitButton disabled dimming', () {
    testWidgets('disabled: both parts and their borders draw at the disabled '
        'opacity, so the whole button dims together', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.outline, disabled: true)),
      );
      await tester.pumpAndSettle();
      for (final part in [_mainPart, _caretPart]) {
        final border = find.descendant(
          of: part,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).border != null,
          ),
        );
        final dimming = tester.widgetList<AnimatedOpacity>(
          find.ancestor(of: border, matching: find.byType(AnimatedOpacity)),
        );
        expect(
          dimming.map((opacity) => opacity.opacity),
          contains(fakeTheme.opacity.disabled),
        );
        expect(
          dimming.map((opacity) => opacity.opacity).reduce((a, b) => a * b),
          fakeTheme.opacity.disabled,
        );
      }
    });
  });

  group('StratumSplitButton parts', () {
    testWidgets('a leading icon draws before the label and a trailing icon '
        'after it at the step icon side, both inside the main part', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              leadingIcon: PhosphorIconsRegular.check,
              trailingIcon: PhosphorIconsRegular.arrowRight,
            ),
          ),
        );
        expect(tester.getSize(_leading), const Size.square(20));
        expect(
          tester.getCenter(_leading).dx,
          lessThan(tester.getCenter(_text).dx),
        );
        expect(
          tester.getCenter(_trailing).dx,
          greaterThan(tester.getCenter(_text).dx),
        );
        expect(
          find.descendant(of: _mainPart, matching: _leading),
          findsOneWidget,
        );
        expect(
          find.descendant(of: _mainPart, matching: _trailing),
          findsOneWidget,
        );
        expect(
          tester.getCenter(_caret).dx,
          greaterThan(tester.getCenter(_trailing).dx),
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

    testWidgets('screen reader: the badge icon adds nothing to the name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(badgeText: '233')));
      expect(find.bySemanticsLabel('$_label 233'), findsOneWidget);
      await tester.pumpWidget(
        themedHost(
          _widget(
            badgeText: '233',
            badgeIcon: PhosphorIconsRegular.checkCircle,
          ),
        ),
      );
      expect(find.bySemanticsLabel('$_label 233'), findsOneWidget);
      expect(find.bySemanticsLabel(_menuLabel), findsOneWidget);
      handle.dispose();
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

    testWidgets('both icons and a badge at once draw without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            leadingIcon: PhosphorIconsRegular.check,
            trailingIcon: PhosphorIconsRegular.arrowRight,
            badgeText: '12',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_badge, findsOneWidget);
    });
  });

  group('StratumSplitButton hover and press', () {
    for (final style in StratumButtonStyle.values) {
      for (final (partName, part, target) in [
        ('main', _mainPart, _text),
        ('caret', _caretPart, _caret),
      ]) {
        final other = partName == 'main' ? _caretPart : _mainPart;
        testWidgets(
          '${style.name} hover on the $partName part draws its hover fill and '
          'bevel on that part alone',
          (tester) async {
            final tiers = _tiers(style, fakeTheme);
            final idle = _contract(style, fakeTheme).fill;
            await tester.pumpWidget(themedHost(_widget(style: style)));
            expect(_bevel(tester, part), isEmpty);
            await _hover(tester, target);
            await tester.pumpAndSettle();
            expect(_bevel(tester, part), tiers.bevel);
            if (tiers.paintsOwn) {
              expect(_overlay(tester, part), isNull);
              expect(_fills(tester, part), [
                isSameColorAs(_laid(tiers.hover, idle)),
              ]);
            } else {
              expect(_overlay(tester, part), isSameColorAs(tiers.hover));
            }
            expect(_bevel(tester, other), isEmpty);
            expect(_overlay(tester, other), isNull);
            expect(_fills(tester, other), [
              if (idle != null) isSameColorAs(idle),
            ]);
          },
        );

        testWidgets(
          '${style.name} press on the $partName part draws its press fill and '
          'no bevel on that part alone',
          (tester) async {
            final tiers = _tiers(style, fakeTheme);
            final idle = _contract(style, fakeTheme).fill;
            await tester.pumpWidget(themedHost(_widget(style: style)));
            final gesture = await _hover(tester, target);
            await gesture.down(tester.getCenter(target));
            await tester.pumpAndSettle();
            expect(_bevel(tester, part), isEmpty);
            if (tiers.paintsOwn) {
              expect(_fills(tester, part), [
                isSameColorAs(_laid(tiers.press, idle)),
              ]);
            } else {
              expect(_overlay(tester, part), isSameColorAs(tiers.press));
            }
            expect(_bevel(tester, other), isEmpty);
            expect(_overlay(tester, other), isNull);
            expect(_fills(tester, other), [
              if (idle != null) isSameColorAs(idle),
            ]);
            await gesture.up();
          },
        );
      }
    }

    for (final style in StratumButtonStyle.values) {
      final keeps = style == StratumButtonStyle.outline;
      testWidgets('${style.name} ${keeps ? 'keeps' : 'hides'} the divider '
          'while a part is hovered, as its Figma frame draws it', (
        tester,
      ) async {
        double dividerOpacity() => tester
            .widget<AnimatedOpacity>(
              find
                  .ancestor(
                    of: _divider,
                    matching: find.byType(AnimatedOpacity),
                  )
                  .first,
            )
            .opacity;
        await tester.pumpWidget(themedHost(_widget(style: style)));
        expect(dividerOpacity(), 1);
        await _hover(tester, _caret);
        await tester.pumpAndSettle();
        expect(dividerOpacity(), keeps ? 1 : 0);
      });
    }

    testWidgets('a forced hovered state draws the main part hovered and a '
        'forced pressed state draws it pressed', (tester) async {
      final tiers = _tiers(StratumButtonStyle.outline, fakeTheme);
      final idle = _contract(StratumButtonStyle.outline, fakeTheme).fill;
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: StratumButtonStyle.outline,
            state: FullWidgetState.hovered,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_partStyle(tester, _mainPart).dropShadow, tiers.bevel);
      expect(_fills(tester, _mainPart), [
        isSameColorAs(_laid(tiers.hover, idle)),
      ]);
      expect(_partStyle(tester, _caretPart).dropShadow, isEmpty);
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: StratumButtonStyle.outline,
            state: FullWidgetState.pressed,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_partStyle(tester, _mainPart).dropShadow, isEmpty);
      expect(_fills(tester, _mainPart), [
        isSameColorAs(_laid(tiers.press, idle)),
      ]);
    });

    for (final (partName, part, target) in [
      ('main', _mainPart, _text),
      ('caret', _caretPart, _caret),
    ]) {
      testWidgets('the $partName part hands the theme hover level to its box '
          'as its drop shadow while hovered, and none under a press', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget()));
        expect(_partStyle(tester, part).dropShadow, isEmpty);
        final gesture = await _hover(tester, target);
        await tester.pump();
        expect(_partStyle(tester, part).dropShadow, fakeTheme.shadow.hover);
        await gesture.down(tester.getCenter(target));
        await tester.pump();
        expect(_partStyle(tester, part).dropShadow, isEmpty);
        await gesture.up();
      });

      testWidgets('the $partName part change runs on the theme fast level '
          'with the sine curve, and jumps under reduced motion', (
        tester,
      ) async {
        final theme = motionTheme(standard: const StratumNamedCurve('easeIn'));
        await tester.pumpWidget(themedHost(_widget(), theme: theme));
        final animation = _partStyle(tester, part).animationStyle!;
        expect(animation.duration, theme.animation.fast.duration);
        expect(animation.curve, Curves.easeInOutSine);
        expect(animation.reverseCurve, Curves.easeInOutSine);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(_widget()),
          ),
        );
        expect(
          _partStyle(tester, part).animationStyle,
          AnimationStyle.noAnimation,
        );
      });
    }

    for (final (label, disabled, loading) in [
      ('disabled', true, false),
      ('busy', false, true),
    ]) {
      for (final (partName, part) in [
        ('main', _mainPart),
        ('caret', _caretPart),
      ]) {
        testWidgets('the bevel stays off the $partName part while $label', (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                state: FullWidgetState.hovered,
                disabled: disabled,
                loading: loading,
              ),
            ),
          );
          await _hover(tester, _subject);
          await tester.pump(const Duration(milliseconds: 500));
          expect(_bevel(tester, part), isEmpty);
          expect(_partStyle(tester, part).dropShadow, isEmpty);
        });
      }
    }

    testWidgets('a custom background keeps its fill and gets the tap surface '
        'overlay on hover of either part', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            customStyle: const StratumSplitButtonCustomStyle(
              background: Color(0xFF123456),
            ),
          ),
        ),
      );
      await _hover(tester, _caret);
      await tester.pumpAndSettle();
      expect(_fills(tester, _caretPart), [
        isSameColorAs(const Color(0xFF123456)),
      ]);
      expect(
        _overlay(tester, _caretPart),
        isSameColorAs(fakeTheme.color.state.hover),
      );
      expect(_overlay(tester, _mainPart), isNull);
    });

    testWidgets('the hover fill of a part passes between the idle and hover '
        'fills half way through the change', (tester) async {
      final idle = fakeTheme.color.background.control.input;
      final hover = _laid(fakeTheme.color.state.hoverLight, idle);
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.outline)),
      );
      await _hover(tester, _text);
      await tester.pump();
      await tester.pump(fakeTheme.animation.fast.duration! ~/ 2);
      final fill = _fills(tester, _mainPart).single;
      expect(fill, isNot(isSameColorAs(idle)));
      expect(fill, isNot(isSameColorAs(hover)));
      await tester.pumpAndSettle();
      expect(_fills(tester, _mainPart), [isSameColorAs(hover)]);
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
      final pointer = await _hover(tester, _text);
      await tester.pumpAndSettle();
      expect(
        _partStyle(tester, _mainPart).dropShadow,
        fakeTheme.shadow.hoverLight,
      );
      await tester.pumpWidget(host(disabled: true));
      expect(_partStyle(tester, _mainPart).dropShadow, isEmpty);
      expect(
        _partStyle(tester, _mainPart).backgroundColor,
        isSameColorAs(fakeTheme.color.background.control.input),
      );
      await tester.tap(_text, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(presses, 0);
      await pointer.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpAndSettle();
      expect(_bevel(tester, _mainPart), isEmpty);
      expect(_fills(tester, _mainPart), [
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
      final gesture = await tester.startGesture(tester.getCenter(_text));
      await tester.pumpAndSettle();
      expect(
        _partStyle(tester, _mainPart).backgroundColor,
        isSameColorAs(_laid(fakeTheme.color.state.pressLight, idle)),
      );
      await tester.pumpWidget(host(disabled: true));
      expect(
        _partStyle(tester, _mainPart).backgroundColor,
        isSameColorAs(idle),
      );
      expect(_partStyle(tester, _mainPart).dropShadow, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(presses, 0);
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpAndSettle();
      expect(_bevel(tester, _mainPart), isEmpty);
      expect(_fills(tester, _mainPart), [isSameColorAs(idle)]);
    });
  });

  group('StratumSplitButton activation', () {
    testWidgets('a disabled button dims once and runs nothing on either part', (
      tester,
    ) async {
      var presses = 0;
      var menu = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _widget(
            disabled: true,
            onPressed: () => presses++,
            onMenuPressed: () => menu++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_text, warnIfMissed: false);
      await tester.tap(_caret, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect((presses, menu), (0, 0));
      final dimming = find
          .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
          .first;
      expect(
        tester.widget<AnimatedOpacity>(dimming).opacity,
        fakeTheme.opacity.disabled,
      );
    });

    for (final (name, press, tabs, expected)
        in <
          (String, Future<void> Function(WidgetTester, Finder), int, (int, int))
        >[
          ('Enter', _sendKey(LogicalKeyboardKey.enter), 1, (1, 0)),
          ('Space', _sendKey(LogicalKeyboardKey.space), 1, (1, 0)),
          ('Down Arrow', _sendKey(LogicalKeyboardKey.arrowDown), 1, (0, 0)),
          ('Enter', _sendKey(LogicalKeyboardKey.enter), 2, (0, 1)),
          ('Space', _sendKey(LogicalKeyboardKey.space), 2, (0, 1)),
          ('Down Arrow', _sendKey(LogicalKeyboardKey.arrowDown), 2, (0, 1)),
        ]) {
      final partName = tabs == 1 ? 'main part' : 'caret';
      testWidgets('$name on the focused $partName calls '
          '${expected.$1} onPressed and ${expected.$2} onMenuPressed', (
        tester,
      ) async {
        var presses = 0;
        var menu = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _widget(onPressed: () => presses++, onMenuPressed: () => menu++),
          ),
        );
        for (var tab = 0; tab < tabs; tab++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pump();
        await press(tester, _subject);
        await tester.pump();
        expect((presses, menu), expected);
      });
    }

    testWidgets('a tap on the main part calls onPressed once and a tap on the '
        'caret calls onMenuPressed once', (tester) async {
      var presses = 0;
      var menu = 0;
      await tester.pumpWidget(
        themedHost(
          _widget(onPressed: () => presses++, onMenuPressed: () => menu++),
        ),
      );
      await tester.tap(_text);
      expect((presses, menu), (1, 0));
      await tester.tap(_caret);
      expect((presses, menu), (1, 1));
    });

    testWidgets('a click with a mouse on each part runs the same call as a '
        'tap', (tester) async {
      var presses = 0;
      var menu = 0;
      await tester.pumpWidget(
        themedHost(
          _widget(onPressed: () => presses++, onMenuPressed: () => menu++),
        ),
      );
      final gesture = await _hover(tester, _text);
      for (final target in [_text, _caret]) {
        await gesture.moveTo(tester.getCenter(target));
        await gesture.down(tester.getCenter(target));
        await gesture.up();
      }
      await tester.pump();
      expect((presses, menu), (1, 1));
    });

    testWidgets('a main part with no onPressed keeps its idle look under a '
        'pointer, takes no Tab stop, and reads as no activatable button while '
        'the caret keeps its stop, node, and onMenuPressed', (tester) async {
      final handle = tester.ensureSemantics();
      var menu = 0;
      await tester.pumpWidget(
        _keyboardHost(
          StratumSplitButton(
            label: _label,
            menuLabel: _menuLabel,
            style: StratumButtonStyle.outline,
            onMenuPressed: () => menu++,
          ),
        ),
      );
      final idle = _contract(StratumButtonStyle.outline, fakeTheme).fill;
      final gesture = await _hover(tester, _text);
      await tester.pumpAndSettle();
      expect(_bevel(tester, _mainPart), isEmpty);
      expect(_overlay(tester, _mainPart), isNull);
      expect(_fills(tester, _mainPart), [isSameColorAs(idle!)]);
      await gesture.down(tester.getCenter(_text));
      await tester.pumpAndSettle();
      expect(_fills(tester, _mainPart), [isSameColorAs(idle)]);
      await gesture.up();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocus(tester, _mainPart), isFalse);
      expect(_hasFocus(tester, _caretPart), isTrue);
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.tap(_caret);
      expect(menu, 2);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_menuLabel)),
        matchesSemantics(
          label: _menuLabel,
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

    testWidgets('a caret part with no onMenuPressed keeps its idle look under '
        'a pointer, takes no Tab stop, and reads as no activatable button '
        'while the main part keeps its stop, node, and onPressed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          StratumSplitButton(
            label: _label,
            menuLabel: _menuLabel,
            style: StratumButtonStyle.outline,
            onPressed: () => presses++,
          ),
        ),
      );
      final idle = _contract(StratumButtonStyle.outline, fakeTheme).fill;
      await _hover(tester, _caret);
      await tester.pumpAndSettle();
      expect(_bevel(tester, _caretPart), isEmpty);
      expect(_overlay(tester, _caretPart), isNull);
      expect(_fills(tester, _caretPart), [isSameColorAs(idle!)]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocus(tester, _caretPart), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocus(tester, _mainPart), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(presses, 1);
      final data = tester
          .getSemantics(find.bySemanticsLabel(_menuLabel))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('a button with both callbacks null takes no Tab stop', (
      tester,
    ) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StratumSplitButton(label: _label, menuLabel: _menuLabel),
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

    for (final (name, build) in <(String, Widget Function())>[
      ('label', () => _widget(label: '')),
      ('menuLabel', () => _widget(menuLabel: '')),
      ('semanticLabel', () => _widget(semanticLabel: '')),
      ('loadingLabel', () => _widget(loadingLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumSplitButton.$name'));
      });
    }
  });

  group('StratumSplitButton width and wrapping', () {
    testWidgets('in a loose parent the button is as wide as its parts', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(Center(child: _widget())));
        final size = tester.getSize(_subject);
        expect(
          size.width,
          tester.getSize(_mainPart).width +
              tester.getSize(_caretPart).width -
              fakeTheme.border.md,
        );
        expect(size.width, lessThan(300));
      });
    });

    testWidgets('in a tight parent the main part fills the width with its '
        'content centered and the caret part keeps its width', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(Center(child: SizedBox(width: 300, child: _widget()))),
        );
        expect(tester.getSize(_subject).width, 300);
        expect(tester.getSize(_caretPart).width, 40);
        expect(tester.getSize(_mainPart).width, 260 + fakeTheme.border.md);
        expect(
          tester.getCenter(_text).dx,
          closeTo(tester.getCenter(_mainPart).dx, 1),
        );
      });
    });

    testWidgets('a label too long for the width wraps onto more lines, grows '
        'both parts taller, and is never cut', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Center(
              child: SizedBox(width: 200, child: _widget(label: _longLabel)),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final label = find.text(_longLabel);
        expect(_lineCount(tester, label), greaterThan(1));
        final height = tester.getSize(_subject).height;
        expect(height, greaterThan(40));
        final main = find
            .ancestor(of: label, matching: find.byType(ContainerLayout))
            .first;
        expect(tester.getSize(main).height, height);
        expect(tester.getSize(_caretPart).height, height);
      });
    });

    testWidgets('a parent that sets a minimum width fills it with both fills', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 300),
                child: _widget(),
              ),
            ),
          ),
        );
        final subject = tester.getRect(_subject);
        expect(subject.width, 300);
        expect(_fillRect(tester, _mainPart).left, subject.left);
        expect(_fillRect(tester, _caretPart).right, subject.right);
      });
    });

    testWidgets('the button reports the baseline of its label, so a '
        'baseline-aligned row lines up with it', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [const Text('Name'), _widget()],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        double baselineOf(Finder text) {
          final paragraph = tester.renderObject<RenderParagraph>(text);
          final distance = paragraph.computeDistanceToActualBaseline(
            TextBaseline.alphabetic,
          );
          return tester.getTopLeft(text).dy + distance;
        }

        final labelBaseline = baselineOf(_text);
        final nameBaseline = baselineOf(find.text('Name'));
        expect(labelBaseline, moreOrLessEquals(nameBaseline));
      });
    });

    testWidgets('inside an intrinsic-width column the button takes the width '
        'of its widest sibling', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisIntrinsic: true,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_widget(), const SizedBox(width: 320, height: 10)],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).width, 320);
      });
    });

    testWidgets('a label too long for a loose parent wraps inside the width '
        'the parent allows', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: _widget(label: _longLabel),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, find.text(_longLabel)), greaterThan(1));
        expect(tester.getSize(_subject).width, lessThanOrEqualTo(200));
      });
    });

    testWidgets('twice the text size grows the button taller and the label '
        'wraps with no overflow', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: _widget(size: WidgetSize.large),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, greaterThan(48));
        expect(
          tester.getSize(_caretPart).height,
          tester.getSize(_subject).height,
        );
      });
    });

    testWidgets('a label given room for its longest word wraps with no '
        'ellipsis', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Center(
              child: SizedBox(width: 200, child: _widget(label: _longLabel)),
            ),
          ),
        );
        expect(_lineCount(tester, find.text(_longLabel)), greaterThan(1));
        expect(_isPainted(tester, find.text(_longLabel)), isTrue);
        expect(_isPainted(tester, _truncatedLabel(_longLabel)), isFalse);
      });
    });

    testWidgets('the label wraps with no ellipsis under an ancestor text '
        'style that keeps text to one cut line', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            DefaultTextStyle(
              style: const TextStyle(),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: SizedBox(width: 200, child: _widget(label: _longLabel)),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final text = find.text(_longLabel);
        expect(_lineCount(tester, text), greaterThan(1));
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(paragraph.maxLines, isNull);
        expect(paragraph.softWrap, isTrue);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
      });
    });

    for (final (name, host) in <(String, Widget Function(Widget))>[
      ('a tight 60 px width', (child) => SizedBox(width: 60, child: child)),
      ('a tight 40 px width', (child) => SizedBox(width: 40, child: child)),
    ]) {
      testWidgets('$name, narrower than the icon and caret, clips the '
          'content at its edge with no overflow and keeps both names '
          'whole', (tester) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              host(
                _widget(
                  label: 'Save',
                  size: WidgetSize.small,
                  leadingIcon: PhosphorIconsRegular.check,
                  badgeText: '12',
                  customWidth: 20,
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(
            _buttonNodes(tester)
                .map((node) => node.getSemanticsData().label)
                .toSet(),
            {'Save 12', _menuLabel},
          );
          expect(tester.renderObject(_subject), paints..clipRect());
        });
        handle.dispose();
      });
    }

    testWidgets('text scale: three times the text size wraps the label with '
        'every part on and grows the button with no overflow', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(3)),
            child: themedHost(
              SizedBox(
                width: 700,
                child: _widget(
                  size: WidgetSize.large,
                  leadingIcon: PhosphorIconsRegular.check,
                  trailingIcon: PhosphorIconsRegular.arrowRight,
                  badgeText: '12',
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(48));
        expect(
          tester.getSize(_caretPart).height,
          tester.getSize(_mainPart).height,
        );
      });
    });
  });

  group('StratumSplitButton busy and progress', () {
    Widget full({bool loading = false, double? progress}) => _widget(
      leadingIcon: PhosphorIconsRegular.check,
      trailingIcon: PhosphorIconsRegular.arrowRight,
      badgeText: '12',
      loading: loading,
      progress: progress,
    );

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

    testWidgets('a busy button keeps its width and height with every part '
        'given', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(full()));
        final idle = tester.getSize(_subject);
        await tester.pumpWidget(themedHost(full(loading: true)));
        expect(tester.getSize(_subject), idle);
        await tester.pumpWidget(themedHost(full(loading: true, progress: 0.4)));
        expect(tester.getSize(_subject), idle);
      });
    });

    testWidgets('a busy button hides the label, icons, badge, and caret from '
        'the eye and the screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(full(loading: true)));
      for (final part in [_text, _leading, _trailing, _badge, _caret]) {
        final hidden = find.ancestor(of: part, matching: find.byType(Opacity));
        expect(tester.widget<Opacity>(hidden.first).opacity, 0);
        expect(
          find.ancestor(of: part, matching: find.byType(ExcludeSemantics)),
          findsWidgets,
        );
      }
      handle.dispose();
    });

    testWidgets('a busy button draws one spinner centered across the whole '
        'button and no caret', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(loading: true)));
        expect(_spinner, findsOneWidget);
        expect(_bar, findsNothing);
        expect(tester.getCenter(_spinner), tester.getCenter(_subject));
        final opacity = tester.widget<Opacity>(
          find.ancestor(of: _caret, matching: find.byType(Opacity)).first,
        );
        expect(opacity.opacity, 0);
      });
    });

    testWidgets('a busy button with progress draws one bar whose rect spans '
        'both parts, clamped to 0 to 1', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: 0.4)),
        );
        expect(_bar, findsOneWidget);
        expect(_spinner, findsNothing);
        expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.4);
        final bar = tester.getRect(_bar);
        expect(bar.left, lessThan(tester.getRect(_mainPart).right));
        expect(bar.right, greaterThan(tester.getRect(_caretPart).left));
        expect(bar.center.dx, closeTo(tester.getCenter(_subject).dx, 1));
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: 7)),
        );
        expect(tester.widget<LinearProgressIndicator>(_bar).value, 1);
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: double.nan)),
        );
        expect(_bar, findsNothing);
        expect(_spinner, findsOneWidget);
      });
    });

    testWidgets('a busy button runs neither callback on a tap, Enter, Space, '
        'or Down Arrow on either part', (tester) async {
      var presses = 0;
      var menu = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _widget(
            loading: true,
            onPressed: () => presses++,
            onMenuPressed: () => menu++,
          ),
        ),
      );
      await tester.tapAt(tester.getCenter(_mainPart));
      await tester.tapAt(tester.getCenter(_caretPart));
      for (final tabs in [1, 1]) {
        for (var tab = 0; tab < tabs; tab++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pump();
      expect((presses, menu), (0, 0));
    });

    testWidgets('loading turning off returns the idle look and runs both '
        'callbacks again', (tester) async {
      var presses = 0;
      var menu = 0;
      Widget host({required bool loading}) => themedHost(
        _widget(
          loading: loading,
          onPressed: () => presses++,
          onMenuPressed: () => menu++,
        ),
      );
      await tester.pumpWidget(host(loading: true));
      await tester.tap(_text, warnIfMissed: false);
      expect((presses, menu), (0, 0));
      await tester.pumpWidget(host(loading: false));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_spinner, findsNothing);
      await tester.tap(_text);
      await tester.tap(_caret);
      expect((presses, menu), (1, 1));
    });

    testWidgets('a busy button keeps both Tab stops and the focus of each '
        'part', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpWidget(_keyboardHost(_widget(loading: true)));
      await tester.pump();
      expect(_hasFocus(tester, _mainPart), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_hasFocus(tester, _mainPart), isFalse);
      expect(_hasFocus(tester, _caretPart), isTrue);
      await tester.pumpWidget(_keyboardHost(_widget(loading: false)));
      await tester.pump();
      expect(_hasFocus(tester, _caretPart), isTrue);
    });

    for (final (style, token) in [
      (StratumButtonStyle.filledBrand, 'gray'),
      (StratumButtonStyle.outline, 'input'),
      (StratumButtonStyle.shaded, 'gray'),
      (StratumButtonStyle.filled, 'gray'),
      (StratumButtonStyle.destructive, 'negative'),
    ]) {
      testWidgets('a busy ${style.name} button swaps the fill of both parts '
          'for the busy fill and shows no hover', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        await _hover(tester, _caret);
        await tester.pump(const Duration(milliseconds: 500));
        final background = fakeTheme.color.background;
        final expected = switch (token) {
          'gray' => background.subtle.gray,
          'input' => background.control.input,
          _ => background.subtle.negative,
        };
        for (final part in [_mainPart, _caretPart]) {
          expect(_fills(tester, part), [isSameColorAs(expected)]);
          expect(_overlay(tester, part), isNull);
        }
      });
    }

    testWidgets('a busy ghost button shows no fill on either part', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.ghost, loading: true)),
      );
      final gesture = await _hover(tester, _text);
      await gesture.down(tester.getCenter(_text));
      await tester.pump(const Duration(milliseconds: 500));
      for (final part in [_mainPart, _caretPart]) {
        expect(_fills(tester, part), isEmpty);
      }
      await gesture.up();
    });

    testWidgets('a busy button reads the main name and the caret name, then '
        'one busy node with the loading label, or the percent once progress '
        'shows', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(find.bySemanticsLabel(_menuLabel), findsOneWidget);
      expect(_busyNodes(tester).single.label, _loadingLabel(tester));
      await tester.pumpWidget(
        themedHost(_widget(loading: true, loadingLabel: 'Saving')),
      );
      expect(_busyNodes(tester).single.label, 'Saving');
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.25)),
      );
      expect(_busyNodes(tester).single.value, '25%');
      handle.dispose();
    });

    testWidgets('a disabled button keeps its size and dims both parts, and a '
        'busy and disabled one runs nothing', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        var presses = 0;
        var menu = 0;
        await tester.pumpWidget(themedHost(_widget()));
        final idle = tester.getSize(_subject);
        await tester.pumpWidget(
          themedHost(
            _widget(
              loading: true,
              disabled: true,
              onPressed: () => presses++,
              onMenuPressed: () => menu++,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.getSize(_subject), idle);
        await tester.tap(_text, warnIfMissed: false);
        await tester.tap(_caret, warnIfMissed: false);
        expect((presses, menu), (0, 0));
      });
    });
  });

  group('StratumSplitButton custom size', () {
    testWidgets('a custom width narrower than the caret keeps a main fill '
        'with room for its content, and a tap on it runs the main action', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        var presses = 0;
        await tester.pumpWidget(
          themedHost(
            Align(
              child: _widget(
                label: 'Save',
                size: WidgetSize.small,
                leadingIcon: PhosphorIconsRegular.check,
                customWidth: 20,
                onPressed: () => presses++,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final part = find
            .ancestor(
              of: find.text('Save'),
              matching: find.byType(ContainerLayout),
            )
            .first;
        final main = _fillRect(tester, part);
        final icon = tester.getRect(_leading);
        expect(main.intersect(icon), icon);
        await tester.tapAt(main.center);
        expect(presses, 1);
      });
    });

    testWidgets('a custom width in a tight width too narrow for the caret '
        'lays out with no exception', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 20,
              child: _widget(size: WidgetSize.small, customWidth: 20),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    });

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
              Align(child: _widget(customWidth: 160, customHeight: 44)),
            ),
          ),
        );
        expect(
          StratumSplitButtonMetrics.of(WidgetSize.medium).height,
          lessThan(44),
        );
        expect(tester.takeException(), isNull);
        expect(_lineCount(tester, _text), greaterThan(1));
        expect(tester.getSize(_subject).height, greaterThan(44));
        final paragraph = tester.renderObject<RenderParagraph>(_text);
        expect(paragraph.maxLines, isNull);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
      });
    });
    testWidgets('a custom height between two steps draws that height on both '
        'parts with the label and icon of the lower step', (tester) async {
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
        expect(tester.getSize(_subject).height, 44);
        expect(tester.getSize(_mainPart).height, 44);
        expect(tester.getSize(_caretPart).height, 44);
        expect(
          tester.getSize(_leading),
          Size.square(StratumSplitButtonMetrics.of(WidgetSize.medium).iconSide),
        );
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.medium));
      });
    });

    testWidgets('a custom height above the largest step draws that height on '
        'both parts with the label and icon of the largest step', (
      tester,
    ) async {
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
        final huge = StratumSplitButtonMetrics.of(WidgetSize.huge);
        expect(huge.height, lessThan(80));
        expect(tester.getSize(_subject).height, 80);
        expect(tester.getSize(_mainPart).height, 80);
        expect(tester.getSize(_caretPart).height, 80);
        expect(tester.getSize(_leading), Size.square(huge.iconSide));
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.huge));
      });
    });

    testWidgets('a custom width draws that width across both parts and keeps '
        'the height of the size step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(Align(child: _widget(size: WidgetSize.large))),
        );
        final caretWidth = tester.getSize(_caretPart).width;
        await tester.pumpWidget(
          themedHost(
            Align(child: _widget(size: WidgetSize.large, customWidth: 360)),
          ),
        );
        expect(_drawnWidth(tester), 360);
        expect(tester.getSize(_subject).height, 48);
        expect(tester.getSize(_caretPart).width, caretWidth);
        expect(
          tester.getRect(_caretPart).right,
          tester.getRect(_subject).right,
        );
      });
    });

    for (final size in [WidgetSize.small, WidgetSize.medium]) {
      testWidgets('a custom width at the ${size.name} size on a touch '
          'platform keeps the caret part and the tap targets', (tester) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(TargetPlatform.android, () async {
          await tester.pumpWidget(
            themedHost(Align(child: _widget(size: size))),
          );
          final caretWidth = tester.getSize(_caretPart).width;
          await tester.pumpWidget(
            themedHost(Align(child: _widget(size: size, customWidth: 360))),
          );
          expect(_drawnWidth(tester), 360);
          expect(tester.getSize(_caretPart).width, caretWidth);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        });
        handle.dispose();
      });
    }

    testWidgets('a custom width and height set both axes over the size '
        'step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            Align(
              child: _widget(
                size: WidgetSize.large,
                customWidth: 340,
                customHeight: 36,
              ),
            ),
          ),
        );
        expect(_drawnWidth(tester), 340);
        expect(tester.getSize(_subject).height, 36);
        expect(tester.getSize(_caretPart).height, 36);
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.small));
      });
    });

    testWidgets('a custom height below the smallest step keeps the small '
        'step label', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.large, customHeight: 28)),
        );
        expect(_labelSize(tester), _stepLabelSize(tester, WidgetSize.small));
        expect(tester.getSize(_mainPart).height, 28);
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
              customStyle: const StratumSplitButtonCustomStyle(height: 60),
            ),
          ),
        );
        expect(tester.getSize(_mainPart).height, 60);
        expect(tester.getSize(_caretPart).height, 60);
      });
    });

    testWidgets('a tight parent width wins over a custom width', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(SizedBox(width: 400, child: _widget(customWidth: 300))),
        );
        expect(tester.getSize(_subject).width, 400);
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
        expect(tester.getSize(_caretPart).height, 44);
      });
    });
  });
}

/// A key press on whatever holds the focus, for the activation table.
Future<void> Function(WidgetTester, Finder) _sendKey(LogicalKeyboardKey key) =>
    (tester, _) => tester.sendKeyEvent(key);
