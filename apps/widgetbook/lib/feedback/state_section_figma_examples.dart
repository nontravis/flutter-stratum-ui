import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/illustration_knobs.dart' show IllustrationPlaceholders;
import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the state section, in Figma order.
final List<GalleryExample> stateSectionExamples = [
  _example('No pull requests yet', 326, _pullRequests),
  _example('No people on a list yet', 280, _emptyList),
  _example('A profile is ready', 323, _profileReady),
  _example('No contacts yet', 280, _noContacts),
  _example('No match for a filter', 280, _noMatch),
  _example('No notifications yet', 280, _noNotifications),
];

// MARK: - Texts

const _pullTitle = SampleText(
  th: 'ดูเหมือนคุณยังไม่มี pull request',
  en: 'You don\'t seem to have any\u00A0pull\u00A0requests.',
);
const _pullBody = SampleText(
  th:
      'Pull request ช่วยให้คุยเรื่องการเปลี่ยนแปลงได้ '
      'ก่อนรวมเข้ากับ branch หลัก',
  en:
      'Pull requests help you discuss potential changes before your changes '
      'are merged into the base branch.',
);
const _learnMore = SampleText(th: 'ดูเพิ่มเติม', en: 'Learn more');
const _newPull = SampleText(th: 'สร้าง pull request', en: 'New pull request');

const _listTitle = SampleText(
  th: 'เพิ่มรายชื่อแรกของคุณ',
  en: 'Add your first person',
);
const _listBody = SampleText(
  th: 'เริ่มรายการใหม่ด้วยการนำเข้ารายชื่อจากไฟล์ CSV หรือเพิ่มรายชื่อแรกของคุณ',
  en:
      'Kick-start your new list by importing people from a CSV or add your '
      'first person.',
);
const _addPerson = SampleText(th: 'เพิ่มคน', en: 'Add person');

const _profileTitle = SampleText(
  th: 'เยี่ยมมาก โปรไฟล์ของคุณพร้อมแล้ว',
  en: 'Nice work! Your profile\'s ready.',
);
const _profileBody = SampleText(
  th:
      'ยินดีด้วย มีงานให้เลือกหลายพันตำแหน่ง '
      'เริ่มเสนอตัวในงานที่เหมาะกับทักษะของคุณได้เลย',
  en:
      'Congratulations! With thousands to choose from, it\'s time to start '
      'bidding on roles that are the perfect fit for your skills.',
);
const _browseJobs = SampleText(th: 'ดูตำแหน่งงาน', en: 'Browse jobs');
const _viewProfile = SampleText(th: 'ดูโปรไฟล์', en: 'View my profile');

const _contactsTitle = SampleText(
  th: 'ยังไม่มีรายชื่อติดต่อในพื้นที่ทำงาน',
  en: 'No contacts in your workspace',
);
const _contactsBody = SampleText(
  th: 'มาเริ่มกันเลย เพิ่มรายชื่อติดต่อเพื่อค้นหาผู้คนและบริษัท',
  en:
      'Let\'s get this party started! Add contacts to search people and '
      'companies.',
);
const _google = SampleText(
  th: 'เชื่อมต่อบัญชี Google',
  en: 'Connect Google account',
);
const _microsoft = SampleText(
  th: 'เชื่อมต่อบัญชี Microsoft',
  en: 'Connect Microsoft account',
);

const _matchTitle = SampleText(th: 'ไม่พบรายการ', en: 'No matches found');
const _matchBody = SampleText(
  th: 'ลองเปลี่ยนตัวกรอง หรือลองในกล่องข้อความอื่น',
  en: 'Try different filter combinations, or try in a different inbox',
);
const _clearFilters = SampleText(th: 'ล้างตัวกรอง', en: 'Clear filters');

const _noticeTitle = SampleText(
  th: 'คุณยังไม่มีการแจ้งเตือน',
  en: 'You don\'t have any notifications',
);
const _noticeBody = SampleText(
  th: 'เราจะแจ้งคุณเมื่อมีอัปเดตสำคัญและเมื่อมีคนกล่าวถึงคุณ',
  en:
      'We\'ll notify you about important updates and any time you\'re '
      'mentioned',
);
const _settings = SampleText(th: 'ไปที่การตั้งค่า', en: 'Go to settings');

// MARK: - Drawings

/// The room for the ring a state icon paints outside its section, in px.
const _ringInset = 8.0;

/// An example whose section is at most [width] px, the Figma width.
GalleryExample _example(String caption, double width, WidgetBuilder section) =>
    (
      caption: caption,
      build: (context) => Padding(
        padding: const EdgeInsets.all(_ringInset),
        child: SizedBox(width: width, child: section(context)),
      ),
    );

StratumFeedbackAction _action(BuildContext context, SampleText label) =>
    StratumFeedbackAction(
      label: label.of(context),
      onPressed: reportCallback(context, label.en),
    );

/// A button of an example, which reports its press under its English [label].
Widget _button(
  BuildContext context,
  SampleText label,
  StratumButtonStyle style, {
  WidgetSize size = WidgetSize.large,
  IconData? icon,
}) => StratumButton(
  label: label.of(context),
  style: style,
  size: size,
  leadingIcon: icon,
  onPressed: reportCallback(context, label.en),
);

Widget _pullRequests(BuildContext context) => StratumStateSection(
  size: WidgetSize.large,
  title: _pullTitle.of(context),
  description: _pullBody.of(context),
  icon: const Icon(PhosphorIconsRegular.gitPullRequest),
  type: StratumStateSectionType.icon,
  actions: StratumStateActions.buttons(
    primary: _action(context, _newPull),
    secondary: _action(context, _learnMore),
  ),
);

Widget _emptyList(BuildContext context) => StratumStateSection(
  size: WidgetSize.large,
  title: _listTitle.of(context),
  description: _listBody.of(context),
  illustration: const StratumIllustration.decorative(
    StratumIllustrationName.noMessages,
  ),
  actions: StratumStateActions.slot(
    Center(
      child: _button(
        context,
        _addPerson,
        StratumButtonStyle.filled,
        icon: PhosphorIconsRegular.plus,
      ),
    ),
  ),
);

Widget _profileReady(BuildContext context) => StratumStateSection(
  size: WidgetSize.large,
  title: _profileTitle.of(context),
  description: _profileBody.of(context),
  center: false,
  type: StratumStateSectionType.icon,
  actions: StratumStateActions.slot(
    WrapLayout(
      gap: context.theme.space.sm,
      children: [
        _button(context, _browseJobs, StratumButtonStyle.filledBrand),
        _button(context, _viewProfile, StratumButtonStyle.shaded),
      ],
    ),
  ),
);

Widget _noContacts(BuildContext context) => StratumStateSection(
  size: WidgetSize.large,
  title: _contactsTitle.of(context),
  description: _contactsBody.of(context),
  illustration: const StratumIllustration.decorative(
    // A second drawing, so the two contact examples differ.
    IllustrationPlaceholders.multiColor,
  ),
  actions: StratumStateActions.slot(
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.sm,
      children: [
        StratumSocialButton(
          brand: StratumSocialBrand.google,
          label: _google.of(context),
          size: WidgetSize.large,
          onPressed: reportCallback(context, _google.en),
        ),
        StratumSocialButton(
          brand: StratumSocialBrand.microsoft,
          label: _microsoft.of(context),
          size: WidgetSize.large,
          onPressed: reportCallback(context, _microsoft.en),
        ),
      ],
    ),
  ),
);

Widget _noMatch(BuildContext context) => StratumStateSection(
  size: WidgetSize.large,
  title: _matchTitle.of(context),
  description: _matchBody.of(context),
  center: false,
  accent: StratumStateSectionAccent.medium,
  type: StratumStateSectionType.icon,
  actions: StratumStateActions.slot(
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: _button(
        context,
        _clearFilters,
        StratumButtonStyle.outline,
        size: WidgetSize.medium,
      ),
    ),
  ),
);

Widget _noNotifications(BuildContext context) => StratumStateSection(
  size: WidgetSize.large,
  title: _noticeTitle.of(context),
  description: _noticeBody.of(context),
  icon: const Icon(PhosphorIconsRegular.bell),
  center: false,
  type: StratumStateSectionType.icon,
  actions: StratumStateActions.buttons(primary: _action(context, _settings)),
);
