import 'package:stratum_ui_widgetbook/kit/sample_text.dart';

/// The built-in text of the docs node, in both toolbar languages.
///
/// Resolve each with `toolbarLocale`.
abstract final class CatalogText {
  static const openInFigma = SampleText(
    th: 'เปิดใน Figma',
    en: 'Open in Figma',
  );
  static const noFigmaDesign = SampleText(
    th: 'ไม่มีแบบใน Figma',
    en: 'No Figma design',
  );
  static const copy = SampleText(th: 'คัดลอก', en: 'Copy');
  static const usage = SampleText(th: 'การใช้งาน', en: 'Usage');
  static const run = SampleText(th: 'ลองรัน', en: 'Run');
  static const copied = SampleText(th: 'คัดลอกแล้ว', en: 'Copied');
  static const copyFailed = SampleText(
    th: 'คัดลอกไม่สำเร็จ',
    en: 'Copy failed',
  );
  static const example = SampleText(th: 'ตัวอย่าง', en: 'Example');
  static const doLabel = SampleText(th: 'ควรทำ', en: 'Do');
  static const dontLabel = SampleText(th: 'ไม่ควรทำ', en: "Don't");
  static const doAndDont = SampleText(
    th: 'ควรทำและไม่ควรทำ',
    en: "Do and Don't",
  );
  static const props = SampleText(th: 'พร็อพ', en: 'Props');
  static const propName = SampleText(th: 'ชื่อ', en: 'Name');
  static const propValue = SampleText(th: 'ค่า', en: 'Value');
  static const propDescription = SampleText(th: 'คำอธิบาย', en: 'Description');
  static const accessibility = SampleText(
    th: 'การเข้าถึง',
    en: 'Accessibility',
  );
  static const filterGlyphs = SampleText(
    th: 'กรองไอคอนตามชื่อหรือคำสำคัญ',
    en: 'Filter glyphs by name or keyword',
  );
  static const filterFlags = SampleText(
    th: 'กรองธงตามชื่อหรือรหัส',
    en: 'Filter flags by name or code',
  );
  static const filterBankLogos = SampleText(
    th: 'กรองโลโก้ธนาคารตามชื่อหรือรหัส',
    en: 'Filter bank logos by name or code',
  );
}
