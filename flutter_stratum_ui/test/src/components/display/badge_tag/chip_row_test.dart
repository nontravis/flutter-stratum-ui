import 'dart:io';

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Draft';
const _longLabel = 'Alpha beta gamma delta epsilon zeta eta theta';
const _accessible = Color(0xFF204060);
const _rowHeight = 16.0;

void _noop() {}

Finder get _subject => find.byType(ChipRow);
Finder get _close => find.byType(StratumBadgeCloseButton);
Finder get _ring =>
    find.descendant(of: _subject, matching: find.byType(StratumFocusBorder));
Finder get _glyph => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is CloseGlyphPainter,
  ),
);

Widget _row({
  String label = _label,
  VoidCallback? onRemove = _noop,
  String? removeLabel,
  int? maxLines,
  Widget? leading,
  Widget? trailing,
  WidgetSize size = WidgetSize.small,
  StratumChipStyle? customStyle,
  Color? labelColor,
  Color? shadowFill,
  double? height = _rowHeight,
  double? customWidth,
  StratumTextStyle? labelStyle,
}) => ChipRow(
  size: size,
  label: label,
  labelStyle: labelStyle ?? StratumTextStyle.body.s12.medium,
  labelColor: labelColor,
  shadowFill: shadowFill,
  leading: leading,
  trailing: trailing,
  maxLines: maxLines,
  onRemove: onRemove,
  removeLabel: removeLabel,
  gap: 2,
  box: WidgetStyle(
    height: height,
    padding: SpaceDirectional.insetSymmetric(horizontal: 4),
    borderRadius: const BorderRadius.all(Radius.circular(4)),
  ),
  customWidth: customWidth,
  customStyle: customStyle,
);

/// A family the SDK's Roboto Regular and Black register under: unlike the
/// test font, its glyphs differ in width and its bold is wider.
const _realFamily = 'ChipRowUnevenGlyphs';

/// Loads [_realFamily] from the Roboto files every Flutter SDK caches.
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) fail('FLUTTER_ROOT is unset; run under flutter test.');
  final loader = FontLoader(_realFamily);
  for (final face in ['Regular', 'Black']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
    );
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

/// The fake theme with every type drawn in [_realFamily] at weight 400.
StratumThemeData _realFontTheme() {
  const type = '{ weight: 400, sizes: { s12: { spaceHeight: 4 } } }';
  final document = loadYaml('''
typography:
  fonts:
    uneven: { family: $_realFamily }
  families:
    default:
      header: uneven
      paragraph: uneven
      body: uneven
      table: uneven
      number: uneven
      code: uneven
      mono: uneven
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

/// A 12 px square standing in for a slot widget.
Widget _slot(Key key) => SizedBox(key: key, width: 12, height: 12);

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

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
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

/// How many paths the close glyph draws: one for the glyph, one more for each
/// shadow layer.
int _strokeCount(WidgetTester tester) {
  var strokes = 0;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      if (method == #drawPath) strokes++;
      return true;
    }),
  );
  return strokes;
}

TextStyle _labelStyle(WidgetTester tester, [String label = _label]) =>
    tester.widget<Text>(find.text(label)).style!;

RenderParagraph _paragraph(WidgetTester tester, [String label = _label]) =>
    tester.renderObject<RenderParagraph>(find.text(label));

Widget _scaled(Widget child, {double scale = 2}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: _pageHost(child, theme: fakeTheme),
);

/// A component on the stateless base that returns the redirect from the
/// base's hook, as a badge or tag does.
class _Chip extends StratumStatelessWidget {
  const new({super.disabled, required this.onRemove, this.height = _rowHeight});

  final VoidCallback onRemove;
  final double height;

  @override
  Widget wrapOutside(Widget child) => CloseHitRedirect(child: child);

  @override
  Widget build(BuildContext context) =>
      _row(onRemove: onRemove, height: height);
}

void main() {
  group('ChipRow accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_row()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast and labels: exception, the escape hatch replaces the '
        'close glyph color', (tester) async {
      await tester.pumpWidget(_pageHost(_row()));
      final themed = _glyphColor(tester);
      await tester.pumpWidget(
        _pageHost(
          _row(customStyle: const StratumChipStyle(iconColor: _accessible)),
        ),
      );
      await tester.pumpAndSettle();
      expect(_glyphColor(tester), isNot(isSameColorAs(themed)));
      expect(
        _glyphColor(tester),
        isSameColorAs(_accessible.withValues(alpha: 0.6)),
      );
    });

    testWidgets('keyboard and focus: Tab reaches the close button once and the '
        'ring around the whole row appears', (tester) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _row(
                leading: _slot(const Key('leading')),
                trailing: _slot(const Key('trailing')),
              ),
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
      final idle = _ringLook(tester);
      expect(idle.color.a, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(after.hasFocus, isFalse);
      final focused = _ringLook(tester);
      expect(focused.color.a, greaterThan(0));
      // The ring paints in the local space of its own box, which is the row's.
      final row = tester.getSize(_subject);
      expect(focused.bounds.left, lessThan(0));
      expect(focused.bounds.top, lessThan(0));
      expect(focused.bounds.right, greaterThan(row.width));
      expect(focused.bounds.bottom, greaterThan(row.height));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(after.hasFocus, isTrue);
      expect(_ringLook(tester).color.a, 0);
    });

    testWidgets(
      "keyboard and focus: a mouse press after Tab hides the close button's "
      'ring, and a key brings it back',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_row()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringLook(tester).color.a, greaterThan(0));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.down(tester.getCenter(find.text(_label)));
        await mouse.up();
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: _subject,
            matching: find.byElementPredicate(
              (element) =>
                  element == FocusManager.instance.primaryFocus?.context,
            ),
          ),
          findsOneWidget,
        );
        expect(_ringLook(tester).color.a, 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.pumpAndSettle();

        expect(_ringLook(tester).color.a, greaterThan(0));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('keyboard and focus: Enter, Space, Delete, and Backspace each '
        'call onRemove once', (tester) async {
      var calls = 0;
      await tester.pumpWidget(_keyboardHost(_row(onRemove: () => calls++)));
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
        expect(calls, index + 1, reason: key.keyLabel);
      }
    });

    testWidgets('pointer and drag: a tap on the close button calls onRemove '
        'with no drag', (tester) async {
      var calls = 0;
      await tester.pumpWidget(themedHost(_row(onRemove: () => calls++)));
      await tester.tap(_close);
      await tester.pump();
      expect(calls, 1);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion the close glyph '
          '${reduced ? 'jumps to' : 'fades toward'} its hovered opacity', (
        tester,
      ) async {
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
            child: themedHost(_row()),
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
        'shows every word on more lines with no ellipsis', (tester) async {
      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _row(label: 'A'))),
      );
      final oneLine = _paragraph(tester, 'A').size.height;

      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _row(label: _longLabel))),
      );
      final paragraph = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.size.height, greaterThan(oneLine * 1.5));
      expect(tester.getSize(_subject).height, greaterThan(_rowHeight));
      expect(
        _labelStyle(tester, _longLabel).overflow,
        isNot(TextOverflow.ellipsis),
      );
    });

    testWidgets('text scale: at twice the text size maxLines 1 keeps one line '
        'with an ellipsis', (tester) async {
      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _row(label: 'A', maxLines: 1))),
      );
      final oneLine = _paragraph(tester, 'A').size.height;

      await tester.pumpWidget(
        _scaled(
          SizedBox(width: 160, child: _row(label: _longLabel, maxLines: 1)),
        ),
      );
      final paragraph = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(paragraph.size.height, oneLine);
    });

    testWidgets('text scale: at the unscaled size an unset maxLines label '
        'ends in an ellipsis on one line', (tester) async {
      await tester.pumpWidget(
        _pageHost(SizedBox(width: 120, child: _row(label: _longLabel))),
      );
      final paragraph = _paragraph(tester, _longLabel);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(tester.getSize(_subject).height, _rowHeight);
    });

    testWidgets('target size: the close button hit area is 24 x 24 and a tap '
        'outside the row edge inside it calls onRemove', (tester) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await tester.pumpWidget(
        themedHost(CloseHitRedirect(child: _row(onRemove: () => calls++))),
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

      final row = tester.getRect(_subject);
      await tester.tapAt(Offset(tester.getCenter(_close).dx, row.bottom + 3));
      await tester.pump();
      expect(calls, 1);
      await tester.tapAt(Offset(tester.getCenter(_close).dx, row.top - 3));
      await tester.pump();
      expect(calls, 2);
      await tester.tapAt(Offset(tester.getCenter(_close).dx, row.bottom + 9));
      await tester.pump();
      expect(calls, 2);
      handle.dispose();
    });

    for (final platform in const [
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    ]) {
      testWidgets(
        'target size: on ${platform.name} a chip of any height keeps a '
        '24 px square, never the platform minimum',
        (tester) async {
          final handle = tester.ensureSemantics();
          debugDefaultTargetPlatformOverride = platform;
          try {
            for (final height in const [31.0, 32.0, 33.0, 40.0, 60.0]) {
              await tester.pumpWidget(themedHost(_row(height: height)));
              expect(
                tester
                    .getSemantics(find.bySemanticsLabel('Remove $_label'))
                    .rect
                    .size,
                const Size.square(24),
                reason: '$height px chip',
              );
            }
          } finally {
            debugDefaultTargetPlatformOverride = null;
            handle.dispose();
          }
        },
      );

      testWidgets('target size: on ${platform.name} a chip grown past 32 px '
          'by enlarged text keeps a 24 px square', (tester) async {
        final handle = tester.ensureSemantics();
        debugDefaultTargetPlatformOverride = platform;
        try {
          for (final scale in const [1.0, 3.0]) {
            await tester.pumpWidget(_scaled(_row(), scale: scale));
            expect(
              tester
                  .getSemantics(find.bySemanticsLabel('Remove $_label'))
                  .rect
                  .size,
              const Size.square(24),
              reason: 'text at $scale times',
            );
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
          handle.dispose();
        }
      });
    }

    testWidgets('screen reader: the close button reads as a button named '
        'Remove with the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_row()));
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

    testWidgets('screen reader: a removeLabel replaces the built-in name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_row(removeLabel: 'Clear filter')));
      expect(find.bySemanticsLabel('Clear filter'), findsOneWidget);
      expect(find.bySemanticsLabel('Remove $_label'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a truncated label reads in full', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(SizedBox(width: 120, child: _row(label: _longLabel))),
      );
      expect(find.bySemanticsLabel(_longLabel), findsOneWidget);
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_pageHost(_row(), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: exception, the escape hatch '
        'replaces the close glyph color in each bundled theme', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(
          _pageHost(
            _row(customStyle: const StratumChipStyle(iconColor: _accessible)),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _glyphColor(tester),
          isSameColorAs(_accessible.withValues(alpha: 0.6)),
        );
      }
    });

    testWidgets('color-only meaning: the close button shows a glyph and the '
        'focus a ring under high contrast', (tester) async {
      await tester.pumpWidget(_keyboardHost(_highContrastHost(_row())));
      await tester.pumpAndSettle();
      expect(_glyphColor(tester).a, greaterThan(0));
      expect(_ringLook(tester).color.a, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = _ringLook(tester);
      expect(focused.color.a, greaterThan(0));
      expect(focused.bounds, isNot(Rect.zero));
    });

    testWidgets('theme look: the label color follows the theme', (
      tester,
    ) async {
      await tester.pumpWidget(_pageHost(_row(), theme: defaultThemeSet.light));
      final light = _labelStyle(tester).color!;
      await tester.pumpWidget(_pageHost(_row(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_labelStyle(tester).color, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: a label color shows and the glyph keeps the '
        'theme default', (tester) async {
      await tester.pumpWidget(_pageHost(_row()));
      final themedGlyph = _glyphColor(tester);
      await tester.pumpWidget(
        _pageHost(
          _row(customStyle: const StratumChipStyle(labelColor: _accessible)),
        ),
      );
      await tester.pumpAndSettle();
      expect(_labelStyle(tester).color, isSameColorAs(_accessible));
      expect(_glyphColor(tester), isSameColorAs(themedGlyph));
    });

    testWidgets('custom style: a box fill shows and the label keeps the theme '
        'default', (tester) async {
      await tester.pumpWidget(_pageHost(_row()));
      final themedLabel = _labelStyle(tester).color!;
      await tester.pumpWidget(
        _pageHost(
          _row(
            customStyle: const StratumChipStyle(
              box: WidgetStyle(backgroundColor: Color(0xFFFF00FF)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.renderObject(_subject),
        paints..something(
          (method, arguments) =>
              (method == #drawRRect || method == #drawRect) &&
              arguments.whereType<Paint>().any(
                (paint) => paint.color == const Color(0xFFFF00FF),
              ),
        ),
      );
      expect(_labelStyle(tester).color, isSameColorAs(themedLabel));
    });
  });

  group('ChipRow', () {
    testWidgets('no close button shows without onRemove', (tester) async {
      await tester.pumpWidget(themedHost(_row(onRemove: null)));
      expect(_close, findsNothing);
      expect(find.text(_label), findsOneWidget);
    });

    testWidgets('under StratumDisabled the whole row paints at the disabled '
        'opacity and the close button takes no tap or focus', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _keyboardHost(
          StratumDisabled(disabled: true, child: _row(onRemove: () => calls++)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first)
            .opacity,
        fakeTheme.opacity.disabled,
      );
      await tester.tap(_close, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(calls, 0);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('right to left puts the close button at the left', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_row(), textDirection: TextDirection.rtl),
      );
      expect(
        tester.getCenter(_close).dx,
        lessThan(tester.getCenter(find.text(_label)).dx),
      );
      expect(
        tester.getRect(_close).left - tester.getRect(_subject).left,
        lessThan(tester.getRect(_subject).right - tester.getRect(_close).right),
      );
    });

    testWidgets('a trailing widget sits between the label and the close '
        'button and a leading widget before the label', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _row(
            leading: _slot(const Key('leading')),
            trailing: _slot(const Key('trailing')),
          ),
        ),
      );
      final leading = tester.getCenter(find.byKey(const Key('leading'))).dx;
      final label = tester.getCenter(find.text(_label)).dx;
      final trailing = tester.getCenter(find.byKey(const Key('trailing'))).dx;
      final close = tester.getCenter(_close).dx;
      expect(leading, lessThan(label));
      expect(label, lessThan(trailing));
      expect(trailing, lessThan(close));
    });

    testWidgets('a solid fill whose contrast with the label is low adds the '
        'text shadow to the label and the glyph, a fill that passes adds '
        'none', (tester) async {
      const white = Color(0xFFFFFFFF);
      await tester.pumpWidget(
        _pageHost(_row(labelColor: white, shadowFill: white)),
      );
      expect(_labelStyle(tester).shadows, fakeTheme.shadow.text);
      expect(_strokeCount(tester), 1 + fakeTheme.shadow.text.length);

      await tester.pumpWidget(
        _pageHost(_row(labelColor: white, shadowFill: _accessible)),
      );
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 1);

      await tester.pumpWidget(_pageHost(_row(labelColor: white)));
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 1);
    });

    testWidgets('on a component base, a tap 3 px outside the chip edge inside '
        'the hit area calls onRemove, and none does while disabled', (
      tester,
    ) async {
      var calls = 0;
      Widget host({required bool disabled}) =>
          themedHost(_Chip(disabled: disabled, onRemove: () => calls++));
      await tester.pumpWidget(host(disabled: false));
      final chip = tester.getRect(find.byType(_Chip));
      final outside = Offset(tester.getCenter(_close).dx, chip.bottom + 3);
      await tester.tapAt(outside);
      await tester.pump();
      expect(calls, 1);

      await tester.pumpWidget(host(disabled: true));
      await tester.pumpAndSettle();
      await tester.tapAt(outside);
      await tester.pump();
      expect(calls, 1);
    });

    testWidgets('on a component base, a tap inside the chip beside the close '
        'glyph box, still inside the 24 px hit area, calls onRemove', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        themedHost(_Chip(height: 31, onRemove: () => calls++)),
      );
      final box = tester.getRect(_close);
      expect(box.width, lessThan(24));
      final center = box.center;
      // Each side is within 3 px of the box and 11 px of its center.
      final beside = [
        Offset(box.left - 3, center.dy),
        Offset(box.right + 3, center.dy),
        Offset(center.dx, box.top - 3),
        Offset(center.dx, box.bottom + 3),
      ];
      for (final (index, point) in beside.indexed) {
        await tester.tapAt(point);
        await tester.pump();
        expect(calls, index + 1, reason: '$point');
      }
      await tester.tapAt(Offset(box.left - 9, center.dy));
      await tester.pump();
      expect(calls, beside.length);
    });

    testWidgets('a focused close button that loses onRemove drops the ring', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_row()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringLook(tester).color.a, greaterThan(0));

      await tester.pumpWidget(_keyboardHost(_row(onRemove: null)));
      await tester.pumpAndSettle();
      expect(_ringLook(tester).color.a, 0);
    });

    testWidgets('a row that gains onRemove later still hides the ring when '
        'the input switches to touch', (tester) async {
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(_keyboardHost(_row(onRemove: null)));
      await tester.pumpWidget(_keyboardHost(_row()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringLook(tester).color.a, greaterThan(0));

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      await tester.pumpAndSettle();

      expect(_ringLook(tester).color.a, 0);
    });

    testWidgets('text scale: a badge and a tag at a custom height between two '
        'steps grow past it at twice the text size with no overflow', (
      tester,
    ) async {
      for (final (widget, custom) in [
        (const StratumBadge(label: _longLabel, customHeight: 22), 22.0),
        (const StratumTag(label: _longLabel, customHeight: 28), 28.0),
      ]) {
        await tester.pumpWidget(_scaled(SizedBox(width: 160, child: widget)));
        expect(tester.takeException(), isNull, reason: '$custom');
        expect(
          tester.getSize(find.byType(ChipRow)).height,
          greaterThan(custom),
          reason: '$custom',
        );
      }
    });

    testWidgets('text scale: a badge and a tag at a custom width and height '
        'keep the width and grow taller at twice the text size with no '
        'overflow', (tester) async {
      for (final (widget, custom) in [
        (
          const StratumBadge(
            label: _longLabel,
            customWidth: 160,
            customHeight: 22,
          ),
          22.0,
        ),
        (
          const StratumTag(
            label: _longLabel,
            customWidth: 160,
            customHeight: 28,
          ),
          28.0,
        ),
      ]) {
        await tester.pumpWidget(_scaled(widget));
        expect(tester.takeException(), isNull, reason: '$custom');
        final size = tester.getSize(find.byType(ChipRow));
        expect(size.width, 160, reason: '$custom');
        expect(size.height, greaterThan(custom), reason: '$custom');
      }
    });

    testWidgets("each custom axis yields only to the instance style's own "
        'axis', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumTag(
            label: _label,
            customWidth: 120,
            customHeight: 28,
            customStyle: StratumChipStyle(box: WidgetStyle(height: 40)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(StratumTag)), const Size(120, 40));

      await tester.pumpWidget(
        themedHost(
          const StratumTag(
            label: _label,
            customWidth: 120,
            customHeight: 28,
            customStyle: StratumChipStyle(box: WidgetStyle(width: 90)),
          ),
        ),
      );
      final size = tester.getSize(find.byType(StratumTag));
      expect(size.width, 90);
      expect(size.height, greaterThanOrEqualTo(28));
    });

    testWidgets('a custom width with an empty label draws no label width and '
        'throws nothing', (tester) async {
      await tester.pumpWidget(
        themedHost(_row(label: '', customWidth: 60, onRemove: null)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, 60);
    });

    testWidgets('a custom width centers each line of a wrapped label', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const StratumBadge(label: 'AAAA BB', customWidth: 80)),
      );
      expect(tester.takeException(), isNull);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('AAAA BB'),
      );
      final lines = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 7),
          )
          .map((box) => box.top.round())
          .toSet();
      expect(lines.length, 2);
      final second = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 5, extentOffset: 7),
          )
          .single;
      final origin = tester.getTopLeft(find.text('AAAA BB'));
      expect(
        origin.dx + (second.left + second.right) / 2,
        closeTo(tester.getCenter(find.byType(StratumBadge)).dx, 0.5),
      );
    });

    testWidgets("an instance style's width bounds clamp customWidth", (
      tester,
    ) async {
      for (final (style, expected) in [
        (const WidgetStyle(maxWidth: 100), 100.0),
        (const WidgetStyle(minWidth: 150), 150.0),
      ]) {
        await tester.pumpWidget(
          themedHost(
            StratumTag(
              label: _label,
              customWidth: 120,
              customStyle: StratumChipStyle(box: style),
            ),
          ),
        );
        expect(tester.getSize(find.byType(StratumTag)).width, expected);
      }
    });

    testWidgets('a custom width alone keeps a style height below the step as '
        "the chip's height", (tester) async {
      await tester.pumpWidget(
        themedHost(
          _row(
            height: 40,
            customWidth: 120,
            onRemove: null,
            customStyle: const StratumChipStyle(box: WidgetStyle(height: 24)),
          ),
        ),
      );
      expect(tester.getSize(_subject), const Size(120, 24));
    });

    testWidgets("an instance style's min size below a custom size only bounds "
        'it', (tester) async {
      const style = StratumChipStyle(
        box: WidgetStyle(minWidth: 10, minHeight: 10),
      );
      for (final widget in const [
        StratumTag(
          label: 'Hi',
          customWidth: 120,
          customHeight: 40,
          customStyle: style,
        ),
        StratumBadge(
          label: 'Hi',
          customWidth: 120,
          customHeight: 40,
          customStyle: style,
        ),
        StratumStatusIndicator(
          label: 'Hi',
          customWidth: 120,
          customHeight: 40,
          customStyle: style,
        ),
      ]) {
        await tester.pumpWidget(themedHost(widget));
        expect(
          tester.getSize(_subject),
          const Size(120, 40),
          reason: '${widget.runtimeType}',
        );
      }
    });

    testWidgets("an instance style's max width below the parts that cannot "
        'wrap never clips them', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _row(
            customWidth: 4,
            customStyle: const StratumChipStyle(box: WidgetStyle(maxWidth: 4)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(_close).right,
        lessThanOrEqualTo(tester.getRect(_subject).right),
      );
    });
  });

  group('ChipRow custom width floor in a font of uneven glyphs', () {
    setUpAll(_loadRealFont);

    testWidgets('a custom width holds the widest grapheme of the label as '
        'drawn, in bold under Bold Text', (tester) async {
      for (final (label, bold) in [('iW', false), ('i', true)]) {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(boldText: bold),
            child: themedHost(
              _row(
                label: label,
                customWidth: 1,
                onRemove: null,
                labelStyle: StratumTextStyle.body.s12.regular,
              ),
              theme: _realFontTheme(),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: label);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        for (var index = 0; index < label.length; index++) {
          final glyph = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: index, extentOffset: index + 1),
              )
              .single;
          expect(glyph.left, greaterThanOrEqualTo(0), reason: '$label $index');
          expect(
            glyph.right,
            lessThanOrEqualTo(paragraph.size.width),
            reason: '$label $index',
          );
        }
      }
    });
  });
}
