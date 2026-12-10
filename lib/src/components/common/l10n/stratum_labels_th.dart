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
  String get chartNoData => 'ไม่มีข้อมูล';

  @override
  String get chartTypeLine => 'แผนภูมิเส้น';

  @override
  String get chartTypeBar => 'แผนภูมิแท่ง';

  @override
  String get chartTypePie => 'แผนภูมิวงกลม';

  @override
  String chartSummaryPeriod(String from, String to) {
    return '$from ถึง $to';
  }

  @override
  String chartLatest(String value) {
    return 'ล่าสุด $value';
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
}
