import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart'
    show StratumFocusBorder;
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input_look.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

late StratumTheme _tokens;
late BuildContext _context;

Future<TagInputLook> _resolve(
  WidgetTester tester, {
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize size = WidgetSize.large,
  TagInputLookState state = TagInputLookState.normal,
  bool isFilled = false,
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  bool underDisabled = false,
}) async {
  late TagInputLook look;
  Widget probe = Builder(
    builder: (context) {
      _tokens = StratumTheme.of(context);
      _context = context;
      look = TagInputLook.resolve(
        context,
        style: style,
        size: size,
        state: state,
        isFilled: isFilled,
      );
      return const SizedBox.shrink();
    },
  );
  if (underDisabled) probe = StratumDisabled(disabled: true, child: probe);
  await tester.pumpWidget(
    themedHost(probe, theme: theme, textDirection: textDirection),
  );
  return look;
}

/// The one-row height the box draws: the padding above and below one tag.
double _oneRowHeight(TagInputLook look) =>
    look.inputPadding.top +
    StratumTagMetrics.of(look.tagSize).height +
    look.inputPadding.bottom;

void main() {
  group('TagInputLook', () {
    final color = fakeTheme.color;
    final statuses = {
      TagInputLookState.negative: (
        color.background.subtle.negative,
        color.border.color.negative,
      ),
      TagInputLookState.warning: (
        color.background.subtle.warning,
        color.border.color.warning,
      ),
      TagInputLookState.positive: (
        color.background.subtle.positive,
        color.border.color.positive,
      ),
    };

    for (final (state, fill, border) in [
      (
        TagInputLookState.normal,
        color.background.control.inputOutlined,
        color.border.defaults.normal,
      ),
      (
        TagInputLookState.disabled,
        color.background.control.inputDisabled,
        color.border.defaults.normal,
      ),
      (
        TagInputLookState.hovered,
        color.background.control.inputOutlined,
        color.border.defaults.hover,
      ),
      (
        TagInputLookState.focused,
        color.background.control.inputOutlined,
        color.border.defaults.active,
      ),
      for (final entry in statuses.entries)
        (entry.key, entry.value.$1, entry.value.$2),
    ]) {
      testWidgets('fill and border: outline ${state.name} takes its theme '
          'tokens', (tester) async {
        final look = await _resolve(tester, state: state);

        expect(look.fill, fill);
        expect(look.border.color, border);
        expect(look.border.width, _tokens.data.border.md);
      });
    }

    for (final (state, fill, border) in [
      (
        TagInputLookState.normal,
        color.background.control.inputShaded,
        color.border.control.shaded,
      ),
      (
        TagInputLookState.disabled,
        color.background.control.inputDisabled,
        color.border.control.shaded,
      ),
      (
        TagInputLookState.hovered,
        color.background.control.inputShaded,
        color.border.defaults.hover,
      ),
      (
        TagInputLookState.focused,
        color.background.control.inputShaded,
        color.border.defaults.active,
      ),
      for (final entry in statuses.entries)
        (entry.key, color.background.control.inputShaded, entry.value.$2),
    ]) {
      testWidgets('fill and border: shaded ${state.name} takes its theme '
          'tokens', (tester) async {
        final look = await _resolve(
          tester,
          style: StratumFieldStyle.shaded,
          state: state,
        );

        expect(look.fill, fill);
        expect(look.border.color, border);
      });
    }

    for (final style in StratumFieldStyle.values) {
      testWidgets('status: each status state of the ${style.name} style draws '
          'its status color on the border', (tester) async {
        for (final entry in statuses.entries) {
          final look = await _resolve(tester, style: style, state: entry.key);

          expect(look.border.color, entry.value.$2);
        }
      });
    }

    for (final (size, height, padding, tagGap, rowGap) in [
      (WidgetSize.large, 48.0, (12.0, 12.0, 12.0), 8.0, 6.0),
      (WidgetSize.medium, 40.0, (8.0, 10.0, 8.0), 6.0, 6.0),
      (WidgetSize.small, 32.0, (8.0, 8.0, 8.0), 6.0, 8.0),
    ]) {
      testWidgets('size: ${size.name} resolves its radius, one-row height, '
          'input padding, and gaps', (tester) async {
        final look = await _resolve(tester, size: size);

        expect(
          look.radius,
          BorderRadius.circular(
            size == WidgetSize.small ? _tokens.radius.sm : _tokens.radius.md,
          ),
        );
        expect(_oneRowHeight(look), height);
        expect(look.inputPadding.top, padding.$1);
        expect(look.inputPadding.end, padding.$2);
        expect(look.inputPadding.bottom, padding.$3);
        expect(look.inputPadding.start, 0);
        expect(look.tagGap, tagGap);
        expect(look.rowGap, rowGap);
      });
    }

    for (final (size, filled, text, minWidth) in [
      (WidgetSize.large, false, StratumTextStyle.body.s16.regular, 72.0),
      (WidgetSize.large, true, StratumTextStyle.body.s14.regular, 64.0),
      (WidgetSize.medium, false, StratumTextStyle.body.s14.regular, 64.0),
      (WidgetSize.medium, true, StratumTextStyle.body.s14.regular, 64.0),
      (WidgetSize.small, false, StratumTextStyle.body.s12.regular, 56.0),
      (WidgetSize.small, true, StratumTextStyle.body.s12.regular, 56.0),
    ]) {
      testWidgets('text: ${size.name} ${filled ? 'filled' : 'empty'} sets '
          'its typed text, placeholder, and least input width', (tester) async {
        final look = await _resolve(tester, size: size, isFilled: filled);
        final fontSize = text.build(_context).fontSize;

        expect(look.textStyle.fontSize, fontSize);
        expect(look.placeholderStyle.fontSize, fontSize);
        expect(look.textStyle.color, _tokens.color.text.defaults.primary);
        expect(
          look.placeholderStyle.color,
          _tokens.color.text.defaults.secondary,
        );
        expect(look.minInputWidth, minWidth);
      });
    }

    for (final (size, tag, item, spinner, spinnerPadding, markEnd) in [
      (
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.large,
        20.0,
        (12.0, 12.0),
        12.0,
      ),
      (
        WidgetSize.medium,
        WidgetSize.medium,
        WidgetSize.medium,
        20.0,
        (8.0, 10.0),
        10.0,
      ),
      (
        WidgetSize.small,
        WidgetSize.small,
        WidgetSize.small,
        16.0,
        (4.0, 8.0),
        8.0,
      ),
    ]) {
      testWidgets('parts: ${size.name} resolves its tag and item steps and '
          'the spinner, required mark, and shortcut spaces', (tester) async {
        final look = await _resolve(tester, size: size);

        expect(look.tagSize, tag);
        expect(look.itemSize, item);
        expect(look.spinnerSize, spinner);
        expect(look.spinnerPadding.top, spinnerPadding.$1);
        expect(look.spinnerPadding.bottom, spinnerPadding.$1);
        expect(look.spinnerPadding.end, spinnerPadding.$2);
        expect(look.spinnerPadding.start, 0);
        expect(look.requiredMarkPadding.end, markEnd);
        expect(look.shortcutPadding.end, markEnd);
      });
    }

    testWidgets('opacity: only a disabled state fades the parts, at the '
        'disabled level', (tester) async {
      for (final state in TagInputLookState.values) {
        final look = await _resolve(tester, state: state);

        expect(
          look.partOpacity,
          state == TagInputLookState.disabled ? fakeTheme.opacity.disabled : 1,
          reason: state.name,
        );
      }
    });

    testWidgets('ink: a disabled field reads in the tertiary ink and a '
        'field under a disabled component keeps the secondary one', (
      tester,
    ) async {
      final enabled = await _resolve(tester);
      final disabled = await _resolve(
        tester,
        state: TagInputLookState.disabled,
      );
      final faded = await _resolve(
        tester,
        state: TagInputLookState.disabled,
        underDisabled: true,
      );
      final ink = _tokens.color.text.defaults;

      expect(enabled.placeholderStyle.color, ink.secondary);
      expect(disabled.placeholderStyle.color, ink.tertiary);
      expect(disabled.textStyle.color, ink.tertiary);
      expect(faded.placeholderStyle.color, ink.secondary);
    });

    testWidgets('right-to-left: the input padding mirrors', (tester) async {
      final ltr = await _resolve(tester);
      final rtl = await _resolve(tester, textDirection: TextDirection.rtl);

      expect(ltr.inputPadding.resolve(TextDirection.ltr).right, 12);
      expect(rtl.inputPadding.resolve(TextDirection.rtl).left, 12);
      expect(rtl.inputPadding.resolve(TextDirection.rtl).right, 0);
    });

    testWidgets('theme look: every value the look reads from a token follows a '
        'theme that changes it', (tester) async {
      const outline = Color(0xFF123456);
      const edge = Color(0xFF654321);
      const primary = Color(0xFF111111);
      const secondary = Color(0xFF222222);
      StratumByWindowSize<StratumDimension> dimension(double value) =>
          StratumByWindowSize.all(StratumDimension.fixed(value));
      final changed = fakeTheme.copyWith(
        color: StratumColorTokens.fromMap({
          ...defaultThemeConfig.color.light,
          'background.control.input-outlined': outline,
          'border.default.normal': edge,
          'text.default.primary': primary,
          'text.default.secondary': secondary,
        }),
        space: {
          ...fakeTheme.space,
          'sm': dimension(31),
          'xs': dimension(32),
          '2xs': dimension(33),
          '3xs': dimension(34),
        },
        radius: {...fakeTheme.radius, 'md': dimension(35), 'sm': dimension(36)},
        border: StratumBorderTokens.fromMap({'sm': 1, 'md': 5, 'lg': 6}),
        opacity: StratumOpacityTokens.fromMap({'disabled': 0.31, 'scrim': 0.5}),
      );

      final large = await _resolve(tester, theme: changed);
      final small = await _resolve(
        tester,
        size: WidgetSize.small,
        state: TagInputLookState.disabled,
        theme: changed,
      );

      expect(large.fill, outline);
      expect(large.border, const BorderSide(color: edge, width: 5));
      expect(large.radius, BorderRadius.circular(35));
      expect(large.inputPadding.top, 31);
      expect(large.inputPadding.end, 31);
      expect(large.tagGap, 33);
      expect(large.rowGap, 34);
      expect(large.textStyle.color, primary);
      expect(large.placeholderStyle.color, secondary);
      expect(large.spinnerPadding.end, 31);
      expect(large.requiredMarkPadding.end, 31);
      expect(small.radius, BorderRadius.circular(36));
      expect(small.inputPadding.top, 33);
      expect(small.partOpacity, 0.31);
    });
  });

  group('StratumTagInput text scale', () {
    testWidgets('text scale: a filled medium field at twice the text size '
        'draws with no overflow', (tester) async {
      await tester.pumpWidget(
        themedHost(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 300,
              child: StratumTagInput(
                label: 'Emails',
                size: WidgetSize.medium,
                value: const ['anna@example.com', 'bob@example.com', 'cy'],
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, greaterThan(40));
    });

    testWidgets('text scale: twice the text size at a custom width wraps the '
        'tags inside that width with no overflow', (tester) async {
      await tester.pumpWidget(
        _scaledField(
          customWidth: _customWidth,
          value: const ['anna@example.com', 'bob@example.com', 'cy'],
        ),
      );

      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      expect(box.width, closeTo(_customWidth, 0.5));
      for (final tag in find.byType(StratumTag).evaluate()) {
        final rect = tester.getRect(find.byWidget(tag.widget));
        expect(rect.right, lessThanOrEqualTo(box.right + 0.5));
      }
    });

    testWidgets('text scale: twice the text size at a custom height grows the '
        'box past that height and clips no tag', (tester) async {
      await tester.pumpWidget(
        _scaledField(
          customHeight: _customHeight,
          value: const ['anna@example.com'],
        ),
      );

      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      final tag = tester.getRect(find.byType(StratumTag));
      expect(box.height, greaterThan(_customHeight));
      expect(tag.top, greaterThanOrEqualTo(box.top));
      expect(tag.bottom, lessThanOrEqualTo(box.bottom));
    });
  });

  group('StratumTagInput contrast', () {
    testWidgets('contrast in every theme: the label, a tag, the helper text, '
        'the typed value, and the placeholder reach the text contrast in '
        'every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final low = <String>[];
      for (final (name, theme) in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            theme,
            ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              gap: 16,
              children: [
                StratumTagInput(
                  label: 'Emails',
                  value: const ['anna@example.com'],
                  helperText: 'Press Enter after each address',
                  onChanged: (_) {},
                ),
                // A new field per theme: one that stays keeps its typed text.
                StratumTagInput(
                  key: ValueKey(name),
                  label: 'Labels',
                  placeholder: _placeholder,
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // The guideline measures no text field's typed value, and the
        // placeholder adds no node, so each ratio is read off the color the
        // field paints it in, over the fill and the page behind it.
        final under = Color.alphaBlend(
          _fill(tester),
          theme.color.background.defaults.normal,
        );
        final placeholderRatio = _contrast(_placeholderColor(tester), under);
        if (placeholderRatio < _minimumTextRatio) {
          low.add('$name ${placeholderRatio.toStringAsFixed(2)}:1');
        }
        await tester.enterText(_inputOf('Labels'), 'ann');
        await tester.pump();
        expect(
          _contrast(_valueColor(tester), under),
          greaterThanOrEqualTo(_minimumTextRatio),
          reason: '$name typed value',
        );
      }
      expect(low, _placeholderShortfalls);
      handle.dispose();
    });
  });

  group('StratumTagInput color-only meaning', () {
    testWidgets('color-only meaning: each status shows a glyph, a required '
        'field a mark, the selected tag a ring, and the focused input a '
        'caret under high contrast', (tester) async {
      for (final (field, cue) in [
        (const StratumTagInput(label: 'Emails', errorText: 'Wrong'), '⚠'),
        (const StratumTagInput(label: 'Emails', warningText: 'Check'), '⚠'),
        (const StratumTagInput(label: 'Emails', successText: 'Fine'), '✓'),
        (const StratumTagInput(label: 'Emails', isRequired: true), '✱'),
      ]) {
        await tester.pumpWidget(_highContrastHost(field));
        await tester.pumpAndSettle();
        expect(find.text(cue), findsOneWidget, reason: cue);
      }

      await tester.pumpWidget(
        _highContrastHost(
          StratumTagInput(
            label: 'Emails',
            value: const ['a', 'b'],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.showKeyboard(_inputOf('Emails'));
      await tester.pumpAndSettle();
      final ringBefore = _ringAlpha(tester, 'b');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(_ringAlpha(tester, 'b'), greaterThan(ringBefore));

      final editable = tester.state<EditableTextState>(_inputOf('Emails'));
      expect(editable.renderEditable.hasFocus, isTrue);
      expect(editable.widget.cursorColor.a, greaterThan(0));
      expect(editable.widget.cursorWidth, greaterThan(0));
    });
    testWidgets('caret: it draws 1 point wide', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          defaultThemeSet.light,
          const StratumTagInput(label: 'Labels', placeholder: _placeholder),
        ),
      );
      expect(
        tester
            .state<EditableTextState>(_inputOf('Labels'))
            .renderEditable
            .cursorWidth,
        1,
      );
      expect(
        tester
            .state<EditableTextState>(_inputOf('Labels'))
            .renderEditable
            .cursorHeight,
        18,
      );
    });

    testWidgets('border align: the outline box draws its border outside and '
        'the shaded box at rest inside', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          defaultThemeSet.light,
          const StratumTagInput(label: 'Labels', placeholder: _placeholder),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<ContainerLayout>(_box).style!.border!.top.strokeAlign,
        BorderSide.strokeAlignOutside,
      );

      await tester.pumpWidget(
        _pageHost(
          defaultThemeSet.light,
          const StratumTagInput(
            label: 'Labels',
            placeholder: _placeholder,
            style: StratumFieldStyle.shaded,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<ContainerLayout>(_box).style!.border!.top.strokeAlign,
        BorderSide.strokeAlignInside,
      );
    });
  });

  group('StratumTagInput theme look', () {
    testWidgets('theme look: the painted fill and ink follow the bundled theme '
        'with no custom style', (tester) async {
      final painted = <(Color, Color)>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await tester.pumpWidget(
          _pageHost(
            theme,
            const StratumTagInput(label: 'Labels', placeholder: _placeholder),
          ),
        );
        await tester.pumpAndSettle();
        painted.add((_fill(tester), _placeholderColor(tester)));
      }

      expect(painted[1].$1, isNot(isSameColorAs(painted[0].$1)));
      expect(painted[1].$2, isNot(isSameColorAs(painted[0].$2)));
    });
  });
}

const _placeholder = 'Add labels';
const _customWidth = 200.0;
const _customHeight = 36.0;
const double _minimumTextRatio =
    MinimumTextContrastGuideline.kMinimumRatioNormalText;

/// The bundled themes `defaultThemeSet` holds.
final List<(String, StratumThemeData)> _bundledThemes = [
  ('light', defaultThemeSet.light),
  ('dark', defaultThemeSet.dark!),
  ('highContrastLight', defaultThemeSet.highContrastLight!),
  ('highContrastDark', defaultThemeSet.highContrastDark!),
];

/// The themes whose placeholder falls short of the text contrast, with the
/// ratio it draws at: the placeholder takes the design's secondary ink as
/// drawn, which the light theme keeps at half. Nothing else may fall short.
const _placeholderShortfalls = ['light 3.98:1'];

Finder get _box => find
    .descendant(
      of: find.byType(StratumTagInput).first,
      matching: find.byType(ContainerLayout),
    )
    .first;

Finder _inputOf(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byType(StratumTagInput),
  ),
  matching: find.byType(EditableText),
);

/// A field of [value] at twice the text size, in a parent 300 px wide.
Widget _scaledField({
  required List<String> value,
  double? customWidth,
  double? customHeight,
}) => themedHost(
  MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(2)),
    child: SizedBox(
      width: 300,
      child: StratumTagInput(
        label: 'Emails',
        value: value,
        customWidth: customWidth,
        customHeight: customHeight,
        onChanged: (_) {},
      ),
    ),
  ),
);

/// [child] on the page background of [theme]: text contrast reads against the
/// surface an app paints behind the field.
Widget _pageHost(StratumThemeData theme, Widget child) => themedHost(
  ColoredBox(
    color: theme.color.background.defaults.normal,
    child: SizedBox(width: 300, child: child),
  ),
  theme: theme,
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Overlay.wrap(
      child: Center(child: SizedBox(width: 300, child: child)),
    ),
  ),
);

/// The WCAG contrast ratio of [ink], laid over the opaque [under].
double _contrast(Color ink, Color under) {
  final shown = Color.alphaBlend(ink, under).computeLuminance();
  final back = under.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

/// The fill the first box paints this frame, the first unblurred rectangle
/// its fill layer draws.
Color _fill(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: _box,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration is StyleDecoration,
            ),
          )
          .first,
    ),
    paints..something((method, arguments) {
      if (method != #drawRRect && method != #drawRect) return false;
      final paint = arguments.whereType<Paint>().single;
      if (paint.maskFilter != null) return false;
      color = paint.color;
      return true;
    }),
  );
  return color;
}

/// The color the paragraph showing the placeholder paints in.
Color _placeholderColor(WidgetTester tester) => tester
    .renderObject<RenderParagraph>(find.text(_placeholder))
    .text
    .style!
    .color!;

/// The color the editor paints the typed value in, read off the text its
/// render object lays out.
Color _valueColor(WidgetTester tester) => tester
    .state<EditableTextState>(_inputOf('Labels'))
    .renderEditable
    .text!
    .style!
    .color!;

/// The alpha of the ring the focus border nearest above the tag [label] paints
/// this frame, the last `drawDRRect` under it.
double _ringAlpha(WidgetTester tester, String label) {
  late double alpha;
  final rings =
      find
          .ancestor(
            of: find.widgetWithText(StratumTag, label),
            matching: find.byType(StratumFocusBorder),
          )
          .evaluate()
          .toList()
        ..sort((a, b) => b.depth.compareTo(a.depth));
  expect(
    tester.renderObject(find.byWidget(rings.first.widget)),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        alpha = arguments.whereType<Paint>().single.color.a;
      }
      return true;
    }),
  );
  return alpha;
}
