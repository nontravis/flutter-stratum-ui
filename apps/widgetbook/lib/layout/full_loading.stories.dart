import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_full_loading.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/sample_text.dart';
import '../kit/scene_scale.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';

part 'full_loading.stories.g.dart';
part 'full_loading.stories.usage.g.dart';

@UsageExample.run()
void _example(BuildContext context) => showFullLoading(
  context,
  task: Future<void>.delayed(const Duration(seconds: 2)),
  useRootNavigator: false,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3008-112348',
  ),
  usage: _$usage,
  dos: [
    'Call showFullLoading with the task itself, such as a payment or a save; '
        'the block ends with the task, by a value or an error.',
    'Pass useRootNavigator false to cover the nearest navigator only.',
    'Catch the error at the call and tell the user what to do next.',
    'Use PageLayout.loading while a page loads its own content, and the '
        'loading flag of an alert while its action runs.',
  ],
  donts: [
    'Call it for work the user can carry on beside; show a spinner or a '
        'progress bar where the result lands.',
    'Pass a task that can run forever; give it a time limit of its own, since '
        'the user can not cancel it.',
  ],
  accessibility: [
    'The layer reads as busy with its label, once, also when the label is '
        'hidden.',
    'Nothing behind the layer can be tapped, focused, or read; focus returns '
        'to the control that held it when the layer hides.',
    'A task that ends within 300 ms shows and says nothing; a layer that '
        'shows stays at least 500 ms.',
    'Under reduced motion the layer still fades and the spinner holds still.',
  ],
);

const meta = Meta(FullLoadingPage.new);

final componentMeta = ComponentMeta(
  name: 'Full loading',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// How long the task of a story runs.
enum TaskLength {
  fast(Duration(milliseconds: 100)),
  slow(Duration(seconds: 3));

  const TaskLength(this.duration);

  final Duration duration;
}

const _start = SampleText(th: 'เริ่มงาน', en: 'Start task');

/// The call that covers the app while one task runs: a button here starts a
/// task and covers the story until it ends.
class FullLoadingPage extends StatelessWidget {
  const FullLoadingPage({
    super.key,
    this.label,
    this.showLabel = true,
    this.inverse = false,
    this.taskLength = TaskLength.slow,
  });

  final String? label;
  final bool showLabel;
  final bool inverse;
  final TaskLength taskLength;

  @override
  Widget build(BuildContext context) => _Stage(
    actions: [
      _Action(
        _start,
        (context) => _run(
          context,
          taskLength.duration,
          label: label == '' ? null : label,
          showLabel: showLabel,
          inverse: inverse,
        ),
      ),
    ],
  );
}

Future<void> _run(
  BuildContext context,
  Duration task, {
  String? label,
  bool showLabel = true,
  bool inverse = false,
}) => showFullLoading(
  context,
  task: Future<void>.delayed(task),
  label: label,
  showLabel: showLabel,
  inverse: inverse,
  useRootNavigator: false,
);

Future<void> _runFast(BuildContext context) =>
    _run(context, TaskLength.fast.duration);

/// One button of a stage and the call it makes.
class _Action {
  const _Action(this.label, this.run);

  final SampleText label;
  final Future<void> Function(BuildContext context) run;
}

/// The height of a stage at the default text size.
const _height = 360.0;

/// A navigator of its own, so the layer covers the stage alone.
class _Stage extends StatelessWidget {
  const _Stage({required this.actions});

  final List<_Action> actions;

  @override
  Widget build(BuildContext context) => fixedBox(
    height: _height * sceneTextScale(context),
    child: _StageActions(
      actions: actions,
      child: HeroControllerScope.none(
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => Material(
              child: Center(
                child: ColumnLayout(
                  mainAxisSize: MainAxisSize.min,
                  gap: context.theme.space.sm,
                  children: [
                    for (final action in _StageActions.of(context))
                      StratumButton(
                        label: action.label.of(context),
                        onPressed: () => unawaited(action.run(context)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The stage's buttons, read by its route so a new knob value reaches the
/// page already open.
class _StageActions extends InheritedWidget {
  const _StageActions({required this.actions, required super.child});

  final List<_Action> actions;

  static List<_Action> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StageActions>()!.actions;

  @override
  bool updateShouldNotify(_StageActions oldWidget) =>
      actions != oldWidget.actions;
}

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
FullLoadingPage _frameChild(BuildContext context, FullLoadingPageArgs args) =>
    const FullLoadingPage();

final $Playground = _Story(setup: playgroundSetup);

const _paying = SampleText(th: 'กำลังชำระเงิน', en: 'Paying');

/// The layer as a page draws it, which is the layer the call shows.
Widget _look({String? label, bool showLabel = true, bool inverse = false}) =>
    PageLayout(
      loading: true,
      loadingLabel: label,
      showLoadingLabel: showLabel,
      loadingInverse: inverse,
      body: const SizedBox.expand(),
    );

Widget _cell(Widget child) => SizedBox(width: 240, height: 240, child: child);

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'label and inverse',
      cells: [
        VariantCell(caption: 'built-in label', child: _cell(_look())),
        VariantCell(
          caption: 'own label',
          child: _cell(_look(label: _paying.of(context))),
        ),
        VariantCell(
          caption: 'showLabel false',
          child: _cell(_look(showLabel: false)),
        ),
        VariantCell(caption: 'inverse', child: _cell(_look(inverse: true))),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: FullLoadingPageArgs.fixed(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: (_) => const FullLoadingPage()),
  args: FullLoadingPageArgs.fixed(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _slowScenario = 'Banking: a slow transfer';
const _fastScenario = 'Notes: a fast save that shows nothing';
const _failingScenario = 'Travel: a booking that fails';
const _twoScenario = 'Photo sharing: two uploads at once';

const _transfer = SampleText(th: 'โอนเงิน', en: 'Transfer');
const _transferring = SampleText(th: 'กำลังโอนเงิน', en: 'Transferring');
const _save = SampleText(th: 'บันทึก', en: 'Save note');
const _book = SampleText(th: 'จองเลย', en: 'Book now');
const _bookingFailed = SampleText(
  th: 'จองไม่สำเร็จ ลองอีกครั้ง',
  en: 'The booking did not go through. Try again.',
);
const _upload = SampleText(th: 'อัปโหลดสองรูป', en: 'Upload two photos');
const _firstUpload = SampleText(th: 'รูปที่ 1', en: 'Photo 1');
const _secondUpload = SampleText(th: 'รูปที่ 2', en: 'Photo 2');

Widget _slowScene(BuildContext context) =>
    const _Stage(actions: [_Action(_transfer, _runTransfer)]);

Widget _fastScene(BuildContext context) =>
    const _Stage(actions: [_Action(_save, _runFast)]);

Future<void> _runTransfer(BuildContext context) =>
    _run(context, TaskLength.slow.duration, label: _transferring.of(context));

Future<void> _bookAndFail(BuildContext context) async {
  try {
    await showFullLoading(
      context,
      task: Future<void>.delayed(
        const Duration(seconds: 1),
        () => throw StateError('No seat left'),
      ),
      useRootNavigator: false,
    );
  } on StateError {
    if (!context.mounted) return;
    context.showToast(
      message: _bookingFailed.of(context),
      kind: FeedbackState.negative,
    );
  }
}

Widget _failingScene(BuildContext context) => const StratumToastHost(
  child: _Stage(actions: [_Action(_book, _bookAndFail)]),
);

Future<void> _runUploads(BuildContext context) => Future.wait([
  _run(context, const Duration(seconds: 4), label: _firstUpload.of(context)),
  _run(context, const Duration(seconds: 2), label: _secondUpload.of(context)),
]);

Widget _twoScene(BuildContext context) =>
    const _Stage(actions: [_Action(_upload, _runUploads)]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _slowScenario, scene: _slowScene),
    ExampleScenario(name: _fastScenario, scene: _fastScene),
    ExampleScenario(
      name: _failingScenario,
      scene: _failingScene,
      needsWholeStage: true,
    ),
    ExampleScenario(name: _twoScenario, scene: _twoScene),
  ]),
  args: FullLoadingPageArgs.fixed(),
  builder: _frameChild,
  setup: exampleSetup,
);
