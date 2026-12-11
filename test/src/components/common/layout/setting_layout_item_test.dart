import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/setting_layout_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';

void _noop() {}

const _title = 'Title';
const _description = 'Description';

/// A row wide enough for the control beside the label, and one too narrow
/// for it, each counted with the side margin on both sides.
const _wide = 600.0;
const _narrow = 400.0;

/// The widest a control stands when `fillsWidth` is false.
const _controlCap = 400.0;

/// A control that fills the width its column gives it, standing in for an
/// app's toggle: one tap target with toggled semantics and no label.
const _control = StratumInkWell(
  onTap: _noop,
  semantics: SemanticsProperties(toggled: true),
  child: SizedBox(key: Key('control'), width: double.infinity, height: 48),
);

/// A row of [width], so its own width, not the window's, is what it reads.
Widget _row({
  double width = _wide,
  String? description = _description,
  SettingLayoutItemLayout? layout,
  bool fillsWidth = false,
  bool isRequired = false,
  String? requiredLabel,
  String title = _title,
  SettingLayoutItemStyle? style,
}) => SizedBox(
  width: width,
  child: layout == null
      ? SettingLayoutItem(
          title: title,
          description: description,
          body: _control,
          fillsWidth: fillsWidth,
          isRequired: isRequired,
          requiredLabel: requiredLabel,
          customStyle: style,
        )
      : SettingLayoutItem(
          title: title,
          description: description,
          body: _control,
          layout: layout,
          fillsWidth: fillsWidth,
          isRequired: isRequired,
          requiredLabel: requiredLabel,
          customStyle: style,
        ),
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
);

/// A view wider than any row of these tests.
void _wideView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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

Finder get _item => find.byType(SettingLayoutItem);
Finder get _titleText => find.textContaining(_title);
Finder get _descriptionText => find.text(_description);
Finder get _controlBox => find.byKey(const Key('control'));

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

StratumSpaceTokens _spaceOf(WidgetTester tester) =>
    tester.element(_item).theme.space;

/// The side margin the theme gives the row at the current window size.
double _margin(WidgetTester tester) => _spaceOf(tester).pageSpace;

/// A view of [width] px, so the theme resolves the window size it falls in.
void _viewWidth(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The box decoration the row paints its divider with.
BoxDecoration _rowDecoration(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _item, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .firstWhere((decoration) => decoration.border != null);

/// The title's own span: the root span Text.rich wraps it in holds only the
/// inherited default style.
TextSpan _titleSpan(WidgetTester tester) =>
    (tester.renderObject<RenderParagraph>(_titleText).text as TextSpan)
            .children!
            .single
        as TextSpan;

/// The painted text style of the text found by [finder].
TextStyle _paintedStyle(WidgetTester tester, Finder finder) =>
    tester.renderObject<RenderParagraph>(finder).text.style!;

/// The number of painted lines of [paragraph].
int _lineCount(RenderParagraph paragraph) => {
  for (final box in paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  ))
    box.top,
}.length;

/// The contrast ratio of [text] over the opaque [under].
double _contrast(Color text, Color under) {
  final a = Color.alphaBlend(text, under).computeLuminance();
  final b = under.computeLuminance();
  return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}

/// The themes whose default description color measures below the contrast
/// minimum on the page fill, as the theme tokens give them. The contrast test
/// fails when a theme joins or leaves this set, so a token change shows.
const _descriptionBelowContrast = <String>{'light', 'highContrastLight'};

Map<String, StratumThemeData> get _themes => {
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'highContrastLight': defaultThemeSet.highContrastLight!,
  'highContrastDark': defaultThemeSet.highContrastDark!,
};

void main() {
  group('SettingLayoutItem', () {
    testWidgets(
      'draws the title with the description under it, the side and vertical '
      'insets, and a bottom divider',
      (tester) async {
        final theme = defaultThemeSet.light;
        await tester.pumpWidget(
          themedHost(
            _row(layout: SettingLayoutItemLayout.vertical),
            theme: theme,
          ),
        );
        final space = _spaceOf(tester);
        final item = _rect(tester, _item);
        final title = _rect(tester, _titleText);
        final description = _rect(tester, _descriptionText);
        expect(space.xl, 24);
        expect(title.left, item.left + space.pageSpace);
        expect(title.top, item.top + space.xl);
        expect(description.top, greaterThanOrEqualTo(title.bottom));
        expect(description.left, title.left);
        expect(item.bottom - _rect(tester, _controlBox).bottom, space.xl);
        final border = _rowDecoration(tester).border! as Border;
        expect(border.bottom.width, 1);
        expect(
          border.bottom.color,
          isSameColorAs(theme.color.border.defaults.normal),
        );
        expect(border.top, BorderSide.none);
        expect(border.left, BorderSide.none);
        expect(border.right, BorderSide.none);
      },
    );

    testWidgets(
      'side margin follows the page-space token: 16 on a mobile window and 32 '
      'on a desktop window',
      (tester) async {
        for (final (width, expected) in [(400.0, 16.0), (1400.0, 32.0)]) {
          _viewWidth(tester, width);
          await tester.pumpWidget(
            themedHost(
              _row(width: 360, layout: SettingLayoutItemLayout.vertical),
            ),
          );
          expect(_margin(tester), expected);
          expect(
            _rect(tester, _titleText).left,
            _rect(tester, _item).left + expected,
          );
          expect(
            _rect(tester, _item).right - _rect(tester, _controlBox).right,
            expected,
          );
        }
      },
    );

    testWidgets('a null description draws none', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _row(description: null, layout: SettingLayoutItemLayout.vertical),
        ),
      );
      expect(_descriptionText, findsNothing);
      final title = _rect(tester, _titleText);
      final control = _rect(tester, _controlBox);
      expect(control.top, title.bottom + 8);
      expect(_rect(tester, _item).bottom - control.bottom, _spaceOf(tester).xl);
    });

    testWidgets('horizontal gives the label one third and the control two '
        'thirds, apart by the column gap', (tester) async {
      await tester.pumpWidget(
        themedHost(_row(layout: SettingLayoutItemLayout.horizontal)),
      );
      final content = _rect(tester, _item).width - 2 * _margin(tester);
      final label = _rect(tester, _titleText);
      final control = _rect(tester, _controlBox);
      final shares = content - 20;
      expect(control.left - label.left, closeTo(shares / 3 + 20, 0.5));
      expect(control.width, closeTo(shares * 2 / 3, 0.5));
    });

    testWidgets('vertical stacks the control below the label, full width, '
        'apart by the stack gap', (tester) async {
      _wideView(tester);
      await tester.pumpWidget(
        themedHost(_row(width: 900, layout: SettingLayoutItemLayout.vertical)),
      );
      final description = _rect(tester, _descriptionText);
      final control = _rect(tester, _controlBox);
      expect(control.top, description.bottom + 8);
      expect(control.width, 900 - 2 * _margin(tester));
      expect(control.left, _rect(tester, _titleText).left);
    });

    testWidgets('responsive places the control beside the label on a wide '
        'row', (tester) async {
      await tester.pumpWidget(themedHost(_row()));
      final label = _rect(tester, _titleText);
      final control = _rect(tester, _controlBox);
      expect(control.left, greaterThan(label.right));
      expect(control.top, lessThan(_rect(tester, _descriptionText).bottom));
      // A third of the content is under the label minimum.
      const labelWidth = 200.0;
      expect(control.left - label.left, closeTo(labelWidth + 20, 0.5));
    });

    testWidgets('responsive stacks the control below the label on a narrow '
        'row', (tester) async {
      await tester.pumpWidget(themedHost(_row(width: _narrow)));
      final description = _rect(tester, _descriptionText);
      final control = _rect(tester, _controlBox);
      expect(control.top, greaterThanOrEqualTo(description.bottom));
      expect(control.left, _rect(tester, _titleText).left);
    });

    testWidgets('responsive switches at the label minimum plus the gap plus '
        'the control minimum', (tester) async {
      await tester.pumpWidget(themedHost(_row()));
      // 460 of content plus the side margin on both sides.
      final flip = 460 + 2 * _margin(tester);
      await tester.pumpWidget(themedHost(_row(width: flip - 1)));
      expect(
        _rect(tester, _controlBox).top,
        greaterThanOrEqualTo(_rect(tester, _descriptionText).bottom),
      );
      await tester.pumpWidget(themedHost(_row(width: flip)));
      expect(
        _rect(tester, _controlBox).left,
        greaterThan(_rect(tester, _titleText).right),
      );
    });

    testWidgets("responsive follows the row's own width, not the window's", (
      tester,
    ) async {
      _wideView(tester);
      await tester.pumpWidget(themedHost(_row(width: _narrow)));
      expect(
        _rect(tester, _controlBox).top,
        greaterThanOrEqualTo(_rect(tester, _descriptionText).bottom),
      );
    });

    testWidgets('the control stops at its cap when fillsWidth is false', (
      tester,
    ) async {
      _wideView(tester);
      await tester.pumpWidget(
        themedHost(
          _row(width: 1200, layout: SettingLayoutItemLayout.horizontal),
        ),
      );
      final control = _rect(tester, _controlBox);
      expect(control.width, _controlCap);
    });

    testWidgets('fillsWidth lets the control fill its column', (tester) async {
      _wideView(tester);
      await tester.pumpWidget(
        themedHost(
          _row(
            width: 1200,
            layout: SettingLayoutItemLayout.horizontal,
            fillsWidth: true,
          ),
        ),
      );
      final content = 1200 - 2 * _margin(tester);
      expect(
        _rect(tester, _controlBox).width,
        closeTo((content - 20) * 2 / 3, 0.5),
      );
    });

    testWidgets('vertical ignores fillsWidth and gives the control the full '
        'row', (tester) async {
      _wideView(tester);
      await tester.pumpWidget(
        themedHost(_row(width: 1200, layout: SettingLayoutItemLayout.vertical)),
      );
      expect(_rect(tester, _controlBox).width, 1200 - 2 * _margin(tester));
    });

    testWidgets('a required row shows a brand asterisk after the title', (
      tester,
    ) async {
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(themedHost(_row(isRequired: true), theme: theme));
      final span = _titleSpan(tester);
      expect(span.toPlainText(), startsWith(_title));
      expect(span.toPlainText(), endsWith('*'));
      final mark = span.children!.single as TextSpan;
      expect(mark.style!.color, isSameColorAs(theme.color.text.color.brand));
    });

    testWidgets('a row that is not required shows no asterisk', (tester) async {
      await tester.pumpWidget(themedHost(_row()));
      expect(
        tester.renderObject<RenderParagraph>(_titleText).text.toPlainText(),
        _title,
      );
    });

    testWidgets(
      'screen reader: a required row says the built-in required label with '
      'the title',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_row(isRequired: true)));
        expect(tester.getSemantics(_item).label, 'Title, Required');
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (context) => Localizations(
                locale: const Locale('th'),
                delegates: const [DefaultWidgetsLocalizations.delegate],
                child: _row(isRequired: true),
              ),
            ),
          ),
        );
        expect(tester.getSemantics(_item).label, 'Title, จำเป็น');
        handle.dispose();
      },
    );

    testWidgets(
      "screen reader: a Developer's required label replaces the built-in one",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_row(isRequired: true, requiredLabel: 'Must fill')),
        );
        expect(tester.getSemantics(_item).label, 'Title, Must fill');
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a row that is not required says only the title',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_row(requiredLabel: 'Must fill')));
        expect(tester.getSemantics(_item).label, _title);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: one merged node reads the title first, the control '
      'next, and the description last',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_row()));
        final node = tester.getSemantics(_item);
        expect(node.label, _title);
        expect(node.hint, _description);
        node.visitChildren((child) {
          expect(child.isMergedIntoParent, isTrue);
          return true;
        });
        expect(
          node,
          isSemantics(
            label: _title,
            hint: _description,
            hasToggledState: true,
            isToggled: true,
            hasTapAction: true,
            hasFocusAction: true,
            isFocusable: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'text scale: the title wraps onto more lines and never ends in an '
      'ellipsis at twice the text size',
      (tester) async {
        const title = 'Send me a reminder before each class starts';
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themedHost(_row(width: 360, title: title)),
        );
        await tester.pumpWidget(host(1));
        final finder = find.textContaining('Send me');
        final lines = _lineCount(tester.renderObject(finder));
        await tester.pumpWidget(host(2));
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        expect(tester.takeException(), isNull);
        expect(_lineCount(paragraph), greaterThan(lines));
        expect(_lineCount(paragraph), greaterThan(1));
        expect(paragraph.didExceedMaxLines, isFalse);
        final text = tester.widget<Text>(finder);
        expect(text.maxLines, isNull);
        expect(text.overflow, isNot(TextOverflow.ellipsis));
      },
    );

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets(
        'reduced motion: with $source reduced motion one frame after the '
        'width drops shows the stacked position, since the row runs no '
        'animation',
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          Widget host(double width) => MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(_row(width: width)),
          );
          // The target: the stacked position once every animation has settled.
          await tester.pumpWidget(host(_narrow));
          await tester.pumpAndSettle();
          final target = _rect(tester, _controlBox);
          await tester.pumpWidget(host(_wide));
          await tester.pumpAndSettle();
          expect(
            _rect(tester, _controlBox),
            isNot(rectMoreOrLessEquals(target)),
          );
          await tester.pumpWidget(host(_narrow));
          expect(tester.hasRunningAnimations, isFalse);
          expect(_rect(tester, _controlBox), rectMoreOrLessEquals(target));
        },
      );
    }

    testWidgets(
      "custom style: a set divider border replaces the theme's and the "
      'insets keep theirs',
      (tester) async {
        const color = Color(0xFFFF0000);
        await tester.pumpWidget(
          themedHost(
            _row(
              style: const SettingLayoutItemStyle(
                row: WidgetStyle(
                  border: Border(bottom: BorderSide(color: color, width: 2)),
                ),
              ),
            ),
            theme: defaultThemeSet.light,
          ),
        );
        final border = _rowDecoration(tester).border! as Border;
        expect(border.bottom.color, isSameColorAs(color));
        expect(border.bottom.width, 2);
        final space = _spaceOf(tester);
        expect(
          _rect(tester, _titleText).left,
          _rect(tester, _item).left + space.pageSpace,
        );
        expect(
          _rect(tester, _titleText).top,
          _rect(tester, _item).top + space.xl,
        );
      },
    );

    testWidgets(
      "custom style: a set description text style wins over the theme's, "
      'and the title keeps its style',
      (tester) async {
        final theme = defaultThemeSet.light;
        final page = theme.color.background.defaults.normal;
        const strong = Color(0xFF404040);
        expect(_contrast(strong, page), greaterThanOrEqualTo(4.5));
        await tester.pumpWidget(themedHost(_row(), theme: theme));
        final themedTitle = _titleSpan(tester).style!;
        final themedDescription = _paintedStyle(tester, _descriptionText);
        expect(_contrast(themedDescription.color!, page), lessThan(4.5));
        await tester.pumpWidget(
          themedHost(
            _row(
              style: const SettingLayoutItemStyle(
                description: TextStyle(color: strong),
              ),
            ),
            theme: theme,
          ),
        );
        final description = _paintedStyle(tester, _descriptionText);
        expect(description.color, isSameColorAs(strong));
        expect(description.fontSize, themedDescription.fontSize);
        expect(_titleSpan(tester).style, themedTitle);
      },
    );

    testWidgets('keyboard and focus: Tab lands on the control, never on the '
        'row', (tester) async {
      await tester.pumpWidget(_keyboardHost(_row()));
      final control = _rect(tester, _controlBox);
      for (var press = 0; press < 2; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus!;
        expect(control.contains(focus.rect.center), isTrue);
        expect(focus.rect.size, isNot(_rect(tester, _item).size));
      }
    });

    testWidgets('contrast and labels: the title and the description are '
        'painted in the theme text colors and the control carries the row '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(themedHost(_row(), theme: theme));
      expect(
        _titleSpan(tester).style!.color,
        isSameColorAs(theme.color.text.defaults.primary),
      );
      expect(
        _paintedStyle(tester, _descriptionText).color,
        isSameColorAs(theme.color.text.defaults.secondary),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: the title passes in every bundled theme, and '
      'the description passes except in the listed themes',
      (tester) async {
        final below = <String>{};
        for (final MapEntry(key: name, value: theme) in _themes.entries) {
          await tester.pumpWidget(themedHost(_row(), theme: theme));
          final page = theme.color.background.defaults.normal;
          expect(
            _contrast(_titleSpan(tester).style!.color!, page),
            greaterThanOrEqualTo(4.5),
            reason: '$name title',
          );
          final ratio = _contrast(
            _paintedStyle(tester, _descriptionText).color!,
            page,
          );
          if (ratio < 4.5) below.add(name);
        }
        expect(below, _descriptionBelowContrast);
      },
    );

    testWidgets(
      'color-only meaning: a required row keeps the asterisk shape and the '
      'required label under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_highContrastHost(_row(isRequired: true)));
        expect(
          tester.renderObject<RenderParagraph>(_titleText).text.toPlainText(),
          endsWith('*'),
        );
        expect(tester.getSemantics(_item).label, contains('Required'));
        handle.dispose();
      },
    );

    testWidgets('theme look: the divider and text colors follow the theme', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_row(), theme: defaultThemeSet.light));
      final light = _rowDecoration(tester).border!;
      final lightText = _titleSpan(tester).style!.color!;
      await tester.pumpWidget(themedHost(_row(), theme: defaultThemeSet.dark));
      expect(_rowDecoration(tester).border, isNot(light));
      expect(_titleSpan(tester).style!.color, isNot(lightText));
    });

    testWidgets('right to left: the label sits at the start side and the '
        'control at the end side', (tester) async {
      await tester.pumpWidget(
        themedHost(_row(), textDirection: TextDirection.rtl),
      );
      final item = _rect(tester, _item);
      final label = _rect(tester, _titleText);
      final control = _rect(tester, _controlBox);
      final margin = _margin(tester);
      expect(label.right, item.right - margin);
      expect(control.right, lessThan(label.left));
      expect(control.left, greaterThanOrEqualTo(item.left + margin));
    });

    testWidgets('lays out with no exception under an unbounded width', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SettingLayoutItem(
              title: _title,
              description: _description,
              body: _control,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        _rect(tester, _controlBox).top,
        greaterThanOrEqualTo(_rect(tester, _descriptionText).bottom),
      );
    });

    testWidgets('a long unbroken title at twice the text size lays out with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_row(width: 300, title: 'W' * 60)),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        _rect(tester, find.textContaining('WWW')).right,
        lessThanOrEqualTo(_rect(tester, _item).right),
      );
    });
  });
}
