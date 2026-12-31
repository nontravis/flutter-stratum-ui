import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'alert_figma_examples.dart';

// MARK: - Frame

/// The width of the Figma frame around each modal, in px.
const _frameWidth = 816.0;

/// The widths of the Figma modals, in px.
const _narrowModalWidth = 400.0;
const _wideModalWidth = 600.0;

/// A centered modal [width] wide over the grey scrim, drawn in the page.
///
/// Its close button removes it.
GalleryExample _framed(
  String caption,
  double width,
  StratumMarketingModal Function(BuildContext context, VoidCallback close)
  modal,
) => (
  caption: caption,
  build: (context) {
    final theme = context.theme;
    final scrim = theme.color.background.defaults.normalInverse;
    return ContainerLayout(
      style: WidgetStyle(
        width: _frameWidth,
        backgroundColor: scrim.withValues(
          alpha: scrim.a * theme.data.opacity.scrim,
        ),
        padding: EdgeInsets.all(theme.space.lg),
      ),
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: width,
          child: ClosableExample(
            builder: (context, close) => ModalLayoutScope(
              style: ModalLayoutStyle.modal,
              onDismiss: close,
              child: modal(context, close),
            ),
          ),
        ),
      ),
    );
  },
);

// MARK: - Examples

const _upgradeTitle = SampleText(
  th: 'ถึงเวลาอัปเกรดแล้ว',
  en: 'Time for an upgrade',
);
const _upgradeBody = SampleText(
  th:
      'ด้วยแพ็กเกจ Organization คุณนำตราสินค้าออกจากแบบสำรวจได้ '
      'เพื่อให้ดูเป็นของคุณเอง ติดต่อเราเพื่อเรียนรู้เพิ่มเติม',
  en:
      'With our Organization plan, you can remove branding from your surveys '
      'for an original look. Get in touch to learn more.',
);
const _getInTouch = SampleText(th: 'ติดต่อเรา', en: 'Get in touch');
const _pictureLabel = SampleText(
  th: 'พระอาทิตย์ตกที่อ่าว',
  en: 'Sunset over the bay',
);
const _newsTitle = SampleText(th: 'ติดตาม Stratum', en: 'Subscribe to Stratum');
const _newsBody = SampleText(
  th: 'กิจกรรมใหม่ส่งตรงถึงกล่องจดหมายของคุณทุกสัปดาห์',
  en: 'New events, straight to your inbox, every week.',
);
const _email = SampleText(th: 'อีเมล', en: 'Email');
const _subscribe = SampleText(th: 'สมัครรับข่าว', en: 'Subscribe');
const _premiumTitle = SampleText(
  th: 'อัปเกรดเป็น Premium',
  en: 'Upgrade to Premium',
);
const _premiumBody = SampleText(
  th:
      'เพิ่มพลังให้เวิร์กสเปซและปลดล็อกฟีเจอร์ขั้นสูง เช่น '
      'ประชุมทางโทรศัพท์และโอนสาย การเชื่อมต่อระบบ รายงานวิเคราะห์ละเอียด '
      'และอีกมากมาย!',
  en:
      'Supercharge your workspace and unlock advanced features such as '
      'conference calling and call transfers, integrations, detailed '
      'analytics, and much more!',
);
const _upgradeNow = SampleText(th: 'อัปเกรดเลย', en: 'Upgrade now');
const _maybeLater = SampleText(th: 'ไว้ทีหลัง', en: 'Maybe later');

/// The Figma examples of the marketing modal, in Figma order.
final List<GalleryExample> marketingModalExamples = [
  _framed(
    'Upgrade the plan',
    _narrowModalWidth,
    (context, close) => StratumMarketingModal(
      title: _upgradeTitle.of(context),
      description: _upgradeBody.of(context),
      position: StratumMarketingModalPosition.top,
      actionsPosition: StratumBottomActionsPosition.horizontal,
      media: StratumImage(
        image: const AssetImage('assets/sample_sunset.png'),
        semanticLabel: _pictureLabel.of(context),
        ratio: StratumMediaRatio.r16x10,
      ),
      primaryButton: figmaButton(
        context,
        _getInTouch,
        style: StratumButtonStyle.shaded,
        size: WidgetSize.large,
      ),
      onClose: close,
    ),
  ),
  _framed(
    'Subscribe to a newsletter',
    _wideModalWidth,
    (context, close) => StratumMarketingModal(
      title: _newsTitle.of(context),
      description: _newsBody.of(context),
      icon: const Icon(PhosphorIconsRegular.envelope),
      textInput: StratumTextInput(
        // A placeholder alone leaves the field with no accessible name.
        label: _email.of(context),
        size: WidgetSize.large,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
      ),
      primaryButton: figmaButton(
        context,
        _subscribe,
        style: StratumButtonStyle.filled,
        size: WidgetSize.large,
      ),
      onClose: close,
    ),
  ),
  _framed('Upgrade to Premium', _narrowModalWidth, (context, close) {
    final later = reportCallback(context, _maybeLater.en);
    return StratumMarketingModal(
      title: _premiumTitle.of(context),
      description: _premiumBody.of(context),
      position: StratumMarketingModalPosition.top,
      actionsPosition: StratumBottomActionsPosition.vertical,
      // The catalog theme's own drawing for the done state.
      illustration: const StratumIllustration.decorative(
        StratumIllustrationName.done,
        width: 256,
        height: 194,
      ),
      primaryButton: figmaButton(
        context,
        _upgradeNow,
        style: StratumButtonStyle.filledBrand,
        leadingIcon: PhosphorIconsFill.lightning,
      ),
      secondaryButton: StratumButton(
        label: _maybeLater.of(context),
        style: StratumButtonStyle.outline,
        onPressed: () {
          later();
          close();
        },
      ),
      onClose: close,
    );
  }),
];
