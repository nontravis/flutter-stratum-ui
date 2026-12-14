part of 'chat_view.stories.dart';

/// What the Playground's assistant answers with, in turn: plain words, then
/// a markdown answer, then two more plain ones.
const _replies = [
  SampleText(
    th: 'ได้เลยค่ะ ขอตรวจสอบสักครู่นะคะ แล้วจะแจ้งผลให้ทราบ',
    en: 'Sure. Give me a moment to check, and I will tell you what I find.',
  ),
  SampleText(
    th:
        'นี่คือขั้นตอนที่แนะนำ:\n\n- อ่าน**เลขที่คำสั่งซื้อ**\n- ตรวจสอบสต็อก\n'
        '- ยืนยันกับลูกค้า\n\n```dart\nprint(order);\n```',
    en:
        'Here is the plan I suggest:\n\n- Read the **order number**\n'
        '- Check the stock\n- Confirm with the customer\n\n'
        '```dart\nprint(order);\n```',
  ),
  SampleText(
    th: 'เข้าใจแล้วค่ะ ต้องการให้ช่วยอะไรเพิ่มเติมไหมคะ',
    en: 'Got it. Is there anything else I can help with?',
  ),
  SampleText(
    th: 'ขอบคุณที่แจ้งนะคะ เรื่องนี้ **จัดการเรียบร้อย** แล้วค่ะ',
    en: 'Thanks for telling me. That one is **all taken care of** now.',
  ),
];

/// What Anna writes in turn when the reader presses Receive message: plain
/// words, then pictures and a file, then a reply to a message the thread has
/// not loaded.
const _incoming = [
  SampleText(
    th: 'ขอเลขที่คำสั่งซื้ออีกครั้งได้ไหมคะ',
    en: 'Could you send the order number once more?',
  ),
  SampleText(
    th: 'ส่งรูปและไฟล์ที่เกี่ยวข้องมาให้ค่ะ',
    en: 'Here are the pictures and the file that go with it.',
  ),
  SampleText(
    th: 'ตามที่คุยกันก่อนหน้านี้นะคะ',
    en: 'As we talked about before.',
  ),
];

/// The message the third incoming one quotes, which the thread loads only when
/// the reader taps the quote.
const SampleText _earlierText = SampleText(
  th: 'เลขที่คำสั่งซื้อคือ 48213 ค่ะ',
  en: 'The order number is 48213.',
);

const String _earlierId = 'earlier';

const _resetLabel = SampleText(
  th: 'เริ่มบทสนทนาใหม่',
  en: 'Reset conversation',
);
const _clearLabel = SampleText(th: 'ล้างแชท', en: 'Clear chat');
const _receiveLabel = SampleText(th: 'รับข้อความ', en: 'Receive message');
const _failNextLabel = SampleText(
  th: 'ให้การส่งครั้งหน้าล้มเหลว',
  en: 'Fail next send',
);
const _failArmedLabel = SampleText(
  th: 'การส่งครั้งหน้าจะล้มเหลว',
  en: 'Next send fails',
);
const _copyItem = SampleText(th: 'คัดลอก', en: 'Copy');
const _editItem = SampleText(th: 'แก้ไข', en: 'Edit');
const _deleteItem = SampleText(th: 'ลบ', en: 'Delete');
const _reactItem = SampleText(th: 'รีแอ็กต์', en: 'React');
const _copiedNote = SampleText(th: 'คัดลอกแล้ว', en: 'Copied to the clipboard');
const _openedNote = SampleText(th: 'เปิด', en: 'Opened');
const _cameraNote = SampleText(
  th: 'แอปเปิดกล้องตรงนี้',
  en: 'The app opens the camera here',
);
const _mediaNote = SampleText(
  th: 'แอปเปิดคลังรูปตรงนี้',
  en: 'The app opens the photo library here',
);
const _emojiNote = SampleText(
  th: 'แอปเปิดแผงอีโมจิตรงนี้',
  en: 'The app opens the emoji panel here',
);

/// The reactions the React item and the reaction chips toggle.
const _emojis = ['👍', '❤️', '😂'];

const StratumChatUser _assistant = StratumChatUser(
  id: 'assistant',
  name: 'Assistant',
);
