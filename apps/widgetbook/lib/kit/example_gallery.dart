import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'example_scenario.dart';
import 'story_set.dart';

/// One Figma example of a gallery: the caption under it, and its drawing.
typedef GalleryExample = ({String caption, WidgetBuilder build});

/// The name of the one scenario a gallery page's Example story holds; a
/// single web path segment, so it needs no `:` or `/`.
const figmaExamplesScenarioName = 'Figma examples';

/// The name of the one scenario that draws a page's real uses together; a
/// single web path segment, as [figmaExamplesScenarioName] is.
const realUsesScenarioName = 'Real uses';

/// The recipe of an example caption.
final _captionStyle = StratumTextStyle.body.s12.colorTertiary;

/// The gap between an example and its caption.
const _captionGap = 4.0;

/// The gap between examples.
const _exampleGap = 24.0;

/// The one Example scenario of a page whose Figma page draws an Examples
/// frame.
///
/// Asserts there is at least one example, every caption is non-empty, and no
/// two captions repeat.
class ExampleGalleryScenario<
  TWidget extends Widget,
  TArgs extends StoryArgs<TWidget>
>
    extends ExampleScenario<TWidget, TArgs> {
  ExampleGalleryScenario({required this.examples, this.scrollsSideways = true})
    : assert(examples.isNotEmpty),
      assert(examples.every((example) => example.caption.isNotEmpty)),
      assert(
        examples.map((example) => example.caption).toSet().length ==
            examples.length,
      ),
      super(
        name: figmaExamplesScenarioName,
        scene: (context) => ExampleGallery(
          examples: examples,
          scrollsSideways: scrollsSideways,
        ),
      );

  /// The Figma examples, in Figma order.
  final List<GalleryExample> examples;

  /// Passed to [ExampleGallery.scrollsSideways].
  final bool scrollsSideways;
}

/// Lays out [examples] in list order, each with its caption under it.
///
/// An example wider than the window scrolls sideways inside its own row,
/// unless [scrollsSideways] is false.
class ExampleGallery extends StatelessWidget {
  const ExampleGallery({
    super.key,
    required this.examples,
    this.scrollsSideways = true,
  });

  final List<GalleryExample> examples;

  /// Whether each example sits in a sideways scroll view; false gives it the
  /// window's width as its maximum, for one that scrolls itself.
  final bool scrollsSideways;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: _exampleGap,
    children: [
      for (final example in examples)
        _Example(example: example, scrollsSideways: scrollsSideways),
    ],
  );
}

class _Example extends StatelessWidget {
  const _Example({required this.example, required this.scrollsSideways});

  final GalleryExample example;
  final bool scrollsSideways;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: _captionGap,
    children: [
      if (scrollsSideways)
        RowLayout(
          scroll: const Scroll(),
          children: [Builder(builder: example.build)],
        )
      else
        Builder(builder: example.build),
      Text(example.caption, style: _captionStyle.build(context)),
    ],
  );
}

/// Whether [component]'s Example story holds exactly one
/// [ExampleGalleryScenario].
bool isGalleryPage(Component component) => component.stories.any(
  (story) =>
      story.name == StoryNames.example &&
      story.scenarios.length == 1 &&
      story.scenarios.single is ExampleGalleryScenario,
);
