import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_plate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/link/linkified_text.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'media_ground_knobs.dart';

part 'media_ground.stories.g.dart';
part 'media_ground.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => MediaGround(
  media: Image.asset('assets/sample_ocean.png', width: 320, height: 240),
  child: const Align(
    alignment: AlignmentDirectional.bottomStart,
    child: MediaPlate(child: Text('Morning sea')),
  ),
);

final _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Wrap a picture when a button or a text of yours lies on it.',
    'Put text on a picture in a MediaPlate.',
  ],
  donts: [
    'Name a color for text in a plate; it takes the one that reads.',
    'Wrap a Stratum box with an opaque fill in MediaGroundEnd; it ends the '
        'ground on its own.',
  ],
  accessibility: [
    'The ground and the plate add no screen reader node.',
    'A change of look jumps when motion is reduced.',
  ],
);

const meta = Meta(MediaGround.new, argsType: MediaGroundKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Media ground',
  path: CatalogSection.foundation.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
MediaGroundKnobsArgs _knobs() => MediaGroundKnobsArgs(
  media: requiredPresetKnob('media', mediaPresets),
  child: requiredPresetKnob('child', childPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
MediaGroundKnobsArgs _fixedKnobs() => MediaGroundKnobsArgs.fixed(
  media: mediaPresets.first,
  child: childPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
MediaGround _frameChild(BuildContext context, MediaGroundKnobsArgs args) =>
    const MediaGround(media: BrightPhoto(), child: SizedBox.shrink());

/// The pictures the Variants story shows: every still one.
final _stillPictures = [
  for (final picture in mediaPresets)
    if (picture.name != 'animated') picture,
];

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final mode in [ThemeMode.light, ThemeMode.dark])
      VariantSection(
        title: mode.name,
        cells: [
          for (final picture in _stillPictures)
            VariantCell(
              caption: picture.name,
              child: GivenThemeMode(
                mode: mode,
                child: Builder(
                  builder: (context) => GroundFrame(
                    picture: picture,
                    ground: MediaGround(
                      media: picture.valueOf(context),
                      child: firstThreePreset.valueOf(context),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
  ],
);

/// The ground the Accessibility scenarios draw: a close button, a button row,
/// and a caption on a bright photo.
Widget _scene(BuildContext context) => MediaGround(
  media: const BrightPhoto(),
  child: firstThreePreset.valueOf(context),
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => playgroundSetup(
    context,
    GroundFrame(picture: args.media, ground: child),
    args,
  ),
  builder: (context, args) => MediaGround(
    media: args.media.valueOf(context),
    child: args.child.valueOf(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _scene),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _travelScenario = 'Travel: photo card with a close button';
const _socialScenario = 'Social: gallery tile with a caption';
const _musicScenario = 'Music: cover with an icon row';
const _newsScenario = 'News: photo caption with links';

const _removeLabel = SampleText(th: 'ลบออกจากรายการ', en: 'Remove from list');
const _tripName = SampleText(th: 'เกาะกูด 3 วัน', en: 'Koh Kood, 3 days');
const _tileCaption = SampleText(
  th: 'พระอาทิตย์ตกที่หัวหิน',
  en: 'Sunset at Hua Hin',
);
const _storyCaption = SampleText(
  th: 'อ่าน[เรื่องนี้](https://example.com/coast)',
  en: 'Read [the story](https://example.com/coast).',
);
const _mapLabel = SampleText(th: 'แผนที่', en: 'Map');
const _playLabel = SampleText(th: 'เล่นเพลง', en: 'Play');
const _likeLabel = SampleText(th: 'ถูกใจ', en: 'Like');
const _shareLabel = SampleText(th: 'แชร์', en: 'Share');

/// The buttons only show their look, so a press does nothing.
void _ignorePress() {}

void _ignoreLink(Uri _) {}

/// A scene's ground at the top of the story.
Widget _sceneGround(Widget media, Widget child) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: MediaGround(media: media, child: child),
);

Widget _travelScene(BuildContext context) => _sceneGround(
  const BrightPhoto(),
  StackLayout(
    fit: StackFit.expand,
    children: [
      Align(
        alignment: AlignmentDirectional.topEnd,
        child: ContainerLayout(
          style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
          child: StratumCloseButton(
            semanticLabel: _removeLabel.of(context),
            showLeadingSpace: false,
            onPressed: _ignorePress,
          ),
        ),
      ),
      const PlateAtBottom(caption: _tripName),
    ],
  ),
);

Widget _socialScene(BuildContext context) =>
    _sceneGround(const DarkPhoto(), const PlateAtBottom(caption: _tileCaption));

Widget _musicScene(BuildContext context) => _sceneGround(
  const DarkPhoto(),
  Align(
    alignment: AlignmentDirectional.bottomCenter,
    child: ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
      child: WrapLayout(
        gap: context.theme.space.md,
        children: [
          for (final (icon, label) in [
            (PhosphorIconsRegular.play, _playLabel),
            (PhosphorIconsRegular.heart, _likeLabel),
            (PhosphorIconsRegular.shareNetwork, _shareLabel),
          ])
            StratumIconButton(
              icon: icon,
              semanticLabel: label.of(context),
              style: StratumButtonStyle.ghost,
              onPressed: _ignorePress,
            ),
        ],
      ),
    ),
  ),
);

Widget _newsScene(BuildContext context) => _sceneGround(
  const DarkPhoto(),
  Align(
    alignment: AlignmentDirectional.bottomStart,
    child: ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)),
      child: MediaPlate(
        // Side by side, so both fit the picture at large text.
        child: WrapLayout(
          gap: context.theme.space.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LinkifiedText(
              text: _storyCaption.of(context),
              onLinkPressed: _ignoreLink,
            ),
            StratumLinkText(
              text: _mapLabel.of(context),
              isExternal: true,
              onPressed: _ignorePress,
            ),
          ],
        ),
      ),
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _travelScenario, scene: _travelScene),
    ExampleScenario(name: _socialScenario, scene: _socialScene),
    ExampleScenario(name: _musicScenario, scene: _musicScene),
    ExampleScenario(name: _newsScenario, scene: _newsScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
