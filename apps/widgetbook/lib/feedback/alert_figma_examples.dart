import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Shared parts

const _showAgain = SampleText(th: 'แสดงอีกครั้ง', en: 'Show again');

/// An example its own close action removes, with a button that brings it back.
class ClosableExample extends StatefulWidget {
  const ClosableExample({super.key, required this.builder});

  /// Builds the example; `close` removes it.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  @override
  State<ClosableExample> createState() => _ClosableExampleState();
}

class _ClosableExampleState extends State<ClosableExample> {
  var _isShown = true;

  @override
  Widget build(BuildContext context) => _isShown
      ? widget.builder(context, () => setState(() => _isShown = false))
      : StratumButton(
          label: _showAgain.of(context),
          style: StratumButtonStyle.outline,
          size: WidgetSize.small,
          onPressed: () => setState(() => _isShown = true),
        );
}

/// A button of an example, which reports its press under its English [label].
StratumButton figmaButton(
  BuildContext context,
  SampleText label, {
  StratumButtonStyle? style,
  WidgetSize? size,
  IconData? leadingIcon,
}) => StratumButton(
  label: label.of(context),
  style: style,
  size: size,
  leadingIcon: leadingIcon,
  onPressed: reportCallback(context, label.en),
);

/// A link of an example, which reports its press under its English [label].
StratumLinkText figmaLink(BuildContext context, SampleText label) =>
    StratumLinkText(
      text: label.of(context),
      onPressed: reportCallback(context, label.en),
    );

/// The width of the Figma alert and callout frames, in px.
const figmaMessageWidth = 560.0;

/// A message example [figmaMessageWidth] wide.
GalleryExample figmaMessage(
  String caption,
  Widget Function(BuildContext context) build,
) => (
  caption: caption,
  build: (_) => SizedBox(
    width: figmaMessageWidth,
    child: Builder(builder: build),
  ),
);

/// A [figmaMessage] its close button removes.
GalleryExample closableFigmaMessage(
  String caption,
  Widget Function(BuildContext context, VoidCallback close) build,
) => figmaMessage(caption, (_) => ClosableExample(builder: build));

// MARK: - Alert

const _payoutTitle = SampleText(
  th: 'เพิ่มข้อมูลการรับเงิน',
  en: 'Add your payout details',
);
const _payoutBody = SampleText(
  th:
      'เพิ่มข้อมูลบัญชีธนาคารเพื่อให้เริ่มรับการจองจากผู้เข้าพักได้ '
      'เมื่อยืนยันข้อมูลแล้ว คุณจะเปิดรับการจองได้',
  en:
      'Add your bank account details to ensure you can start accepting '
      'reservations from guests. Once your details are verified, you\'ll be '
      'able to open for bookings.',
);
const _addBank = SampleText(th: 'เพิ่มบัญชีธนาคาร', en: 'Add bank details');
const _inboxTitle = SampleText(
  th: 'ตรวจสอบกล่องจดหมาย',
  en: 'Check your inbox',
);
const _inboxBody = SampleText(
  th:
      'เราส่งอีเมลให้คุณกดลิงก์เพื่อยืนยันว่าเป็นเจ้าของบัญชีนี้ '
      'หากไม่ได้รับอีเมล กรุณาติดต่อ help@example.com',
  en:
      'An email was sent that will ask you to click on a link to verify that '
      'you own this account. If you don\'t get the email, please contact '
      'help@example.com.',
);
const _resendEmail = SampleText(th: 'ส่งอีเมลอีกครั้ง', en: 'Resend email');
const _contactSupport = SampleText(
  th: 'ติดต่อฝ่ายช่วยเหลือ',
  en: 'Contact support',
);
const _boughtTitle = SampleText(
  th: 'ซื้อสินค้าสำเร็จ',
  en: 'Purchase completed',
);
const _boughtBody = SampleText(
  th: 'คุณจะได้รับอีเมลยืนยันพร้อมรายละเอียดคำสั่งซื้อในไม่ช้า',
  en: 'You\'ll get a confirmation email with your order details shortly.',
);
const _deliveryTitle = SampleText(
  th: 'เราพร้อมดูแลคุณ',
  en: 'We\'re here for you',
);
const _deliveryBody = SampleText(
  th: 'จัดส่งถึงหน้าประตูบ้านคุณอย่างปลอดภัย',
  en: 'Delivering safely to your door.',
);
const _deliveryLink = SampleText(th: 'ดูวิธีของเรา', en: 'Here’s how');

/// The Figma examples of the alert, in Figma order.
final List<GalleryExample> alertExamples = [
  figmaMessage(
    'Payout details are missing',
    (context) => StratumAlert(
      feedbackState: FeedbackState.negative,
      accent: StratumFeedbackAccent.medium,
      size: WidgetSize.large,
      announce: false,
      title: _payoutTitle.of(context),
      description: _payoutBody.of(context),
      primaryButton: figmaButton(
        context,
        _addBank,
        style: StratumButtonStyle.destructive,
        size: WidgetSize.medium,
      ),
    ),
  ),
  closableFigmaMessage(
    'Verify an email address',
    (context, close) => StratumAlert(
      feedbackState: FeedbackState.positive,
      size: WidgetSize.large,
      announce: false,
      title: _inboxTitle.of(context),
      description: _inboxBody.of(context),
      icon: const Icon(PhosphorIconsRegular.envelopeSimple),
      primaryButton: figmaButton(
        context,
        _resendEmail,
        style: StratumButtonStyle.filled,
      ),
      secondaryButton: figmaButton(
        context,
        _contactSupport,
        style: StratumButtonStyle.ghost,
      ),
      onClose: close,
    ),
  ),
  closableFigmaMessage(
    'A purchase went through',
    (context, close) => StratumAlert(
      feedbackState: FeedbackState.positive,
      accent: StratumFeedbackAccent.medium,
      size: WidgetSize.large,
      announce: false,
      title: _boughtTitle.of(context),
      description: _boughtBody.of(context),
      onClose: close,
    ),
  ),
  closableFigmaMessage(
    'A delivery promise',
    (context, close) => StratumAlert(
      feedbackState: FeedbackState.info,
      size: WidgetSize.large,
      announce: false,
      title: _deliveryTitle.of(context),
      description: _deliveryBody.of(context),
      icon: Icon(
        PhosphorIconsFill.truck,
        color: context.theme.color.icon.color.brand,
      ),
      link: figmaLink(context, _deliveryLink),
      onClose: close,
    ),
  ),
];

// MARK: - Inline alert

const _testModeBody = SampleText(
  th: 'รายการเรียกเก็บเงินในโหมดทดสอบไม่มีข้อมูลประเมินความเสี่ยง',
  en: 'Risk insights are unavailable for charges created in test mode.',
);
const _errorTitle = SampleText(th: 'ผิดพลาด', en: 'Error');
const _uploadBody = SampleText(
  th: 'อัปโหลดไฟล์ไม่สำเร็จ',
  en: 'The file wasn\'t uploaded',
);
const _retry = SampleText(th: 'ลองอีกครั้ง', en: 'Retry');
const _stepBody = SampleText(
  th: 'เยี่ยมมาก! ขั้นตอนนี้เสร็จแล้ว',
  en: 'Nice work! This step is done.',
);

/// The Figma examples of the inline alert, in Figma order.
final List<GalleryExample> inlineAlertExamples = [
  closableFigmaMessage(
    'No risk check in test mode',
    (context, close) => StratumInlineAlert(
      feedbackState: FeedbackState.warning,
      accent: StratumFeedbackAccent.medium,
      size: WidgetSize.large,
      announce: false,
      description: _testModeBody.of(context),
      onClose: close,
    ),
  ),
  figmaMessage(
    'A file did not upload',
    (context) => StratumInlineAlert(
      feedbackState: FeedbackState.negative,
      accent: StratumFeedbackAccent.strong,
      size: WidgetSize.large,
      announce: false,
      title: _errorTitle.of(context),
      description: _uploadBody.of(context),
      icon: const Icon(PhosphorIconsFill.xCircle),
      primaryButton: figmaButton(
        context,
        _retry,
        style: StratumButtonStyle.filled,
        size: WidgetSize.small,
      ),
    ),
  ),
  figmaMessage(
    'A step is done',
    (context) => StratumInlineAlert(
      feedbackState: FeedbackState.positive,
      accent: StratumFeedbackAccent.strong,
      size: WidgetSize.large,
      announce: false,
      description: _stepBody.of(context),
    ),
  ),
];
