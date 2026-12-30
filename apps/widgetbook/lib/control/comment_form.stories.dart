import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_form_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment_form.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'comment_form_knobs.dart';

part 'comment_form.stories.g.dart';
part 'comment_form.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumCommentForm(onSubmitted: (text) {}, onCancelled: () {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=1101-24052',
  ),
  usage: _$usage,
  dos: [
    'Pass the failed post back as the error text: the form keeps what the '
        'user typed and offers Retry.',
    'Pass loading while the post is in flight, then end it: with no error '
        'text the form clears its field and announces the saved post.',
    'Pass the author a reply answers as replyTo, so the field reads '
        '"Reply to" that author.',
  ],
  donts: [
    'Use it to edit or read a comment already posted; that takes the '
        'comment.',
    'Use it as the whole comment section; that takes the comments block.',
    'Post on Enter: Enter adds a line, and Ctrl or Cmd with Enter posts.',
  ],
  accessibility: [
    'The field reads as a multiline text field named "Comment", or "Reply '
        'to" the author a reply answers.',
    'Tab moves from the field to the post button, then Retry and Cancel; '
        'Esc closes a reply form.',
    'The post button stays disabled while the text is blank, and reads '
        'Loading while the post is in flight.',
    'A failed post shows its text with a glyph, announces it once, and '
        'keeps the typed text.',
    'The avatar keeps its size at any text scale and the buttons wrap; '
        'every target keeps 44 by 44 points.',
  ],
);

const meta = Meta(StratumCommentForm.new, argsType: CommentFormKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Comment form',
  path: CatalogFolder.comment,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A comment form with the text, state, and wording a variant or a scene
/// needs, its controller kept in its state.
class _FormDemo extends StatefulWidget {
  const _FormDemo({
    this.text = '',
    this.reply = false,
    this.loading = false,
    this.failed = false,
    this.disabled = false,
  });

  final String text;
  final bool reply;
  final bool loading;
  final bool failed;
  final bool disabled;

  @override
  State<_FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<_FormDemo> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumCommentForm(
    controller: _controller,
    replyTo: widget.reply ? sampleReplyTarget.of(context) : null,
    errorText: widget.failed ? commentFormFailedText(context) : null,
    loading: widget.loading,
    disabled: widget.disabled,
    onSubmitted: (text) {},
    onCancelled: () {},
  );
}

/// A fresh set of knobs: one per constructor param but the controller and
/// the callbacks.
CommentFormKnobsArgs _knobs() => CommentFormKnobsArgs(
  avatar: presetKnob('avatar', commentFormAvatarPresets),
  errorText: presetKnob('errorText', commentFormErrorPresets),
  customStyle: presetKnob('customStyle', commentFormCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CommentFormKnobsArgs _fixedKnobs() => CommentFormKnobsArgs.fixed(
  avatar: commentFormAvatarPresets.first,
  errorText: commentFormErrorPresets.first,
  customStyle: commentFormCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCommentForm _frameChild(
  BuildContext context,
  CommentFormKnobsArgs args,
) => const StratumCommentForm();

/// A top-level form, the Accessibility scenarios' component.
Widget _form(BuildContext context) => const _FormDemo(text: '');

const _typed = SampleText(
  th: 'อ่านจบแล้ว ชอบตอนจบมาก',
  en: 'Just finished it. The ending is great.',
);
const _longTyped = SampleText(
  th:
      'บรรทัดที่ 1\nบรรทัดที่ 2\nบรรทัดที่ 3\nบรรทัดที่ 4\nบรรทัดที่ 5\n'
      'บรรทัดที่ 6',
  en: 'Line 1\nLine 2\nLine 3\nLine 4\nLine 5\nLine 6',
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'โพสต์ไม่สำเร็จ', en: 'Failed post'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ ข้อความข้อผิดพลาด และปุ่มลองใหม่',
      en: 'The ⚠ glyph, the error text, and the Retry button',
    ),
    build: (context) => _FormDemo(text: _typed.of(context), failed: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโพสต์', en: 'Posting'),
    cue: const SampleText(
      th: 'ปุ่มโพสต์แสดงตัวหมุนและอ่านว่ากำลังโหลด',
      en: 'The post button shows a spinner and reads Loading',
    ),
    build: (context) => _FormDemo(text: _typed.of(context), loading: true),
  ),
];

/// A top-level form and a reply form, each in the states a form shows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'kind',
      cells: const [
        VariantCell(caption: 'comment', child: _FormDemo()),
        VariantCell(caption: 'reply', child: _FormDemo(reply: true)),
      ],
    ),
    VariantSection(
      title: 'state',
      cells: [
        VariantCell(
          caption: 'typed text',
          child: _FormDemo(text: _typed.of(context)),
        ),
        VariantCell(
          caption: 'grows with its text',
          child: _FormDemo(text: _longTyped.of(context)),
        ),
        VariantCell(
          caption: 'posting',
          child: _FormDemo(text: _typed.of(context), loading: true),
        ),
        VariantCell(
          caption: 'failed post',
          child: _FormDemo(text: _typed.of(context), failed: true),
        ),
        VariantCell(
          caption: 'disabled',
          child: _FormDemo(text: _typed.of(context), disabled: true),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumCommentForm(
    avatar: args.avatar.build(context),
    replyTo: args.replyTo,
    placeholder: args.placeholder,
    submitLabel: args.submitLabel,
    fieldLabel: args.fieldLabel,
    errorText: args.errorText.build(context),
    retryLabel: args.retryLabel,
    cancelLabel: args.cancelLabel,
    postedAnnouncement: args.postedAnnouncement,
    disabled: args.disabled,
    loading: args.loading,
    customStyle: args.customStyle.build(context),
    onSubmitted: reportValue(context, 'onSubmitted'),
    onCancelled: reportCallback(context, 'onCancelled'),
    onMentionQuery: reportValue(context, 'onMentionQuery'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _form, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _articleScenario = 'News - a reader comments on an article';
const _recipeScenario = 'Cooking - a cook replies to a review';
const _failedScenario = 'Social - a post fails and keeps the text';

const _articleHeadline = SampleText(
  th: 'ค่าไฟเดือนนี้ทำไมถึงสูงขึ้น',
  en: 'Why this month’s energy bill went up',
);
const _recipeReview = SampleText(
  th: 'ลองทำตามสูตรแล้ว ซอสเข้มข้นกำลังดี',
  en: 'Tried it tonight. The sauce came out rich.',
);
const _recipeAnswer = SampleText(
  th: 'ขอบคุณที่ลองทำ ลดเกลือลงได้ตามชอบ',
  en: 'Thanks for trying it. Use less salt if you like.',
);
const _failedDraft = SampleText(
  th: 'ขอบคุณสำหรับรูปจากงานเมื่อวาน',
  en: 'Thanks for the photos from yesterday.',
);

Widget _articleScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(_articleHeadline.of(context)), const _FormDemo()],
);

Widget _recipeScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_recipeReview.of(context)),
    _FormDemo(text: _recipeAnswer.of(context), reply: true),
  ],
);

Widget _failedScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [_FormDemo(text: _failedDraft.of(context), failed: true)],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _articleScenario, scene: _articleScene),
    ExampleScenario(name: _recipeScenario, scene: _recipeScene),
    ExampleScenario(name: _failedScenario, scene: _failedScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
