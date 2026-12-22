import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/select_tooltip.stories.dart'
    as select_tooltip;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

const _story = '${CatalogFolder.tooltip}/Select tooltip/${StoryNames.example}';
const _fieldScenario = 'Notes - long-press a word in a field';
const _areaScenario = 'Docs - right-click on a selection';

/// Every Example scene that draws read-only text beside or in place of a
/// select tooltip.
const _textScenarios = [
  'Reader - a selection near the top of the screen',
  'Chat - long-press in an empty field with text to paste',
  'Article - a selection in read-only text',
  'Docs - right-click on a selection',
  'Translator - an app action on a narrow screen',
];

final _catalog = [select_tooltip.StratumSelectTooltipComponent];

/// Drags a mouse from the left edge of [target] to its right edge, as a person
/// selects text with a pressed primary button.
Future<void> _mouseDragAcross(WidgetTester tester, Finder target) async {
  final rect = tester.getRect(target);
  final gesture = await tester.startGesture(
    Offset(rect.left + 1, rect.center.dy),
    kind: PointerDeviceKind.mouse,
  );
  addTearDown(gesture.removePointer);
  await tester.pump();
  for (var step = 1; step <= 10; step++) {
    await gesture.moveTo(
      Offset(rect.left + (rect.width - 2) * step / 10, rect.center.dy),
    );
    await tester.pump();
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a mouse drag selects text in the field scene and paints its '
      'highlight', (tester) async {
    await openScenario<EditableText>(
      tester,
      _story,
      _fieldScenario,
      catalog: _catalog,
    );
    final field = find.descendant(
      of: find.byKey(exampleSceneKey),
      matching: find.byType(EditableText),
    );

    await _mouseDragAcross(tester, field);

    final editable = tester.state<EditableTextState>(field).renderEditable;
    final selection = editable.selection;
    expect(selection?.isCollapsed, isFalse, reason: 'selection: $selection');
    final highlight = editable.selectionColor;
    expect(highlight, isNotNull, reason: 'no selection highlight paints');
    expect(highlight!.a, greaterThan(0), reason: 'a clear highlight');
  }, variant: TargetPlatformVariant.desktop());

  for (final scenario in _textScenarios) {
    testWidgets('a mouse drag selects the read-only text of the scene: '
        '$scenario', (tester) async {
      await openScenario<RichText>(tester, _story, scenario, catalog: _catalog);
      final text = find
          .descendant(
            of: find.byKey(exampleSceneKey),
            matching: find.byElementPredicate(
              (element) =>
                  element.widget is RichText &&
                  element
                          .findAncestorWidgetOfExactType<
                            StratumSelectTooltip
                          >() ==
                      null,
            ),
          )
          .first;

      await _mouseDragAcross(tester, text);

      final paragraph = tester.renderObject<RenderParagraph>(text);
      expect(
        paragraph.selections.any((selection) => !selection.isCollapsed),
        isTrue,
        reason: 'selections: ${paragraph.selections}',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  for (final (scenario, Type selectable) in [
    (_fieldScenario, EditableText),
    (_areaScenario, SelectableRegion),
  ]) {
    testWidgets('a right-click on a mouse selection opens the list of '
        'actions: $scenario', (tester) async {
      await openScenario<RichText>(tester, _story, scenario, catalog: _catalog);
      final text = find.descendant(
        of: find.byKey(exampleSceneKey),
        matching: find.byType(selectable),
      );
      await _mouseDragAcross(tester, text);

      await tester.tapAt(
        tester.getCenter(text),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumSelectTooltip), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
