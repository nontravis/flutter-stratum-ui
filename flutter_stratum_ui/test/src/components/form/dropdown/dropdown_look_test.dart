import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';

const _globeLead = StratumIconContent.icon(PhosphorIconsRegular.globe);

late StratumTheme _tokens;
late BuildContext _context;

const _primaryK = [StratumKey.primary(), StratumKey.character('K')];

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

/// A "find" shortcut of [_primaryK] that does nothing when it runs.
StratumKeyboardShortcut _findShortcut({bool disabled = false}) =>
    StratumKeyboardShortcut(
      id: 'find',
      keys: _primaryK,
      disabled: disabled,
      onInvoked: () {},
    );

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says.
Widget _declared({
  required Widget child,
  required StratumKeyboardShortcut declared,
  StratumShortcutHintVisibility visibility = .always,
}) => ShortcutSetup(
  overrides: const {},
  hintVisibility: visibility,
  child: StratumShortcutScope(shortcuts: [declared], child: child),
);

Future<DropdownLook> _resolve(
  WidgetTester tester, {
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize size = WidgetSize.large,
  DropdownLookState state = DropdownLookState.normal,
  bool isFilled = false,
}) async {
  late DropdownLook look;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          _tokens = StratumTheme.of(context);
          _context = context;
          look = DropdownLook.resolve(
            context,
            style: style,
            size: size,
            state: state,
            isFilled: isFilled,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return look;
}

const List<StratumDropdownOption<String>> _options = [
  StratumDropdownOption(value: 'de', label: 'Germany'),
];

Finder get _subject => find.byType(StratumDropdown<String>);

Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

/// The product of the fades above [target].
double _fadeAbove(WidgetTester tester, Finder target) {
  var product = 1.0;
  for (final element
      in find.ancestor(of: target, matching: find.byType(Opacity)).evaluate()) {
    product *= (element.widget as Opacity).opacity;
  }
  return product;
}

void main() {
  group('DropdownLook', () {
    final color = fakeTheme.color;
    final statuses = {
      DropdownLookState.negative: (
        color.background.subtle.negative,
        color.border.color.negative,
      ),
      DropdownLookState.warning: (
        color.background.subtle.warning,
        color.border.color.warning,
      ),
      DropdownLookState.positive: (
        color.background.subtle.positive,
        color.border.color.positive,
      ),
    };

    for (final (state, fill, tint, border) in [
      (
        DropdownLookState.normal,
        color.background.control.inputOutlined,
        null,
        color.border.defaults.normal,
      ),
      (
        DropdownLookState.disabled,
        color.background.control.inputDisabled,
        null,
        color.border.defaults.normal,
      ),
      (
        DropdownLookState.hovered,
        color.background.control.inputOutlined,
        color.button.secondary.hover,
        color.border.defaults.hover,
      ),
      (
        DropdownLookState.focused,
        color.background.control.inputOutlined,
        color.button.secondary.active,
        color.border.defaults.active,
      ),
      for (final entry in statuses.entries)
        (entry.key, entry.value.$1, null, entry.value.$2),
    ]) {
      testWidgets('fill and border: outline ${state.name} takes its theme '
          'tokens', (tester) async {
        final look = await _resolve(tester, state: state);

        expect(look.fill, fill);
        expect(look.tint, tint);
        expect(look.border.color, border);
        expect(look.border.width, _tokens.data.border.md);
      });
    }

    for (final (state, fill, border) in [
      (
        DropdownLookState.normal,
        color.button.shaded.normal,
        color.border.control.shaded,
      ),
      (
        DropdownLookState.disabled,
        color.background.control.inputDisabled,
        color.border.control.shaded,
      ),
      (
        DropdownLookState.hovered,
        color.button.shaded.hover,
        color.border.control.shaded,
      ),
      (
        DropdownLookState.focused,
        color.button.shaded.active,
        color.border.control.shaded,
      ),
      for (final entry in statuses.entries)
        (entry.key, color.button.shaded.normal, entry.value.$2),
    ]) {
      testWidgets('fill and border: shaded ${state.name} takes its theme '
          'tokens and lays no tint', (tester) async {
        final look = await _resolve(
          tester,
          style: StratumFieldStyle.shaded,
          state: state,
        );

        expect(look.fill, fill);
        expect(look.tint, isNull);
        expect(look.border.color, border);
      });
    }

    testWidgets('fill: a hovered outline box draws its tint over the page '
        'fill', (tester) async {
      final look = await _resolve(tester, state: DropdownLookState.hovered);

      expect(
        look.composedFill,
        Color.alphaBlend(
          color.button.secondary.hover,
          color.background.control.inputOutlined,
        ),
      );
    });

    for (final (state, isFilled, ink) in [
      (DropdownLookState.normal, false, color.text.defaults.secondary),
      (DropdownLookState.normal, true, color.text.defaults.primary),
      (DropdownLookState.disabled, true, color.text.defaults.tertiary),
      (DropdownLookState.disabled, false, color.text.defaults.tertiary),
    ]) {
      testWidgets('text: ${isFilled ? 'a picked' : 'an empty'} ${state.name} '
          'field reads in its own ink', (tester) async {
        final look = await _resolve(tester, state: state, isFilled: isFilled);

        expect(look.valueStyle.color, ink);
      });
    }

    for (final (
          size,
          height,
          text,
          icon,
          spinner,
          clear,
          shortcutEnd,
          itemGap,
          endPadding,
        )
        in [
          (
            WidgetSize.large,
            48.0,
            StratumTextStyle.body.s16.regular,
            24.0,
            28.0,
            36.0,
            8.0,
            12.0,
            12.0,
          ),
          (
            WidgetSize.medium,
            40.0,
            StratumTextStyle.body.s14.regular,
            20.0,
            26.0,
            32.0,
            6.0,
            10.0,
            6.0,
          ),
          (
            WidgetSize.small,
            32.0,
            StratumTextStyle.body.s12.regular,
            16.0,
            18.0,
            24.0,
            4.0,
            8.0,
            6.0,
          ),
        ]) {
      testWidgets('size: ${size.name} resolves its box, text, icon, spinner, '
          'clear button, and shortcut', (tester) async {
        final look = await _resolve(tester, size: size);
        final metrics = StratumDropdownMetrics.of(size);

        expect(metrics.height, height);
        final line = text.build(_context);
        expect(look.valueStyle.fontSize, line.fontSize);
        expect(metrics.iconSize, icon);
        expect(metrics.spinnerSize + metrics.spinnerEndPadding, spinner);
        expect(metrics.clearSide, clear);
        expect(metrics.shortcutEndPadding, shortcutEnd);
        expect(metrics.itemGap, itemGap);
        expect(metrics.clearInset, 4);
        expect(metrics.endPadding, endPadding);
        expect(
          look.radius,
          BorderRadius.circular(
            size == WidgetSize.small ? _tokens.radius.sm : _tokens.radius.md,
          ),
        );
        expect(
          look.inputPadding.start,
          size == WidgetSize.large ? 18 : 12,
          reason: 'the icon slot, 18 at large and 12 below',
        );
        expect(look.inputPadding.end, endPadding);
        expect(
          look.inputPadding.vertical + line.fontSize! * line.height!,
          closeTo(height, 0.001),
        );
      });
    }

    testWidgets('size: a box shorter than its step takes less room above and '
        'below the line', (tester) async {
      late DropdownLook short;
      late DropdownLook plain;
      await tester.pumpWidget(
        themedHost(
          Builder(
            builder: (context) {
              short = DropdownLook.resolve(
                context,
                style: StratumFieldStyle.outline,
                size: WidgetSize.small,
                state: DropdownLookState.normal,
                isFilled: false,
                boxHeight: 28,
              );
              plain = DropdownLook.resolve(
                context,
                style: StratumFieldStyle.outline,
                size: WidgetSize.small,
                state: DropdownLookState.normal,
                isFilled: false,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(
        short.inputPadding.vertical,
        lessThan(plain.inputPadding.vertical),
      );
    });

    testWidgets('opacity: only a disabled box fades its parts, at the '
        'disabled level', (tester) async {
      final enabled = await _resolve(tester);
      final disabled = await _resolve(
        tester,
        state: DropdownLookState.disabled,
      );

      expect(enabled.partOpacity, 1);
      expect(disabled.partOpacity, fakeTheme.opacity.disabled);
    });
  });

  group('StratumDropdown look', () {
    Widget field({
      StratumFieldStyle style = StratumFieldStyle.outline,
      WidgetSize size = WidgetSize.large,
      bool disabled = false,
      bool loading = false,
      String? value,
      String? helper,
      String? error,
      StratumKeyboardShortcut? shortcut,
      bool shortcutDisabled = false,
      StratumShortcutHintVisibility visibility = .always,
      FocusNode? focusNode,
      String? label,
      bool showIcon = true,
      TextDirection textDirection = TextDirection.ltr,
      double? customHeight,
    }) => themedHost(
      Center(
        child: SizedBox(
          width: 300,
          child: _declared(
            declared: _findShortcut(disabled: shortcutDisabled),
            visibility: visibility,
            child: StratumDropdown<String>(
              semanticLabel: 'Country',
              label: label,
              options: _options,
              style: style,
              size: size,
              disabled: disabled,
              loading: loading,
              value: value,
              helperText: helper,
              errorText: error,
              shortcut: shortcut,
              focusNode: focusNode,
              customHeight: customHeight,
              lead: showIcon ? _globeLead : null,
              isRequired: true,
            ),
          ),
        ),
      ),
      textDirection: textDirection,
    );

    for (final (size, end) in [
      (WidgetSize.large, 8.0),
      (WidgetSize.medium, 6.0),
      (WidgetSize.small, 4.0),
    ]) {
      testWidgets('icon: ${size.name} puts $end px between the icon and the '
          'text', (tester) async {
        await tester.pumpWidget(field(size: size, value: 'de'));

        expect(StratumDropdownMetrics.of(size).iconEndPadding, end);
        expect(
          tester.getTopLeft(find.text('Germany')).dx -
              tester.getTopRight(find.byType(StratumIcon)).dx,
          closeTo(end, 0.5),
        );
      });
    }

    for (final (size, noIcon, withIcon) in [
      (WidgetSize.large, 18.0, 42.0),
      (WidgetSize.medium, 12.0, 32.0),
      (WidgetSize.small, 12.0, 28.0),
    ]) {
      testWidgets('text start: ${size.name} starts the text $noIcon px in '
          'without an icon and $withIcon px in after one', (tester) async {
        double textStart() =>
            tester.getTopLeft(find.text('Germany')).dx -
            tester.getTopLeft(_box).dx;

        await tester.pumpWidget(
          field(size: size, value: 'de', showIcon: false),
        );
        expect(textStart(), noIcon);

        await tester.pumpWidget(field(size: size, value: 'de'));
        await tester.pumpAndSettle();
        expect(textStart(), withIcon);
      });
    }

    for (final (size, noIcon, withIcon) in [
      (WidgetSize.large, 18.0, 42.0),
      (WidgetSize.medium, 12.0, 32.0),
      (WidgetSize.small, 12.0, 28.0),
    ]) {
      testWidgets('text start: ${size.name} mirrors the start from the end '
          'edge right to left', (tester) async {
        double textStart() =>
            tester.getTopRight(_box).dx -
            tester.getTopRight(find.text('Germany')).dx;

        await tester.pumpWidget(
          field(
            size: size,
            value: 'de',
            showIcon: false,
            textDirection: TextDirection.rtl,
          ),
        );
        expect(textStart(), noIcon);

        await tester.pumpWidget(
          field(size: size, value: 'de', textDirection: TextDirection.rtl),
        );
        await tester.pumpAndSettle();
        expect(textStart(), withIcon);
      });
    }

    testWidgets('custom height: a 24 px box stays 24 px tall around the 24 px '
        'caret', (tester) async {
      await tester.pumpWidget(
        field(size: WidgetSize.small, value: 'de', customHeight: 24),
      );

      expect(tester.getSize(_box).height, 24);
      expect(
        tester.getSize(
          find.descendant(of: _subject, matching: find.byType(StratumCaret)),
        ),
        const Size.square(24),
      );
    });

    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      testWidgets('caret: it takes a 24 px box at ${size.name}', (
        tester,
      ) async {
        await tester.pumpWidget(field(size: size, value: 'de'));

        expect(
          tester.getSize(
            find.descendant(of: _subject, matching: find.byType(StratumCaret)),
          ),
          const Size.square(24),
        );
      });
    }

    testWidgets('focus ring: it draws inside the box on hover and on focus, '
        'as the other fields do', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(field(focusNode: focusNode));
      final idle = focusRingAlpha(tester, _subject);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_box));
      await tester.pumpAndSettle();

      final hovered = focusRingAlpha(tester, _subject);
      await mouse.removePointer();
      focusNode.requestFocus();
      await tester.pumpAndSettle();

      expect(hovered, greaterThan(idle));
      expect(focusRingAlpha(tester, _subject), greaterThan(idle));
      final rings = tester.widgetList<StratumFocusBorder>(
        find.descendant(
          of: _subject,
          matching: find.byType(StratumFocusBorder),
        ),
      );
      expect(rings, hasLength(1));
      expect(
        rings.single.customStyle?.placement,
        StratumFocusBorderPlacement.inside,
      );
    });

    testWidgets('caret: it takes the tertiary ink alone while disabled, with '
        'no fade over it', (tester) async {
      await tester.pumpWidget(field(disabled: true));
      final caret = find.descendant(
        of: _subject,
        matching: find.byType(StratumCaret),
      );

      expect(
        tester.widget<StratumCaret>(caret).customColor,
        fakeTheme.color.icon.defaults.tertiary,
      );
      expect(_fadeAbove(tester, caret), 1);
    });

    testWidgets('label: it draws the 14 point type at the small step too', (
      tester,
    ) async {
      await tester.pumpWidget(field(size: WidgetSize.small, label: 'Country'));

      expect(
        tester.widget<Text>(find.text('Country')).style!.fontSize,
        StratumTextStyle.body.s14.semiBold
            .build(tester.element(_subject))
            .fontSize,
      );
    });

    testWidgets('border align: the outline box draws its border outside and '
        'the shaded box at rest inside', (tester) async {
      await tester.pumpWidget(field());
      expect(
        tester.widget<ContainerLayout>(_box).style!.border!.top.strokeAlign,
        BorderSide.strokeAlignOutside,
      );

      await tester.pumpWidget(field(style: StratumFieldStyle.shaded));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ContainerLayout>(_box).style!.border!.top.strokeAlign,
        BorderSide.strokeAlignInside,
      );
    });

    testWidgets('border align: the shaded box keeps its border inside while '
        'hovered and focused, and draws it outside with a status', (
      tester,
    ) async {
      double align() =>
          tester.widget<ContainerLayout>(_box).style!.border!.top.strokeAlign;

      await tester.pumpWidget(field(style: StratumFieldStyle.shaded));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_box));
      await tester.pumpAndSettle();
      expect(align(), BorderSide.strokeAlignInside, reason: 'hovered');
      await mouse.removePointer();

      await tester.pumpWidget(field(style: StratumFieldStyle.shaded));
      await tester.pumpAndSettle();
      await tester.tap(_box);
      await tester.pumpAndSettle();
      expect(align(), BorderSide.strokeAlignInside, reason: 'focused');

      await tester.pumpWidget(
        field(style: StratumFieldStyle.shaded, error: 'Wrong'),
      );
      await tester.pumpAndSettle();
      expect(align(), BorderSide.strokeAlignOutside, reason: 'status');
    });

    testWidgets('fill: the shaded box draws the shaded button fill and its '
        'faint border', (tester) async {
      await tester.pumpWidget(field(style: StratumFieldStyle.shaded));
      final style = tester.widget<ContainerLayout>(_box).style!;

      expect(style.backgroundColor, fakeTheme.color.button.shaded.normal);
      expect(style.border!.top.color, fakeTheme.color.border.control.shaded);
    });

    testWidgets('hover: a pointer over the outline box lays the hover tint '
        'over its fill and darkens its border', (tester) async {
      await tester.pumpWidget(field());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_box));
      await tester.pumpAndSettle();
      final style = tester.widget<ContainerLayout>(_box).style!;

      expect(
        style.backgroundColor,
        Color.alphaBlend(
          fakeTheme.color.button.secondary.hover,
          fakeTheme.color.background.control.inputOutlined,
        ),
      );
      expect(style.border!.top.color, fakeTheme.color.border.defaults.hover);
    });

    testWidgets('disabled: the icon, the required mark, and the shortcut '
        'fade to the disabled level and the focus ring stays off', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        field(disabled: true, shortcut: _findShortcut(), focusNode: focusNode),
      );
      focusNode.requestFocus();
      await tester.pump();
      final fade = fakeTheme.opacity.disabled;

      expect(_fadeAbove(tester, find.byType(StratumIcon)), fade);
      expect(_fadeAbove(tester, find.text('✱')), fade);
      expect(
        StratumDisabled.fadesOf(
          tester.element(find.byType(StratumShortcutGroup)),
        ),
        isTrue,
      );
      expect(
        tester
            .widget<StratumFocusBorder>(
              find.descendant(
                of: _subject,
                matching: find.byType(StratumFocusBorder),
              ),
            )
            .state,
        FullWidgetState.normal,
      );
    });

    testWidgets('disabled: the loading arc fades to the disabled level', (
      tester,
    ) async {
      await tester.pumpWidget(field(disabled: true, loading: true));

      expect(
        _fadeAbove(tester, find.byType(StratumSpinnerIndeterminate)),
        fakeTheme.opacity.disabled,
      );
    });

    testWidgets('shortcut: the caps resolved for macOS show before the caret '
        'while no value is picked', (tester) async {
      await tester.pumpWidget(field(shortcut: _findShortcut()));

      final caps = find.byType(StratumShortcutGroup);
      expect(tester.widget<StratumShortcutGroup>(caps).keys, const [
        StratumKey.command(),
        StratumKey.character('K'),
      ]);
      expect(
        tester.getTopRight(caps).dx,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(StratumCaret)).dx),
      );
    }, variant: _macOS);

    testWidgets('shortcut: the caps resolved for Windows show before the '
        'caret while no value is picked', (tester) async {
      await tester.pumpWidget(field(shortcut: _findShortcut()));

      final caps = find.byType(StratumShortcutGroup);
      expect(tester.widget<StratumShortcutGroup>(caps).keys, const [
        StratumKey.control(),
        StratumKey.character('K'),
      ]);
      expect(
        tester.getTopRight(caps).dx,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(StratumCaret)).dx),
      );
    }, variant: _windows);

    testWidgets('shortcut: the caps hide once a value is picked, or while '
        'loading', (tester) async {
      await tester.pumpWidget(field(shortcut: _findShortcut(), value: 'de'));
      expect(find.byType(StratumShortcutGroup), findsNothing);

      await tester.pumpWidget(field(shortcut: _findShortcut(), loading: true));
      expect(find.byType(StratumShortcutGroup), findsNothing);
    }, variant: _macOS);

    testWidgets('shortcut: caps hidden by the hint visibility draw nothing '
        'and take no space', (tester) async {
      await tester.pumpWidget(field());
      final bare = tester.getTopLeft(find.byType(StratumCaret)).dx;

      await tester.pumpWidget(
        field(shortcut: _findShortcut(), visibility: .never),
      );

      expect(find.byType(StratumShortcutGroup), findsNothing);
      expect(tester.getTopLeft(find.byType(StratumCaret)).dx, bare);
    }, variant: _macOS);

    testWidgets('shortcut: a disabled shortcut draws the caps in the '
        'disabled look and an enabled one does not', (tester) async {
      await tester.pumpWidget(field(shortcut: _findShortcut()));
      expect(
        StratumDisabled.fadesOf(
          tester.element(find.byType(StratumShortcutGroup)),
        ),
        isFalse,
      );

      await tester.pumpWidget(
        field(shortcut: _findShortcut(), shortcutDisabled: true),
      );

      expect(
        StratumDisabled.fadesOf(
          tester.element(find.byType(StratumShortcutGroup)),
        ),
        isTrue,
      );
    }, variant: _macOS);

    for (final (name, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark ?? defaultThemeSet.light),
    ]) {
      testWidgets('contrast: both styles with a pick, a placeholder, and a '
          'status read at the text ratio in the $name theme', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            theme: theme,
            ColoredBox(
              color: theme.color.background.defaults.normal,
              child: Column(
                children: [
                  for (final style in StratumFieldStyle.values) ...[
                    for (final value in ['de', null])
                      StratumDropdown<String>(
                        semanticLabel: 'Country',
                        placeholder: 'Select',
                        options: _options,
                        style: style,
                        value: value,
                      ),
                    StratumDropdown<String>(
                      semanticLabel: 'Country',
                      options: _options,
                      style: style,
                      errorText: 'Choose one',
                    ),
                  ],
                ],
              ),
            ),
          ),
        );

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });
}
