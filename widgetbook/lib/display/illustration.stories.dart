import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/docs/catalog_docs.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../shell/catalog_section.dart';
import 'illustration_knobs.dart';

part 'illustration.stories.g.dart';

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=957-21317',
  ),
  usage: '''
StratumIllustration(
  StratumIllustrationName.pageNotFound,
  width: 240,
  semanticLabel: 'Page not found',
)''',
  dos: [
    'Name each file under `illustrations.files` in the theme; the widget '
        'draws nothing for a name the theme lacks.',
    'Give the art a `semanticLabel` when it carries meaning a screen reader '
        'user needs.',
    'Paint one-file art in the three key colors so it follows the theme; '
        'give a light and dark pair for art that keeps its own colors.',
  ],
  donts: [
    'Put third-party art in a public repository.',
    'Set a height beside a width unless the art should fit that box.',
  ],
  accessibility: [
    'Art with a label reads as an image with that label; art without one is '
        'skipped by a screen reader.',
    'The art keeps its width at 200% text scale.',
    'One-file art paints in the theme roles, so its contrast follows the '
        'theme.',
  ],
);

const meta = Meta(StratumIllustration.new, argsType: IllustrationKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Illustration',
  path: CatalogSection.display.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The width every Variants and example frame draws at, in px.
const _variantWidth = 200.0;

const _emptyStateText = SampleText(
  th: 'ยังไม่มีรายการ',
  en: 'Nothing here yet',
);

/// A fresh set of knobs: one per constructor param other than `height`, in
/// constructor order.
IllustrationKnobsArgs _knobs() => IllustrationKnobsArgs(
  name: requiredPresetKnob('name', illustrationNamePresets),
  width: presetKnob('width', illustrationWidthPresets),
  semanticLabel: presetKnob('semanticLabel', illustrationLabelPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
IllustrationKnobsArgs _fixedKnobs() => IllustrationKnobsArgs.fixed(
  name: illustrationNamePresets.first,
  width: illustrationWidthPresets.first,
  semanticLabel: illustrationLabelPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumIllustration _frameChild(
  BuildContext context,
  IllustrationKnobsArgs args,
) => const StratumIllustration(IllustrationPlaceholders.flat);

/// The labelled placeholder of each kind: flat, multi-color, and a light and
/// dark pair that follows the toolbar's theme mode.
Widget _variantsGrid() => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: 16,
  children: [
    for (final (label, name) in [
      ('flat', IllustrationPlaceholders.flat),
      ('multi-color', IllustrationPlaceholders.multiColor),
      ('pair, light and dark by the theme mode', IllustrationPlaceholders.pair),
    ])
      ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: 4,
        children: [
          Text(label),
          StratumIllustration(name, width: _variantWidth),
        ],
      ),
  ],
);

/// One labelled multi-color placeholder, at the art's own size.
Widget _labelled(BuildContext context) => StratumIllustration(
  IllustrationPlaceholders.multiColor,
  semanticLabel: illustrationLabel.of(context),
);

/// The story at the top start, so the width knob sets the art's width: the
/// page gives its story tight constraints, which override a width.
Widget _atTopStart(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => Align(
  alignment: AlignmentDirectional.topStart,
  child: Story.defaultSetup(context, child, args),
);

final $Playground = _Story(
  args: _knobs(),
  setup: _atTopStart,
  builder: (context, args) => StratumIllustration(
    args.name.valueOf(context),
    width: args.width.build(context),
    semanticLabel: args.semanticLabel.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Responsive = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => responsiveFrames(_labelled),
);

final $Accessibility = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => accessibilityFrames(build: _labelled),
);

final $ExampleEmptyState = _Story(
  name: StoryNames.example('empty state'),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => Builder(
    builder: (context) => ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: 8,
      children: [
        const StratumIllustration(
          IllustrationPlaceholders.flat,
          width: _variantWidth,
        ),
        Text(_emptyStateText.of(context)),
      ],
    ),
  ),
);
