import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/reorder_handle.stories.dart'
    as handle;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/reorderable_list_view_layout.stories.dart'
    as list;
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[list.ReorderableListViewLayoutComponent];

const _insertKey = ValueKey('reorder insert item');
const _removeKey = ValueKey('reorder remove item');

Future<void> _open(WidgetTester tester, Map<String, String> knobs) =>
    openStory<ReorderableListViewLayout>(
      tester,
      '${CatalogFolder.layoutPrimitives}/ReorderableListViewLayout/'
      '${StoryNames.playground}',
      catalog: _catalog,
      knobs: knobs,
      toolbar: {
        'viewport': {'name': WindowSize.desktop.name},
      },
    );

ReorderableListViewLayout _layout(WidgetTester tester) => tester
    .widget<ReorderableListViewLayout>(find.byType(ReorderableListViewLayout));

void main() {
  for (final (page, args) in [
    ('the list page', list.$Playground.args.list),
    ('the handle page', handle.$Playground.args.list),
  ]) {
    test('every preset knob of $page offers more than one value', () {
      final presets = [for (final arg in args) ?arg].whereType<PresetArgBase>();

      expect(presets, isNotEmpty);
      for (final arg in presets) {
        expect(arg.values.length, greaterThan(1), reason: arg.name);
      }
    });
  }

  group('the list Playground', () {
    for (final (knob, value, matches)
        in <(String, String, bool Function(ReorderableListViewLayout))>[
          ('controller', 'Start at item 2', (l) => l.controller != null),
          (
            'itemsController',
            'Insert and remove',
            (l) => l.itemsController != null,
          ),
          (
            'itemTransitionBuilder',
            'Fade',
            (l) => l.itemTransitionBuilder != null,
          ),
          (
            'itemTransitionBuilder',
            'Size',
            (l) => l.itemTransitionBuilder != null,
          ),
          (
            'dragStyle',
            'Lifted',
            (l) =>
                (l.dragStyle?.dropShadow?.isNotEmpty ?? false) &&
                l.dragStyle?.padding == EdgeInsets.zero,
          ),
          ('dragStyle', 'Outlined', (l) => l.dragStyle?.border != null),
          (
            'findChildIndexCallback',
            'By key',
            (l) => l.findChildIndexCallback != null,
          ),
        ]) {
      testWidgets('the $knob knob picks $value and the list gets it', (
        tester,
      ) async {
        await _open(tester, {knob: value});

        expect(tester.takeException(), isNull);
        expect(matches(_layout(tester)), isTrue);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('the dragStyle knob picks Card and lifts it on the surface '
        'fill with the card padding', (tester) async {
      await _open(tester, {'dragStyle': 'Card'});

      final style = _layout(tester).dragStyle;
      final theme = tester
          .element(find.byType(ReorderableListViewLayout))
          .theme;
      expect(style?.backgroundColor, theme.color.background.control.popover);
      expect(style?.padding, EdgeInsets.all(theme.space.md));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the itemBuilder knob offers rows with a second line', (
      tester,
    ) async {
      await _open(tester, {'itemBuilder': 'Two-line rows'});

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('item 1')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('item 1')),
          matching: find.byType(Text),
        ),
        findsNWidgets(2),
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the findChildIndexCallback follows an item the list moved', (
      tester,
    ) async {
      await _open(tester, {'findChildIndexCallback': 'By key'});

      final find = _layout(tester).findChildIndexCallback!;
      expect(find(const ValueKey('item 3')), 2);
      expect(find(const ValueKey('item 9')), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the items controller buttons insert and remove an item', (
      tester,
    ) async {
      await _open(tester, {'itemsController': 'Insert and remove'});
      expect(find.byKey(const ValueKey('item 4')), findsNothing);

      await tester.tap(find.byKey(_insertKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('item 4')), findsOneWidget);
      expect(_layout(tester).itemCount, 4);

      await tester.tap(find.byKey(_removeKey));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('item 4')), findsNothing);
      expect(_layout(tester).itemCount, 3);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('no insert or remove button shows without an items '
        'controller', (tester) async {
      await _open(tester, {});

      expect(find.byKey(_insertKey), findsNothing);
      expect(find.byKey(_removeKey), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
