import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The three sizes the Figma state sets draw.
const stateSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The width of the ring `StateIcon` draws outside its box.
const _stateIconRingWidth = 8.0;

/// The `setup:` of a state Playground: `playgroundSetup` with the section
/// inset by the ring width, since the ring paints outside the section and a
/// frame the section fills would cut it.
Widget stateRingPlaygroundSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(
  context,
  Padding(padding: const EdgeInsets.all(_stateIconRingWidth), child: child),
  args,
);

/// The widths and heights the state pages offer, in px; 216 is the least
/// width of the medium and small sizes, 280 that of the large one.
final stateCustomWidths = customSizePresets(const [216.0, 280.0, 360.0]);
final stateCustomHeights = customSizePresets(const [240.0, 400.0]);

const _nothingHere = SampleText(th: 'ยังไม่มีรายการ', en: 'Nothing here yet');
const _addFirst = SampleText(
  th: 'เพิ่มรายการแรกเพื่อเริ่มต้นใช้งาน',
  en: 'Add your first item to get started.',
);
const _addItem = SampleText(th: 'เพิ่มรายการ', en: 'Add item');
const _learnMore = SampleText(th: 'ดูวิธีใช้', en: 'See how it works');
const _skipIt = SampleText(th: 'ไว้ทีหลัง', en: 'Not now');
const _button = SampleText(th: 'ปุ่ม', en: 'Button');
const _illustrationLabel = 'illustration';

/// The title the State section page opens with.
final nothingFoundTitle = RequiredPreset<String>(
  'Nothing found',
  (context) =>
      const SampleText(th: 'ไม่พบรายการ', en: 'Nothing found').of(context),
);

/// The title the Empty state section page opens with.
final noContentTitle = RequiredPreset<String>(
  'No Content',
  (context) =>
      const SampleText(th: 'ไม่มีเนื้อหา', en: 'No Content').of(context),
);

/// The description the State section page opens with.
final perfectWorldDescription = RequiredPreset<String>(
  'Perfect world',
  (context) => const SampleText(
    th:
        'ในโลกที่สมบูรณ์แบบ เนื้อหามักสั้นกระชับ '
        'แต่เมื่อจำเป็นต้องใช้คำมากขึ้น ข้อความก็จะขยายออกมาเป็นแบบนี้',
    en:
        'In a perfect world, content stays brief. Yet, when more words are '
        'essential, it unfolds like this.',
  ).of(context),
);

/// The description the Empty state section page opens with.
final emptyInboxDescription = RequiredPreset<String>(
  'Empty inbox',
  (context) => const SampleText(
    th: 'กล่องข้อความของคุณไม่มีอะไรเหลืออยู่แล้ว',
    en: 'Nothing left in your inbox.',
  ).of(context),
);

/// The titles the state pages offer.
final stateTitles = <RequiredPreset<String>>[
  RequiredPreset('Title', (context) => SampleTexts.title.of(context)),
  RequiredPreset('Headline', (context) => _nothingHere.of(context)),
  nothingFoundTitle,
  noContentTitle,
];

/// The descriptions the state pages offer.
final stateDescriptions = <RequiredPreset<String>>[
  RequiredPreset('Message', (context) => SampleTexts.message.of(context)),
  RequiredPreset('Guidance', (context) => _addFirst.of(context)),
  perfectWorldDescription,
  emptyInboxDescription,
];

/// The illustration the State section page opens with.
final noMessagesIllustration = Preset<Widget>(
  'No messages',
  (context) =>
      const StratumIllustration.decorative(StratumIllustrationName.noMessages),
);

/// `None`, three Figma illustrations, and a slot for the app's own art.
final stateIllustrations = <Preset<Widget>>[
  const Preset.none(),
  Preset(
    'List is empty',
    (context) => const StratumIllustration.decorative(
      StratumIllustrationName.listIsEmpty,
    ),
  ),
  Preset(
    'Searching',
    (context) =>
        const StratumIllustration.decorative(StratumIllustrationName.searching),
  ),
  noMessagesIllustration,
  Preset('Slot', (context) => const StratumSlot(name: _illustrationLabel)),
];

/// `None` keeps the kind's mark, then an icon that takes its place.
final stateIcons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Bell', (context) => const Icon(PhosphorIconsRegular.bell)),
];

/// `None`, then two colors that win over the kind's own.
final stateIconColors = <Preset<Color>>[
  const Preset.none(),
  Preset('Brand', (context) => context.theme.color.icon.color.brand),
  Preset('Pink', (context) => const Color(0xFFE91E63)),
];

StratumFeedbackAction _action(
  BuildContext context,
  SampleText label,
  String name,
) => StratumFeedbackAction(
  label: label.of(context),
  onPressed: reportCallback(context, name),
);

StratumStateActions _buttons(
  BuildContext context, {
  SampleText primaryLabel = _addItem,
  SampleText secondaryLabel = _learnMore,
  bool secondary = false,
  bool tertiary = false,
  StratumBottomActionsPosition? position,
}) => StratumStateActions.buttons(
  primary: _action(context, primaryLabel, 'primary'),
  secondary: secondary ? _action(context, secondaryLabel, 'secondary') : null,
  tertiary: tertiary ? _action(context, _skipIt, 'tertiary') : null,
  position: position,
);

/// Two buttons with the short label Figma draws, so a row stays on one line
/// at the least width; the State pages open on it.
final shortButtonsAction = Preset<StratumStateActions>(
  'Two short buttons',
  (context) => _buttons(
    context,
    primaryLabel: _button,
    secondaryLabel: _button,
    secondary: true,
  ),
);

/// `None`, then buttons at each position and the caller's own widget; every
/// button reports its slot.
final stateActionPresets = <Preset<StratumStateActions>>[
  const Preset.none(),
  Preset('Primary', (context) => _buttons(context)),
  Preset('Two buttons', (context) => _buttons(context, secondary: true)),
  shortButtonsAction,
  Preset(
    'Three buttons',
    (context) => _buttons(context, secondary: true, tertiary: true),
  ),
  for (final position in StratumBottomActionsPosition.values)
    Preset(
      'Two buttons, ${position.name}',
      (context) => _buttons(context, secondary: true, position: position),
    ),
  Preset(
    'Slot',
    (context) => const StratumStateActions.slot(
      StratumSlot(name: 'actions', height: 40),
    ),
  ),
];

/// A button row that does nothing, for a story with no callback report.
StratumStateActions quietButtons({
  required BuildContext context,
  required SampleText primary,
  SampleText? secondary,
  StratumBottomActionsPosition? position,
}) => StratumStateActions.buttons(
  primary: StratumFeedbackAction(label: primary.of(context), onPressed: () {}),
  secondary: secondary == null
      ? null
      : StratumFeedbackAction(label: secondary.of(context), onPressed: () {}),
  position: position,
);

/// The sample texts the non-Playground stories draw.
abstract final class StateTexts {
  static const addItem = _addItem;
  static const learnMore = _learnMore;
  static const nothingHere = _nothingHere;
  static const addFirst = _addFirst;
}
