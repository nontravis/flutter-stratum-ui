import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../feedback/alert_figma_examples.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

/// The width of the Figma picture frames, in px.
const _frameWidth = 280.0;

const _coverLabel = SampleText(th: 'คลื่นทะเลสีฟ้า', en: 'Blue ocean waves');
const _coverTitle = SampleText(th: 'เพลงช่วยจดจ่อ', en: 'Focus Flow Music');
const _coverBody = SampleText(
  th: 'ฮิปฮอปบรรเลงจังหวะสนุก',
  en: 'Uptempo instrumental hip hop beats.',
);
const _missingLabel = SampleText(th: 'รูปจากทริป', en: 'A photo from the trip');
const _unavailable = SampleText(
  th: 'แสดงรูปภาพไม่ได้',
  en: 'Photo unavailable',
);
const _sendLabel = SampleText(
  th: 'พระอาทิตย์ตกที่อ่าว',
  en: 'Sunset over the bay',
);
const _removePhoto = SampleText(th: 'ลบรูปภาพ', en: 'Remove the photo');

/// The Figma examples of the image, in Figma order.
final List<GalleryExample> imageExamples = [
  (
    caption: 'A playlist cover',
    build: (context) => ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.md,
      style: const WidgetStyle(width: _frameWidth),
      children: [
        StratumImage(
          image: const AssetImage('assets/sample_ocean.png'),
          semanticLabel: _coverLabel.of(context),
        ),
        ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: context.theme.space.xs4,
          children: [
            Text(
              _coverTitle.of(context),
              style: StratumTextStyle.header.s18.colorPrimary.build(context),
            ),
            Text(
              _coverBody.of(context),
              style: StratumTextStyle.paragraph.s16.colorPrimary.build(context),
            ),
          ],
        ),
      ],
    ),
  ),
  (
    caption: 'A photo that cannot be shown',
    build: (context) => SizedBox(
      width: _frameWidth,
      child: StratumImage(
        image: null,
        semanticLabel: _missingLabel.of(context),
        ratio: StratumMediaRatio.r4x3,
        label: _unavailable.of(context),
      ),
    ),
  ),
  (
    caption: 'A photo to send',
    build: (_) => SizedBox(
      width: _frameWidth,
      child: ClosableExample(
        builder: (context, close) => StratumImage(
          image: const AssetImage('assets/sample_sunset.png'),
          semanticLabel: _sendLabel.of(context),
          removeLabel: _removePhoto.of(context),
          onRemove: close,
        ),
      ),
    ),
  ),
];
