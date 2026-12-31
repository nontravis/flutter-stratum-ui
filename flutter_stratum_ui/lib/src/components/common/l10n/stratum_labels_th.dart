// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'stratum_labels.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class StratumLabelsTh extends StratumLabels {
  StratumLabelsTh([String locale = 'th']) : super(locale);

  @override
  String get closeButtonLabel => 'ปิด';

  @override
  String get expanded => 'ขยายแล้ว';

  @override
  String get collapsed => 'ยุบแล้ว';

  @override
  String removeItemLabel(String label) {
    return 'ลบ $label';
  }

  @override
  String increaseLabel(String target) {
    return 'เพิ่ม $target';
  }

  @override
  String decreaseLabel(String target) {
    return 'ลด $target';
  }

  @override
  String removedItemLabel(String label) {
    return 'ลบ $label แล้ว';
  }

  @override
  String get loadingLabel => 'กำลังโหลด';

  @override
  String get doneLabel => 'เสร็จแล้ว';

  @override
  String get failedLabel => 'ไม่สำเร็จ';

  @override
  String get loadingMoreLabel => 'กำลังโหลดเพิ่ม';

  @override
  String progressCountLabel(int completed, int total) {
    return '$completed จาก $total';
  }

  @override
  String get requiredMarker => 'จำเป็น';

  @override
  String get showMenuLabel => 'แสดงเมนู';

  @override
  String get retryLabel => 'ลองอีกครั้ง';

  @override
  String get placeholderPageTitle => 'เร็วๆ นี้';

  @override
  String reorderMoveAnnouncement(int position, int count) {
    return 'ย้ายไปลำดับที่ $position จาก $count';
  }

  @override
  String get reorderAtStartAnnouncement => 'อยู่ต้นรายการแล้ว';

  @override
  String get reorderAtEndAnnouncement => 'อยู่ท้ายรายการแล้ว';

  @override
  String get drawerLabel => 'เมนูการนำทาง';

  @override
  String get dismissLabel => 'ปิด';

  @override
  String get dialogLabel => 'กล่องโต้ตอบ';

  @override
  String get sheetLabel => 'ชีต';

  @override
  String get backLabel => 'ย้อนกลับ';

  @override
  String get dividerLabel => 'ปรับขนาดแผง';

  @override
  String get noticePositiveLabel => 'สำเร็จ';

  @override
  String get noticeInfoLabel => 'ข้อมูล';

  @override
  String get noticeWarningLabel => 'คำเตือน';

  @override
  String get noticeNegativeLabel => 'ข้อผิดพลาด';

  @override
  String noticeShortcutHint(String key) {
    return 'กด $key เพื่อไปที่การแจ้งเตือนนี้';
  }

  @override
  String get removePhotoLabel => 'ลบรูปภาพ';

  @override
  String get removeVideoLabel => 'ลบวิดีโอ';

  @override
  String get imageUnavailableLabel => 'แสดงรูปภาพไม่ได้';

  @override
  String get videoUnavailableLabel => 'แสดงวิดีโอไม่ได้';

  @override
  String get videoKindLabel => 'วิดีโอ';

  @override
  String get mediaPreviewPicture => 'รูปภาพ';

  @override
  String get mediaPreviewAudio => 'เสียง';

  @override
  String get mediaPreviewFile => 'ไฟล์';

  @override
  String get mediaPreviewOpenPicture => 'เปิดรูปภาพ';

  @override
  String mediaPreviewOpenPictureNamed(String name) {
    return 'เปิดรูปภาพ $name';
  }

  @override
  String get mediaPreviewOpenVideo => 'เปิดวิดีโอ';

  @override
  String mediaPreviewOpenVideoNamed(String name) {
    return 'เปิดวิดีโอ $name';
  }

  @override
  String get mediaPreviewOpenAudio => 'เปิดเสียง';

  @override
  String mediaPreviewOpenAudioNamed(String name) {
    return 'เปิดเสียง $name';
  }

  @override
  String get mediaPreviewOpenFile => 'เปิดไฟล์';

  @override
  String mediaPreviewOpenFileNamed(String name) {
    return 'เปิดไฟล์ $name';
  }

  @override
  String get mediaPreviewPlayVideo => 'เล่นวิดีโอ';

  @override
  String mediaPreviewPlayVideoNamed(String name) {
    return 'เล่นวิดีโอ $name';
  }

  @override
  String get mediaPreviewPlayAudio => 'เล่นเสียง';

  @override
  String mediaPreviewPlayAudioNamed(String name) {
    return 'เล่นเสียง $name';
  }

  @override
  String get mediaPreviewRemoveFile => 'ลบไฟล์';

  @override
  String get shiftKeyName => 'Shift';

  @override
  String get controlKeyName => 'Control';

  @override
  String get optionKeyName => 'Option';

  @override
  String get commandKeyName => 'Command';

  @override
  String get escapeKeyName => 'Escape';

  @override
  String get spaceKeyName => 'Space';

  @override
  String get upArrowKeyName => 'Up arrow';

  @override
  String get downArrowKeyName => 'Down arrow';

  @override
  String get leftArrowKeyName => 'Left arrow';

  @override
  String get rightArrowKeyName => 'Right arrow';

  @override
  String get returnKeyName => 'Return';

  @override
  String get backspaceKeyName => 'Backspace';

  @override
  String avatarNewCountLabel(int count) {
    return '$count รายการใหม่';
  }

  @override
  String get avatarLabel => 'รูปโปรไฟล์';

  @override
  String get escHintLabel => 'ESC';

  @override
  String get breadcrumbLabel => 'เส้นทางนำทาง';

  @override
  String get currentPageMarker => 'หน้าปัจจุบัน';

  @override
  String tabPositionLabel(int n, int count) {
    return 'แท็บที่ $n จาก $count';
  }

  @override
  String treeLevelLabel(int n) {
    return 'ระดับ $n';
  }

  @override
  String treePositionLabel(int n, int count) {
    return '$n จาก $count';
  }

  @override
  String get externalLinkLabel => 'เปิดในแท็บใหม่';

  @override
  String get fileKindImage => 'รูปภาพ';

  @override
  String get fileKindVectorImage => 'ภาพเวกเตอร์';

  @override
  String get fileKindVideo => 'วิดีโอ';

  @override
  String get fileKindAudio => 'เสียง';

  @override
  String get fileKindDocument => 'เอกสาร';

  @override
  String get fileKindSpreadsheet => 'สเปรดชีต';

  @override
  String get fileKindPresentation => 'งานนำเสนอ';

  @override
  String get fileKindText => 'ข้อความ';

  @override
  String get fileKindCode => 'โค้ด';

  @override
  String get fileKindArchive => 'ไฟล์บีบอัด';

  @override
  String get fileKindFile => 'ไฟล์';

  @override
  String get stepStatusNotStarted => 'ยังไม่เริ่ม';

  @override
  String get stepStatusCurrent => 'ปัจจุบัน';

  @override
  String get stepStatusCompleted => 'เสร็จแล้ว';

  @override
  String get stepStatusUnavailable => 'ไม่พร้อมใช้งาน';

  @override
  String get stepStatusWarning => 'คำเตือน';

  @override
  String get stepStatusError => 'ผิดพลาด';

  @override
  String stepPosition(int position, int total) {
    return 'ขั้นที่ $position จาก $total';
  }

  @override
  String chartUpPercent(String percent) {
    return 'เพิ่มขึ้น $percent เปอร์เซ็นต์';
  }

  @override
  String chartDownPercent(String percent) {
    return 'ลดลง $percent เปอร์เซ็นต์';
  }

  @override
  String get chartNoChange => 'ไม่เปลี่ยนแปลง';

  @override
  String get chartToday => 'วันนี้';

  @override
  String get noDataLabel => 'ไม่มีข้อมูล';

  @override
  String get chartTypeLine => 'แผนภูมิเส้น';

  @override
  String get chartTypeBar => 'แผนภูมิแท่ง';

  @override
  String get chartTypePie => 'แผนภูมิวงกลม';

  @override
  String get chartTypeShareBar => 'แถบสัดส่วน';

  @override
  String chartSummaryPeriod(String from, String to) {
    return '$from ถึง $to';
  }

  @override
  String chartLatest(String value) {
    return 'ล่าสุด $value';
  }

  @override
  String chartThreshold(String value) {
    return 'เกณฑ์ $value';
  }

  @override
  String chartPoint(String label, String value) {
    return '$label, $value';
  }

  @override
  String chartSeriesPoint(String series, String label, String value) {
    return '$series, $label, $value';
  }

  @override
  String chartBucket(
    String from,
    String to,
    String low,
    String high,
    String last,
  ) {
    return '$from ถึง $to, ต่ำสุด $low, สูงสุด $high, ล่าสุด $last';
  }

  @override
  String chartSeriesBucket(
    String series,
    String from,
    String to,
    String low,
    String high,
    String last,
  ) {
    return '$series, $from ถึง $to, ต่ำสุด $low, สูงสุด $high, ล่าสุด $last';
  }

  @override
  String chartSeriesSummary(
    String series,
    int count,
    String low,
    String high,
    String latest,
  ) {
    return '$series, $count จุด, ต่ำสุด $low, สูงสุด $high, ล่าสุด $latest';
  }

  @override
  String chartSeriesNumbered(int index) {
    return 'ชุดที่ $index';
  }

  @override
  String get chartReaderLabel => 'อ่านค่า';

  @override
  String avatarGroupLabel(int count) {
    return '$count คน';
  }

  @override
  String avatarGroupOverflowLabel(int count) {
    return 'แสดงอีก $count คน';
  }

  @override
  String get noResultsLabel => 'ไม่พบผลลัพธ์';

  @override
  String resultCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ผลลัพธ์',
    );
    return '$_temp0';
  }

  @override
  String get clearLabel => 'ล้าง';

  @override
  String showOptionsLabel(String target) {
    return 'แสดงตัวเลือก $target';
  }

  @override
  String get editHint => 'กดเพื่อแก้ไข';

  @override
  String get numberValueLabel => 'ตัวเลข';

  @override
  String get numberMinusLabel => 'ลบ';

  @override
  String get numberPlusLabel => 'บวก';

  @override
  String get numberUpLabel => 'เพิ่มขึ้น';

  @override
  String get numberDownLabel => 'ลดลง';

  @override
  String get numberAboutLabel => 'ประมาณ';

  @override
  String get numberRangeLabel => 'ถึง';

  @override
  String get numberPercentLabel => 'เปอร์เซ็นต์';

  @override
  String get amountHiddenLabel => 'ซ่อนจำนวนเงินไว้';

  @override
  String get partlyOnLabel => 'เปิดบางส่วน';

  @override
  String get savingLabel => 'กำลังบันทึก';

  @override
  String get themeToggleLabel => 'ธีม';

  @override
  String get lightModeName => 'สว่าง';

  @override
  String get darkModeName => 'มืด';

  @override
  String get systemModeName => 'ตามระบบ';

  @override
  String socialButtonLabel(String name) {
    return 'ดำเนินการต่อด้วย $name';
  }

  @override
  String walletButtonLabel(String name) {
    return '$name';
  }

  @override
  String connectWalletLabel(String name) {
    return 'เชื่อมต่อ $name';
  }

  @override
  String get googlePlayBadgeLabel => 'Get it on Google Play';

  @override
  String get appStoreBadgeLabel => 'Download on the App Store';

  @override
  String get macAppStoreBadgeLabel => 'Download on the Mac App Store';

  @override
  String get galaxyStoreBadgeLabel => 'Available on Galaxy Store';

  @override
  String get appGalleryBadgeLabel => 'Explore it on AppGallery';

  @override
  String ratingShownLabel(String label) {
    return 'ให้คะแนน $label จาก 5';
  }

  @override
  String ratingStarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ดาว',
    );
    return '$_temp0';
  }

  @override
  String ratingHeartLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count หัวใจ',
    );
    return '$_temp0';
  }

  @override
  String ratingDotLabel(int position) {
    return '$position จาก 5';
  }

  @override
  String get ratingFaceAngryLabel => 'ไม่พอใจมาก';

  @override
  String get ratingFaceFrowningLabel => 'ไม่พอใจ';

  @override
  String get ratingFaceNeutralLabel => 'เฉย ๆ';

  @override
  String get ratingFaceSmilingLabel => 'พอใจ';

  @override
  String get ratingFaceGrinningLabel => 'พอใจมาก';

  @override
  String get ratingNotRatedLabel => 'ยังไม่ได้ให้คะแนน';

  @override
  String get yesterdayLabel => 'เมื่อวาน';

  @override
  String relativeMinutesAgo(int count) {
    return '$count นาทีที่แล้ว';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count ชั่วโมงที่แล้ว';
  }

  @override
  String get editedLabel => 'แก้ไขแล้ว';

  @override
  String get messageDeletedLabel => 'ข้อความถูกลบแล้ว';

  @override
  String get sendFailedAnnouncement => 'ส่งข้อความไม่สำเร็จ ลองอีกครั้ง';

  @override
  String newMessagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ข้อความใหม่ $count ข้อความ',
    );
    return '$_temp0';
  }

  @override
  String incomingMessageLabel(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String commentCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ความคิดเห็น',
    );
    return '$_temp0';
  }

  @override
  String get noCommentsLabel => 'ยังไม่มีความคิดเห็น';

  @override
  String get commentPostedAnnouncement => 'โพสต์ความคิดเห็นแล้ว';

  @override
  String showMoreRepliesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ดูการตอบกลับอีก $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get loadMoreCommentsLabel => 'โหลดความคิดเห็นเพิ่มเติม';

  @override
  String replyToLabel(String author) {
    return 'ตอบกลับ $author';
  }

  @override
  String likeCommentLabel(String author, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ถูกใจ',
    );
    return 'ถูกใจความคิดเห็นของ $author, $_temp0';
  }

  @override
  String dislikeCommentLabel(String author, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไม่ถูกใจ',
    );
    return 'ไม่ถูกใจความคิดเห็นของ $author, $_temp0';
  }

  @override
  String get highlightedLabel => 'ไฮไลต์';

  @override
  String get emptyChatLabel => 'ยังไม่มีข้อความ';

  @override
  String get postErrorText => 'โพสต์ความคิดเห็นไม่สำเร็จ';

  @override
  String get jumpToLatestLabel => 'ไปที่ข้อความล่าสุด';

  @override
  String typingLabel(String name) {
    return '$name กำลังพิมพ์';
  }

  @override
  String typingManyLabel(String names) {
    return '$names กำลังพิมพ์';
  }

  @override
  String get messageOptionsLabel => 'ตัวเลือกข้อความ';

  @override
  String get originalMessageLabel => 'ข้อความต้นฉบับ';

  @override
  String get sendingStatus => 'กำลังส่ง';

  @override
  String get sentStatus => 'ส่งแล้ว';

  @override
  String get readStatus => 'อ่านแล้ว';

  @override
  String get discardLabel => 'ทิ้ง';

  @override
  String get replyLabel => 'ตอบกลับ';

  @override
  String get stopLabel => 'หยุด';

  @override
  String get copyLabel => 'คัดลอก';

  @override
  String copyItemLabel(String name) {
    return 'คัดลอก $name';
  }

  @override
  String get copiedLabel => 'คัดลอกแล้ว';

  @override
  String get copyFailedLabel => 'คัดลอกไม่สำเร็จ';

  @override
  String get cutLabel => 'ตัด';

  @override
  String get pasteLabel => 'วาง';

  @override
  String get selectAllLabel => 'เลือกทั้งหมด';

  @override
  String get textActionsLabel => 'การทำงานกับข้อความที่เลือก';

  @override
  String get regenerateLabel => 'สร้างใหม่';

  @override
  String get alertNoteLabel => 'หมายเหตุ';

  @override
  String get alertTipLabel => 'เคล็ดลับ';

  @override
  String get alertImportantLabel => 'สำคัญ';

  @override
  String get alertWarningLabel => 'คำเตือน';

  @override
  String get alertCautionLabel => 'ระวัง';

  @override
  String get editLabel => 'แก้ไข';

  @override
  String get deleteLabel => 'ลบ';

  @override
  String get saveLabel => 'บันทึก';

  @override
  String get cancelLabel => 'ยกเลิก';

  @override
  String get chatLoadErrorText => 'โหลดข้อความไม่สำเร็จ';

  @override
  String get sendLabel => 'ส่ง';

  @override
  String get attachFileLabel => 'แนบไฟล์';

  @override
  String get takePhotoLabel => 'ถ่ายรูป';

  @override
  String get addMediaLabel => 'เพิ่มสื่อ';

  @override
  String get addEmojiLabel => 'เพิ่มอีโมจิ';

  @override
  String messageFieldLabel(String thread) {
    return 'ส่งข้อความถึง $thread';
  }

  @override
  String get messagePlaceholder => 'ส่งข้อความ…';

  @override
  String get commentPlaceholder => 'เขียนความคิดเห็น…';

  @override
  String get replyPlaceholder => 'เขียนคำตอบกลับ…';

  @override
  String get commentLabel => 'แสดงความคิดเห็น';

  @override
  String moreImagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รูปภาพอีก $count รูป',
    );
    return '$_temp0';
  }

  @override
  String moreFilesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ไฟล์อีก $count ไฟล์',
    );
    return '$_temp0';
  }

  @override
  String get noOptionsLabel => 'ไม่มีตัวเลือก';

  @override
  String pickedCountPhrase(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เลือกแล้ว $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String moreItemsPhrase(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อีก $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String get mediaViewerLabel => 'ตัวดูรูป วิดีโอ และไฟล์';

  @override
  String get zoomInLabel => 'ซูมเข้า';

  @override
  String get zoomOutLabel => 'ซูมออก';

  @override
  String get nextLabel => 'ถัดไป';

  @override
  String get previousLabel => 'ก่อนหน้า';

  @override
  String get moreLabel => 'เพิ่มเติม';

  @override
  String mediaPositionPhrase(int position, int count) {
    return '$position จาก $count';
  }

  @override
  String mediaImagePhrase(int position, int count) {
    return 'รูปที่ $position จาก $count';
  }

  @override
  String mediaVideoPhrase(int position, int count) {
    return 'วิดีโอที่ $position จาก $count';
  }

  @override
  String mediaFilePhrase(int position, int count) {
    return 'ไฟล์ที่ $position จาก $count';
  }

  @override
  String get mediaViewerShare => 'แชร์';

  @override
  String get mediaViewerDownload => 'ดาวน์โหลด';

  @override
  String get mediaViewerCopy => 'คัดลอก';

  @override
  String get mediaViewerOpenWith => 'เปิดด้วย';

  @override
  String get mediaViewerOpenInNewTab => 'เปิดในแท็บใหม่';

  @override
  String get mediaViewerSaved => 'บันทึกแล้ว';

  @override
  String get mediaViewerNoApp => 'ไม่มีแอปที่เปิดไฟล์นี้ได้';

  @override
  String mediaViewerActionFailed(String action) {
    return '$actionไม่สำเร็จ ลองอีกครั้ง';
  }

  @override
  String mediaViewerActionUnsupported(String action) {
    return '$actionใช้กับไฟล์นี้ไม่ได้';
  }

  @override
  String get mediaViewerDeletePrompt => 'ลบรายการนี้ไหม';

  @override
  String get mediaViewerEmptyFile => 'ไฟล์ว่าง';

  @override
  String get mediaViewerTooLong =>
      'แสดงเฉพาะส่วนต้น ไฟล์ยาวเกินกว่าจะแสดงทั้งหมด';

  @override
  String get mediaViewerCannotPreview => 'ไม่สามารถแสดงตัวอย่างได้';

  @override
  String get mediaViewerFileFailed => 'เปิดไฟล์นี้ไม่สำเร็จ';

  @override
  String get mediaViewerLoadFailed => 'โหลดไฟล์ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String mediaViewerPdfPage(int page, int count) {
    return 'หน้า $page จาก $count';
  }

  @override
  String get qrCodeLabel => 'คิวอาร์โค้ด';

  @override
  String get barcodeLabel => 'บาร์โค้ด';

  @override
  String get codeExpiredText => 'โค้ดหมดอายุ';

  @override
  String get codeRefreshLabel => 'รีเฟรช';

  @override
  String get codeErrorText => 'แสดงโค้ดไม่ได้';

  @override
  String tagAddedLabel(String label) {
    return 'เพิ่ม $label แล้ว';
  }

  @override
  String tagDuplicateLabel(String label) {
    return 'มี $label อยู่แล้ว';
  }

  @override
  String selectedTagLabel(String label) {
    return '$label กด Backspace เพื่อลบ';
  }

  @override
  String get dropZoneLabel => 'วางไฟล์ที่นี่ หรือคลิกเพื่ออัปโหลด';

  @override
  String get dropZoneDragLabel => 'ปล่อยเพื่อเริ่มอัปโหลด';

  @override
  String dropZoneFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เพิ่มแล้ว $count ไฟล์',
    );
    return '$_temp0';
  }

  @override
  String get reorderHandleLabel => 'จัดลำดับ';

  @override
  String get sliderMinimumLabel => 'ค่าต่ำสุด';

  @override
  String get sliderMaximumLabel => 'ค่าสูงสุด';

  @override
  String pinCodeLengthLabel(int length) {
    return 'รหัส $length หลัก';
  }

  @override
  String pinReferenceLabel(String reference) {
    return 'อ้างอิง: $reference';
  }

  @override
  String pinFilledCountLabel(int filled, int length) {
    return '$filled จาก $length';
  }

  @override
  String get playLabel => 'เล่น';

  @override
  String get pauseLabel => 'หยุดชั่วคราว';

  @override
  String get replayLabel => 'เล่นอีกครั้ง';

  @override
  String get muteLabel => 'ปิดเสียง';

  @override
  String get unmuteLabel => 'เปิดเสียง';

  @override
  String get volumeLabel => 'ระดับเสียง';

  @override
  String get playbackPositionLabel => 'ตำแหน่งการเล่น';

  @override
  String mediaSeekReading(String past, String total) {
    return '$past จาก $total';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ชั่วโมง',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count นาที',
    );
    return '$_temp0';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วินาที',
    );
    return '$_temp0';
  }

  @override
  String get settingsLabel => 'การตั้งค่า';

  @override
  String get speedLabel => 'ความเร็ว';

  @override
  String get normalSpeedLabel => 'ปกติ';

  @override
  String get captionsLabel => 'คำบรรยาย';

  @override
  String get captionsOffLabel => 'ปิด';

  @override
  String get fullScreenLabel => 'เต็มจอ';

  @override
  String get exitFullScreenLabel => 'ออกจากเต็มจอ';

  @override
  String get audioUnavailableLabel => 'เล่นเสียงไม่ได้';

  @override
  String get unsavedChangesTitle => 'ออกโดยไม่บันทึกไหม';

  @override
  String get unsavedChangesDescription => 'ข้อมูลที่แก้ไว้จะหายไป';

  @override
  String get unsavedChangesLeaveLabel => 'ออก';

  @override
  String get unsavedChangesStayLabel => 'อยู่ต่อ';
}
