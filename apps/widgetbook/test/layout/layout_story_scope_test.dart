import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/custom_scroll_view_layout.stories.dart'
    as custom;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/grid_view_layout.stories.dart'
    as grid;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/list_view_layout.stories.dart'
    as list;
import 'package:stratum_ui_widgetbook/layout/page_layout.stories.dart' as page;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/page_view_layout.stories.dart'
    as page_view;
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/split_layout.stories.dart'
    as split;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

/// One Playground whose controller preset the story must own: where it opens,
/// the preset to pick, a knob to change beside it, and the controller the
/// built layout holds.
class _ControllerPage<T extends Widget> {
  const _ControllerPage({
    required this.name,
    required this.component,
    required this.preset,
    required this.knob,
    required this.value,
    required this.controllerOf,
  });

  final String name;
  final Component component;
  final String preset;
  final String knob;
  final String value;
  final ChangeNotifier? Function(T layout) controllerOf;

  String get path => '${component.path}/$name/Playground';

  Future<void> open(WidgetTester tester) => openStory<T>(
    tester,
    path,
    catalog: [component],
    knobs: {'controller': preset},
    toolbar: {
      'viewport': {'name': WindowSize.desktop.name},
    },
  );

  ChangeNotifier controller(WidgetTester tester) =>
      controllerOf(tester.widget<T>(find.byType(T)))!;

  /// Changes [knob] to [value] through the toolbar state, as the knob panel
  /// does.
  Future<void> change(WidgetTester tester) async {
    WidgetbookState.of(
      tester.element(find.byType(T)),
    ).updateQueryField(groupName: knob, fieldName: 'value', fieldValue: value);
    await tester.pump();
  }
}

final _pages = <_ControllerPage<Widget>>[
  _ControllerPage<ListViewLayout>(
    name: 'ListViewLayout',
    component: list.ListViewLayoutComponent,
    preset: 'Start at item 2',
    knob: 'reverse',
    value: 'true',
    controllerOf: (layout) => layout.controller,
  ),
  _ControllerPage<GridViewLayout>(
    name: 'GridViewLayout',
    component: grid.GridViewLayoutComponent,
    preset: 'Start at item 2',
    knob: 'reverse',
    value: 'true',
    controllerOf: (layout) => layout.controller,
  ),
  _ControllerPage<CustomScrollViewLayout>(
    name: 'CustomScrollViewLayout',
    component: custom.CustomScrollViewLayoutComponent,
    preset: 'Start at item 2',
    knob: 'reverse',
    value: 'true',
    controllerOf: (layout) => layout.controller,
  ),
  _ControllerPage<PageViewLayout>(
    name: 'PageViewLayout',
    component: page_view.PageViewLayoutComponent,
    preset: 'Start at page 2',
    knob: 'reverse',
    value: 'true',
    controllerOf: (layout) => layout.controller,
  ),
  _ControllerPage<SplitLayout>(
    name: 'SplitLayout',
    component: split.SplitLayoutComponent,
    preset: 'Start pane 30%',
    knob: 'dividerLabel',
    value: 'Label',
    controllerOf: (layout) => layout.controller,
  ),
  _ControllerPage<PageLayout>(
    name: 'PageLayout',
    component: page.PageLayoutComponent,
    preset: 'Story controller',
    knob: 'rightAsOverlay',
    value: 'true',
    controllerOf: (layout) => layout.controller,
  ),
];

void main() {
  for (final page in _pages) {
    testWidgets('the ${page.name} controller preset keeps one '
        'controller across a knob change', (tester) async {
      await page.open(tester);
      final before = page.controller(tester);

      await page.change(tester);

      expect(page.controller(tester), same(before));
    });

    testWidgets('the ${page.name} controller preset disposes '
        'its controller with the story', (tester) async {
      await page.open(tester);
      final controller = page.controller(tester);

      await tester.pumpWidget(const SizedBox.shrink());

      expect(() => controller.addListener(() {}), throwsFlutterError);
    });
  }

  testWidgets('a knob change keeps the divider position the '
      'EndUser dragged the SplitLayout to', (tester) async {
    final split = _pages.firstWhere((page) => page.name == 'SplitLayout');
    await split.open(tester);
    final controller = split.controller(tester) as SplitLayoutController;
    expect(controller.fractions, [0.3, 0.7]);
    controller.fractions = const [0.5, 0.5];
    await tester.pump();

    await split.change(tester);

    expect((split.controller(tester) as SplitLayoutController).fractions, [
      0.5,
      0.5,
    ]);
  });

  testWidgets('the SplitLayout preset refits its fractions '
      'when the pane count changes', (tester) async {
    final split = _pages.firstWhere((page) => page.name == 'SplitLayout');
    await split.open(tester);
    final controller = split.controller(tester) as SplitLayoutController;
    controller.fractions = const [0.5, 0.5];
    await tester.pump();

    WidgetbookState.of(
      tester.element(find.byType(SplitLayout)),
    ).updateQueryField(groupName: 'panes', fieldName: 'value', fieldValue: '3');
    await tester.pump();

    final refit =
        (split.controller(tester) as SplitLayoutController).fractions!;
    expect(refit.length, 3);
    expect(refit.first, 0.3);
  });

  for (final setting in const ['Global', 'Catalog id']) {
    testWidgets('the SplitLayout setting preset '
        '"$setting" opens under the story settings', (tester) async {
      await openStory<SplitLayout>(
        tester,
        '${CatalogFolder.layoutPrimitives}/SplitLayout/Playground',
        catalog: [split.SplitLayoutComponent],
        knobs: {'setting': setting},
        toolbar: {
          'viewport': {'name': WindowSize.desktop.name},
        },
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SplitLayout), findsOneWidget);
    });
  }
}
