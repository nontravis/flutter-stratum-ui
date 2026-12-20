import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumSelectTooltip` constructor param that takes a knob,
/// then one per tap callback that decides whether its action draws, the
/// `argsType` of its stories.
///
/// `onDismiss` has no field, and a tap callback is wired to report its name on
/// screen while its `show` field is on.
class SelectTooltipKnobs {
  const SelectTooltipKnobs({
    this.tailSide = StratumOverlaySide.bottom,
    this.tailOffset = 0.5,
    this.layout = StratumSelectTooltipLayout.horizontal,
    required this.label,
    required this.cutLabel,
    required this.copyLabel,
    required this.pasteLabel,
    required this.selectAllLabel,
    required this.moreLabel,
    this.themeMode,
    this.showCut = true,
    this.showCopy = true,
    this.showPaste = true,
    this.showSelectAll = true,
  });

  final StratumOverlaySide? tailSide;
  final double tailOffset;
  final StratumSelectTooltipLayout layout;
  final Preset<String> label;
  final Preset<String> cutLabel;
  final Preset<String> copyLabel;
  final Preset<String> pasteLabel;
  final Preset<String> selectAllLabel;
  final Preset<String> moreLabel;
  final ThemeMode? themeMode;
  final bool showCut;
  final bool showCopy;
  final bool showPaste;
  final bool showSelectAll;
}

/// The texts the tooltip's presets and scenes share, in Thai and English.
abstract final class SelectTooltipTexts {
  static const group = SampleText(th: 'เครื่องมือข้อความ', en: 'Text tools');
  static const cut = SampleText(th: 'ตัดข้อความ', en: 'Cut text');
  static const copy = SampleText(th: 'คัดลอกข้อความ', en: 'Copy text');
  static const paste = SampleText(th: 'วางข้อความ', en: 'Paste text');
  static const selectAll = SampleText(
    th: 'เลือกข้อความทั้งหมด',
    en: 'Pick all',
  );
  static const more = SampleText(th: 'ดูเพิ่ม', en: 'See more');
  static const translate = SampleText(th: 'แปล', en: 'Translate');
  static const fieldText = SampleText(
    th: 'ข้อความที่ใช้ลองเลือก',
    en: 'Text to try a selection on',
  );
  static const areaText = SampleText(
    th: 'ย่อหน้าที่เลือกคัดลอกได้',
    en: 'A paragraph to select and copy',
  );
}

/// A label preset: the built-in label, then a custom one.
List<Preset<String>> _labelPresets(SampleText custom) => [
  const Preset.none(),
  Preset('Custom', custom.of),
];

/// The name a screen reader reads for the row.
final selectTooltipLabelPresets = _labelPresets(SelectTooltipTexts.group);

/// The Cut label.
final selectTooltipCutLabelPresets = _labelPresets(SelectTooltipTexts.cut);

/// The Copy label.
final selectTooltipCopyLabelPresets = _labelPresets(SelectTooltipTexts.copy);

/// The Paste label.
final selectTooltipPasteLabelPresets = _labelPresets(SelectTooltipTexts.paste);

/// The Select all label.
final selectTooltipSelectAllLabelPresets = _labelPresets(
  SelectTooltipTexts.selectAll,
);

/// The name of the More button.
final selectTooltipMoreLabelPresets = _labelPresets(SelectTooltipTexts.more);
