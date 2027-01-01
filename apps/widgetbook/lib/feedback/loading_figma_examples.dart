import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Bars

/// The width of the Figma bars, in px.
const _barWidth = 280.0;

GalleryExample _bar(String caption, WidgetBuilder build) => (
  caption: caption,
  build: (_) => SizedBox(
    width: _barWidth,
    child: Builder(builder: build),
  ),
);

const _responses = SampleText(th: 'คำตอบ 5 รายการ', en: '5 responses');
const _toGoal = SampleText(th: 'ถึงเป้าหมาย 50%', en: '50% to your goal');
const _complete = SampleText(th: 'เสร็จแล้ว 30%', en: '30% complete');
const _tasksLeft = SampleText(
  th: 'เหลือ 3 งาน (ประมาณ 4 นาที)',
  en: '3 tasks left (about 4 minutes)',
);

/// The Figma examples of the progress bar, in Figma order.
final List<GalleryExample> progressBarExamples = [
  _bar(
    'Responses toward a goal',
    (context) => StratumProgressBar(
      value: 0.5,
      size: WidgetSize.large,
      label: _responses.of(context),
      showLabel: true,
      helperText: _toGoal.of(context),
    ),
  ),
  _bar(
    'Tasks left',
    (context) => StratumProgressBar(
      value: 0.3,
      colored: true,
      size: WidgetSize.large,
      label: _complete.of(context),
      showLabel: true,
      helperText: _tasksLeft.of(context),
    ),
  ),
];

const _stepsPassed = SampleText(
  th: 'ผ่านแล้ว 3 จาก 4 ขั้นตอน',
  en: '3 of 4 steps passed',
);
const _tooHot = SampleText(
  th: 'อุณหภูมิใกล้ถึง 90 °C',
  en: 'Temperature is close to 90 °C',
);
const _passwordLabel = SampleText(
  th: 'ความแข็งแรงของรหัสผ่าน',
  en: 'Password strength',
);
const _passwordNote = SampleText(
  th: 'ดีแล้ว เพิ่มสัญลักษณ์เพื่อให้แข็งแรง',
  en: 'Good. Add a symbol to make it strong.',
);

/// The Figma examples of the segmented bar, in Figma order.
final List<GalleryExample> segmentedBarExamples = [
  _bar(
    'Steps passed',
    (context) => StratumSegmentedBar(
      segmentCount: 4,
      completedCount: 3,
      colored: true,
      size: WidgetSize.large,
      label: _stepsPassed.of(context),
      showLabel: true,
    ),
  ),
  _bar(
    'A machine close to its limit',
    (context) => StratumSegmentedBar(
      segmentCount: 6,
      completedCount: 5,
      feedbackState: FeedbackState.negative,
      size: WidgetSize.large,
      errorMessage: _tooHot.of(context),
    ),
  ),
  _bar(
    'How strong a password is',
    (context) => StratumSegmentedBar(
      segmentCount: 4,
      completedCount: 3,
      colored: true,
      size: WidgetSize.large,
      label: _passwordLabel.of(context),
      showLabel: true,
      helperText: _passwordNote.of(context),
    ),
  ),
];

const _buffering = SampleText(th: 'กำลังบัฟเฟอร์...', en: 'Buffering...');
const _loadingSong = SampleText(
  th: 'กำลังโหลดเพลง...',
  en: 'Loading the song...',
);
const _reconnecting = SampleText(
  th: 'กำลังเชื่อมต่อไลฟ์สดอีกครั้ง...',
  en: 'Reconnecting to the live stream...',
);

GalleryExample _buffers(String caption, SampleText helper) => _bar(
  caption,
  (context) => StratumBufferingBar(
    size: WidgetSize.large,
    helperText: helper.of(context),
  ),
);

/// The Figma examples of the buffering bar, in Figma order.
final List<GalleryExample> bufferingBarExamples = [
  _buffers('A video that buffers', _buffering),
  _buffers('A song that loads', _loadingSong),
  _buffers('A live stream that reconnects', _reconnecting),
];

// MARK: - Spinner

const _loading = SampleText(th: 'กำลังโหลด…', en: 'Loading…');
const _uploading = SampleText(th: 'กำลังอัปโหลด…', en: 'Uploading…');
const _downloading = SampleText(th: 'กำลังดาวน์โหลด…', en: 'Downloading…');
const _filesSent = SampleText(th: 'ส่งไฟล์แล้ว', en: 'Files sent');
const _noConnection = SampleText(th: 'ไม่มีการเชื่อมต่อ', en: 'No connection');
const _filled = SampleText(th: 'เติมแล้ว 65%', en: '65% filled');

/// The Figma examples of the spinner, in Figma order.
final List<GalleryExample> spinnerExamples = [
  (
    caption: 'A page that loads',
    build: (context) => StratumSpinner(
      size: WidgetSize.large,
      label: _loading.of(context),
      showLabel: true,
    ),
  ),
  (
    caption: 'A file on its way up',
    build: (context) => StratumSpinner(
      type: StratumSpinnerType.pieFill,
      value: 0.65,
      size: WidgetSize.large,
      label: _uploading.of(context),
      showLabel: true,
    ),
  ),
  (
    caption: 'A file on its way down',
    build: (context) => StratumSpinner(
      type: StratumSpinnerType.progress,
      value: 0.25,
      size: WidgetSize.large,
      label: _downloading.of(context),
      showLabel: true,
    ),
  ),
  (
    caption: 'Files sent',
    build: (context) => StratumSpinner(
      feedbackState: FeedbackState.positive,
      size: WidgetSize.large,
      label: _filesSent.of(context),
      successMessage: _filesSent.of(context),
      showLabel: true,
    ),
  ),
  (
    caption: 'No connection',
    build: (context) => StratumSpinner(
      feedbackState: FeedbackState.negative,
      size: WidgetSize.large,
      label: _noConnection.of(context),
      errorMessage: _noConnection.of(context),
      showLabel: true,
    ),
  ),
  (
    caption: 'A tank that fills',
    build: (context) => StratumSpinner(
      type: StratumSpinnerType.progress,
      value: 0.65,
      colored: true,
      size: WidgetSize.large,
      label: _filled.of(context),
      showLabel: true,
    ),
  ),
];
