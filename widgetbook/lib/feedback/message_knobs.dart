import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// The two sizes the Figma message sets draw.
const messageSizes = [WidgetSize.small, WidgetSize.medium];

/// The widths and heights the message pages offer, in px.
final messageCustomWidths = customSizePresets(const [280.0, 360.0]);
final messageCustomHeights = customSizePresets(const [160.0, 240.0]);

const _alertWord = SampleText(th: 'ซิงก์ไม่สำเร็จ', en: 'Sync stopped');
const _viewDetails = SampleText(th: 'ดูรายละเอียด', en: 'View details');
const _dismiss = SampleText(th: 'ไว้ทีหลัง', en: 'Not now');
const _learnMore = SampleText(th: 'ดูเพิ่มเติม', en: 'Learn more');
const _noticeWord = SampleText(th: 'ประกาศ', en: 'Notice');

/// The title and description a message draws by default in the Figma frame.
final class FigmaMessageText {
  const FigmaMessageText({required this.title, required this.description});

  final SampleText title;
  final SampleText description;
}

/// The default texts of the Alert and the Callout.
const blockFigmaText = FigmaMessageText(
  title: SampleText(
    th: 'ข้อความสั้น ๆ ที่เข้าใจง่าย',
    en: 'Short descriptive message',
  ),
  description: SampleText(
    th:
        'ในโลกที่สมบูรณ์แบบ เนื้อหาจะสั้นกระชับ แต่เมื่อจำเป็นต้องใช้คำมากขึ้น '
        'ก็จะขยายความแบบนี้',
    en:
        'In a perfect world, content stays brief. Yet, when more words are '
        'essential, it unfolds like this.',
  ),
);

/// The default texts of the Inline alert and the Inline callout.
const inlineFigmaText = FigmaMessageText(
  title: SampleText(th: 'หัวข้อ', en: 'Title'),
  description: SampleText(th: 'ข้อความ', en: 'Message'),
);

/// The descriptions the message pages offer.
final messageDescriptions = <RequiredPreset<String>>[
  RequiredPreset('Message', (context) => SampleTexts.message.of(context)),
  RequiredPreset('Short', (context) => _alertWord.of(context)),
];

/// `None`, then the sample title.
final messageTitles = <Preset<String>>[
  const Preset.none(),
  Preset('Title', (context) => SampleTexts.title.of(context)),
];

/// `None`, then the sample close label.
final messageCloseLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Close', (context) => SampleTexts.close.of(context)),
];

/// `None`, then the sample kind word.
final messageKindLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Notice', (context) => _noticeWord.of(context)),
];

/// `None`, then a main action that reports `primaryAction called`.
final messagePrimaryActions = <Preset<StratumFeedbackAction>>[
  const Preset.none(),
  Preset(
    'Primary',
    (context) => StratumFeedbackAction(
      label: _viewDetails.of(context),
      onPressed: reportCallback(context, 'primaryAction'),
    ),
  ),
];

/// `None`, then a lesser action that reports `secondaryAction called`.
final messageSecondaryActions = <Preset<StratumFeedbackAction>>[
  const Preset.none(),
  Preset(
    'Secondary',
    (context) => StratumFeedbackAction(
      label: _dismiss.of(context),
      onPressed: reportCallback(context, 'secondaryAction'),
    ),
  ),
];

/// `None`, then an external link and one inside the product, each reporting
/// `link called`.
final messageLinks = <Preset<StratumFeedbackLink>>[
  const Preset.none(),
  Preset(
    'External',
    (context) => StratumFeedbackLink(
      label: _learnMore.of(context),
      onPressed: reportCallback(context, 'link'),
    ),
  ),
  Preset(
    'Internal',
    (context) => StratumFeedbackLink(
      label: _learnMore.of(context),
      onPressed: reportCallback(context, 'link'),
      isExternal: false,
    ),
  ),
];

/// A main action that does nothing, for a story with no callback report.
StratumFeedbackAction quietAction(SampleText label, BuildContext context) =>
    StratumFeedbackAction(label: label.of(context), onPressed: () {});

/// An external link that does nothing, for a story with no callback report.
StratumFeedbackLink quietLink(SampleText label, BuildContext context) =>
    StratumFeedbackLink(label: label.of(context), onPressed: () {});

/// The sample texts of the quiet actions the non-Playground stories draw.
abstract final class MessageTexts {
  static const short = _alertWord;
  static const viewDetails = _viewDetails;
  static const dismiss = _dismiss;
  static const learnMore = _learnMore;
}
