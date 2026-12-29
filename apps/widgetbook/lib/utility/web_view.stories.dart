import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_error.dart';
import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_message.dart';
import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_navigation_decision.dart';
import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/common/web_view/stratum_web_view.dart';
import 'package:flutter_stratum_ui/src/components/common/web_view/stratum_web_view_controller.dart';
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
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'web_view_knobs.dart';

part 'web_view.stories.g.dart';
part 'web_view.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => StratumWebView(
  source: StratumWebViewSource.url(Uri.parse('https://example.com')),
  allowedOrigins: {Uri.parse('https://example.com')},
  onError: (error) => debugPrint(error.description),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'List every origin that may send messages in allowedOrigins; the bridge '
        'stays off while it is empty.',
    'Offer an open-in-new-tab fallback on the web: many sites refuse to be '
        'framed.',
  ],
  donts: [
    'Load a page you do not trust with JavaScript on.',
    'Draw Flutter widgets over the view on Linux; they cannot draw above it.',
  ],
  accessibility: [
    'The page inside carries its own semantics; the view adds none.',
    'Give the view a visible label near it so a screen reader user knows '
        'what it holds.',
  ],
);

const meta = Meta(StratumWebView.new, argsType: WebViewKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Web view',
  path: CatalogSection.utility.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The URL preset is a site that allows framing: the catalog's web build
/// draws a web view as an iframe, and a site that sends
/// `X-Frame-Options: DENY` (flutter.dev does) shows only the browser's
/// blocked-frame page.
final _sources = <RequiredPreset<StratumWebViewSource>>[
  const RequiredPreset('HTML sample', _htmlSample),
  RequiredPreset(
    'example.com',
    (context) => StratumWebViewSource.url(Uri.parse('https://example.com')),
  ),
];

/// The greeting the `HTML sample` page shows, in both toolbar languages.
const _greeting = SampleText(th: 'สวัสดี', en: 'Hello');

StratumWebViewSource _htmlSample(BuildContext context) =>
    StratumWebViewSource.html('<p>${_greeting.of(context)}</p>');

final _controllers = <Preset<StratumWebViewController>>[
  const Preset.none(),
  const Preset('Story controller', _StoryController.of),
];

final _origins = <RequiredPreset<Set<Uri>>>[
  const RequiredPreset('Default', _defaultOrigins),
  RequiredPreset(
    'example.com',
    (context) => {Uri.parse('https://example.com')},
  ),
];

Set<Uri> _defaultOrigins(BuildContext context) => const <Uri>{};

final _decisions = <Preset<StratumNavigationDecision Function(Uri url)>>[
  const Preset.none(),
  Preset('Prevent all', (context) => _preventAll),
];

StratumNavigationDecision _preventAll(Uri url) =>
    StratumNavigationDecision.prevent;

/// A fresh set of knobs: one per constructor param, in constructor order.
WebViewKnobsArgs _knobs() => WebViewKnobsArgs(
  source: requiredPresetKnob('source', _sources),
  controller: presetKnob('controller', _controllers),
  allowedOrigins: requiredPresetKnob('allowedOrigins', _origins),
  navigationPolicy: presetKnob('navigationPolicy', _decisions),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
WebViewKnobsArgs _fixedKnobs() => WebViewKnobsArgs.fixed(
  source: _sources.first,
  controller: _controllers.first,
  allowedOrigins: _origins.first,
  navigationPolicy: _decisions.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumWebView _frameChild(BuildContext context, WebViewKnobsArgs args) =>
    StratumWebView(source: _sources.first.valueOf(context));

/// [source] in a fixed box, since a web view needs a bounded size.
Widget _boxedView(StratumWebViewSource source) =>
    fixedBox(width: 320, height: 240, child: StratumWebView(source: source));

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => _StoryControllerScope(
    child: fillingPlaygroundSetup(context, child, args),
  ),
  builder: (context, args) => StratumWebView(
    source: args.source.valueOf(context),
    controller: args.controller.build(context),
    allowedOrigins: args.allowedOrigins.valueOf(context),
    javaScriptEnabled: args.javaScriptEnabled,
    onMessage: reportValue<StratumWebViewMessage>(context, 'onMessage'),
    onNavigationRequest: args.navigationPolicy.build(context),
    onPageStarted: reportValue<Uri?>(context, 'onPageStarted'),
    onPageFinished: reportValue<Uri?>(context, 'onPageFinished'),
    onError: reportValue<StratumWebViewError>(context, 'onError'),
  ),
);

/// One web view per source preset, each in a box.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'source',
        cells: [
          for (final preset in _sources)
            VariantCell(
              caption: preset.name,
              child: _boxedView(preset.valueOf(context)),
            ),
        ],
      ),
    ],
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _boxedView(_sources.first.valueOf(context)),
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _helpScenario = 'E-commerce: help center article';
const _policyScenario = 'Insurance: read the policy terms before buying';
const _venueScenario = 'Ticketing: venue guide from the organizer';

const _helpCenter = SampleText(th: 'ศูนย์ช่วยเหลือ', en: 'Help center');
const _returnPolicy = SampleText(th: 'นโยบายการคืนสินค้า', en: 'Return policy');
const _returnPolicyBody = [
  SampleText(
    th: 'คืนสินค้าได้ภายใน 7 วัน นับจากวันที่ได้รับ',
    en: 'Return items within 7 days of delivery.',
  ),
  SampleText(
    th: 'สินค้าราคา ฿1,250 ขึ้นไปส่งคืนฟรี',
    en: 'Items of ฿1,250 or more ship back free.',
  ),
  SampleText(
    th: 'เงินคืนเข้าบัญชีภายใน 5 วันทำการ',
    en: 'Refunds reach your account within 5 working days.',
  ),
];

const _policyTitle = SampleText(
  th: 'เงื่อนไขกรมธรรม์ประกันเดินทาง',
  en: 'Travel insurance policy terms',
);
const _policyBody = [
  SampleText(
    th: 'คุ้มครองค่ารักษาพยาบาลสูงสุด ฿500,000 ตลอดการเดินทาง 5 วัน',
    en: 'Covers medical costs up to ฿500,000 for a 5-day trip.',
  ),
  SampleText(
    th: 'ไม่คุ้มครองกิจกรรมผาดโผนที่ไม่ได้แจ้งไว้ก่อนซื้อ',
    en: 'Does not cover extreme sports you did not declare before buying.',
  ),
  SampleText(
    th: 'ยกเลิกได้ภายใน 14 วัน คืนเบี้ยเต็มจำนวน',
    en: 'Cancel within 14 days for a full refund of the premium.',
  ),
];
const _acceptPart = 'accept terms button';

const _venueTitle = SampleText(th: 'คู่มือสถานที่จัดงาน', en: 'Venue guide');
const _venueBody = [
  SampleText(
    th: 'ที่อยู่: ลานแสดงริมน้ำ 88 ถนนสายลม',
    en: 'Address: Riverside Arena, 88 Sailom Road',
  ),
  SampleText(
    th: 'ประตู 1 เปิด 17:00 ประตู 2 เปิด 17:30',
    en: 'Gate 1 opens 17:00, gate 2 opens 17:30.',
  ),
  SampleText(th: 'การแสดงเริ่ม 19:00', en: 'The show starts at 19:00.'),
];

/// An HTML document of one paragraph per line: the scenes load no network
/// page. The screen above it carries the title, so the document does not.
StratumWebViewSource _document(BuildContext context, List<SampleText> lines) =>
    StratumWebViewSource.html(
      [for (final line in lines) '<p>${line.of(context)}</p>'].join(),
    );

/// [children] on a padded screen, the way each scene lays out its page.
Widget _screen(BuildContext context, List<Widget> children) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: children,
);

Widget _helpScene(BuildContext context) => _screen(context, [
  Text(_helpCenter.of(context)),
  Text(_returnPolicy.of(context)),
  _boxedView(_document(context, _returnPolicyBody)),
]);

Widget _policyScene(BuildContext context) => _screen(context, [
  Text(_policyTitle.of(context)),
  _boxedView(_document(context, _policyBody)),
  const StratumSlot(name: _acceptPart, height: 48),
]);

Widget _venueScene(BuildContext context) => _screen(context, [
  Text(_venueTitle.of(context)),
  _boxedView(_document(context, _venueBody)),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _helpScenario, scene: _helpScene),
    ExampleScenario(name: _policyScenario, scene: _policyScene),
    ExampleScenario(name: _venueScenario, scene: _venueScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);

/// Holds the one [StratumWebViewController] the `Story controller` preset
/// hands out and disposes it with the story.
///
/// Sits outside Widgetbook's `KeyedSubtree`, so a knob change keeps the
/// controller while the view below it is rebuilt.
class _StoryControllerScope extends StatefulWidget {
  const _StoryControllerScope({required this.child});

  final Widget child;

  @override
  State<_StoryControllerScope> createState() => _StoryControllerScopeState();
}

class _StoryControllerScopeState extends State<_StoryControllerScope> {
  StratumWebViewController? _controller;

  /// The controller, created on first use so the story pays for a platform
  /// view only when the preset asks for one.
  StratumWebViewController get controller =>
      _controller ??= StratumWebViewController();

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Reads the controller of the nearest [_StoryControllerScope].
abstract final class _StoryController {
  static StratumWebViewController of(BuildContext context) {
    final state = context.findAncestorStateOfType<_StoryControllerScopeState>();
    if (state == null) {
      throw StateError('Story controller needs the Playground setup');
    }
    return state.controller;
  }
}
