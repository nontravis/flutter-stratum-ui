import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_initials.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show jane, removePerson;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'tag_knobs.dart';

part 'tag.stories.g.dart';
part 'tag.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumTag(label: 'Jane Cooper', onRemove: () => removePerson(jane));

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55651-40146',
  ),
  usage: _$usage,
  dos: [
    'Show the picked value as the user knows it, such as a full name like '
        '`Jane Cooper`.',
    'Remove the item from your own state in `onRemove`; the tag announces '
        '`Removed {label}` first.',
    'Move focus on after a removal, to the next tag or the field; the tag '
        'leaves that to you.',
    'Keep at least 8 px between rows of small tags, so no two close targets '
        'overlap.',
    'Set `customStyle` to an icon color that passes where the close glyph at '
        'rest falls under 3:1.',
  ],
  donts: [
    'Label a record with a status or category; the badge takes those.',
    'Show a number in a tag; the counter takes numbers.',
  ],
  accessibility: [
    'A screen reader reads the label in full; the lead is decorative and '
        'hidden.',
    'The close button reads `Remove {label}` or your `removeLabel`; it is the '
        "tag's one Tab stop, and Enter, Space, Delete, and Backspace remove.",
    'The close button offers a 24 x 24 px target on chips up to 32 px tall '
        'and at every `customHeight`.',
    'A long label wraps at 200% text scale unless `maxLines` limits it.',
  ],
);

const meta = Meta(StratumTag.new, argsType: TagKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Tag',
  path: CatalogFolder.badgesAndTags,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _jane = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');
const _longName = SampleText(
  th: 'ศาสตราจารย์ ดร. สมชาย ใจดีมาก แห่งมหาวิทยาลัยเชียงใหม่',
  en: 'Professor Jane Cooper-Whittington of the University of Edinburgh',
);
const _removeJane = SampleText(th: 'เอาสมชายออก', en: 'Remove Jane');

final _labels = <RequiredPreset<String>>[
  RequiredPreset('Person', (context) => _jane.of(context)),
  RequiredPreset('Long', (context) => _longName.of(context)),
];

final _removeLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _removeJane.of(context)),
];

final _styles = <Preset<StratumChipStyle>>[
  const Preset.none(),
  Preset(
    'Brand glyph',
    (context) =>
        StratumChipStyle(iconColor: context.theme.color.text.color.brand),
  ),
  Preset(
    'Square',
    (context) => StratumChipStyle(
      box: WidgetStyle(
        borderRadius: BorderRadius.circular(context.theme.radius.sm),
      ),
    ),
  ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
TagKnobsArgs _knobs() => TagKnobsArgs(
  label: requiredPresetKnob('label', _labels),
  lead: presetKnob('lead', tagLeadPresets),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
  ),
  customHeight: presetKnob('customHeight', tagCustomHeightPresets),
  customWidth: presetKnob('customWidth', tagCustomWidthPresets),
  removeLabel: presetKnob('removeLabel', _removeLabels),
  metrics: presetKnob('metrics', tagMetricsPresets),
  closeButtonMetrics: presetKnob(
    'closeButtonMetrics',
    tagCloseButtonMetricsPresets,
  ),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TagKnobsArgs _fixedKnobs() => TagKnobsArgs.fixed(
  label: _labels.first,
  lead: tagLeadPresets.first,
  customHeight: tagCustomHeightPresets.first,
  customWidth: tagCustomWidthPresets.first,
  removeLabel: _removeLabels.first,
  metrics: tagMetricsPresets.first,
  closeButtonMetrics: tagCloseButtonMetricsPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTag _frameChild(BuildContext context, TagKnobsArgs args) =>
    const StratumTag(label: 'Tag');

/// The tag of an Accessibility scenario: removable, so the close button shows
/// with its name, its target, and its focus ring.
Widget _removable(BuildContext context) => StratumTag(
  label: _jane.of(context),
  variant: StratumTagVariant.outline,
  onRemove: () {},
);

const _sizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The tags of one variant: each size, then the close button, the leads, and
/// the disabled look.
List<VariantSection> _variantSections(
  BuildContext context,
  StratumTagVariant variant,
) {
  final label = _jane.of(context);
  return [
    VariantSection(
      title: '${variant.name} size',
      cells: [
        for (final size in _sizes)
          VariantCell(
            caption: size.name,
            child: StratumTag(label: label, variant: variant, size: size),
          ),
      ],
    ),
    VariantSection(
      title: '${variant.name} close button',
      cells: [
        for (final size in _sizes)
          VariantCell(
            caption: size.name,
            child: StratumTag(
              label: label,
              variant: variant,
              size: size,
              onRemove: () {},
            ),
          ),
        VariantCell(
          caption: 'disabled',
          child: StratumTag(
            label: label,
            variant: variant,
            onRemove: () {},
            disabled: true,
          ),
        ),
      ],
    ),
    VariantSection(
      title: '${variant.name} glyph lead',
      cells: [
        for (final size in _sizes)
          VariantCell(
            caption: size.name,
            child: StratumTag(
              label: label,
              variant: variant,
              size: size,
              lead: const StratumIconContent.icon(PhosphorIconsRegular.star),
              onRemove: () {},
            ),
          ),
      ],
    ),
    VariantSection(
      title: '${variant.name} avatar lead',
      cells: [
        for (final size in _sizes)
          VariantCell(
            caption: size.name,
            child: StratumTag(
              label: label,
              variant: variant,
              size: size,
              lead: const StratumIconContent.circleAvatar(initials: 'JC'),
              onRemove: () {},
            ),
          ),
      ],
    ),
  ];
}

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final variant in StratumTagVariant.values)
      ..._variantSections(context, variant),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumTag(
    label: args.label.valueOf(context),
    variant: args.variant,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    lead: args.lead.build(context),
    leadStyle: args.leadStyle,
    maxLines: args.maxLines,
    onRemove: args.removable ? reportCallback(context, 'onRemove') : null,
    removeLabel: args.removeLabel.build(context),
    metrics: args.metrics.build(context),
    closeButtonMetrics: args.closeButtonMetrics.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _removable,
    gestureAlternatives: const [
      GestureAlternative(
        gesture: SampleText(
          th: 'แตะปุ่มปิดของแท็ก',
          en: "Tap the tag's close button",
        ),
        alternative: SampleText(
          th: 'กด Tab ไปที่ปุ่มปิด แล้วกด Enter, Space, Delete หรือ Backspace',
          en:
              'Tab to the close button, then press Enter, Space, Delete, or '
              'Backspace',
        ),
      ),
    ],
    states: [
      AccessibilityState(
        name: _jane,
        cue: const SampleText(
          th: 'ชื่อบนแท็กและเส้นขอบของแท็กแบบเส้นขอบ',
          en: 'The name on the tag and the outline of the outline look',
        ),
        build: (context) => StratumTag(
          label: _jane.of(context),
          variant: StratumTagVariant.outline,
        ),
      ),
      AccessibilityState(
        name: _removeJane,
        cue: const SampleText(
          th: 'เครื่องหมาย × ที่ปลายแท็ก',
          en: 'A × glyph at the end of the tag',
        ),
        build: (context) =>
            StratumTag(label: _jane.of(context), onRemove: () {}),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _mailScenario = 'Email - recipients of a new message';
const _storeScenario = 'Online store - applied filters';
const _jobsScenario = 'Job board - skills you picked';

const _mailTo = SampleText(th: 'ถึง', en: 'To');
const _mailSubject = SampleText(
  th: 'เรื่อง: ใบเสนอราคาเดือนธันวาคม',
  en: 'Subject: December quote',
);
const _mailPeople = [
  SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper'),
  SampleText(th: 'วิภา รัตนากร', en: 'Wipa Rattanakorn'),
  SampleText(th: 'ธนา สุขสวัสดิ์', en: 'Thana Suksawat'),
];

const _filtersTitle = SampleText(th: 'ตัวกรองที่ใช้อยู่', en: 'Active filters');
const _filters = [
  SampleText(th: 'รองเท้าวิ่ง', en: 'Running shoes'),
  SampleText(th: 'ไม่เกิน ฿2,000', en: 'Under ฿2,000'),
  SampleText(th: 'ส่งฟรี', en: 'Free shipping'),
  SampleText(th: 'ลดราคา', en: 'On sale'),
];

const _skillsTitle = SampleText(th: 'ทักษะของคุณ', en: 'Your skills');
const _skills = [
  SampleText(th: 'การออกแบบ UX', en: 'UX design'),
  SampleText(th: 'การวางแผนโปรเจกต์', en: 'Project planning'),
  SampleText(th: 'การทดสอบซอฟต์แวร์', en: 'Software testing'),
];

/// A surface the scene draws its rows on.
Widget _card(BuildContext context, {required List<Widget> children}) =>
    ContainerLayout(
      style: WidgetStyle(
        backgroundColor: context.theme.color.background.defaults.surface,
        borderRadius: BorderRadius.circular(context.theme.radius.lg),
        padding: SpaceDirectional.insetAll(context.theme.space.md),
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: children,
      ),
    );

/// The tags of one scene, each removed from the list when its close button
/// is pressed.
class _RemovableTags extends StatefulWidget {
  const new({required this.items, required this.tagOf});

  final List<SampleText> items;

  final StratumTag Function(
    BuildContext context,
    SampleText item,
    VoidCallback onRemove,
  )
  tagOf;

  @override
  State<_RemovableTags> createState() => _RemovableTagsState();
}

class _RemovableTagsState extends State<_RemovableTags> {
  late final List<SampleText> _items = [...widget.items];

  @override
  Widget build(BuildContext context) => WrapLayout(
    gap: 8,
    runGap: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final item in _items)
        widget.tagOf(context, item, () => setState(() => _items.remove(item))),
    ],
  );
}

Widget _mailScene(BuildContext context) => _card(
  context,
  children: [
    Text(_mailTo.of(context)),
    _RemovableTags(
      items: _mailPeople,
      tagOf: (context, person, onRemove) => StratumTag(
        label: person.of(context),
        lead: StratumIconContent.circleAvatar(
          initials: avatarInitials(person.of(context), single: false),
          color: StratumBadgeColor.fromSeed(person.en),
        ),
        onRemove: onRemove,
      ),
    ),
    Text(_mailSubject.of(context)),
  ],
);

Widget _storeScene(BuildContext context) => _card(
  context,
  children: [
    Text(_filtersTitle.of(context)),
    _RemovableTags(
      items: _filters,
      tagOf: (context, filter, onRemove) => StratumTag(
        label: filter.of(context),
        variant: StratumTagVariant.outline,
        size: WidgetSize.small,
        onRemove: onRemove,
      ),
    ),
  ],
);

Widget _jobsScene(BuildContext context) => _card(
  context,
  children: [
    Text(_skillsTitle.of(context)),
    _RemovableTags(
      items: _skills,
      tagOf: (context, skill, onRemove) => StratumTag(
        label: skill.of(context),
        size: WidgetSize.large,
        lead: const StratumIconContent.icon(PhosphorIconsRegular.star),
        onRemove: onRemove,
      ),
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _mailScenario, scene: _mailScene),
    ExampleScenario(name: _storeScenario, scene: _storeScene),
    ExampleScenario(name: _jobsScenario, scene: _jobsScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
