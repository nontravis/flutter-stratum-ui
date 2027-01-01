import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/image_knobs.dart' show samplePicturePath;
import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'alert_figma_examples.dart';
import 'toast_story_parts.dart' show toastKindSamples;

// MARK: - Frame

/// The width of the Figma toasts, in px.
const _toastWidth = 320.0;

/// The size of the spinner in the icon's place, in px.
const _spinnerSide = 24.0;

/// One notice drawn in the page. Its close button, or a press of its button or
/// link, closes it.
GalleryExample _notice(
  String caption, {
  required SampleText message,
  SampleText? title,
  FeedbackState? kind,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  StratumToastLayout layout = StratumToastLayout.card,
  Widget Function(BuildContext context)? icon,
  StratumButton Function(BuildContext context)? primary,
  StratumButton Function(BuildContext context)? secondary,
  StratumLinkText Function(BuildContext context)? link,
  bool showIcon = true,
  bool showCloseable = false,
}) => (
  caption: caption,
  build: (_) => SizedBox(
    width: _toastWidth,
    child: ClosableExample(
      builder: (context, close) => StratumToastPlainLook(
        notice: StratumToastNotice(
          message: message.of(context),
          title: title?.of(context),
          kind: kind,
          accent: accent,
          layout: layout,
          size: WidgetSize.large,
          placement: const StratumToastFloat(StratumToastCorner.bottomCenter),
          insets: EdgeInsets.zero,
          pageSnack: null,
          customStyle: null,
          primaryButton: primary?.call(context),
          secondaryButton: secondary?.call(context),
          link: link?.call(context),
          icon: icon?.call(context),
          showIcon: showIcon,
          showCloseable: showCloseable,
          close: close,
          closeLabel: SampleTexts.close.of(context),
          kindLabel: toastKindSamples[kind]?.of(context),
        ),
      ),
    ),
  ),
);

// MARK: - Toast

const _downloadTitle = SampleText(
  th: 'กำลังดาวน์โหลด invoice.pdf',
  en: 'Downloading invoice.pdf',
);
const _downloadBody = SampleText(
  th: 'อาจใช้เวลาสักครู่',
  en: 'This may take a while',
);
const _viewProgress = SampleText(th: 'ดูความคืบหน้า', en: 'View progress');
const _cancel = SampleText(th: 'ยกเลิก', en: 'Cancel');
const _sender = SampleText(th: 'อเล็กซ์ มอร์แกน', en: 'Alex Morgan');
const _senderMessage = SampleText(
  th: 'ว่าไงเพื่อน ถึงไหนแล้ว? ดูเหมือนว่าสินค้าจะเจ๋งมากเลย!',
  en: 'Hey buddy, what’s the status? Seems like the product would be amazing!',
);
const _quotaTitle = SampleText(th: 'โควตาเสริมข้อมูล', en: 'Enrichment quota');
const _quotaBody = SampleText(
  th: 'เดือนนี้คุณเหลือการเสริมข้อมูล 10 จาก 100 ครั้ง',
  en: 'You have 10 of 100 enrichments left this month',
);
const _protectedTitle = SampleText(
  th: 'เอกสารนี้ถูกป้องกันไว้',
  en: 'This doc is protected',
);
const _protectedBody = SampleText(
  th: 'กดปุ่มเพื่อแก้ไข',
  en: 'Click on the button to edit.',
);
const _editDoc = SampleText(th: 'แก้ไขเอกสาร', en: 'Edit doc');
const _notNow = SampleText(th: 'ยังก่อน', en: 'Not now');

/// The Figma examples of the toast card, in Figma order.
final List<GalleryExample> toastExamples = [
  _notice(
    'An invoice downloads',
    title: _downloadTitle,
    message: _downloadBody,
    kind: FeedbackState.info,
    accent: StratumFeedbackAccent.medium,
    icon: (_) => const Icon(PhosphorIconsFill.fileText),
    primary: (context) => figmaButton(context, _viewProgress),
    secondary: (context) => figmaButton(context, _cancel),
  ),
  _notice(
    'A message from a friend',
    title: _sender,
    message: _senderMessage,
    accent: StratumFeedbackAccent.strong,
    icon: (_) => const StratumCircleAvatar.decorative(
      image: AssetImage(samplePicturePath),
      size: WidgetSize.small,
    ),
    showCloseable: true,
  ),
  _notice(
    'A quota is almost used up',
    title: _quotaTitle,
    message: _quotaBody,
    kind: FeedbackState.negative,
    accent: StratumFeedbackAccent.medium,
    icon: (_) => const Icon(PhosphorIconsFill.xCircle),
  ),
  _notice(
    'A protected document',
    title: _protectedTitle,
    message: _protectedBody,
    showIcon: false,
    primary: (context) => figmaButton(context, _editDoc),
    secondary: (context) => figmaButton(context, _notNow),
  ),
];

// MARK: - Inline toast

const _reminders = SampleText(
  th: 'แสดงการเตือนกิจกรรมไม่ได้',
  en: 'Event reminders can\'t be shown',
);
const _linkCopied = SampleText(
  th: 'คัดลอกลิงก์สัญญาแล้ว',
  en: 'Contract link copied',
);
const _openLink = SampleText(th: 'เปิดลิงก์', en: 'Open link');
const _recommendations = SampleText(
  th: 'มีคำแนะนำใหม่!',
  en: 'New recommendations!',
);
const _view = SampleText(th: 'ดู', en: 'View');
const _cohort = SampleText(th: 'สร้างกลุ่มแล้ว', en: 'Cohort created');
const _undo = SampleText(th: 'เลิกทำ', en: 'Undo');
const _loadingCanvas = SampleText(th: 'กำลังโหลดแคนวาส', en: 'Loading canvas');

StratumButton _smallButton(BuildContext context, SampleText label) =>
    figmaButton(context, label, size: WidgetSize.small);

/// The Figma examples of the inline toast, in Figma order.
final List<GalleryExample> inlineToastExamples = [
  _notice(
    'Reminders cannot be shown',
    message: _reminders,
    kind: FeedbackState.negative,
    accent: StratumFeedbackAccent.strong,
    layout: StratumToastLayout.inline,
    showCloseable: true,
  ),
  _notice(
    'A contract link was copied',
    message: _linkCopied,
    kind: FeedbackState.positive,
    accent: StratumFeedbackAccent.medium,
    layout: StratumToastLayout.inline,
    link: (context) => StratumLinkText(
      text: _openLink.of(context),
      onPressed: reportCallback(context, _openLink.en),
    ),
  ),
  _notice(
    'New recommendations',
    message: _recommendations,
    layout: StratumToastLayout.inline,
    icon: (_) => const Icon(PhosphorIconsFill.lightbulb),
    primary: (context) => _smallButton(context, _view),
  ),
  _notice(
    'A group was created',
    message: _cohort,
    kind: FeedbackState.info,
    accent: StratumFeedbackAccent.strong,
    layout: StratumToastLayout.inline,
    icon: (_) => const Icon(PhosphorIconsFill.users),
    primary: (context) => _smallButton(context, _view),
    secondary: (context) => figmaButton(
      context,
      _undo,
      style: StratumButtonStyle.ghost,
      size: WidgetSize.small,
    ),
  ),
  _notice(
    'A canvas loads',
    message: _loadingCanvas,
    kind: FeedbackState.positive,
    layout: StratumToastLayout.inline,
    icon: (context) => StratumSpinnerIndeterminate(
      customSize: _spinnerSide,
      customStyle: WidgetStyle(
        foregroundColor: context.theme.color.icon.defaults.secondary,
      ),
    ),
    primary: (context) => _smallButton(context, _cancel),
  ),
];
