import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/button.stories.dart';
import 'package:stratum_ui_widgetbook/control/menu_item.stories.dart';
import 'package:stratum_ui_widgetbook/form/dropdown.stories.dart';
import 'package:stratum_ui_widgetbook/form/icon_dropdown.stories.dart';
import 'package:stratum_ui_widgetbook/form/tag_input.stories.dart';
import 'package:stratum_ui_widgetbook/form/text_dropdown.stories.dart';
import 'package:stratum_ui_widgetbook/form/text_input.stories.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip_container.stories.dart';

import '../support/open_catalog_path.dart';
import '../support/press_shortcut.dart';

const _keyboardScene =
    '${StoryNames.accessibility}/${StoryNames.keyboardAndFocus}';

void main() {
  for (final (page, story, key, withShift, report) in [
    (
      StratumButtonComponent,
      StoryNames.variants,
      LogicalKeyboardKey.keyS,
      false,
      'save shortcut called',
    ),
    (
      MenuItemRowComponent,
      StoryNames.variants,
      LogicalKeyboardKey.keyS,
      true,
      'sample shortcut called',
    ),
    (
      MenuItemRowComponent,
      _keyboardScene,
      LogicalKeyboardKey.keyC,
      false,
      'copy shortcut called',
    ),
    (
      StratumSimpleTooltipComponent,
      StoryNames.variants,
      LogicalKeyboardKey.keyB,
      false,
      'bold shortcut called',
    ),
    (
      StratumSimpleTooltipComponent,
      _keyboardScene,
      LogicalKeyboardKey.keyB,
      false,
      'bold shortcut called',
    ),
    (
      StratumSimpleTooltipContainerComponent,
      StoryNames.variants,
      LogicalKeyboardKey.keyB,
      false,
      'bold shortcut called',
    ),
    (
      StratumRichTooltipComponent,
      StoryNames.variants,
      LogicalKeyboardKey.keyK,
      false,
      'share shortcut called',
    ),
  ]) {
    testWidgets('${page.name} $story reports the keys it shows', (
      tester,
    ) async {
      await openCatalogPath(tester, '${page.fullPath}/$story', catalog: [page]);
      expect(find.text(report), findsNothing);

      await pressShortcut(tester, key, withShift: withShift);

      expect(find.text(report).hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (page, story, field) in [
    (StratumDropdownComponent, StoryNames.variants, StratumDropdown<String>),
    (
      StratumTextDropdownComponent,
      StoryNames.variants,
      StratumTextDropdown<String>,
    ),
    (
      StratumIconDropdownComponent,
      StoryNames.variants,
      StratumIconDropdown<String>,
    ),
    (StratumTextInputComponent, StoryNames.variants, StratumTextInput),
    (StratumTagInputComponent, StoryNames.variants, StratumTagInput),
    (
      StratumTagInputComponent,
      '${StoryNames.example}/$realUsesScenarioName',
      StratumTagInput,
    ),
  ]) {
    testWidgets('${page.name} $story moves the focus to a field by the keys '
        'it shows', (tester) async {
      await openCatalogPath(tester, '${page.fullPath}/$story', catalog: [page]);
      bool isFieldFocused() {
        final focused = FocusManager.instance.primaryFocus?.context;
        var isInField = false;
        focused?.visitAncestorElements((ancestor) {
          isInField = ancestor.widget.runtimeType == field;
          return !isInField;
        });
        return isInField;
      }

      expect(isFieldFocused(), isFalse);

      await pressShortcut(tester, LogicalKeyboardKey.keyK);

      expect(isFieldFocused(), isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the Button Variants page answers the keys it shows', (
    tester,
  ) async {
    await openCatalogPath(
      tester,
      '${StratumButtonComponent.fullPath}/${StoryNames.variants}',
      catalog: [StratumButtonComponent],
    );
    // The page also draws buttons forced to the pressed state, so only the
    // buttons with a shortcut are probed.
    final surfaces = find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is StratumButton && widget.shortcut != null,
      ),
      matching: find.byType(StratumInkWell),
    );
    List<bool> pressed() => [
      for (final surface in tester.widgetList<StratumInkWell>(surfaces))
        surface.statesController!.value.contains(WidgetState.pressed),
    ];
    expect(pressed(), isNotEmpty);
    expect(pressed(), everyElement(isFalse));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(pressed(), everyElement(isTrue));

    await tester.pump(const Duration(milliseconds: 100));
    expect(pressed(), everyElement(isFalse));
    await tester.pumpWidget(const SizedBox());
  });
}
