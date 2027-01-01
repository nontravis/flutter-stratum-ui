import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'alert_figma_examples.dart';

// MARK: - Callout

const _membersTitle = SampleText(
  th: 'เฉพาะสมาชิกที่ได้รับเชิญในสตรีมนี้เท่านั้นที่เห็นโพสต์',
  en: 'Only invited members of this stream can see its posts',
);
const _membersBody = SampleText(
  th: 'ตั้งสตรีมเป็นสาธารณะ หากต้องการให้ทุกคนในเวิร์กสเปซเห็นโพสต์',
  en:
      'Make the stream public if you want everybody in your workspace to see '
      'the posts.',
);
const _helpDocs = SampleText(th: 'ไปที่คู่มือช่วยเหลือ', en: 'Go to Help Docs');
const _welcomeTitle = SampleText(
  th: 'ยินดีต้อนรับสู่หน้าคำถาม!',
  en: 'Welcome to the Questions page!',
);
const _welcomeBody = SampleText(
  th:
      'ใช้หน้านี้ออกแบบและดูตัวอย่างแบบศึกษาของคุณ เมื่อพร้อมแล้ว '
      'ไปที่แท็บกลุ่มเป้าหมายเพื่อตั้งค่าการเลือกกลุ่มและการส่ง',
  en:
      'Use this screen to design and preview your study. Once you\'re ready, '
      'progress to the Audience tab to configure your targeting and delivery.',
);
const _basicsTitle = SampleText(
  th: 'ยินดีด้วย — ดูเหมือนคุณใช้งานเป็นแล้ว!',
  en: 'Congrats — it looks like you know your way around here!',
);
const _basicsBody = SampleText(
  th:
      'ตอนนี้คุณเข้าใจพื้นฐานจากโปรเจกต์ตัวอย่างนี้แล้ว '
      'มาเริ่มทำงานร่วมกับทีมของคุณกัน',
  en:
      'Now that you understand the basics from this sample project, let\'s '
      'start collaborating with your team.',
);
const _inviteTeam = SampleText(th: 'เชิญเพื่อนร่วมทีม', en: 'Invite teammates');
const _createProject = SampleText(th: 'สร้างโปรเจกต์', en: 'Create a project');

/// The Figma examples of the callout, in Figma order.
final List<GalleryExample> calloutExamples = [
  closableFigmaMessage(
    'A stream only for members',
    (context, close) => StratumCallout(
      size: WidgetSize.large,
      showIcon: false,
      title: _membersTitle.of(context),
      description: _membersBody.of(context),
      link: figmaLink(context, _helpDocs),
      onClose: close,
    ),
  ),
  closableFigmaMessage(
    'Welcome to a new page',
    (context, close) => StratumCallout(
      accent: StratumFeedbackAccent.strong,
      size: WidgetSize.large,
      icon: const Icon(PhosphorIconsFill.handWaving),
      title: _welcomeTitle.of(context),
      description: _welcomeBody.of(context),
      onClose: close,
    ),
  ),
  figmaMessage(
    'The basics are done',
    (context) => StratumCallout(
      accent: StratumFeedbackAccent.medium,
      size: WidgetSize.large,
      icon: const Icon(PhosphorIconsFill.confetti),
      title: _basicsTitle.of(context),
      description: _basicsBody.of(context),
      primaryButton: figmaButton(
        context,
        _inviteTeam,
        style: StratumButtonStyle.filledBrand,
        size: WidgetSize.medium,
      ),
      secondaryButton: figmaButton(
        context,
        _createProject,
        style: StratumButtonStyle.outline,
        size: WidgetSize.medium,
      ),
    ),
  ),
];

// MARK: - Inline callout

const _workspacesBody = SampleText(
  th: 'การแก้ไขโปรไฟล์จะมีผลกับทุกเวิร์กสเปซของคุณ',
  en: 'Changes to your profile will apply to all of your workspaces.',
);
const _betterBody = SampleText(
  th: 'Stratum ทำงานได้ดีกว่าเมื่อมีทีมของคุณ',
  en: 'Stratum works better with your team',
);
const _invitePeople = SampleText(th: 'เชิญผู้คน →', en: 'Invite people →');

/// The Figma examples of the inline callout, in Figma order.
final List<GalleryExample> inlineCalloutExamples = [
  closableFigmaMessage(
    'A change that reaches every workspace',
    (context, close) => StratumInlineCallout(
      size: WidgetSize.large,
      icon: const Icon(PhosphorIconsLight.info),
      description: _workspacesBody.of(context),
      onClose: close,
    ),
  ),
  figmaMessage(
    'Invite the team',
    (context) => StratumInlineCallout(
      accent: StratumFeedbackAccent.medium,
      size: WidgetSize.large,
      icon: const Icon(PhosphorIconsLight.userCirclePlus),
      description: _betterBody.of(context),
      primaryButton: figmaButton(
        context,
        _invitePeople,
        style: StratumButtonStyle.filled,
        size: WidgetSize.small,
      ),
    ),
  ),
];
