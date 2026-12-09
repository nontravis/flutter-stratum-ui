import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_shadow.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'In review';
const _longLabel = 'Alpha beta gamma delta epsilon zeta eta theta';
const _accessible = Color(0xFF102030);

void _noop() {}

Finder get _subject => find.byType(StratumBadge);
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

/// The light theme with the space tokens in [tokens] set to one value each.
StratumThemeData _spaced(Map<String, double> tokens) => _light.copyWith(
  space: {
    ..._light.space,
    for (final MapEntry(:key, :value) in tokens.entries)
      key: StratumByWindowSize.all(StratumDimension.fixed(value)),
  },
);

/// What a badge icon sees from the icon theme above it.
class _IconProbe extends StatelessWidget {
  const new();

  static IconThemeData? seen;

  @override
  Widget build(BuildContext context) {
    seen = IconTheme.of(context);
    return const SizedBox.shrink();
  }
}

Widget _badge({
  String label = _label,
  StratumBadgeVariant variant = StratumBadgeVariant.filled,
  StratumBadgeColor color = StratumBadgeColor.brand,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool disabled = false,
  Widget? icon,
  int? maxLines,
  VoidCallback? onRemove,
  String? removeLabel,
  StratumChipStyle? customStyle,
  StratumBadgeMetrics? metrics,
  StratumBadgeCloseButtonMetrics? closeButtonMetrics,
}) => StratumBadge(
  label: label,
  variant: variant,
  color: color,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  disabled: disabled,
  icon: icon,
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
/// contrast reads against the surface an app paints behind the badge.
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

/// The 19 hues: every [StratumBadgeColor] but black and white.
final Iterable<StratumBadgeColor> _hues = StratumBadgeColor.values.where(
  (color) => color.hue != null,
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

/// Matches a list of painted colors that holds [color].
Matcher _has(Color color) => anyElement(isSameColorAs(color));

/// The visible colors the badge paints with [method], in paint order.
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
      if (method == #drawLine) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// How many strokes the close glyph draws: two for the glyph, two more for
/// each shadow layer.
int _strokeCount(WidgetTester tester) {
  var strokes = 0;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      if (method == #drawLine) strokes++;
      return true;
    }),
  );
  return strokes;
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

/// Records each `announce` message of [SystemChannels.accessibility] into
/// [events] as `announce: <message>`, and its text direction into
/// [directions].
void _recordAnnouncements(
  WidgetTester tester,
  List<String> events, [
  List<int>? directions,
]) {
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        final data = map['data'] as Map;
        events.add('announce: ${data['message']}');
        directions?.add(data['textDirection'] as int);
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
  group('StratumBadge accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _badge(color: StratumBadgeColor.indigo, onRemove: _noop),
              _badge(color: StratumBadgeColor.black, onRemove: _noop),
              _badge(
                variant: StratumBadgeVariant.outline,
                color: StratumBadgeColor.black,
                onRemove: _noop,
              ),
              _badge(
                variant: StratumBadgeVariant.subtle,
                color: StratumBadgeColor.black,
                onRemove: _noop,
              ),
              _badge(
                variant: StratumBadgeVariant.ghost,
                color: StratumBadgeColor.black,
              ),
              _badge(color: StratumBadgeColor.white, onRemove: _noop),
              // The light white looks paint for a dark surface.
              ColoredBox(
                color: _tokens.background.defaults.normalInverse,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final variant in [
                      StratumBadgeVariant.outline,
                      StratumBadgeVariant.subtle,
                      StratumBadgeVariant.ghost,
                    ])
                      _badge(
                        variant: variant,
                        color: StratumBadgeColor.white,
                        onRemove: _noop,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final variant in [
      StratumBadgeVariant.outline,
      StratumBadgeVariant.subtle,
      StratumBadgeVariant.ghost,
    ]) {
      testWidgets('contrast and labels: exception, customStyle.labelColor '
          'replaces the gray ${variant.name} text and then passes', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        Widget host({StratumChipStyle? style}) => _pageHost(
          _badge(
            variant: variant,
            color: StratumBadgeColor.gray,
            customStyle: style,
          ),
        );
        await tester.pumpWidget(host());
        expect(
          _labelStyle(tester).color,
          isSameColorAs(_tokens.text.defaults.secondary),
        );
        await tester.pumpWidget(
          host(style: const StratumChipStyle(labelColor: _accessible)),
        );
        await tester.pumpAndSettle();
        expect(_labelStyle(tester).color, isSameColorAs(_accessible));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('contrast and labels: exception, customStyle replaces the '
        'filled on-color text and icon', (tester) async {
      Widget host({StratumChipStyle? style}) => _pageHost(
        _badge(
          color: StratumBadgeColor.red,
          icon: const _IconProbe(),
          customStyle: style,
        ),
      );
      await tester.pumpWidget(host());
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primaryOnColor),
      );
      expect(
        _IconProbe.seen!.color,
        isSameColorAs(_tokens.icon.defaults.primaryOnColor),
      );

      await tester.pumpWidget(
        host(style: const StratumChipStyle(labelColor: _accessible)),
      );
      await tester.pumpAndSettle();
      expect(_labelStyle(tester).color, isSameColorAs(_accessible));
      expect(
        _IconProbe.seen!.color,
        isSameColorAs(_tokens.icon.defaults.primaryOnColor),
      );

      await tester.pumpWidget(
        host(style: const StratumChipStyle(iconColor: _accessible)),
      );
      await tester.pumpAndSettle();
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primaryOnColor),
      );
      expect(_IconProbe.seen!.color, isSameColorAs(_accessible));
    });

    testWidgets('contrast and labels: exception, customStyle.iconColor '
        'replaces the close glyph color', (tester) async {
      Widget host({StratumChipStyle? style}) => _pageHost(
        _badge(
          variant: StratumBadgeVariant.outline,
          onRemove: _noop,
          customStyle: style,
        ),
      );
      await tester.pumpWidget(host());
      expect(
        _glyphColor(tester),
        isSameColorAs(_tokens.text.color.brand.withValues(alpha: 0.6)),
      );
      await tester.pumpWidget(
        host(style: const StratumChipStyle(iconColor: _accessible)),
      );
      await tester.pumpAndSettle();
      expect(
        _glyphColor(tester),
        isSameColorAs(_accessible.withValues(alpha: 0.6)),
      );
    });

    testWidgets('keyboard and focus: a removable badge is one Tab stop and '
        'focus draws the ring around the whole badge', (tester) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _badge(onRemove: _noop),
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
      final badge = tester.getSize(_subject);
      expect(focused.bounds.left, lessThan(0));
      expect(focused.bounds.right, greaterThan(badge.width));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(after.hasFocus, isTrue);
    });

    testWidgets('keyboard and focus: a plain badge takes no focus', (
      tester,
    ) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _badge(),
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
          'glyph ${reduced ? 'jumps to' : 'fades toward'} its hovered '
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
            child: themedHost(_badge(onRemove: _noop), theme: _light),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(1, 1));
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(_close));
        await tester.pump();
        expect(
          _glyphColor(tester).a,
          reduced ? closeTo(1.0, 0.01) : lessThan(0.99),
        );
        await tester.pumpAndSettle();
        expect(_glyphColor(tester).a, closeTo(1.0, 0.01));
      });
    }

    testWidgets('text scale: at twice the text size an unset maxLines label '
        'wraps with every word and no overflow, and maxLines 1 keeps one '
        'line', (tester) async {
      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _badge(label: 'A'))),
      );
      final oneLine = _paragraph(tester, 'A').size.height;

      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _badge(label: _longLabel))),
      );
      final wrapped = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(wrapped.didExceedMaxLines, isFalse);
      expect(wrapped.size.height, greaterThan(oneLine * 1.5));

      await tester.pumpWidget(
        _scaled(
          SizedBox(width: 160, child: _badge(label: _longLabel, maxLines: 1)),
        ),
      );
      final limited = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(limited.didExceedMaxLines, isTrue);
      expect(limited.size.height, oneLine);
    });

    testWidgets('target size: the close button hit area is 24 x 24 and a tap '
        'outside the badge edge inside it calls onRemove', (tester) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await tester.pumpWidget(
        themedHost(
          _badge(size: WidgetSize.small, onRemove: () => calls++),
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

      final badge = tester.getRect(_subject);
      final x = tester.getCenter(_close).dx;
      await tester.tapAt(Offset(x, badge.bottom + 3));
      await tester.pump();
      expect(calls, 1);
      await tester.tapAt(Offset(x, badge.top - 3));
      await tester.pump();
      expect(calls, 2);
      await tester.tapAt(Offset(x, badge.bottom + 9));
      await tester.pump();
      expect(calls, 2);
      handle.dispose();
    });

    testWidgets('screen reader: reads the label, leaves the icon out, and '
        'names the close button with the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _badge(
            icon: const Icon(
              IconData(0xE000),
              semanticLabel: 'decorative glyph',
            ),
            onRemove: _noop,
          ),
          theme: _light,
        ),
      );
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(find.bySemanticsLabel('decorative glyph'), findsNothing);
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

    testWidgets('screen reader: a removeLabel replaces the built-in name and '
        'a truncated label reads in full', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 120,
            child: _badge(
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

    testWidgets('contrast in every theme: the passing looks keep text '
        'contrast and the exceptions take the escape hatch in each bundled '
        'theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _badge(color: StratumBadgeColor.indigo),
                for (final color in [
                  StratumBadgeColor.black,
                  StratumBadgeColor.white,
                ]) ...[
                  _badge(color: color),
                  _badge(variant: StratumBadgeVariant.outline, color: color),
                ],
              ],
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.pumpWidget(
          _pageHost(
            _badge(
              variant: StratumBadgeVariant.subtle,
              color: StratumBadgeColor.gray,
              onRemove: _noop,
              customStyle: const StratumChipStyle(
                labelColor: _accessible,
                iconColor: _accessible,
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(_labelStyle(tester).color, isSameColorAs(_accessible));
        expect(
          _glyphColor(tester),
          isSameColorAs(_accessible.withValues(alpha: 0.6)),
        );
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the label and the close glyph show under '
        'high contrast', (tester) async {
      await tester.pumpWidget(
        _highContrastHost(
          _badge(variant: StratumBadgeVariant.outline, onRemove: _noop),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_label), findsOneWidget);
      expect(_glyphColor(tester).a, greaterThan(0));
    });

    testWidgets('pointer and drag: a tap and each of Enter, Space, Delete, '
        'and Backspace call onRemove with no drag', (tester) async {
      var calls = 0;
      final events = <String>[];
      _recordAnnouncements(tester, events);
      await tester.pumpWidget(_keyboardHost(_badge(onRemove: () => calls++)));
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
        expect(
          events,
          List.filled(index + 2, 'announce: Removed $_label'),
          reason: key.keyLabel,
        );
      }
    });

    testWidgets('screen reader: activating the close button announces the '
        'removed label, then calls onRemove', (tester) async {
      final events = <String>[];
      _recordAnnouncements(tester, events);
      await tester.pumpWidget(
        themedHost(
          _badge(onRemove: () => events.add('onRemove')),
          theme: _light,
        ),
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
            _badge(onRemove: () => events.add('onRemove')),
            theme: _light,
          ),
        ),
      );
      await tester.tap(_close);
      await tester.pump();
      expect(events, ['announce: ลบ $_label แล้ว', 'onRemove']);
    });

    testWidgets('screen reader: the announcement carries the text direction '
        'of the badge', (tester) async {
      final events = <String>[];
      final directions = <int>[];
      _recordAnnouncements(tester, events, directions);
      await tester.pumpWidget(
        themedHost(
          _badge(onRemove: _noop),
          theme: _light,
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.tap(_close);
      await tester.pump();
      expect(directions, [TextDirection.rtl.index]);
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(
        _pageHost(_badge(), theme: defaultThemeSet.light),
      );
      final light = _fills(tester).first;
      await tester.pumpWidget(_pageHost(_badge(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_fills(tester).first, isNot(isSameColorAs(light)));
    });

    testWidgets('theme look: the filled icon and label read the primary '
        'on-color tokens of the dark theme', (tester) async {
      final dark = defaultThemeSet.dark!;
      await tester.pumpWidget(
        _pageHost(
          _badge(color: StratumBadgeColor.blue, icon: const _IconProbe()),
          theme: dark,
        ),
      );
      expect(
        _labelStyle(tester).color,
        isSameColorAs(dark.color.text.defaults.primaryOnColor),
      );
      expect(
        _IconProbe.seen!.color,
        isSameColorAs(dark.color.icon.defaults.primaryOnColor),
      );
    });

    testWidgets('custom style: a box fill shows and the label keeps the theme '
        'default', (tester) async {
      const magenta = Color(0xFFFF00FF);
      await tester.pumpWidget(_pageHost(_badge()));
      final themedLabel = _labelStyle(tester).color!;
      await tester.pumpWidget(
        _pageHost(
          _badge(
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

  group('StratumBadge', () {
    testWidgets('each variant paints the fill, border, and text its tokens '
        'name for a hue', (tester) async {
      Future<void> look(StratumBadgeVariant variant, StratumBadgeColor color) =>
          tester.pumpWidget(_pageHost(_badge(variant: variant, color: color)));

      await look(StratumBadgeVariant.filled, StratumBadgeColor.red);
      expect(_fills(tester), _has(_tokens.background.color.negative));
      expect(_borders(tester), _has(_tokens.border.control.solid));
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.defaults.primaryOnColor),
      );

      await look(StratumBadgeVariant.outline, StratumBadgeColor.green);
      expect(_fills(tester), _has(_tokens.background.control.input));
      expect(_borders(tester), _has(_tokens.border.subtle.positive));
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.color.positive),
      );

      await look(StratumBadgeVariant.subtle, StratumBadgeColor.amber);
      expect(_fills(tester), _has(_tokens.background.subtle.warning));
      expect(_borders(tester), _has(_tokens.border.control.shaded));
      expect(
        _labelStyle(tester).color,
        isSameColorAs(_tokens.text.color.warning),
      );

      await look(StratumBadgeVariant.ghost, StratumBadgeColor.blue);
      expect(_fills(tester), isEmpty);
      expect(_borders(tester), isEmpty);
      expect(_labelStyle(tester).color, isSameColorAs(_tokens.text.color.blue));
    });

    for (final (name, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark!),
    ]) {
      testWidgets('black maps to the inverse and contrast tokens of each '
          'variant in the $name theme', (tester) async {
        final tokens = theme.color;
        Future<void> look(StratumBadgeVariant variant) => tester.pumpWidget(
          _pageHost(
            _badge(variant: variant, color: StratumBadgeColor.black),
            theme: theme,
          ),
        );

        await look(StratumBadgeVariant.filled);
        expect(_fills(tester), _has(tokens.background.defaults.normalInverse));
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primaryInverse),
        );

        await look(StratumBadgeVariant.outline);
        expect(_borders(tester), _has(tokens.border.defaults.contrast));
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primary),
        );

        await look(StratumBadgeVariant.subtle);
        expect(_fills(tester), _has(tokens.button.shaded.normal));

        await look(StratumBadgeVariant.ghost);
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primary),
        );
      });

      testWidgets('white maps to the normal default tokens when filled and the '
          'on-color tokens otherwise in the $name theme', (tester) async {
        final tokens = theme.color;
        Future<void> look(StratumBadgeVariant variant) => tester.pumpWidget(
          _pageHost(
            _badge(variant: variant, color: StratumBadgeColor.white),
            theme: theme,
          ),
        );

        await look(StratumBadgeVariant.filled);
        expect(_fills(tester), _has(tokens.background.defaults.normal));
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primary),
        );

        await look(StratumBadgeVariant.outline);
        expect(_fills(tester), isEmpty);
        expect(_borders(tester), _has(tokens.border.defaults.onColor));
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primaryOnColor),
        );

        await look(StratumBadgeVariant.subtle);
        expect(_fills(tester), _has(tokens.background.subtle.white));
        expect(_borders(tester), _has(tokens.border.control.shadedOnColor));
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primaryOnColor),
        );

        await look(StratumBadgeVariant.ghost);
        expect(_fills(tester), isEmpty);
        expect(_borders(tester), isEmpty);
        expect(
          _labelStyle(tester).color,
          isSameColorAs(tokens.text.defaults.primaryOnColor),
        );
      });
    }

    for (final (color, variant, role) in [
      (
        StratumBadgeColor.black,
        StratumBadgeVariant.filled,
        'icon.default.primary-inverse',
      ),
      (
        StratumBadgeColor.black,
        StratumBadgeVariant.outline,
        'icon.default.primary',
      ),
      (
        StratumBadgeColor.black,
        StratumBadgeVariant.subtle,
        'icon.default.primary',
      ),
      (
        StratumBadgeColor.black,
        StratumBadgeVariant.ghost,
        'icon.default.primary',
      ),
      (
        StratumBadgeColor.white,
        StratumBadgeVariant.filled,
        'icon.default.primary',
      ),
      (
        StratumBadgeColor.white,
        StratumBadgeVariant.outline,
        'icon.default.primary-on-color',
      ),
      (
        StratumBadgeColor.white,
        StratumBadgeVariant.subtle,
        'icon.default.primary-on-color',
      ),
      (
        StratumBadgeColor.white,
        StratumBadgeVariant.ghost,
        'icon.default.primary-on-color',
      ),
    ]) {
      testWidgets('${color.name} ${variant.name} draws the icon and the close '
          'glyph with the $role token', (tester) async {
        const primary = Color(0xFF0A0A01);
        const inverse = Color(0xFF0A0A02);
        const onColor = Color(0xFF0A0A03);
        final theme = _light.copyWith(
          color: StratumColorTokens.fromMap({
            ...defaultThemeConfig.color.light,
            'icon.default.primary': primary,
            'icon.default.primary-inverse': inverse,
            'icon.default.primary-on-color': onColor,
          }),
        );
        final expected = switch (role) {
          'icon.default.primary-inverse' => inverse,
          'icon.default.primary-on-color' => onColor,
          _ => primary,
        };
        await tester.pumpWidget(
          _pageHost(
            _badge(
              variant: variant,
              color: color,
              icon: const _IconProbe(),
              onRemove: _noop,
            ),
            theme: theme,
          ),
        );

        expect(_IconProbe.seen!.color, isSameColorAs(expected));
        // The glyph rests at 0.6 opacity.
        expect(
          _glyphColor(tester),
          isSameColorAs(expected.withValues(alpha: 0.6)),
        );
      });
    }

    testWidgets('a white subtle badge draws no text shadow under its icon or '
        'close glyph, for its fill is translucent', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          _badge(
            variant: StratumBadgeVariant.subtle,
            color: StratumBadgeColor.white,
            icon: const _IconProbe(),
            onRemove: _noop,
          ),
        ),
      );

      expect(_IconProbe.seen!.shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 2);
    });

    test(
      'the inherited color holds the hue, and black and white hold none',
      () {
        for (final color in StratumBadgeColor.values) {
          expect(
            StratumBadge(label: _label, color: color).color,
            color.hue,
            reason: color.name,
          );
        }
        expect(
          const StratumBadge(label: _label, color: StratumBadgeColor.red).color,
          ColorEnum.red,
        );
        expect(
          const StratumBadge(
            label: _label,
            color: StratumBadgeColor.black,
          ).color,
          isNull,
        );
        expect(
          const StratumBadge(
            label: _label,
            color: StratumBadgeColor.white,
          ).color,
          isNull,
        );
      },
    );

    testWidgets('a filled indigo badge shows no text shadow, a filled brand '
        'badge shows it on the label, icon, and close glyph, and an outline '
        'badge shows none', (tester) async {
      final shadow = _light.shadow.text;
      Future<void> look({
        required StratumBadgeVariant variant,
        required StratumBadgeColor color,
      }) => tester.pumpWidget(
        _pageHost(
          _badge(
            variant: variant,
            color: color,
            icon: const _IconProbe(),
            onRemove: _noop,
          ),
        ),
      );

      await look(
        variant: StratumBadgeVariant.filled,
        color: StratumBadgeColor.indigo,
      );
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      expect(_IconProbe.seen!.shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 2);

      await look(
        variant: StratumBadgeVariant.filled,
        color: StratumBadgeColor.brand,
      );
      expect(_labelStyle(tester).shadows, shadow);
      expect(_IconProbe.seen!.shadows, shadow);
      expect(_strokeCount(tester), 2 + 2 * shadow.length);

      await look(
        variant: StratumBadgeVariant.outline,
        color: StratumBadgeColor.brand,
      );
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      expect(_IconProbe.seen!.shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 2);
    });

    for (final (source, build) in <(String, Widget Function(VoidCallback))>[
      (
        'a StratumDisabled ancestor',
        (onRemove) =>
            StratumDisabled(disabled: true, child: _badge(onRemove: onRemove)),
      ),
      (
        'its disabled prop',
        (onRemove) => _badge(onRemove: onRemove, disabled: true),
      ),
    ]) {
      testWidgets('under $source the badge paints at the disabled opacity and '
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
        () => _badge(onRemove: _noop, removeLabel: ''),
        throwsAssertionError,
      );
    });

    testWidgets('an empty label asserts in debug', (tester) async {
      expect(() => _badge(label: ''), throwsAssertionError);
    });

    testWidgets('a ghost badge puts the Figma space after the icon only, with '
        'no gap before the close button', (tester) async {
      // Per size: icon to label. The label to close button gap is 0.
      const space = <WidgetSize, double>{
        WidgetSize.small: 2,
        WidgetSize.medium: 4,
        WidgetSize.large: 4,
        WidgetSize.huge: 4,
      };
      for (final MapEntry(key: size, value: px) in space.entries) {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: _badge(
                variant: StratumBadgeVariant.ghost,
                size: size,
                icon: const SizedBox(key: Key('icon')),
                onRemove: _noop,
              ),
            ),
            theme: _light,
          ),
        );
        final icon = tester.getRect(find.byKey(const Key('icon')));
        final label = tester.getRect(find.text(_label));

        expect(label.left - icon.right, px, reason: '${size.name} icon');
        expect(
          tester.getRect(_close).left - label.right,
          0,
          reason: '${size.name} close',
        );
      }
    });

    testWidgets('a ghost badge without an icon starts its label at the box '
        'edge', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: _badge(
              variant: StratumBadgeVariant.ghost,
              size: WidgetSize.small,
              onRemove: _noop,
            ),
          ),
          theme: _light,
        ),
      );

      expect(
        tester.getRect(find.text(_label)).left,
        tester.getRect(_subject).left,
      );
    });

    testWidgets('no close button shows without onRemove', (tester) async {
      await tester.pumpWidget(themedHost(_badge(), theme: _light));
      expect(_close, findsNothing);
      expect(find.text(_label), findsOneWidget);
    });

    testWidgets('right to left puts the icon at the right of the label and '
        'the close button at the left', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _badge(
            icon: const SizedBox(key: Key('icon')),
            onRemove: _noop,
          ),
          theme: _light,
          textDirection: TextDirection.rtl,
        ),
      );
      final label = tester.getCenter(find.text(_label)).dx;
      expect(
        tester.getCenter(find.byKey(const Key('icon'))).dx,
        greaterThan(label),
      );
      expect(tester.getCenter(_close).dx, lessThan(label));
    });

    testWidgets('huge is the top step: it reads its own height, and a size '
        'above it resolves to it', (tester) async {
      Future<double> height(WidgetSize size) async {
        await tester.pumpWidget(themedHost(_badge(size: size), theme: _light));
        return tester.getSize(_subject).height;
      }

      final huge = StratumBadgeMetrics.of(WidgetSize.huge).height;
      expect(await height(WidgetSize.huge), huge);
      expect(huge, isNot(StratumBadgeMetrics.of(WidgetSize.large).height));
      expect(await height(WidgetSize.extraHuge), huge);
    });

    testWidgets('the small filled label is semi-bold and every other label '
        'medium', (tester) async {
      Future<FontWeight?> weight(
        StratumBadgeVariant variant,
        WidgetSize size,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _badge(variant: variant, size: size),
            theme: _light,
          ),
        );
        return tester.widget<ChipRow>(_row).labelStyle.fontWeight;
      }

      expect(
        await weight(StratumBadgeVariant.filled, WidgetSize.small),
        FontWeight.w600,
      );
      expect(
        await weight(StratumBadgeVariant.outline, WidgetSize.small),
        FontWeight.w500,
      );
      expect(
        await weight(StratumBadgeVariant.filled, WidgetSize.medium),
        FontWeight.w500,
      );
    });

    for (final MapEntry(key: size, value: token) in {
      WidgetSize.small: 'xs',
      WidgetSize.medium: 'xs',
      WidgetSize.large: 'sm',
      WidgetSize.huge: 'sm',
    }.entries) {
      testWidgets("the ${size.name} corner radius takes the theme's "
          'radius.$token token', (tester) async {
        final themed = _light.copyWith(
          radius: {
            ..._light.radius,
            token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
          },
        );
        await tester.pumpWidget(themedHost(_badge(size: size), theme: themed));
        expect(
          tester.widget<ChipRow>(_row).box.borderRadius,
          BorderRadius.circular(3),
        );
      });
    }

    testWidgets('the corner radius of each size is the default theme radius', (
      tester,
    ) async {
      for (final MapEntry(key: size, value: radius) in {
        WidgetSize.small: 6.0,
        WidgetSize.medium: 6.0,
        WidgetSize.large: 8.0,
        WidgetSize.huge: 8.0,
      }.entries) {
        await tester.pumpWidget(themedHost(_badge(size: size), theme: _light));
        expect(
          tester.widget<ChipRow>(_row).box.borderRadius,
          BorderRadius.circular(radius),
          reason: size.name,
        );
      }
    });

    testWidgets('metrics replace the label padding of the step for this badge '
        'only', (tester) async {
      final custom = StratumBadgeMetrics.of(WidgetSize.large)
          .copyWith(labelPadding: 11);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              _badge(size: WidgetSize.large, metrics: custom),
              _badge(size: WidgetSize.large),
            ],
          ),
          theme: _light,
        ),
      );
      final rows = tester.widgetList<ChipRow>(_row).toList();
      expect(rows.first.labelPaddingStart, 11);
      expect(rows.first.labelPaddingEnd, 11);
      expect(rows.last.labelPaddingStart, 4);
    });

    for (final MapEntry(key: size, value: expected) in {
      WidgetSize.small: [3.0, 0.0],
      WidgetSize.medium: [3.0, 3.0],
      WidgetSize.large: [3.0, 0.0],
      WidgetSize.huge: [3.0, 2.0],
    }.entries) {
      testWidgets("the ${size.name} padding takes the theme's space tokens", (
        tester,
      ) async {
        final token = switch (size) {
          WidgetSize.large => '4xs',
          WidgetSize.huge => '3xs',
          _ => '5xs',
        };
        await tester.pumpWidget(
          themedHost(_badge(size: size), theme: _spaced({token: 3})),
        );
        expect(
          tester.widget<ChipRow>(_row).box.padding,
          SpaceDirectional.insetSymmetric(
            horizontal: expected[0],
            vertical: expected[1],
          ),
        );
      });
    }

    testWidgets("the large outline, subtle, and ghost badges take the theme's "
        'space.zero token as their vertical padding and the filled one draws '
        'none', (tester) async {
      final themed = _spaced({'zero': 3});
      for (final MapEntry(key: variant, value: vertical) in {
        StratumBadgeVariant.filled: 0.0,
        StratumBadgeVariant.outline: 6.0,
        StratumBadgeVariant.subtle: 6.0,
        StratumBadgeVariant.ghost: 6.0,
      }.entries) {
        await tester.pumpWidget(
          themedHost(
            _badge(variant: variant, size: WidgetSize.large),
            theme: themed,
          ),
        );
        final padding = tester.widget<ChipRow>(_row).box.padding;
        expect(padding?.vertical, vertical, reason: variant.name);
      }
    });

    testWidgets('a ghost badge takes only its vertical padding from the '
        'theme', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _badge(variant: StratumBadgeVariant.ghost, size: WidgetSize.medium),
          theme: _spaced({'5xs': 3}),
        ),
      );
      expect(
        tester.widget<ChipRow>(_row).box.padding,
        SpaceDirectional.insetSymmetric(horizontal: 0, vertical: 3),
      );
    });

    testWidgets("the small gap takes the theme's space.5xs token and the "
        'other steps draw none', (tester) async {
      await tester.pumpWidget(
        themedHost(_badge(size: WidgetSize.small), theme: _spaced({'5xs': 3})),
      );
      expect(tester.widget<ChipRow>(_row).gap, 3);
      for (final size in const [
        WidgetSize.medium,
        WidgetSize.large,
        WidgetSize.huge,
      ]) {
        await tester.pumpWidget(
          themedHost(_badge(size: size), theme: _spaced({'5xs': 3})),
        );
        expect(tester.widget<ChipRow>(_row).gap, 0, reason: size.name);
      }
    });

    for (final MapEntry(key: size, value: fontSize) in {
      WidgetSize.small: FontSize.s12,
      WidgetSize.medium: FontSize.s12,
      WidgetSize.large: FontSize.s14,
      WidgetSize.huge: FontSize.s16,
    }.entries) {
      testWidgets('the ${size.name} label takes its named body size', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_badge(size: size), theme: _light));
        final style = tester.widget<ChipRow>(_row).labelStyle;
        expect(style.fontSize, fontSize);
        expect(style.customSize, isNull);
      });
    }

    testWidgets('a custom height still wins over metrics', (tester) async {
      final custom = StratumBadgeMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        themedHost(
          _badge(size: WidgetSize.large, metrics: custom, customHeight: 30),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 30);
    });

    testWidgets('a custom style wins over metrics', (tester) async {
      final custom = StratumBadgeMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        themedHost(
          _badge(
            size: WidgetSize.large,
            metrics: custom,
            customStyle: const StratumChipStyle(box: WidgetStyle(height: 50)),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 50);
    });

    testWidgets('metrics set the box height of this badge', (tester) async {
      final custom = StratumBadgeMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        themedHost(
          _badge(size: WidgetSize.large, metrics: custom),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, 40);
    });

    testWidgets('closeButtonMetrics replace the close glyph of this badge '
        'only', (tester) async {
      final custom = StratumBadgeCloseButtonMetrics.of(WidgetSize.medium)
          .copyWith(glyph: 9);
      await tester.pumpWidget(
        themedHost(
          Column(
            children: [
              _badge(onRemove: _noop, closeButtonMetrics: custom),
              _badge(onRemove: _noop),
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

    testWidgets(
      'target size: a close box of 12 keeps a 24 px square hit area and one of '
      '30 takes a 30 px square',
      (tester) async {
        final handle = tester.ensureSemantics();
        final base = StratumBadgeCloseButtonMetrics.of(WidgetSize.medium);
        for (final MapEntry(key: box, value: hit) in {
          12.0: 24.0,
          30.0: 30.0,
        }.entries) {
          await tester.pumpWidget(
            themedHost(
              _badge(
                onRemove: _noop,
                closeButtonMetrics: base.copyWith(box: box),
              ),
              theme: _light,
            ),
          );
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Remove $_label'))
                .rect
                .size,
            Size.square(hit),
          );
        }
        handle.dispose();
      },
    );

    testWidgets('target size: a badge at a custom height of 40 or at text '
        'scale 3 keeps a 24 px square hit area on iOS, Android, and macOS', (
      tester,
    ) async {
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
                  child: _badge(onRemove: _noop, customHeight: 40),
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
    });

    testWidgets('a custom box fill is the fill the text shadow is judged '
        'against', (tester) async {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      Future<void> look(StratumBadgeColor color, Color fill) =>
          tester.pumpWidget(
            _pageHost(
              _badge(
                color: color,
                customStyle: StratumChipStyle(
                  box: WidgetStyle(backgroundColor: fill),
                ),
              ),
            ),
          );

      // Brand on its theme fill takes the shadow; on black it does not.
      await look(StratumBadgeColor.brand, black);
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      // Indigo on its theme fill takes none; on white it does.
      await look(StratumBadgeColor.indigo, white);
      expect(_labelStyle(tester).shadows, _light.shadow.text);
    });

    testWidgets('a custom label or icon color on a theme fill adds no cache '
        'entry, a theme color adds one', (tester) async {
      Future<void> look(StratumChipStyle? style) => tester.pumpWidget(
        _pageHost(
          _badge(icon: const _IconProbe(), onRemove: _noop, customStyle: style),
        ),
      );

      await look(null);
      final themed = textShadowCacheSize(_light);
      expect(themed, greaterThan(0));

      for (var i = 0; i < 5; i++) {
        await look(
          StratumChipStyle(
            labelColor: Color(0xFF102030 + i),
            iconColor: Color(0xFF203040 + i),
          ),
        );
      }

      expect(textShadowCacheSize(_light), themed);
    });

    testWidgets('a translucent custom box fill takes no text shadow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(
          _badge(
            customStyle: const StratumChipStyle(
              box: WidgetStyle(backgroundColor: Color(0x14000000)),
              labelColor: Color(0xFFFFFFFF),
            ),
          ),
        ),
      );

      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
    });

    testWidgets('a black filled badge is judged on its colors, so a label '
        'color under 4.5:1 takes the shadow', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          _badge(
            color: StratumBadgeColor.black,
            customStyle: const StratumChipStyle(labelColor: Color(0xFF303030)),
          ),
        ),
      );

      expect(_labelStyle(tester).shadows, _light.shadow.text);
    });

    group('hue tokens', () {
      // Read by key from the parsed theme, not through the token classes the
      // component reads, so a swapped arm fails.
      Color token(String key) => defaultThemeConfig.color.light[key]!;
      String tokenName(StratumBadgeColor hue) => switch (hue) {
        StratumBadgeColor.red => 'negative',
        StratumBadgeColor.green => 'positive',
        StratumBadgeColor.amber => 'warning',
        _ => hue.name,
      };

      testWidgets('a filled badge paints each hue fill and on-color text', (
        tester,
      ) async {
        for (final hue in _hues) {
          await tester.pumpWidget(_pageHost(_badge(color: hue)));
          expect(
            _fills(tester),
            _has(token('background.color.${tokenName(hue)}')),
            reason: hue.name,
          );
          expect(
            _labelStyle(tester).color,
            isSameColorAs(token('text.default.primary-on-color')),
            reason: hue.name,
          );
        }
      });

      testWidgets('a subtle badge paints each hue tint and a shaded border', (
        tester,
      ) async {
        for (final hue in _hues) {
          await tester.pumpWidget(
            _pageHost(_badge(variant: StratumBadgeVariant.subtle, color: hue)),
          );
          expect(
            _fills(tester),
            _has(token('background.subtle.${tokenName(hue)}')),
            reason: hue.name,
          );
        }
      });

      testWidgets('an outline badge paints each hue border', (tester) async {
        for (final hue in _hues) {
          await tester.pumpWidget(
            _pageHost(_badge(variant: StratumBadgeVariant.outline, color: hue)),
          );
          expect(
            _borders(tester),
            _has(token('border.subtle.${tokenName(hue)}')),
            reason: hue.name,
          );
        }
      });
    });

    testWidgets("custom size sets the chip height and takes the lower step's "
        'parts', (tester) async {
      final smallest = StratumBadgeMetrics.of(WidgetSize.small).height;
      for (final (custom, step) in [
        (22.0, WidgetSize.medium),
        (26.0, WidgetSize.large),
        (12.0, WidgetSize.small),
      ]) {
        await tester.pumpWidget(themedHost(_badge(size: step), theme: _light));
        final stepStyle = _labelStyle(tester);
        final stepBox = tester.widget<ChipRow>(_row).box;
        await tester.pumpWidget(
          themedHost(
            _badge(size: WidgetSize.huge, customHeight: custom),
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
          _badge(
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
          _badge(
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
      final stepHeight = StratumBadgeMetrics.of(WidgetSize.large).height;
      await tester.pumpWidget(
        themedHost(_badge(size: WidgetSize.large), theme: _light),
      );
      final stepStyle = _labelStyle(tester);

      await tester.pumpWidget(
        themedHost(
          _badge(size: WidgetSize.large, customWidth: 300),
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
          _badge(size: WidgetSize.large, label: _longLabel, customWidth: 60),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'narrower than the label');
      expect(tester.getSize(_subject).width, 60);
      expect(_lineCount(tester, _longLabel), greaterThanOrEqualTo(2));
      expect(tester.getSize(_subject).height, greaterThan(stepHeight));

      await tester.pumpWidget(
        themedHost(
          _badge(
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

    testWidgets("custom width never clips the chip's fixed parts", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _badge(
            customWidth: 20,
            icon: const SizedBox(key: Key('icon')),
            onRemove: _noop,
          ),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_subject);
      expect(box.width, greaterThan(20));
      expect(
        tester.getRect(find.byKey(const Key('icon'))).left,
        greaterThanOrEqualTo(box.left),
      );
      expect(tester.getRect(_close).right, lessThanOrEqualTo(box.right));
      expect(
        tester.getRect(find.byKey(const Key('icon'))).right,
        lessThanOrEqualTo(tester.getRect(find.text(_label)).left),
      );
      expect(tester.getRect(find.text(_label)).width, greaterThan(0));
      expect(
        tester.getRect(find.text(_label)).right,
        lessThanOrEqualTo(tester.getRect(_close).left),
      );
    });
  });
}
