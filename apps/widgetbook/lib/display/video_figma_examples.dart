import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../feedback/alert_figma_examples.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

/// The width of the Figma clip frames, in px.
const _frameWidth = 280.0;

const _welcomeLabel = SampleText(
  th: 'แนะนำการใช้งาน Stratum',
  en: 'An introduction to Stratum',
);
const _welcomeTitle = SampleText(
  th: 'ยินดีต้อนรับสู่ Stratum!',
  en: 'Welcome to Stratum!',
);
const _welcomeBody = SampleText(
  th: 'ชมวิดีโอสั้นนี้เพื่อดูว่า Stratum ช่วยให้คุณทำงานได้ดีขึ้นอย่างไร',
  en:
      'Watch this quick video to know how Stratum can transform your '
      'productivity.',
);
const _loadingLabel = SampleText(th: 'ทัวร์ผลิตภัณฑ์', en: 'Product tour');
const _sendLabel = SampleText(th: 'ล่องเรือในทะเล', en: 'A boat trip at sea');
const _removeVideo = SampleText(th: 'ลบวิดีโอ', en: 'Remove the video');

/// The Figma examples of the video, in Figma order.
final List<GalleryExample> videoExamples = [
  (
    caption: 'A welcome video',
    build: (context) => ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xl,
      style: const WidgetStyle(width: _frameWidth),
      children: [
        StratumVideo(
          poster: const AssetImage('assets/sample_sunset.png'),
          semanticLabel: _welcomeLabel.of(context),
          ratio: StratumMediaRatio.r16x10,
        ),
        ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: context.theme.space.xs2,
          children: [
            Text(
              _welcomeTitle.of(context),
              style: StratumTextStyle.header.s24.colorPrimary.build(context),
            ),
            Text(
              _welcomeBody.of(context),
              style: StratumTextStyle.paragraph.s16.colorSecondary.build(
                context,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
  (
    caption: 'A video that loads',
    build: (context) => SizedBox(
      width: _frameWidth,
      child: StratumVideo(
        semanticLabel: _loadingLabel.of(context),
        ratio: StratumMediaRatio.r16x9,
        loading: true,
      ),
    ),
  ),
  (
    caption: 'A video to send',
    build: (_) => SizedBox(
      width: _frameWidth,
      child: ClosableExample(
        builder: (context, close) => StratumVideo(
          poster: const AssetImage('assets/sample_ocean.png'),
          semanticLabel: _sendLabel.of(context),
          removeLabel: _removeVideo.of(context),
          onRemove: close,
        ),
      ),
    ),
  ),
];
