import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../kit/example_scenario.dart';
import '../../kit/story_set.dart';
import '../../kit/style_presets.dart';

/// The `Do` every Layout primitives page adds for its recipes: the drawer of
/// the `Recipe - page with a drawer` scenario hides below the tablet window
/// size.
const recipeWindowDo =
    'Pick the tablet window size or wider in the toolbar to see the drawer '
    'slot of "Recipe - page with a drawer" in the Example story.';

/// The recipes that keep the whole stage: the page with a drawer fills it.
const wholeStageRecipes = {'Recipe - page with a drawer'};

/// [recipe] on a bounded width, since the Card recipe stretches its children
/// and needs a width to stretch to, and at its own height unless it is a page.
Widget recipeFrame(Widget recipe) => Align(
  alignment: AlignmentDirectional.topStart,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    // A column gives its child no height bound, so a slot in a row stays as
    // tall as its label; a page needs the bound.
    child: recipe is PageWithDrawerRecipe
        ? recipe
        : ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [recipe],
          ),
  ),
);

/// The five recipe scenarios every Layout primitives page ends its Example
/// story with, named by [StoryNames.recipeScenarios]; those named in
/// [wholeStage] set [ExampleScenario.needsWholeStage].
List<ExampleScenario<W, A>> recipeScenarios<
  W extends Widget,
  A extends StoryArgs<W>
>({Set<String> wholeStage = const {}}) => [
  for (final (index, recipe) in const <Widget>[
    FormRowRecipe(),
    CardRecipe(),
    ListItemRecipe(),
    ToolbarRecipe(),
    PageWithDrawerRecipe(),
  ].indexed)
    ExampleScenario<W, A>(
      name: StoryNames.recipeScenarios[index],
      scene: (context) => recipeFrame(recipe),
      needsWholeStage: wholeStage.contains(StoryNames.recipeScenarios[index]),
    ),
];

/// A label beside its field, in a row of two slot placeholders.
class FormRowRecipe extends StatelessWidget {
  const FormRowRecipe({super.key});

  @override
  Widget build(BuildContext context) => RowLayout(
    gap: context.theme.space.md,
    children: const [
      Flexible(child: StratumSlot(name: 'label')),
      Flexible(child: StratumSlot(name: 'field')),
    ],
  );
}

/// A media, title, and body above a row of actions, in a Card styled box.
class CardRecipe extends StatelessWidget {
  const CardRecipe({super.key});

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: _card.build(context),
    child: ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.sm,
      children: [
        const StratumSlot(name: 'media'),
        const StratumSlot(name: 'title'),
        const StratumSlot(name: 'body'),
        RowLayout(
          gap: context.theme.space.sm,
          children: const [StratumSlot(name: 'action')],
        ),
      ],
    ),
  );

  static final _card = widgetStylePresets.firstWhere(
    (preset) => preset.name == 'Card',
  );
}

/// A leading slot, a title over a subtitle, and a trailing slot in one row.
class ListItemRecipe extends StatelessWidget {
  const ListItemRecipe({super.key});

  @override
  Widget build(BuildContext context) => RowLayout(
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: context.theme.space.md,
    children: [
      const Flexible(child: StratumSlot(name: 'leading')),
      Flexible(
        child: ColumnLayout(
          gap: context.theme.space.xs,
          children: const [
            StratumSlot(name: 'title'),
            StratumSlot(name: 'subtitle'),
          ],
        ),
      ),
      const Flexible(child: StratumSlot(name: 'trailing')),
    ],
  );
}

/// A leading slot, a title, and an actions slot in one row.
class ToolbarRecipe extends StatelessWidget {
  const ToolbarRecipe({super.key});

  @override
  Widget build(BuildContext context) => RowLayout(
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: context.theme.space.md,
    children: const [
      Flexible(child: StratumSlot(name: 'leading')),
      Flexible(child: StratumSlot(name: 'title')),
      Flexible(child: StratumSlot(name: 'actions')),
    ],
  );
}

/// A page with a header, a drawer on its start side, and a body.
///
/// Needs bounded constraints, as every [PageLayout] does.
class PageWithDrawerRecipe extends StatelessWidget {
  const PageWithDrawerRecipe({super.key});

  @override
  Widget build(BuildContext context) => const PageLayout(
    header: StratumSlot(name: 'header'),
    left: StratumSlot(name: 'drawer'),
    body: StratumSlot(name: 'body'),
  );
}
