import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the steps, in Figma order.
final List<GalleryExample> stepsExamples = [
  (caption: 'Bring an idea to life', build: _idea),
  (caption: 'A food order on its way', build: _foodOrder),
  (caption: 'Put a work on sale', build: _sale),
  (caption: 'Set up a new workspace', build: _workspace),
  (caption: 'A campaign with a wrong address', build: _campaign),
  (caption: 'Verify an account', build: _verify),
  (caption: 'Track a parcel', build: _parcel),
  (caption: 'A payment that needs a look', build: _payment),
];

// MARK: - Texts

const _submitIdea = SampleText(th: 'เสนอไอเดีย', en: 'Submit an Idea');
const _submitIdeaDetail = SampleText(
  th: 'สำหรับผลิตภัณฑ์เว็บหรือมือถือ',
  en: 'For a web or mobile product.',
);
const _rally = SampleText(th: 'รวมพลังไอเดีย', en: 'Rally Your Idea');
const _rallyDetail = SampleText(
  th: 'ชวนคนอื่นมาสร้างไปด้วยกัน',
  en: 'Gather Others to Build With You.',
);
const _build = SampleText(th: 'สร้างผลิตภัณฑ์', en: 'Build the Product');
const _buildDetail = SampleText(
  th: 'ร่วมกับชุมชน Stratum',
  en: 'With the Stratum Community.',
);
const _order = SampleText(th: 'สั่งซื้อ', en: 'Order');
const _orderDetail = SampleText(th: 'สั่งอาหาร', en: 'Order the food');
const _preparing = SampleText(th: 'กำลังเตรียม', en: 'Preparing');
const _preparingDetail = SampleText(
  th: 'กำลังเตรียมอาหาร',
  en: 'Preparing the food',
);
const _onTheWay = SampleText(th: 'กำลังไปส่ง', en: 'On the way');
const _onTheWayDetail = SampleText(
  th: 'อาหารกำลังเดินทาง',
  en: 'Food is on the way',
);
const _delivered = SampleText(th: 'ส่งถึงแล้ว', en: 'Delivered');
const _deliveredDetail = SampleText(th: 'ส่งอาหารแล้ว', en: 'Food delivered');
const _upload = SampleText(th: 'อัปโหลด', en: 'Upload');
const _uploadDetail = SampleText(
  th: 'อัปโหลดไฟล์สื่อและข้อมูลกำกับทั้งหมดขึ้น IPFS',
  en: 'Uploading of all media assets and metadata to IPFS',
);
const _mint = SampleText(th: 'สร้างโทเคน', en: 'Mint');
const _mintDetail = SampleText(
  th: 'ส่งธุรกรรมเพื่อสร้าง NFT ของคุณ',
  en: 'Send transaction to create your NFT',
);
const _seeStatus = SampleText(th: 'ดูสถานะ', en: 'See status');
const _approve = SampleText(th: 'อนุมัติ', en: 'Approve');
const _approveDetail = SampleText(
  th: 'ทำธุรกรรมนี้เพียงครั้งเดียวต่อคอลเลกชัน',
  en: 'This transaction is conducted only once per collection',
);
const _putInSale = SampleText(th: 'ตั้งขาย', en: 'Put in sale');
const _putInSaleDetail = SampleText(
  th: 'ลงนามข้อความเพื่อกำหนดราคาคงที่',
  en: 'Sign message to set fixed price',
);
const _invite = SampleText(th: 'เชิญทีมของคุณ', en: 'Invite your team');
const _iosApp = SampleText(th: 'ดาวน์โหลดแอป iOS', en: 'Download our iOS app');
const _extension = SampleText(
  th: 'ติดตั้งส่วนขยาย Chrome',
  en: 'Install Chrome Extension',
);
const _firstEntry = SampleText(
  th: 'สร้างรายการแรก',
  en: 'Create your first entry',
);
const _firstNote = SampleText(th: 'สร้างโน้ตแรก', en: 'Create your first note');
const _campaignName = SampleText(th: 'แคมเปญ', en: 'Campaign');
const _content = SampleText(th: 'เนื้อหา', en: 'Content');
const _recipients = SampleText(th: 'ผู้รับ', en: 'Recipients');
const _delivery = SampleText(th: 'การจัดส่ง', en: 'Delivery');
const _confirmEmail = SampleText(th: 'ยืนยันอีเมล', en: 'Confirm your email');
const _confirmEmailDetail = SampleText(
  th: 'เราส่งรหัสไปที่กล่องจดหมายของคุณแล้ว',
  en: 'We sent a code to your inbox',
);
const _checkId = SampleText(th: 'ตรวจบัตรประจำตัว', en: 'Check your ID');
const _checkIdDetail = SampleText(
  th: 'ใช้เวลาประมาณหนึ่งนาที',
  en: 'This takes about a minute',
);
const _passcode = SampleText(th: 'ตั้งรหัสผ่าน', en: 'Set a passcode');
const _passcodeDetail = SampleText(
  th: 'ตัวเลขหกหลักที่คุณจำได้',
  en: 'Six digits you will remember',
);
const _pickedUp = SampleText(th: 'รับพัสดุแล้ว', en: 'Picked up');
const _inTransit = SampleText(th: 'อยู่ระหว่างขนส่ง', en: 'In transit');
const _outForDelivery = SampleText(th: 'กำลังนำส่ง', en: 'Out for delivery');
const _cart = SampleText(th: 'ตะกร้า', en: 'Cart');
const _pay = SampleText(th: 'ชำระเงิน', en: 'Payment');
const _cardEnds = SampleText(
  th: 'บัตรของคุณจะหมดอายุเดือนนี้',
  en: 'Your card ends this month',
);
const _review = SampleText(th: 'ตรวจสอบ', en: 'Review');

// MARK: - Drawings

/// The widths the lists draw at, in px.
const _narrow = 280.0;
const _medium = 540.0;
const _wide = 720.0;

const _completed = StratumStepStatus.completed;
const _current = StratumStepStatus.current;

/// A step named by [title], with [detail] under it.
StratumStep _step(
  BuildContext context,
  SampleText title, {
  SampleText? detail,
  StratumStepStatus status = StratumStepStatus.incomplete,
  IconData? icon,
  Widget? content,
  bool loading = false,
  FeedbackState? feedbackState,
}) => StratumStep(
  title: title.of(context),
  description: detail?.of(context),
  status: status,
  icon: icon == null ? null : Icon(icon),
  content: content,
  loading: loading,
  feedbackState: feedbackState,
);

Widget _idea(BuildContext context) => SizedBox(
  width: _medium,
  child: StratumSteps(
    size: WidgetSize.large,
    style: StratumStepStyle.number,
    steps: [
      _step(context, _submitIdea, detail: _submitIdeaDetail, status: _current),
      _step(context, _rally, detail: _rallyDetail),
      _step(context, _build, detail: _buildDetail),
    ],
  ),
);

Widget _foodOrder(BuildContext context) => SizedBox(
  width: _wide,
  child: StratumSteps(
    size: WidgetSize.large,
    style: StratumStepStyle.icon,
    steps: [
      _step(
        context,
        _order,
        detail: _orderDetail,
        status: _completed,
        icon: PhosphorIconsFill.checkCircle,
      ),
      _step(
        context,
        _preparing,
        detail: _preparingDetail,
        status: _completed,
        icon: PhosphorIconsFill.checkCircle,
      ),
      _step(
        context,
        _onTheWay,
        detail: _onTheWayDetail,
        status: _current,
        icon: PhosphorIconsRegular.truck,
      ),
      _step(
        context,
        _delivered,
        detail: _deliveredDetail,
        icon: PhosphorIconsRegular.forkKnife,
      ),
    ],
  ),
);

Widget _sale(BuildContext context) => SizedBox(
  width: _narrow,
  child: StratumSteps(
    axis: Axis.vertical,
    size: WidgetSize.large,
    style: StratumStepStyle.icon,
    colored: false,
    steps: [
      _step(
        context,
        _upload,
        detail: _uploadDetail,
        status: _completed,
        icon: PhosphorIconsRegular.checkCircle,
      ),
      _step(
        context,
        _mint,
        detail: _mintDetail,
        status: _current,
        icon: PhosphorIconsRegular.hammer,
        content: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: StratumButton(
            label: _seeStatus.of(context),
            style: StratumButtonStyle.outline,
            size: WidgetSize.medium,
            trailingIcon: PhosphorIconsRegular.arrowRight,
            onPressed: () {},
          ),
        ),
      ),
      _step(
        context,
        _approve,
        detail: _approveDetail,
        icon: PhosphorIconsRegular.sealCheck,
      ),
      _step(
        context,
        _putInSale,
        detail: _putInSaleDetail,
        icon: PhosphorIconsRegular.coinVertical,
      ),
    ],
  ),
);

Widget _workspace(BuildContext context) => SizedBox(
  width: _narrow,
  child: StratumSteps(
    axis: Axis.vertical,
    size: WidgetSize.large,
    style: StratumStepStyle.icon,
    colored: false,
    steps: [
      _step(
        context,
        _invite,
        status: _completed,
        icon: PhosphorIconsFill.users,
      ),
      _step(
        context,
        _iosApp,
        status: _completed,
        icon: PhosphorIconsFill.deviceMobile,
      ),
      _step(
        context,
        _extension,
        status: _current,
        icon: PhosphorIconsRegular.googleChromeLogo,
      ),
      _step(context, _firstEntry, icon: PhosphorIconsRegular.files),
      _step(context, _firstNote, icon: PhosphorIconsRegular.filePlus),
    ],
  ),
);

Widget _campaign(BuildContext context) => SizedBox(
  width: _wide,
  child: StratumSteps(
    size: WidgetSize.medium,
    style: StratumStepStyle.dot,
    steps: [
      _step(context, _campaignName, status: _completed),
      _step(context, _content, status: _completed),
      _step(
        context,
        _recipients,
        status: _current,
        feedbackState: FeedbackState.negative,
      ),
      _step(context, _delivery),
    ],
  ),
);

Widget _verify(BuildContext context) => SizedBox(
  width: _narrow,
  child: StratumSteps(
    axis: Axis.vertical,
    size: WidgetSize.large,
    style: StratumStepStyle.number,
    steps: [
      _step(
        context,
        _confirmEmail,
        detail: _confirmEmailDetail,
        status: _completed,
      ),
      _step(
        context,
        _checkId,
        detail: _checkIdDetail,
        status: _current,
        loading: true,
      ),
      _step(context, _passcode, detail: _passcodeDetail),
    ],
  ),
);

Widget _parcel(BuildContext context) => SizedBox(
  width: _narrow,
  child: StratumSteps(
    axis: Axis.vertical,
    size: WidgetSize.medium,
    style: StratumStepStyle.dot,
    steps: [
      _step(context, _pickedUp, status: _completed),
      _step(context, _inTransit, status: _current),
      _step(context, _outForDelivery),
      _step(context, _delivered),
    ],
  ),
);

Widget _payment(BuildContext context) => SizedBox(
  width: _medium,
  child: StratumSteps(
    size: WidgetSize.large,
    style: StratumStepStyle.icon,
    steps: [
      _step(
        context,
        _cart,
        status: _completed,
        icon: PhosphorIconsFill.shoppingCart,
      ),
      _step(
        context,
        _pay,
        detail: _cardEnds,
        status: _current,
        icon: PhosphorIconsRegular.creditCard,
        feedbackState: FeedbackState.warning,
      ),
      _step(context, _review, icon: PhosphorIconsRegular.receipt),
    ],
  ),
);
