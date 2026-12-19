import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_navigation_decision.dart';
import 'package:flutter_stratum_ui/src/components/common/model/web_view/web_view_source.dart';
import 'package:flutter_stratum_ui/src/components/common/web_view/stratum_web_view_controller.dart';

import '../kit/preset.dart';

/// One field per `StratumWebView` constructor param, the `argsType` of its
/// stories.
///
/// `onNavigationRequest` has no field: `navigationPolicy` picks the decision
/// the story's callback returns, and `None` passes no callback. Every other
/// callback is always wired and reports its call under the view.
class WebViewKnobs {
  const WebViewKnobs({
    required this.source,
    required this.controller,
    required this.allowedOrigins,
    this.javaScriptEnabled = true,
    required this.navigationPolicy,
  });

  final RequiredPreset<StratumWebViewSource> source;
  final Preset<StratumWebViewController> controller;
  final RequiredPreset<Set<Uri>> allowedOrigins;
  final bool javaScriptEnabled;
  final Preset<StratumNavigationDecision Function(Uri url)> navigationPolicy;
}
