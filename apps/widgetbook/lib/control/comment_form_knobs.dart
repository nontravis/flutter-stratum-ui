import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_form_custom_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/image_knobs.dart' show samplePicturePath;
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumCommentForm` constructor param, the `argsType` of its
/// stories.
///
/// `controller` has no field: the story's form keeps its own text. The three
/// callbacks have no field: the
/// story passes callbacks that report `onSubmitted called` and the like.
class CommentFormKnobs {
  const CommentFormKnobs({
    required this.avatar,
    this.replyTo,
    this.placeholder,
    this.submitLabel,
    this.fieldLabel,
    required this.errorText,
    this.retryLabel,
    this.cancelLabel,
    this.postedAnnouncement,
    this.disabled = false,
    this.loading = false,
    required this.customStyle,
  });

  final Preset<ImageProvider> avatar;
  final String? replyTo;
  final String? placeholder;
  final String? submitLabel;
  final String? fieldLabel;
  final Preset<String> errorText;
  final String? retryLabel;
  final String? cancelLabel;
  final String? postedAnnouncement;
  final bool disabled;
  final bool loading;
  final Preset<StratumCommentFormCustomStyle> customStyle;
}

/// `None`, which draws the person icon, then a picture.
final commentFormAvatarPresets = <Preset<ImageProvider>>[
  const Preset.none(),
  Preset('Picture', (context) => const AssetImage(samplePicturePath)),
];

/// The name of the person a sample reply form answers.
const sampleReplyTarget = SampleText(th: 'สมชาย ใจดี', en: 'Jane Cooper');

const _failed = SampleText(
  th: 'โพสต์ความเห็นของคุณไม่สำเร็จ',
  en: 'Couldn’t post your comment.',
);

/// `None`, which shows no error, then a failed post.
final commentFormErrorPresets = <Preset<String>>[
  const Preset.none(),
  Preset(_failed.en, (context) => _failed.of(context)),
];

/// The failed-post text of the current language.
String commentFormFailedText(BuildContext context) => _failed.of(context);

/// `None`, which draws the theme's buttons, then a pill-shaped post button,
/// and pill-shaped Cancel and Retry buttons.
final commentFormCustomStylePresets = <Preset<StratumCommentFormCustomStyle>>[
  const Preset.none(),
  Preset(
    'Pill post button',
    (context) => StratumCommentFormCustomStyle(
      submitButton: StratumButtonCustomStyle(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  ),
  Preset(
    'Pill Cancel and Retry',
    (context) => StratumCommentFormCustomStyle(
      actionButtons: StratumButtonCustomStyle(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  ),
];
