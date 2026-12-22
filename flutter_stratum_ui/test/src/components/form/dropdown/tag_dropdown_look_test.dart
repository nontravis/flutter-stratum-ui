import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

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

Future<TagDropdownLook> _resolve(
  WidgetTester tester, {
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize size = WidgetSize.large,
  TagDropdownLookState state = TagDropdownLookState.normal,
}) async {
  late TagDropdownLook look;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          _tokens = StratumTheme.of(context);
          _context = context;
          look = TagDropdownLook.resolve(
            context,
            style: style,
            size: size,
            state: state,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return look;
}

const List<StratumDropdownOption<int>> _options = [
  StratumDropdownOption(value: 0, label: 'Design'),
  StratumDropdownOption(value: 1, label: 'Code'),
];

Finder get _subject => find.byType(StratumTagDropdown<int>);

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

double _fontSize(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.fontSize!;

void main() {
  group('TagDropdownLook', () {
    final color = fakeTheme.color;
    final statuses = {
      TagDropdownLookState.negative: (
        color.background.subtle.negative,
        color.border.color.negative,
      ),
      TagDropdownLookState.warning: (
        color.background.subtle.warning,
        color.border.color.warning,
      ),
      TagDropdownLookState.positive: (
        color.background.subtle.positive,
        color.border.color.positive,
      ),
    };

    for (final (state, fill, border) in [
      (
        TagDropdownLookState.normal,
        color.background.control.inputOutlined,
        color.border.defaults.normal,
      ),
      (
        TagDropdownLookState.disabled,
        color.background.control.inputDisabled,
        color.border.defaults.normal,
      ),
      (
        TagDropdownLookState.hovered,
        color.background.control.inputOutlined,
        color.border.defaults.hover,
      ),
      (
        TagDropdownLookState.focused,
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
        TagDropdownLookState.normal,
        color.background.control.inputShaded,
        color.border.control.shaded,
      ),
      (
        TagDropdownLookState.disabled,
        color.background.control.inputDisabled,
        color.border.control.shaded,
      ),
      (
        TagDropdownLookState.hovered,
        color.background.control.inputShaded,
        color.border.defaults.hover,
      ),
      (
        TagDropdownLookState.focused,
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

    for (final (state, ink) in [
      (TagDropdownLookState.normal, color.text.defaults.secondary),
      (TagDropdownLookState.disabled, color.text.defaults.tertiary),
    ]) {
      testWidgets('text: the placeholder of a ${state.name} field reads in '
          'its own ink', (tester) async {
        final look = await _resolve(tester, state: state);

        expect(look.placeholderStyle.color, ink);
      });
    }

    for (final (size, padding, gap, text, spinnerEnd, requiredEnd, end, itemGap)
        in [
          (
            WidgetSize.large,
            12.0,
            8.0,
            StratumTextStyle.body.s16.regular,
            8.0,
            8.0,
            8.0,
            12.0,
          ),
          (
            WidgetSize.medium,
            8.0,
            6.0,
            StratumTextStyle.body.s14.regular,
            4.0,
            8.0,
            6.0,
            10.0,
          ),
          (
            WidgetSize.small,
            8.0,
            6.0,
            StratumTextStyle.body.s12.regular,
            2.0,
            8.0,
            2.0,
            8.0,
          ),
        ]) {
      testWidgets('size: ${size.name} resolves its content padding, tag gap, '
          'radius, placeholder, parts, and end spaces', (tester) async {
        final look = await _resolve(tester, size: size);

        expect(look.contentPadding.top, padding);
        expect(look.contentPadding.bottom, padding);
        expect(look.tagGap, gap);
        expect(
          look.radius,
          BorderRadius.circular(
            size == WidgetSize.small ? _tokens.radius.sm : _tokens.radius.md,
          ),
        );
        expect(look.placeholderStyle.fontSize, text.build(_context).fontSize);
        expect(
          look.tagSize,
          size == WidgetSize.small ? WidgetSize.small : WidgetSize.medium,
        );
        expect(look.itemSize, size);
        expect(look.spinnerEndPadding, spinnerEnd);
        expect(look.requiredMarkEndPadding, requiredEnd);
        expect(look.endPadding, end);
        expect(StratumDropdownMetrics.of(size).itemGap, itemGap);
      });
    }

    testWidgets('opacity: only a disabled box fades its parts, at the '
        'disabled level', (tester) async {
      final enabled = await _resolve(tester);
      final disabled = await _resolve(
        tester,
        state: TagDropdownLookState.disabled,
      );

      expect(enabled.partOpacity, 1);
      expect(disabled.partOpacity, fakeTheme.opacity.disabled);
    });
  });

  group('StratumTagDropdown look', () {
    Widget field({
      StratumFieldStyle style = StratumFieldStyle.outline,
      WidgetSize size = WidgetSize.large,
      bool disabled = false,
      bool loading = false,
      Set<int> value = const {},
      String? error,
      StratumKeyboardShortcut? shortcut,
      bool shortcutDisabled = false,
      StratumShortcutHintVisibility visibility = .always,
      bool isRequired = true,
      String? helper,
      int maxLines = 3,
      double width = 300,
      String placeholder = 'Pick skills',
      TextDirection textDirection = TextDirection.ltr,
    }) => themedHost(
      Center(
        child: SizedBox(
          width: width,
          child: _declared(
            declared: _findShortcut(disabled: shortcutDisabled),
            visibility: visibility,
            child: StratumTagDropdown<int>(
              label: 'Skills',
              placeholder: placeholder,
              options: _options,
              style: style,
              size: size,
              disabled: disabled,
              loading: loading,
              value: value,
              errorText: error,
              shortcut: shortcut,
              isRequired: isRequired,
              helperText: helper,
              maxLines: maxLines,
            ),
          ),
        ),
      ),
      textDirection: textDirection,
    );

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

    testWidgets('fill: the shaded box draws the shaded input fill and a '
        'hover darkens its border', (tester) async {
      await tester.pumpWidget(field(style: StratumFieldStyle.shaded));
      expect(
        tester.widget<ContainerLayout>(_box).style!.backgroundColor,
        fakeTheme.color.background.control.inputShaded,
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_box));
      await tester.pumpAndSettle();

      expect(
        tester.widget<ContainerLayout>(_box).style!.border!.top.color,
        fakeTheme.color.border.defaults.hover,
      );
    });

    for (final (size, label, placeholder) in [
      (
        WidgetSize.large,
        StratumTextStyle.body.s14.semiBold,
        StratumTextStyle.body.s16.regular,
      ),
      (
        WidgetSize.medium,
        StratumTextStyle.body.s14.semiBold,
        StratumTextStyle.body.s14.regular,
      ),
      (
        WidgetSize.small,
        StratumTextStyle.body.s12.semiBold,
        StratumTextStyle.body.s12.regular,
      ),
    ]) {
      testWidgets('size: ${size.name} sets its label and placeholder type', (
        tester,
      ) async {
        await tester.pumpWidget(field(size: size));
        final context = tester.element(_subject);

        expect(_fontSize(tester, 'Skills'), label.build(context).fontSize);
        expect(
          _fontSize(tester, 'Pick skills'),
          placeholder.build(context).fontSize,
        );
      });
    }

    for (final (size, height) in [
      (WidgetSize.large, 24.0),
      (WidgetSize.medium, 24.0),
      (WidgetSize.small, 16.0),
    ]) {
      testWidgets('tags: a ${size.name} field draws $height px tags', (
        tester,
      ) async {
        await tester.pumpWidget(field(size: size, value: {0}));

        expect(tester.getSize(find.byType(StratumTag).first).height, height);
      });
    }

    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      testWidgets('caret: it takes a 24 px box at ${size.name}', (
        tester,
      ) async {
        await tester.pumpWidget(field(size: size));

        expect(
          tester.getSize(find.byType(StratumCaret)),
          const Size.square(24),
        );
      });
    }

    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      testWidgets('narrow: an empty ${size.name} field at 120 px ends a long '
          'placeholder with an ellipsis and keeps its caret in the box', (
        tester,
      ) async {
        const placeholder = 'Pick the skills you want from this long list';
        await tester.pumpWidget(
          field(size: size, width: 120, placeholder: placeholder),
        );

        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(placeholder),
        );
        expect(paragraph.didExceedMaxLines, isTrue);
        expect(
          tester.getTopRight(find.byType(StratumCaret)).dx,
          lessThanOrEqualTo(tester.getTopRight(_box).dx),
        );
      });
    }

    testWidgets('narrow: right to left, a long placeholder ends in an '
        'ellipsis and the caret stays in the box', (tester) async {
      const placeholder = 'Pick the skills you want from this long list';
      await tester.pumpWidget(
        field(
          width: 120,
          placeholder: placeholder,
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        tester
            .renderObject<RenderParagraph>(find.text(placeholder))
            .didExceedMaxLines,
        isTrue,
      );
      expect(
        tester.getTopLeft(find.byType(StratumCaret)).dx,
        greaterThanOrEqualTo(tester.getTopLeft(_box).dx),
      );
    });

    for (final (size, spinnerWidth, shortcutEnd) in [
      (WidgetSize.large, 32.0, 8.0),
      (WidgetSize.medium, 24.0, 6.0),
      (WidgetSize.small, 18.0, 4.0),
    ]) {
      testWidgets(
        'size: ${size.name} spaces the loading arc, the shortcut, and '
        'the caret by its step',
        (tester) async {
          await tester.pumpWidget(field(size: size, loading: true));
          final arc = find.byType(StratumSpinnerIndeterminate);
          final caret = find.byType(StratumCaret);
          expect(
            tester.getSize(arc).width,
            size == WidgetSize.large
                ? 24
                : StratumDropdownMetrics.of(size).spinnerSize,
          );
          expect(
            tester.getTopRight(caret).dx - tester.getTopLeft(arc).dx,
            spinnerWidth + 24,
          );

          await tester.pumpWidget(
            field(size: size, shortcut: _findShortcut(), isRequired: false),
          );
          expect(
            tester.getTopLeft(caret).dx -
                tester.getTopRight(find.byType(StratumShortcutGroup)).dx,
            closeTo(shortcutEnd, 0.5),
          );
        },
      );
    }

    for (final (name, variant, first) in [
      ('macOS', _macOS, const StratumKey.command()),
      ('Windows', _windows, const StratumKey.control()),
    ]) {
      testWidgets('shortcut: the caps resolved for $name show before the '
          'caret while no tag shows', (tester) async {
        await tester.pumpWidget(field(shortcut: _findShortcut()));

        final caps = find.byType(StratumShortcutGroup);
        expect(tester.widget<StratumShortcutGroup>(caps).keys, [
          first,
          const StratumKey.character('K'),
        ]);
        expect(
          tester.getTopRight(caps).dx,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(StratumCaret)).dx),
        );
      }, variant: variant);
    }

    testWidgets('shortcut: the caps hide once a tag shows, or while '
        'loading', (tester) async {
      await tester.pumpWidget(
        field(shortcut: _findShortcut(), value: const {0}),
      );
      expect(find.byType(StratumShortcutGroup), findsNothing);

      await tester.pumpWidget(field(shortcut: _findShortcut(), loading: true));
      expect(find.byType(StratumShortcutGroup), findsNothing);
    }, variant: _macOS);

    testWidgets('shortcut: caps hidden by the hint visibility draw nothing '
        'and take no space', (tester) async {
      await tester.pumpWidget(field(isRequired: false));
      final bare = tester.getTopLeft(find.byType(StratumCaret)).dx;

      await tester.pumpWidget(
        field(shortcut: _findShortcut(), visibility: .never, isRequired: false),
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

    testWidgets('shortcut: a disabled field draws the caps in the disabled '
        'look', (tester) async {
      await tester.pumpWidget(field(shortcut: _findShortcut(), disabled: true));

      expect(
        StratumDisabled.fadesOf(
          tester.element(find.byType(StratumShortcutGroup)),
        ),
        isTrue,
      );
    }, variant: _macOS);

    testWidgets('required: the mark sits 8 px before the caret at every '
        'size', (tester) async {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        await tester.pumpWidget(field(size: size));

        expect(
          tester.getTopLeft(find.byType(StratumCaret)).dx -
              tester.getTopRight(find.text('✱')).dx,
          closeTo(8, 0.5),
        );
      }
    });

    testWidgets('tags: the tags of a large field sit 8 px apart', (
      tester,
    ) async {
      await tester.pumpWidget(field(value: const {0, 1}, maxLines: 1));
      final tags = find.byType(StratumTag);

      expect(
        tester.getTopLeft(tags.at(1)).dx - tester.getTopRight(tags.at(0)).dx,
        8.0,
      );
    });

    testWidgets('disabled: the label, helper, tag, caret, and loading arc '
        'fade to their levels', (tester) async {
      await tester.pumpWidget(
        field(disabled: true, value: const {0}, helper: 'Pick some'),
      );

      expect(_fadeAbove(tester, find.text('Skills')), 0.4);
      expect(_fadeAbove(tester, find.text('Pick some')), 0.7);
      expect(
        _fadeAbove(tester, find.byType(StratumTag)),
        fakeTheme.opacity.disabled,
      );
      expect(
        _fadeAbove(tester, find.byType(StratumCaret)),
        fakeTheme.opacity.disabled,
      );

      await tester.pumpWidget(field(disabled: true, loading: true));
      expect(
        _fadeAbove(tester, find.byType(StratumSpinnerIndeterminate)),
        fakeTheme.opacity.disabled,
      );
    });

    testWidgets('disabled: the required mark reads in the tertiary ink', (
      tester,
    ) async {
      await tester.pumpWidget(field(disabled: true));

      expect(
        tester.widget<Text>(find.text('✱')).style!.color,
        fakeTheme.color.text.defaults.tertiary,
      );
    });

    testWidgets('status: a message reads in its status color at the small '
        'text step', (tester) async {
      await tester.pumpWidget(field(error: 'Pick one'));
      final style = tester.widget<Text>(find.text('Pick one')).style!;

      expect(style.color, fakeTheme.color.text.color.negative);
      expect(
        style.fontSize,
        StratumTextStyle.body.s12.regular
            .build(tester.element(_subject))
            .fontSize,
      );
    });
  });
}
