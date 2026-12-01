import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/close_hit_redirect.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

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
}) => ChipRow(
  size: size,
  label: label,
  labelStyle: StratumTextStyle.body.s12.medium,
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
  customStyle: customStyle,
);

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
      // The declared exception: a chip of 32 px or less keeps a 24 px target
      // instead of the platform guidelines' 44 and 48.
      expect(tester.getSize(_subject).height, lessThan(32));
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

    for (final (platform, minimum) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets(
        'target size: on ${platform.name} a chip of 32 px or less '
        'keeps 24 px and one of 33 px takes the $minimum px platform target',
        (tester) async {
          final handle = tester.ensureSemantics();
          debugDefaultTargetPlatformOverride = platform;
          try {
            for (final (height, target) in [
              (31.0, 24.0),
              (32.0, 24.0),
              (33.0, minimum),
            ]) {
              await tester.pumpWidget(themedHost(_row(height: height)));
              expect(
                tester
                    .getSemantics(find.bySemanticsLabel('Remove $_label'))
                    .rect
                    .size,
                Size.square(target),
                reason: '$height px chip',
              );
            }
          } finally {
            debugDefaultTargetPlatformOverride = null;
            handle.dispose();
          }
        },
      );

      testWidgets('target size: on ${platform.name} a chip grown past 32 px by '
          'enlarged text takes the $minimum px platform target', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        debugDefaultTargetPlatformOverride = platform;
        try {
          for (final (scale, target) in [(1.0, 24.0), (3.0, minimum)]) {
            await tester.pumpWidget(_scaled(_row(), scale: scale));
            expect(
              tester
                  .getSemantics(find.bySemanticsLabel('Remove $_label'))
                  .rect
                  .size,
              Size.square(target),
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
      expect(_strokeCount(tester), 2 + 2 * fakeTheme.shadow.text.length);

      await tester.pumpWidget(
        _pageHost(_row(labelColor: white, shadowFill: _accessible)),
      );
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 2);

      await tester.pumpWidget(_pageHost(_row(labelColor: white)));
      expect(_labelStyle(tester).shadows ?? const [], isEmpty);
      expect(_strokeCount(tester), 2);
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
  });
}
