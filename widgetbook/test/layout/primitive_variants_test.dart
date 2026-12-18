import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/flex_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MainAxisSize;
import 'package:stratum_ui_widgetbook/components.g.dart' show components;
import 'package:stratum_ui_widgetbook/kit/slot_preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

/// One section a Variants story owes: a Playground knob of enum or bool kind,
/// and the values its cells caption.
typedef _Expected = ({String title, List<String> captions});

/// The sections the Playground knobs of [page] call for, in constructor
/// order. A knob of [SlotPreset] picks a widget, not a value of the
/// primitive's own, so it has no section.
List<_Expected> _expectedSections(Component page) {
  final playground = page.stories.firstWhere(
    (story) => story.name == StoryNames.playground,
  );
  return [
    for (final arg in playground.args.list)
      if (arg is BoolArg || arg is NullableBoolArg)
        (title: arg!.name, captions: ['false', 'true'])
      else if (arg is SingleArg && arg is! EnumArg<SlotPreset>)
        (
          title: arg.name,
          captions: [for (final value in arg.values) (value as Enum).name],
        )
      else if (arg is NullableSingleArg && arg is! NullableEnumArg<SlotPreset>)
        (
          title: arg.name,
          captions: [for (final value in arg.values) (value as Enum).name],
        ),
  ];
}

void main() {
  final primitives = [
    for (final page in components)
      if (page.path == CatalogFolder.layoutPrimitives) page,
  ];
  final otherComponents = {
    for (final page in components)
      if (page.path != CatalogFolder.layoutPrimitives) page.name,
  }..remove('StratumSlot');

  test('the catalog has the primitive pages and other components to check', () {
    expect(primitives, hasLength(14));
    expect(otherComponents, isNotEmpty);
  });

  for (final page in primitives) {
    testWidgets('${page.name} shows one section per enum or bool knob, one '
        'captioned cell per value, of slot placeholders only', (tester) async {
      await openStory<VariantsGrid>(
        tester,
        '${page.fullPath}/${StoryNames.variants}',
        catalog: [page],
        toolbar: const {
          'viewport': {'name': 'desktop'},
        },
      );

      final sections = tester
          .widget<VariantsGrid>(find.byType(VariantsGrid))
          .sections;
      final expected = _expectedSections(page);
      expect(expected, isNotEmpty);
      expect(
        [for (final section in sections) section.title],
        [for (final section in expected) section.title],
      );
      for (var i = 0; i < sections.length; i++) {
        expect(
          [for (final cell in sections[i].cells) cell.caption],
          expected[i].captions,
          reason: sections[i].title,
        );
        for (final cell in sections[i].cells) {
          final inCell = find.byWidget(cell.child);
          expect(
            find.descendant(of: inCell, matching: find.byType(StratumSlot)),
            findsWidgets,
            reason: '${sections[i].title} ${cell.caption}',
          );
          final others = find.descendant(
            of: inCell,
            matching: find.byWidgetPredicate(
              (widget) =>
                  otherComponents.contains(widget.runtimeType.toString()),
            ),
          );
          expect(others, findsNothing, reason: sections[i].title);
        }
        if (sections[i].title == 'mainAxisSize') {
          double areaOf(String caption) {
            final cell = sections[i].cells.firstWhere(
              (cell) => cell.caption == caption,
            );
            final flex = find
                .descendant(
                  of: find.byWidget(cell.child),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is ColumnLayout ||
                        widget is RowLayout ||
                        widget is FlexLayout,
                  ),
                )
                .first;
            final size = tester.getSize(flex);
            return size.width * size.height;
          }

          expect(
            areaOf(MainAxisSize.min.name),
            lessThan(areaOf(MainAxisSize.max.name)),
            reason: '${page.name} mainAxisSize: min hugs its slots',
          );
        }
      }
    });
  }
}
