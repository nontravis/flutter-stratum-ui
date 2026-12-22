import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Jane Cooper';
const _longLabel = 'Alpha beta gamma delta epsilon zeta eta theta';
const _accessible = Color(0xFF102030);

void _noop() {}

Finder get _subject => find.byType(StratumTag);
Finder get _row => find.byType(ChipRow);
Finder get _close => find.byType(StratumBadgeCloseButton);
Finder get _ring =>
    find.descendant(of: _subject, matching: find.byType(StratumFocusBorder));
Finder get _glyph => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is CloseGlyphPainter,
  ),
);

StratumThemeData get _light => defaultThemeSet.light;
StratumColorTokens get _tokens => _light.color;

/// The label color, which the close glyph tints from.
Color get _ink => _tokens.text.defaults.primary;

/// [color] with its own alpha scaled by [opacity], as the close glyph fades.
Color _dimmed(Color color, double opacity) =>
    color.withValues(alpha: color.a * opacity);

/// The light theme with the space tokens in [tokens] set to one value each.
StratumThemeData _spaced(Map<String, double> tokens) => _light.copyWith(
  space: {
    ..._light.space,
    for (final MapEntry(:key, :value) in tokens.entries)
      key: StratumByWindowSize.all(StratumDimension.fixed(value)),
  },
);

const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.gear);

Finder get _lead => find.byType(StratumIcon);

Widget _tag({
  String label = _label,
  StratumTagVariant variant = StratumTagVariant.shaded,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool disabled = false,
  StratumIconContent? lead,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  int? maxLines,
  VoidCallback? onRemove,
  String? removeLabel,
  StratumChipStyle? customStyle,
  StratumTagMetrics? metrics,
  StratumBadgeCloseButtonMetrics? closeButtonMetrics,
}) => StratumTag(
  label: label,
  variant: variant,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  disabled: disabled,
  lead: lead,
  leadStyle: leadStyle,
  maxLines: maxLines,
  onRemove: onRemove,
  removeLabel: removeLabel,
  customStyle: customStyle,
  metrics: metrics,
  closeButtonMetrics: closeButtonMetrics,
);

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
  theme: _light,
);

/// [child] on the page background of [theme], else the light theme: text
/// contrast reads against the surface an app paints behind the tag.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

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

Iterable<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  defaultThemeSet.dark,
  defaultThemeSet.highContrastLight,
  defaultThemeSet.highContrastDark,
].nonNulls;

TextStyle _labelStyle(WidgetTester tester, [String label = _label]) =>
    tester.widget<Text>(find.text(label)).style!;

RenderParagraph _paragraph(WidgetTester tester, [String label = _label]) =>
    tester.renderObject<RenderParagraph>(find.text(label));

/// How many lines [label] draws in: the distinct tops of its glyph boxes.
int _lineCount(WidgetTester tester, String label) => _paragraph(tester, label)
    .getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: label.length),
    )
    .map((box) => box.top.round())
    .toSet()
    .length;

Widget _scaled(Widget child, {double scale = 2}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: _pageHost(child),
);

/// The product of every opacity above [target].
double _opacityAbove(WidgetTester tester, Finder target) {
  var product = 1.0;
  final layers = find.ancestor(
    of: target,
    matching: find.byWidgetPredicate(
      (widget) => widget is Opacity || widget is FadeTransition,
    ),
  );
  for (final element in layers.evaluate()) {
    final widget = element.widget;
    product *= widget is Opacity
        ? widget.opacity
        : (widget as FadeTransition).opacity.value;
  }
  return product;
}

/// Matches a list of painted colors that holds [color].
Matcher _has(Color color) => anyElement(isSameColorAs(color));

/// The visible colors the tag paints with [method], in paint order.
List<Color> _painted(WidgetTester tester, Symbol method) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_row),
    paints..everything((called, arguments) {
      if (called == method) {
        colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      }
      return true;
    }),
  );
  return colors.where((color) => color.a > 0).toList();
}

List<Color> _fills(WidgetTester tester) => _painted(tester, #drawRRect);

List<Color> _borders(WidgetTester tester) => _painted(tester, #drawDRRect);

/// The color the close glyph's last stroke paints.
Color _glyphColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      if (method == #drawPath) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// The outer rect and color the focus ring paints, the last `drawDRRect`
/// under it.
({Rect bounds, Color color}) _ringLook(WidgetTester tester) {
  late Rect bounds;
  late Color color;
  expect(
    tester.renderObject(_ring),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        bounds = (arguments.first as RRect).outerRect;
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return (bounds: bounds, color: color);
}

/// The hit area of every close button, in global coordinates.
List<Rect> _hitRects(WidgetTester tester) => [
  for (final target in tester.renderObjectList<RenderCloseTarget>(
    find.byType(CloseTargetBox),
  ))
    MatrixUtils.transformRect(target.getTransformTo(null), target.hitRect),
];

/// Records each `announce` message of [SystemChannels.accessibility] into
/// [events] as `announce: <message>`.
void _recordAnnouncements(WidgetTester tester, List<String> events) {
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        events.add('announce: ${(map['data'] as Map)['message']}');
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
}

void main() {
  group('StratumTag onRemove toggle', () {
    testWidgets('turning onRemove on or off keeps the lead State and fades '
        'the disabled dim', (tester) async {
      Widget host({required bool removable, required bool disabled}) =>
          themedHost(
            _tag(
              lead: _glyphLead,
              disabled: disabled,
              onRemove: removable ? _noop : null,
            ),
            theme: _light,
          );

      await tester.pumpWidget(host(removable: true, disabled: false));
      final lead = tester.element(_lead);
      await tester.pumpWidget(host(removable: false, disabled: false));
      await tester.pumpWidget(host(removable: true, disabled: false));
      expect(tester.element(_lead), same(lead));

      await tester.pumpWidget(host(removable: false, disabled: false));
      await tester.pumpWidget(host(removable: false, disabled: true));
      await tester.pump(const Duration(milliseconds: 1));

      final shown = tester
          .renderObject<RenderAnimatedOpacity>(
            find.byType(FadeTransition).first,
          )
          .opacity
          .value;
      expect(shown, greaterThan(_light.opacity.disabled));
      expect(_lead, findsOneWidget);
      expect(tester.element(_lead), same(lead));
    });
  });

  group('StratumTag accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final variant in StratumTagVariant.values)
                _tag(variant: variant, onRemove: _noop),
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast and labels: exception, the close glyph rests at '
        'its declared opacity and customStyle.iconColor replaces its color', (
      tester,
    ) async {
      Widget host({StratumChipStyle? style}) =>
          _pageHost(_tag(onRemove: _noop, customStyle: style));
      await tester.pumpWidget(host());
      expect(
        _glyphColor(tester),
        isSameColorAs(_dimmed(_tokens.text.defaults.primary, 0.6)),
      );
      await tester.pumpWidget(
        host(style: const StratumChipStyle(iconColor: _accessible)),
      );
      await tester.pumpAndSettle();
      expect(_glyphColor(tester), isSameColorAs(_dimmed(_accessible, 0.6)));
    });

    testWidgets('contrast and labels: exception, the close glyph fades to '
        'its pressed opacity under a press', (tester) async {
      await tester.pumpWidget(_pageHost(_tag(onRemove: _noop)));
      final press = await tester.startGesture(tester.getCenter(_close));
      await tester.pumpAndSettle();
      expect(_glyphColor(tester).a, closeTo(_dimmed(_ink, 0.7).a, 0.01));
      await press.up();
      await tester.pumpAndSettle();
    });

    testWidgets('contrast and labels: customStyle.labelColor replaces the '
        'label color', (tester) async {
      Widget host({StratumChipStyle? style}) =>
          _pageHost(_tag(customStyle: style));
      await tester.pumpWidget(host());
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primary),
      );
      await tester.pumpWidget(
        host(style: const StratumChipStyle(labelColor: _accessible)),
      );
      await tester.pumpAndSettle();
      expect(_labelStyle(tester).color, isSameColorAs(_accessible));
    });

    testWidgets('keyboard and focus: a removable tag is one Tab stop and '
        'focus draws the ring around the whole tag', (tester) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _tag(onRemove: _noop),
              // Clear of the close button's 24 px hit area, which Tab order
              // reads as its rect.
              const SizedBox(height: 24),
              Focus(
                focusNode: after,
                child: const SizedBox(width: 8, height: 8),
              ),
            ],
          ),
        ),
      );
      expect(_ringLook(tester).color.a, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(after.hasFocus, isFalse);
      final focused = _ringLook(tester);
      expect(focused.color.a, greaterThan(0));
      final tag = tester.getSize(_subject);
      expect(focused.bounds.left, lessThan(0));
      expect(focused.bounds.right, greaterThan(tag.width));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(after.hasFocus, isTrue);
    });

    testWidgets('keyboard and focus: a plain tag takes no focus', (
      tester,
    ) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _tag(),
              Focus(
                focusNode: after,
                child: const SizedBox(width: 8, height: 8),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(after.hasFocus, isTrue);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion the close '
          'glyph tint ${reduced ? 'jumps to' : 'fades toward'} its hovered '
          'opacity', (tester) async {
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
            child: themedHost(_tag(onRemove: _noop), theme: _light),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(1, 1));
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(_close));
        await tester.pump();
        expect(
          _glyphColor(tester).a,
          reduced ? closeTo(_ink.a, 0.01) : lessThan(_ink.a - 0.01),
        );
        await tester.pumpAndSettle();
        expect(_glyphColor(tester).a, closeTo(_ink.a, 0.01));
      });
    }

    testWidgets('text scale: at twice the text size an unset maxLines label '
        'wraps with every word and no overflow, and maxLines 1 keeps one '
        'line', (tester) async {
      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _tag(label: 'A'))),
      );
      final oneLine = _paragraph(tester, 'A').size.height;

      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _tag(label: _longLabel))),
      );
      final wrapped = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(wrapped.didExceedMaxLines, isFalse);
      expect(wrapped.size.height, greaterThan(oneLine * 1.5));

      await tester.pumpWidget(
        _scaled(
          SizedBox(width: 160, child: _tag(label: _longLabel, maxLines: 1)),
        ),
      );
      final limited = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(limited.didExceedMaxLines, isTrue);
      expect(limited.size.height, oneLine);
    });

    testWidgets('text scale: at the unscaled size a long label ends in an '
        'ellipsis on one line and a removable tag at twice the text size '
        'throws nothing', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          SizedBox(
            width: 120,
            child: _tag(label: _longLabel, onRemove: _noop),
          ),
        ),
      );
      expect(_paragraph(tester, _longLabel).didExceedMaxLines, isTrue);
      await tester.pumpWidget(
        _scaled(
          SizedBox(
            width: 120,
            child: _tag(label: _longLabel, onRemove: _noop),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('text scale: at twice the text size a custom width and a '
        'custom height wrap the label, grow the tag past the height, and '
        'clip nothing', (tester) async {
      await tester.pumpWidget(
        _scaled(
          _tag(
            label: 'Alpha beta',
            customWidth: 140,
            customHeight: 24,
            onRemove: _noop,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final box = tester.getRect(_subject);
      final label = tester.getRect(find.text('Alpha beta'));
      expect(box.width, 140);
      expect(box.height, greaterThan(24));
      expect(_paragraph(tester, 'Alpha beta').didExceedMaxLines, isFalse);
      expect(_lineCount(tester, 'Alpha beta'), greaterThanOrEqualTo(2));
      expect(label.top, greaterThanOrEqualTo(box.top));
      expect(label.bottom, lessThanOrEqualTo(box.bottom));
      expect(tester.getRect(_close).right, lessThanOrEqualTo(box.right));
    });

    testWidgets('text scale: at twice the text size a lead keeps its step and '
        'the tag grows around it with the label wrapped and no overflow', (
      tester,
    ) async {
      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await tester.pumpWidget(
          _scaled(
            SizedBox(
              width: 160,
              child: _tag(
                size: size,
                label: _longLabel,
                lead: _glyphLead,
                onRemove: _noop,
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: size.name);
        final side = StratumIconMetrics.of(StratumTagMetrics.of(size).leadStep)
            .side;
        expect(tester.getSize(_lead), Size.square(side), reason: size.name);
        final box = tester.getRect(_subject);
        expect(
          box.height,
          greaterThan(StratumTagMetrics.of(size).height),
          reason: size.name,
        );
        expect(
          _paragraph(tester, _longLabel).didExceedMaxLines,
          isFalse,
          reason: size.name,
        );
        expect(
          tester.getRect(_lead).left,
          greaterThanOrEqualTo(box.left),
          reason: size.name,
        );
        expect(
          tester.getRect(_close).right,
          lessThanOrEqualTo(box.right),
          reason: size.name,
        );
      }
    });

    testWidgets('mouse cursor: the close button shows the plain ink well '
        'cursor and the label keeps the cursor beneath the tag', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      await tester.pumpWidget(
        themedHost(withCursorSentinel(_tag(onRemove: _noop))),
      );

      expect(await cursorAt(tester, tester.getCenter(_close)), plain);
      expect(
        await cursorAt(tester, tester.getCenter(find.text(_label))),
        sentinelCursor,
      );
    });

    testWidgets('target size: the close button hit area is 24 x 24 and a tap '
        'outside the tag edge inside it calls onRemove', (tester) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await tester.pumpWidget(
        themedHost(
          _tag(size: WidgetSize.small, onRemove: () => calls++),
          theme: _light,
        ),
      );
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Remove $_label'));
      expect(node.rect.size, const Size(24, 24));
      // The declared exception: the close button keeps a 24 px target
      // instead of the platform guidelines' 44 and 48.
      for (final guideline in [
        iOSTapTargetGuideline,
        androidTapTargetGuideline,
      ]) {
        expect((await guideline.evaluate(tester)).passed, isFalse);
      }

      final tag = tester.getRect(_subject);
      final x = tester.getCenter(_close).dx;
      await tester.tapAt(Offset(x, tag.bottom + 3));
      await tester.pump();
      expect(calls, 1);
      await tester.tapAt(Offset(x, tag.top - 3));
      await tester.pump();
      expect(calls, 2);
      await tester.tapAt(Offset(x, tag.bottom + 9));
      await tester.pump();
      expect(calls, 2);
      handle.dispose();
    });

    testWidgets('target size: a large tag, 32 px tall, keeps the 24 px close '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _tag(size: WidgetSize.large, onRemove: _noop),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 32);
      final node = tester.getSemantics(find.bySemanticsLabel('Remove $_label'));
      expect(node.rect.size, const Size(24, 24));
      handle.dispose();
    });

    testWidgets('target size: a tap inside the tag within 24 px of the glyph '
        'calls onRemove and one beyond does not', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        themedHost(
          _tag(size: WidgetSize.medium, onRemove: () => calls++),
          theme: _light,
        ),
      );
      final center = tester.getCenter(_glyph);
      await tester.tapAt(center + const Offset(-11, 0));
      await tester.pump();
      expect(calls, 1);
      await tester.tapAt(center + const Offset(11, 0));
      await tester.pump();
      expect(calls, 2);
      await tester.tapAt(center + const Offset(-14, 0));
      await tester.pump();
      expect(calls, 2);
      await tester.tapAt(center + const Offset(14, 0));
      await tester.pump();
      expect(calls, 2);
    });

    testWidgets('screen reader: reads the label, leaves the lead out, and '
        'names the close button with the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _tag(
            lead: const StratumIconContent.circleAvatar(initials: 'JC'),
            onRemove: _noop,
          ),
          theme: _light,
        ),
      );
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(find.bySemanticsLabel('JC'), findsNothing);
      expect(tester.widget<StratumIcon>(_lead).label, isNull);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Remove $_label')),
        matchesSemantics(
          label: 'Remove $_label',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    for (final (source, build) in <(String, Widget Function())>[
      (
        'a StratumDisabled ancestor',
        () => StratumDisabled(disabled: true, child: _tag(onRemove: _noop)),
      ),
      ('its disabled prop', () => _tag(onRemove: _noop, disabled: true)),
    ]) {
      testWidgets('screen reader: under $source the close button reads as '
          'disabled and offers no tap or focus action', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(build(), theme: _light));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Remove $_label')),
          matchesSemantics(
            label: 'Remove $_label',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      });
    }

    testWidgets('screen reader: a removeLabel replaces the built-in name and '
        'a truncated label reads in full', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 120,
            child: _tag(
              label: _longLabel,
              removeLabel: 'Clear filter',
              onRemove: _noop,
            ),
          ),
          theme: _light,
        ),
      );
      expect(find.bySemanticsLabel('Clear filter'), findsOneWidget);
      expect(find.bySemanticsLabel('Remove $_longLabel'), findsNothing);
      expect(find.bySemanticsLabel(_longLabel), findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: activating the close button announces the '
        'removed label, then calls onRemove', (tester) async {
      final events = <String>[];
      _recordAnnouncements(tester, events);
      await tester.pumpWidget(
        themedHost(_tag(onRemove: () => events.add('onRemove')), theme: _light),
      );
      await tester.tap(_close);
      await tester.pump();
      expect(events, ['announce: Removed $_label', 'onRemove']);
    });

    testWidgets('screen reader: the announcement names the label in the '
        'Thai built-in form under a Thai locale', (tester) async {
      final events = <String>[];
      _recordAnnouncements(tester, events);
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('th'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: themedHost(
            _tag(onRemove: () => events.add('onRemove')),
            theme: _light,
          ),
        ),
      );
      await tester.tap(_close);
      await tester.pump();
      expect(events, ['announce: ลบ $_label แล้ว', 'onRemove']);
    });

    testWidgets('contrast in every theme: the looks keep text contrast and '
        'the close glyph takes the escape hatch in each bundled theme', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final variant in StratumTagVariant.values)
                  _tag(variant: variant),
              ],
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.pumpWidget(
          _pageHost(
            _tag(
              onRemove: _noop,
              customStyle: const StratumChipStyle(iconColor: _accessible),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(_glyphColor(tester), isSameColorAs(_dimmed(_accessible, 0.6)));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the label and the close glyph show under '
        'high contrast', (tester) async {
      await tester.pumpWidget(
        _highContrastHost(
          _tag(variant: StratumTagVariant.outline, onRemove: _noop),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_label), findsOneWidget);
      expect(_glyphColor(tester).a, greaterThan(0));
    });

    testWidgets('pointer and drag: a tap and each of Enter, Space, Delete, '
        'and Backspace call onRemove with no drag', (tester) async {
      var calls = 0;
      await tester.pumpWidget(_keyboardHost(_tag(onRemove: () => calls++)));
      await tester.tap(_close);
      await tester.pump();
      expect(calls, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      for (final (index, key) in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.backspace,
      ].indexed) {
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(calls, index + 2, reason: key.keyLabel);
      }
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_pageHost(_tag(), theme: defaultThemeSet.light));
      final light = _fills(tester).first;
      await tester.pumpWidget(_pageHost(_tag(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_fills(tester).first, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: a box fill shows and the label keeps the theme '
        'default', (tester) async {
      const magenta = Color(0xFFFF00FF);
      await tester.pumpWidget(_pageHost(_tag()));
      final themedLabel = _labelStyle(tester).color!;
      await tester.pumpWidget(
        _pageHost(
          _tag(
            customStyle: const StratumChipStyle(
              box: WidgetStyle(backgroundColor: magenta),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), _has(magenta));
      expect(_labelStyle(tester).color, isSameColorAs(themedLabel));
    });
  });

  group('StratumTag', () {
    testWidgets('each variant paints the fill, border, and text its tokens '
        'name', (tester) async {
      Future<void> look(StratumTagVariant variant) =>
          tester.pumpWidget(_pageHost(_tag(variant: variant)));

      await look(StratumTagVariant.outline);
      expect(_fills(tester), _has(_tokens.background.control.input));
      expect(_borders(tester), _has(_tokens.border.defaults.normal));
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primary),
      );

      await look(StratumTagVariant.shaded);
      expect(_fills(tester), _has(_tokens.button.shaded.normal));
      expect(_borders(tester), _has(_tokens.border.control.shaded));
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primary),
      );

      await look(StratumTagVariant.ghost);
      expect(_fills(tester), isEmpty);
      expect(_borders(tester), isEmpty);
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primary),
      );
    });

    testWidgets('a tag with no variant is shaded and draws no text shadow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(const StratumTag(label: _label, onRemove: _noop)),
      );
      expect(_fills(tester), _has(_tokens.button.shaded.normal));
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
    });

    testWidgets('each size reads its height, label size, and weight from its '
        'Figma step', (tester) async {
      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await tester.pumpWidget(themedHost(_tag(size: size), theme: _light));
        expect(
          tester.getSize(_subject).height,
          StratumTagMetrics.of(size).height,
          reason: size.name,
        );
        final style = tester.widget<ChipRow>(_row).labelStyle;
        expect(
          style.fontSize,
          size == WidgetSize.small ? FontSize.s12 : FontSize.s14,
          reason: size.name,
        );
        expect(style.customSize, isNull, reason: size.name);
        expect(style.fontWeight, FontWeight.w500, reason: size.name);
      }
    });

    testWidgets('a lead tag with a close button sits at the Figma px of each '
        'size', (tester) async {
      // Per size: start padding, lead side, lead to label, label to close box,
      // close box side, end padding.
      const px = <WidgetSize, (double, double, double, double, double, double)>{
        WidgetSize.small: (0, 16, 4, 0, 16, 4),
        WidgetSize.medium: (4, 16, 8, 4, 20, 4),
        WidgetSize.large: (4, 24, 8, 0, 24, 8),
      };
      for (final MapEntry(key: size, value: (start, side, gap, trail, box, end))
          in px.entries) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: _tag(size: size, lead: _glyphLead, onRemove: _noop),
            ),
            theme: _light,
          ),
        );
        final tag = tester.getRect(_subject);
        final lead = tester.getRect(_lead);
        final label = tester.getRect(find.text(_label));
        final close = tester.getRect(_close);

        expect(lead.left - tag.left, start, reason: '${size.name} start');
        expect(lead.width, side, reason: '${size.name} lead');
        expect(label.left - lead.right, gap, reason: '${size.name} gap');
        expect(close.left - label.right, trail, reason: '${size.name} trail');
        expect(close.width, box, reason: '${size.name} close box');
        expect(tag.right - close.right, end, reason: '${size.name} end');
      }
    });

    testWidgets('a bare label sits at the Figma start and end px of each '
        'size', (tester) async {
      const edge = <WidgetSize, double>{
        WidgetSize.small: 4,
        WidgetSize.medium: 8,
        WidgetSize.large: 12,
      };
      for (final MapEntry(key: size, value: px) in edge.entries) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: _tag(size: size),
            ),
            theme: _light,
          ),
        );
        final tag = tester.getRect(_subject);
        final label = tester.getRect(find.text(_label));

        expect(label.left - tag.left, px, reason: '${size.name} start');
        expect(tag.right - label.right, px, reason: '${size.name} end');
      }
    });

    testWidgets('the close glyph sits at the Figma offset in the close box of '
        'each size', (tester) async {
      // Figma centers the 7 px glyph in the box less its own padding, so the
      // medium box shifts the glyph 2 px toward the start.
      const offset = <WidgetSize, double>{
        WidgetSize.small: 4.5,
        WidgetSize.medium: 4.5,
        WidgetSize.large: 8.5,
      };
      for (final MapEntry(key: size, value: px) in offset.entries) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: _tag(size: size, onRemove: _noop),
            ),
            theme: _light,
          ),
        );

        expect(
          tester.getRect(_glyph).left - tester.getRect(_close).left,
          px,
          reason: size.name,
        );
      }
    });

    testWidgets('the corner radius is the theme full radius', (tester) async {
      await tester.pumpWidget(themedHost(_tag(), theme: _light));
      expect(
        tester.widget<ChipRow>(_row).box.borderRadius,
        BorderRadius.circular(
          StratumTheme.of(tester.element(_subject)).radius.full,
        ),
      );
    });

    testWidgets('the focus ring follows the pill corner of the box at every '
        'size and variant', (tester) async {
      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        for (final variant in StratumTagVariant.values) {
          await tester.pumpWidget(
            themedHost(
              _tag(size: size, variant: variant),
              theme: _light,
            ),
          );

          expect(
            tester.widget<StratumFocusBorder>(_ring).borderRadius,
            BorderRadius.circular(
              StratumTheme.of(tester.element(_subject)).radius.full,
            ),
            reason: '${size.name} ${variant.name}',
          );
        }
      }
    });

    testWidgets('metrics replace the label padding of the step for this tag '
        'only', (tester) async {
      final custom = StratumTagMetrics.of(WidgetSize.large)
          .copyWith(labelPaddingStart: 13);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              _tag(size: WidgetSize.large, metrics: custom),
              _tag(size: WidgetSize.large),
            ],
          ),
          theme: _light,
        ),
      );
      final rows = tester.widgetList<ChipRow>(_row).toList();
      expect(rows.first.labelPaddingStart, 13);
      expect(rows.last.labelPaddingStart, 8);
    });

    testWidgets("each size's padding takes the theme's space tokens", (
      tester,
    ) async {
      final expected = {
        WidgetSize.small: SpaceDirectional.insetOnly(end: 3),
        WidgetSize.medium: SpaceDirectional.insetOnly(start: 3, end: 3),
        WidgetSize.large: SpaceDirectional.insetOnly(
          start: 3,
          end: 5,
          top: 3,
          bottom: 3,
        ),
      };
      for (final MapEntry(key: size, value: padding) in expected.entries) {
        await tester.pumpWidget(
          themedHost(_tag(size: size), theme: _spaced({'4xs': 3, '2xs': 5})),
        );
        expect(
          tester.widget<ChipRow>(_row).box.padding,
          padding,
          reason: size.name,
        );
      }
    });

    testWidgets('the label start after a lead is its inset plus the lead gap, '
        'never below zero', (tester) async {
      Future<double> labelStart(WidgetSize size, {double? leadGap}) async {
        final step = StratumTagMetrics.of(size);
        await tester.pumpWidget(
          themedHost(
            _tag(
              size: size,
              lead: _glyphLead,
              metrics: leadGap == null ? null : step.copyWith(leadGap: leadGap),
            ),
            theme: _light,
          ),
        );
        return tester.widget<ChipRow>(_row).labelPaddingStart;
      }

      expect(await labelStart(WidgetSize.small), 4);
      expect(await labelStart(WidgetSize.medium), 8);
      expect(await labelStart(WidgetSize.large), 8);
      expect(await labelStart(WidgetSize.large, leadGap: 3), 11);
      expect(await labelStart(WidgetSize.large, leadGap: -20), 0);
    });

    testWidgets('the label end before a close button is its inset plus the '
        'close gap, never below zero, and the lead gap does not move it', (
      tester,
    ) async {
      Future<double> labelEnd(
        WidgetSize size, {
        double? closeGap,
        double? leadGap,
        bool lead = false,
      }) async {
        final step = StratumTagMetrics.of(size);
        await tester.pumpWidget(
          themedHost(
            _tag(
              size: size,
              lead: lead ? _glyphLead : null,
              onRemove: _noop,
              metrics: step.copyWith(
                closeGap: closeGap ?? step.closeGap,
                leadGap: leadGap ?? step.leadGap,
              ),
            ),
            theme: _light,
          ),
        );
        return tester.widget<ChipRow>(_row).labelPaddingEnd;
      }

      expect(await labelEnd(WidgetSize.small), 0);
      expect(await labelEnd(WidgetSize.medium), 4);
      expect(await labelEnd(WidgetSize.large), 0);
      expect(await labelEnd(WidgetSize.large, closeGap: 3), 7);
      expect(await labelEnd(WidgetSize.large, closeGap: -20), 0);
      expect(await labelEnd(WidgetSize.medium, leadGap: 9, lead: true), 4);
    });

    testWidgets('the tag is as wide as Figma draws it around the label at each '
        'size, with and without a lead and a close button', (tester) async {
      // Per size: the width the parts take beside the label, with neither,
      // with a lead, with a close button, and with both.
      const around = <WidgetSize, (double, double, double, double)>{
        WidgetSize.small: (8, 24, 24, 40),
        WidgetSize.medium: (16, 36, 36, 56),
        WidgetSize.large: (24, 48, 44, 68),
      };
      for (final MapEntry(key: size, value: (bare, lead, close, both))
          in around.entries) {
        for (final (hasLead, hasClose, extra) in [
          (false, false, bare),
          (true, false, lead),
          (false, true, close),
          (true, true, both),
        ]) {
          await tester.pumpWidget(
            themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: _tag(
                  size: size,
                  lead: hasLead ? _glyphLead : null,
                  onRemove: hasClose ? _noop : null,
                ),
              ),
              theme: _light,
            ),
          );

          expect(
            tester.getSize(_subject).width -
                tester.getSize(find.text(_label)).width,
            extra,
            reason: '${size.name} lead $hasLead close $hasClose',
          );
        }
      }
    });

    testWidgets('a custom height still wins over metrics', (tester) async {
      final custom = StratumTagMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        themedHost(
          _tag(size: WidgetSize.large, metrics: custom, customHeight: 34),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 34);
    });

    testWidgets('a custom style wins over metrics', (tester) async {
      final custom = StratumTagMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        themedHost(
          _tag(
            size: WidgetSize.large,
            metrics: custom,
            customStyle: const StratumChipStyle(box: WidgetStyle(height: 50)),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 50);
    });

    testWidgets('closeButtonMetrics replace the close glyph of this tag '
        'only', (tester) async {
      final custom = StratumBadgeCloseButtonMetrics.of(WidgetSize.medium)
          .copyWith(glyph: 9);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              _tag(onRemove: _noop, closeButtonMetrics: custom),
              _tag(onRemove: _noop),
            ],
          ),
          theme: _light,
        ),
      );
      expect(_glyph.evaluate().map((e) => e.size).toList(), [
        const Size.square(9),
        const Size.square(7),
      ]);
    });

    testWidgets('the tag close box wins over a forwarded box', (tester) async {
      final forwarded = StratumBadgeCloseButtonMetrics.of(WidgetSize.medium)
          .copyWith(box: 12);
      final own = StratumTagMetrics.of(WidgetSize.medium)
          .copyWith(closeBox: 22);
      await tester.pumpWidget(
        themedHost(
          _tag(onRemove: _noop, metrics: own, closeButtonMetrics: forwarded),
          theme: _light,
        ),
      );
      expect(tester.getSize(_close), const Size.square(22));
    });

    testWidgets(
      'target size: a tag at a custom height of 40 or at text scale 3 keeps a '
      '24 px square hit area on iOS, Android, and macOS',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final platform in const [
          TargetPlatform.iOS,
          TargetPlatform.android,
          TargetPlatform.macOS,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          try {
            for (final scale in const [1.0, 3.0]) {
              await tester.pumpWidget(
                themedHost(
                  MediaQuery(
                    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                    child: _tag(onRemove: _noop, customHeight: 40),
                  ),
                  theme: _light,
                ),
              );
              expect(
                tester
                    .getSemantics(find.bySemanticsLabel('Remove $_label'))
                    .rect
                    .size,
                const Size.square(24),
                reason: '${platform.name} at $scale times',
              );
            }
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        }
        handle.dispose();
      },
    );

    testWidgets('a lead draws before the label at the Icon step of each tag '
        'size', (tester) async {
      const steps = <WidgetSize, (WidgetSize, double)>{
        WidgetSize.small: (WidgetSize.tiny, 16),
        WidgetSize.medium: (WidgetSize.tiny, 16),
        WidgetSize.large: (WidgetSize.medium, 24),
      };
      for (final MapEntry(key: size, value: (step, side)) in steps.entries) {
        await tester.pumpWidget(
          themedHost(
            _tag(size: size, lead: _glyphLead),
            theme: _light,
          ),
        );

        expect(tester.widget<StratumIcon>(_lead).size, step, reason: size.name);
        expect(tester.getSize(_lead), Size.square(side), reason: size.name);
        expect(
          tester.getCenter(_lead).dx,
          lessThan(tester.getCenter(find.text(_label)).dx),
          reason: size.name,
        );
      }
    });

    testWidgets('the label starts after the lead by the lead gap and the label '
        'inset at each size', (tester) async {
      // From the tag's start edge: start padding, lead side, lead gap, label
      // inset.
      const start = <WidgetSize, double>{
        WidgetSize.small: 0 + 16 + 0 + 4,
        WidgetSize.medium: 4 + 16 + 4 + 4,
        WidgetSize.large: 4 + 24 + 0 + 8,
      };
      for (final MapEntry(key: size, value: px) in start.entries) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: _tag(size: size, lead: _glyphLead),
            ),
            theme: _light,
          ),
        );

        expect(
          tester.getRect(find.text(_label)).left -
              tester.getRect(_subject).left,
          px,
          reason: size.name,
        );
      }
    });

    testWidgets('a tag with no lead leaves the label at its own inset', (
      tester,
    ) async {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await tester.pumpWidget(themedHost(_tag(size: size), theme: _light));

        expect(_lead, findsNothing, reason: size.name);
        expect(tester.widget<ChipRow>(_row).leading, isNull, reason: size.name);
        expect(
          tester.widget<ChipRow>(_row).labelPaddingStart,
          StratumTagMetrics.of(size).labelPaddingStart,
          reason: size.name,
        );
      }
    });

    testWidgets('a lead is silent and inert', (tester) async {
      final handle = tester.ensureSemantics();
      var removed = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _tag(
            lead: const StratumIconContent.squareAvatar(initials: 'JC'),
            onRemove: () => removed++,
          ),
        ),
      );

      expect(find.bySemanticsLabel('JC'), findsNothing);
      expect(tester.widget<StratumIcon>(_lead).label, isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find.descendant(of: _close, matching: find.byWidget(focused.widget)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _lead, matching: find.byWidget(focused.widget)),
        findsNothing,
      );

      for (final region in tester.widgetList<MouseRegion>(
        find.descendant(of: _lead, matching: find.byType(MouseRegion)),
      )) {
        expect(region.onEnter ?? region.onHover ?? region.onExit, isNull);
      }
      await tester.tap(_lead, warnIfMissed: false);
      await tester.pump();
      expect(removed, 0);
      handle.dispose();
    });

    testWidgets('a disabled tag fades its lead', (tester) async {
      await tester.pumpWidget(
        themedHost(_tag(lead: _glyphLead, disabled: true), theme: _light),
      );
      await tester.pumpAndSettle();

      final faded = find.byType(AnimatedOpacity).first;
      expect(
        tester.widget<AnimatedOpacity>(faded).opacity,
        _light.opacity.disabled,
      );
      expect(find.descendant(of: faded, matching: _lead), findsOneWidget);
    });

    testWidgets('a disabled tag inside a fading disabled scope fades its lead '
        'one time', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: _tag(lead: _glyphLead, disabled: true),
          ),
          theme: _light,
        ),
      );
      await tester.pumpAndSettle();

      expect(_opacityAbove(tester, _lead), _light.opacity.disabled);
    });

    testWidgets('a lead draws in its lead style, defaulting to ghost', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTag(label: _label, lead: _glyphLead),
          theme: _light,
        ),
      );
      expect(tester.widget<StratumIcon>(_lead).style, StratumIconStyle.ghost);

      for (final style in StratumIconStyle.values) {
        await tester.pumpWidget(
          themedHost(
            _tag(lead: _glyphLead, leadStyle: style),
            theme: _light,
          ),
        );
        expect(tester.widget<StratumIcon>(_lead).style, style);
      }
    });

    testWidgets('a chip style icon color tints a ghost glyph lead only', (
      tester,
    ) async {
      Future<StratumIcon> lead(
        StratumIconContent content,
        StratumIconStyle style,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _tag(
              lead: content,
              leadStyle: style,
              customStyle: const StratumChipStyle(iconColor: _accessible),
            ),
            theme: _light,
          ),
        );
        return tester.widget<StratumIcon>(_lead);
      }

      final ghostGlyph = await lead(_glyphLead, StratumIconStyle.ghost);
      expect(ghostGlyph.customStyle?.foreground, isSameColorAs(_accessible));
      expect(
        tester
            .widget<Icon>(
              find.descendant(of: _lead, matching: find.byType(Icon)),
            )
            .color,
        isSameColorAs(_accessible),
      );

      for (final (content, style) in <(StratumIconContent, StratumIconStyle)>[
        (_glyphLead, StratumIconStyle.filled),
        (_glyphLead, StratumIconStyle.subtle),
        (const StratumIconContent.emoji('\u{1F600}'), StratumIconStyle.ghost),
        (
          const StratumIconContent.circleAvatar(initials: 'JC'),
          StratumIconStyle.ghost,
        ),
        (
          const StratumIconContent.squareAvatar(initials: 'JC'),
          StratumIconStyle.filled,
        ),
      ]) {
        expect(
          (await lead(content, style)).customStyle,
          isNull,
          reason: '${content.runtimeType} ${style.name}',
        );
      }
    });

    for (final (source, build) in <(String, Widget Function(VoidCallback))>[
      (
        'a StratumDisabled ancestor',
        (onRemove) =>
            StratumDisabled(disabled: true, child: _tag(onRemove: onRemove)),
      ),
      (
        'its disabled prop',
        (onRemove) => _tag(onRemove: onRemove, disabled: true),
      ),
    ]) {
      testWidgets('under $source the tag paints at the disabled opacity and '
          'its close button takes no tap or focus', (tester) async {
        var calls = 0;
        await tester.pumpWidget(_keyboardHost(build(() => calls++)));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first)
              .opacity,
          _light.opacity.disabled,
        );
        await tester.tap(_close, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(calls, 0);
        expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
      });
    }

    testWidgets('an empty removeLabel asserts in debug', (tester) async {
      expect(
        () => _tag(onRemove: _noop, removeLabel: ''),
        throwsAssertionError,
      );
    });

    testWidgets('an empty label asserts in debug', (tester) async {
      expect(() => _tag(label: ''), throwsAssertionError);
    });

    testWidgets('no close button shows without onRemove', (tester) async {
      await tester.pumpWidget(themedHost(_tag(), theme: _light));
      expect(_close, findsNothing);
      expect(find.text(_label), findsOneWidget);
    });

    testWidgets('a lead sits on the right under right-to-left text and the '
        'close button at the left', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _tag(lead: _glyphLead, onRemove: _noop),
          theme: _light,
          textDirection: TextDirection.rtl,
        ),
      );
      final label = tester.getCenter(find.text(_label)).dx;
      expect(tester.getCenter(_lead).dx, greaterThan(label));
      expect(tester.getCenter(_close).dx, lessThan(label));
    });

    testWidgets('right to left mirrors every Figma px of the lead and close '
        'box of each size', (tester) async {
      // Per size: start padding, lead to label, label to close box, end
      // padding, glyph offset from the box start.
      const px = <WidgetSize, (double, double, double, double, double)>{
        WidgetSize.small: (0, 4, 0, 4, 4.5),
        WidgetSize.medium: (4, 8, 4, 4, 4.5),
        WidgetSize.large: (4, 8, 0, 8, 8.5),
      };
      for (final MapEntry(key: size, value: (start, gap, trail, end, glyph))
          in px.entries) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topRight,
              child: _tag(size: size, lead: _glyphLead, onRemove: _noop),
            ),
            theme: _light,
            textDirection: TextDirection.rtl,
          ),
        );
        final tag = tester.getRect(_subject);
        final lead = tester.getRect(_lead);
        final label = tester.getRect(find.text(_label));
        final close = tester.getRect(_close);
        expect(tag.right - lead.right, start, reason: '${size.name} start');
        expect(lead.left - label.right, gap, reason: '${size.name} gap');
        expect(label.left - close.right, trail, reason: '${size.name} trail');
        expect(close.left - tag.left, end, reason: '${size.name} end');
        expect(
          close.right - tester.getRect(_glyph).right,
          glyph,
          reason: '${size.name} glyph',
        );
      }
    });

    testWidgets('removing the tag while its close button holds focus throws '
        'nothing and the app keeps the removal', (tester) async {
      final events = <String>[];
      _recordAnnouncements(tester, events);
      var present = true;
      late StateSetter update;
      await tester.pumpWidget(
        _keyboardHost(
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return present
                  ? _tag(onRemove: () => update(() => present = false))
                  : const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringLook(tester).color.a, greaterThan(0));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_subject, findsNothing);
      expect(events, ['announce: Removed $_label']);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('removing the tag from outside while its close button holds '
        'focus throws nothing', (tester) async {
      Widget host({required bool present}) => _keyboardHost(
        present ? _tag(onRemove: _noop) : const SizedBox.shrink(),
      );
      await tester.pumpWidget(host(present: true));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.pumpWidget(host(present: false));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    for (final direction in TextDirection.values) {
      testWidgets('target size: a tag with unequal close paddings centers the '
          'close hit area on the glyph, ${direction.name}', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _tag(size: WidgetSize.medium, onRemove: _noop),
            theme: _light,
            textDirection: direction,
          ),
        );
        final glyph = tester.getCenter(_glyph);
        final hit = _hitRects(tester).single;
        expect(hit.size, const Size.square(24));
        expect(hit.center, glyph);
        expect(tester.getCenter(_close), isNot(glyph));
      });
    }

    testWidgets('a wrap of small tags with 8 px between rows has no '
        'overlapping close targets', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          SizedBox(
            width: 120,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in ['Ann', 'Bob', 'Cat', 'Dee', 'Eli', 'Fay'])
                  _tag(label: name, size: WidgetSize.small, onRemove: _noop),
              ],
            ),
          ),
        ),
      );
      final rects = _hitRects(tester);
      expect(rects, hasLength(6));
      expect(
        Set<double>.from(rects.map((rect) => rect.top)).length,
        greaterThan(1),
        reason: 'the tags wrap onto more than one row',
      );
      for (var first = 0; first < rects.length; first++) {
        for (var second = first + 1; second < rects.length; second++) {
          expect(
            rects[first].overlaps(rects[second]),
            isFalse,
            reason: '$first and $second',
          );
        }
      }
    });

    testWidgets("custom size sets the chip height and takes the lower step's "
        'parts', (tester) async {
      final smallest = StratumTagMetrics.of(WidgetSize.small).height;
      for (final (custom, step) in [
        (20.0, WidgetSize.small),
        (28.0, WidgetSize.medium),
        (12.0, WidgetSize.small),
      ]) {
        await tester.pumpWidget(themedHost(_tag(size: step), theme: _light));
        final stepStyle = _labelStyle(tester);
        final stepBox = tester.widget<ChipRow>(_row).box;
        await tester.pumpWidget(
          themedHost(
            _tag(size: WidgetSize.large, customHeight: custom),
            theme: _light,
          ),
        );
        final height = tester.getSize(_subject).height;
        expect(height, greaterThanOrEqualTo(custom), reason: '$custom');
        if (custom > smallest) expect(height, custom, reason: '$custom');
        final style = _labelStyle(tester);
        expect(style.fontSize, stepStyle.fontSize, reason: '$custom');
        expect(style.fontWeight, stepStyle.fontWeight, reason: '$custom');
        final box = tester.widget<ChipRow>(_row).box;
        expect(box.padding, stepBox.padding, reason: '$custom');
        expect(box.borderRadius, stepBox.borderRadius, reason: '$custom');
      }
    });

    testWidgets('a customStyle box height wins over customHeight', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _tag(
            customHeight: 30,
            customStyle: const StratumChipStyle(box: WidgetStyle(height: 50)),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 50);
    });

    testWidgets('a shorter customStyle box height wins over customHeight', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _tag(
            customHeight: 30,
            customStyle: const StratumChipStyle(box: WidgetStyle(height: 20)),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 20);
    });

    testWidgets('custom width sets the chip width and centers its label', (
      tester,
    ) async {
      final stepHeight = StratumTagMetrics.of(WidgetSize.large).height;
      await tester.pumpWidget(
        themedHost(_tag(size: WidgetSize.large), theme: _light),
      );
      final stepStyle = _labelStyle(tester);

      await tester.pumpWidget(
        themedHost(
          _tag(size: WidgetSize.large, customWidth: 300),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'wider than the label');
      expect(tester.getSize(_subject).width, 300);
      expect(
        tester.getCenter(find.text(_label)).dx,
        closeTo(tester.getCenter(_subject).dx, 0.5),
      );
      final style = _labelStyle(tester);
      expect(style.fontSize, stepStyle.fontSize);
      expect(style.fontWeight, stepStyle.fontWeight);

      await tester.pumpWidget(
        themedHost(
          _tag(size: WidgetSize.large, label: _longLabel, customWidth: 60),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'narrower than the label');
      expect(tester.getSize(_subject).width, 60);
      expect(_lineCount(tester, _longLabel), greaterThanOrEqualTo(2));
      expect(tester.getSize(_subject).height, greaterThan(stepHeight));

      await tester.pumpWidget(
        themedHost(
          _tag(
            size: WidgetSize.large,
            label: _longLabel,
            customWidth: 80,
            maxLines: 2,
          ),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'a line limit');
      final paragraph = _paragraph(tester, _longLabel);
      expect(_lineCount(tester, _longLabel), 2);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(
        tester.widget<Text>(find.text(_longLabel)).overflow,
        TextOverflow.ellipsis,
      );
    });

    testWidgets("custom width never clips the tag's lead or close button", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _tag(customWidth: 20, lead: _glyphLead, onRemove: _noop),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_subject);
      final leadRect = tester.getRect(_lead);
      final labelRect = tester.getRect(find.text(_label));
      expect(box.width, greaterThan(20));
      expect(leadRect.left, greaterThanOrEqualTo(box.left));
      expect(leadRect.right, lessThanOrEqualTo(labelRect.left));
      expect(labelRect.width, greaterThan(0));
      expect(labelRect.right, lessThanOrEqualTo(tester.getRect(_close).left));
      expect(tester.getRect(_close).right, lessThanOrEqualTo(box.right));
    });

    testWidgets("an instance style's height bound picks the tag's step", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_tag(size: WidgetSize.small), theme: _light),
      );
      final small = _labelStyle(tester);
      await tester.pumpWidget(
        themedHost(
          _tag(
            customHeight: 28,
            customStyle: const StratumChipStyle(
              box: WidgetStyle(maxHeight: 20),
            ),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 20);
      expect(_labelStyle(tester).fontSize, small.fontSize);
    });
  });
}
