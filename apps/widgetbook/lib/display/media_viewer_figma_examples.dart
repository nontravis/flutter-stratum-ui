import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart'
    show MediaViewerPdfPreviewer;
import 'package:material_ui/material_ui.dart' hide Badge;

import '../control/media_player_presets.dart' show sampleVideoSource;
import '../kit/callback_report.dart';
import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';
import 'media_viewer_knobs.dart' show mediaSampleFactory, samplePdf;

// MARK: - Box

const _phoneSize = Size(390, 844);
const _phoneInsets = EdgeInsets.only(top: 44, bottom: 34);
const _computerSize = Size(800, 600);

/// A live viewer in a box [size] wide and high, which it reads as its window.
///
/// A narrower stage scales the whole box down: a sideways scroll would take
/// the drags that page the viewer.
GalleryExample _boxed(
  String caption, {
  Size size = _phoneSize,
  EdgeInsets insets = _phoneInsets,
  required MediaViewer Function(BuildContext context) viewer,
}) => (
  caption: caption,
  build: (context) {
    // The box has no route to close, so a press of close only reports.
    final close = reportCallback(context, 'Close');
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.fromSize(
        size: size,
        child: _EnteredByUser(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: size,
              padding: insets,
              viewPadding: insets,
              viewInsets: EdgeInsets.zero,
            ),
            child: WindowSizeScope(
              child: ClipRect(
                child: Navigator(
                  requestFocus: false,
                  routeTraversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
                  onDidRemovePage: (_) {},
                  pages: [
                    MaterialPage<void>(
                      child: PopScope(
                        canPop: false,
                        onPopInvokedWithResult: (_, _) => close(),
                        child: viewer(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  },
);

/// Keeps [child] from taking the focus by itself as it first shows; the user
/// can move the focus into it after that.
class _EnteredByUser extends StatefulWidget {
  const _EnteredByUser({required this.child});

  final Widget child;

  @override
  State<_EnteredByUser> createState() => _EnteredByUserState();
}

class _EnteredByUserState extends State<_EnteredByUser> {
  bool _isOpening = true;

  @override
  void initState() {
    super.initState();
    // The autofocus of the first build is applied before the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isOpening = false);
    });
  }

  @override
  Widget build(BuildContext context) =>
      ExcludeFocus(excluding: _isOpening, child: widget.child);
}

// MARK: - Items

const _mali = SampleText(th: 'มะลิ', en: 'Mali');
const _dawn = SampleText(th: 'วันนี้ 06:12', en: 'Today, 06:12');
const _sunsetLabel = SampleText(
  th: 'พระอาทิตย์ตกที่อ่าว',
  en: 'Sunset over the bay',
);
const _oceanLabel = SampleText(th: 'น้ำทะเลสีฟ้า', en: 'Blue sea water');
const _waves = SampleText(
  th: 'คลื่นเล็กยามรุ่งอรุณ',
  en: 'Small waves at dawn',
);
const _longStory = SampleText(
  th:
      'คลื่นเล็กยามรุ่งอรุณ เราออกจากบ้านตอนตีห้าขณะที่ถนนยังมืด '
      'และได้ชายหาดทั้งผืนเป็นของเราจนกระทั่งเรือประมงลำแรกเข้าฝั่ง '
      'พ่อชงกาแฟบนเตาเล็ก พลอยเจอปูสามตัวใต้หินก้อนเดียวกัน '
      'และไม่มีใครดูโทรศัพท์เลยตลอดสองชั่วโมง น้ำลงต่ำกว่าปีก่อน '
      'เราจึงเดินออกไปถึงท่าเรือเก่าแล้วเดินกลับ ถ้าจะมา ให้จอดรถหลังวัด '
      'เอาเสื้อกันลมมาด้วย และอยู่รอดูแสงหลังหกโมงเล็กน้อย '
      'ทรายเปียกจะกลายเป็นสีชมพูราวสี่นาที แล้วก็หายไป',
  en:
      'Small waves at dawn. We left the house at five, while the road was '
      'still dark, and had the whole beach to ourselves until the first '
      'fishing boats came in. Dad made coffee on the little stove, Ploy found '
      'three crabs under the same rock, and nobody looked at a phone for two '
      'hours. The tide was lower than last year, so we walked all the way out '
      'to the old pier and back. If you go, park behind the temple, bring a '
      'jacket for the wind, and stay for the light just after six: it turns '
      'the wet sand pink for about four minutes, and then it is gone.',
);

const _sunset = AssetImage('assets/sample_sunset.png');
const _ocean = AssetImage('assets/sample_ocean.png');

/// Four photos of one album, the second with [caption].
List<MediaViewerItem> _album(BuildContext context, SampleText caption) {
  MediaViewerItem photo(
    ImageProvider picture,
    SampleText label, [
    SampleText? caption,
  ]) => MediaViewerItem.image(
    picture,
    caption: caption?.of(context),
    title: _mali.of(context),
    subtitle: _dawn.of(context),
    semanticLabel: label.of(context),
  );

  return [
    photo(_ocean, _oceanLabel),
    photo(_sunset, _sunsetLabel, caption),
    photo(_ocean, _oceanLabel),
    photo(_sunset, _sunsetLabel),
  ];
}

MediaViewerAction _share(BuildContext context) {
  final report = reportCallback(context, 'Share');
  return MediaViewerAction(
    icon: PhosphorIconsRegular.shareNetwork,
    label: const SampleText(th: 'แชร์', en: 'Share').of(context),
    onPressed: (_) => report(),
  );
}

MediaViewer _albumViewer(
  BuildContext context, {
  required SampleText name,
  SampleText caption = _waves,
  bool isChromeInitiallyShown = true,
}) => MediaViewer(
  items: _album(context, caption),
  initialIndex: 1,
  actions: [_share(context)],
  semanticLabel: name.of(context),
  isChromeInitiallyShown: isChromeInitiallyShown,
);

// A PDF of the catalog's built-in font, which draws no Thai.
final _plan = samplePdf([
  _planPage([
    'Saturday, by the old pier',
    '',
    'We meet at the pier at eight in the morning.',
    'Park behind the temple and walk down',
    'past the fishing boats.',
  ], heading: 'Plan for the beach day'),
  _planPage([
    'The tide is lowest at nine, so we walk out',
    'to the end of the pier before breakfast.',
    '',
    'Bring a jacket for the wind, water, and a hat.',
    'If it rains, we wait at the cafe by the pier.',
  ]),
]);

/// The drawing commands of one A6 page of [lines] under [heading].
String _planPage(List<String> lines, {String? heading}) => [
  if (heading != null) 'BT /F 20 Tf 32 368 Td ($heading) Tj ET',
  for (final (index, line) in lines.indexed)
    'BT /F 11 Tf 32 ${336 - index * 18} Td ($line) Tj ET',
].join('\n');

// MARK: - Examples

/// The Figma examples of the media viewer, in Figma order.
final List<GalleryExample> mediaViewerExamples = [
  _boxed(
    'A photo in an album',
    viewer: (context) => _albumViewer(
      context,
      name: const SampleText(th: 'ภาพในอัลบั้ม', en: 'A photo in an album'),
    ),
  ),
  _boxed(
    'A photo with a long caption',
    viewer: (context) => _albumViewer(
      context,
      name: const SampleText(
        th: 'ภาพที่มีคำบรรยายยาว',
        en: 'A photo with a long caption',
      ),
      caption: _longStory,
    ),
  ),
  _boxed(
    'One video',
    viewer: (context) => MediaViewer(
      items: [
        MediaViewerItem.video(
          _ocean,
          source: sampleVideoSource,
          caption: const SampleText(
            th: 'ล่องเรือ 0:42',
            en: 'Boat trip, 0:42',
          ).of(context),
          title: const SampleText(th: 'พลอย', en: 'Ploy').of(context),
          subtitle: const SampleText(
            th: 'เมื่อวาน 20:30',
            en: 'Yesterday, 20:30',
          ).of(context),
        ),
      ],
      playbackFactory: mediaSampleFactory,
      semanticLabel: const SampleText(
        th: 'วิดีโอหนึ่งคลิป',
        en: 'One video',
      ).of(context),
    ),
  ),
  _boxed(
    'A photo with the bars hidden',
    viewer: (context) => _albumViewer(
      context,
      name: const SampleText(
        th: 'ภาพที่ซ่อนแถบไว้',
        en: 'A photo with the bars hidden',
      ),
      isChromeInitiallyShown: false,
    ),
  ),
  _boxed(
    'A document in a chat',
    viewer: (context) => MediaViewer(
      items: [
        MediaViewerItem.file(
          MediaViewerFile.bytes(_plan, name: 'beach-day.pdf'),
          title: _mali.of(context),
          subtitle: const SampleText(
            th: 'วันนี้ 09:20',
            en: 'Today, 09:20',
          ).of(context),
        ),
      ],
      actions: [_share(context)],
      previewers: const [MediaViewerPdfPreviewer()],
      semanticLabel: const SampleText(
        th: 'เอกสารในแชต',
        en: 'A document in a chat',
      ).of(context),
    ),
  ),
  _boxed(
    'A photo on a computer',
    size: _computerSize,
    insets: EdgeInsets.zero,
    viewer: (context) => _albumViewer(
      context,
      name: const SampleText(
        th: 'ภาพบนคอมพิวเตอร์',
        en: 'A photo on a computer',
      ),
    ),
  ),
];
