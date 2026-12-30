import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart' show FeedbackState;

import 'common/focus_builder.dart';
import 'common/ink_well.dart';
import 'common/keyboard_visibility_scope.dart';
import 'common/modal_layout.dart';
import 'common/page_drawer.dart';
import 'common/page_drawer_in_safe_area.dart';
import 'common/page_layout.dart';
import 'common/page_layout_bottom.dart';
import 'common/page_layout_loading.dart';
import 'common/reorderable_list_view_layout.dart';
import 'common/select_background.dart';
import 'common/splash_screen.dart';
import 'common/split_layout.dart';
import 'common/web_view.dart';
import 'control/chat_message_input.dart';
import 'control/comment.dart';
import 'control/media_player.dart';
import 'control/slider.dart';
import 'control/toggle.dart';
import 'disclosure/accordion.dart';
import 'display/address_text.dart';
import 'display/avatar.dart';
import 'display/chart_parts.dart';
import 'display/chart_pick.dart';
import 'display/chart_pie_pick.dart';
import 'display/chart_read.dart';
import 'display/media_preview.dart';
import 'display/media_viewer.dart';
import 'display/shortcut.dart';
import 'display/tag.dart';
import 'feedback/alert_announce.dart';
import 'feedback/alert_modal.dart';
import 'feedback/loading_bar.dart';
import 'feedback/loading_more.dart';
import 'feedback/loading_spinner.dart';
import 'feedback/toast_shortcut.dart';
import 'feedback/unsaved_changes_guard.dart';
import 'feedback/update_gate.dart';
import 'form/combobox.dart';
import 'form/drop_zone.dart';
import 'form/field_frame.dart';
import 'form/inline_editable_text.dart';
import 'form/number_input.dart';
import 'form/pin_input.dart';
import 'form/stepper.dart';
import 'form/tag_dropdown.dart';
import 'form/tag_input.dart';
import 'form/text_area.dart';
import 'form/text_input.dart';
import 'navigation/tabs.dart';
import 'navigation/tree_view.dart';
import 'overlay/select_tooltip_fixture.dart';
import 'smoke/semantics_id.dart';
import 'themes/system_style.dart';

/// Builds one fixture widget.
typedef FixtureBuilder = Widget Function(BuildContext context);

/// One registry entry: the fixture's [builder] and how the host page treats
/// the system-bar insets.
///
/// An edge-to-edge fixture draws under the system bars: the host adds no
/// safe-area padding, because the fixture pads its own slots by the insets
/// through `PageLayout.safeArea` or proves the bar styles over content that
/// runs to the screen edge. Every other fixture sits inside the safe area,
/// so no edge-to-edge window hides a row under a bar.
class FixtureEntry {
  const FixtureEntry({required this.builder, this.edgeToEdge = false});

  /// Builds the fixture widget.
  final FixtureBuilder builder;

  /// Whether the host page skips its `SafeArea`, letting the fixture handle
  /// the insets itself.
  final bool edgeToEdge;
}

/// Every fixture the host app can open, keyed `<category>/<widget>`.
///
/// A fixture that builds a `PageLayout` registers `edgeToEdge: true`:
/// `PageLayout` pads its own slots by the insets, and a host `SafeArea` would
/// shrink its box below the screen. `common/page_drawer_in_safe_area` keeps
/// the host `SafeArea` on purpose: it proves a drawer stays inside that
/// smaller box.
final Map<String, FixtureEntry> fixtures = <String, FixtureEntry>{
  'common/focus_builder': FixtureEntry(
    builder: (context) => const FocusBuilderFixture(),
  ),
  'common/ink_well': FixtureEntry(builder: (context) => const InkWellFixture()),
  'common/keyboard_visibility_scope': FixtureEntry(
    builder: (context) => const KeyboardVisibilityScopeFixture(),
  ),
  'common/modal_layout': FixtureEntry(
    builder: (context) => const ModalLayoutFixture(),
  ),
  'common/page_drawer': FixtureEntry(
    builder: (context) => const PageDrawerFixture(),
    edgeToEdge: true,
  ),
  'common/page_drawer_in_safe_area': FixtureEntry(
    builder: (context) => const PageDrawerInSafeAreaFixture(),
    edgeToEdge: false,
  ),
  'common/page_layout': FixtureEntry(
    builder: (context) => const PageLayoutFixture(),
    edgeToEdge: true,
  ),
  'common/page_layout_bottom': FixtureEntry(
    builder: (context) => const PageLayoutBottomFixture(),
    edgeToEdge: true,
  ),
  'common/page_layout_loading': FixtureEntry(
    builder: (context) => const PageLayoutLoadingFixture(),
    edgeToEdge: true,
  ),
  'common/reorderable_list_view_layout': FixtureEntry(
    builder: (context) => const ReorderableListViewLayoutFixture(),
  ),
  'common/select_background': FixtureEntry(
    builder: (context) => const SelectBackgroundFixture(),
  ),
  'common/splash_screen': FixtureEntry(
    builder: (context) => const SplashScreenFixture(),
  ),
  'common/split_layout': FixtureEntry(
    builder: (context) => const SplitLayoutFixture(),
  ),
  'common/web_view': FixtureEntry(builder: (context) => const WebViewFixture()),
  'control/chat_message_input': FixtureEntry(
    builder: (context) => const ChatMessageInputFixture(),
  ),
  'control/comment': FixtureEntry(builder: (context) => const CommentFixture()),
  'control/media_player': FixtureEntry(
    builder: (context) => const MediaPlayerFixture(),
  ),
  'control/media_player_feed': FixtureEntry(
    builder: (context) => const MediaPlayerFeedFixture(),
  ),
  'control/slider': FixtureEntry(builder: (context) => const SliderFixture()),
  'control/toggle': FixtureEntry(builder: (context) => const ToggleFixture()),
  'disclosure/accordion': FixtureEntry(
    builder: (context) => const AccordionFixture(),
  ),
  'display/address_text': FixtureEntry(
    builder: (context) => const AddressTextFixture(),
  ),
  'display/avatar': FixtureEntry(builder: (context) => const AvatarFixture()),
  'display/chart_parts': FixtureEntry(
    builder: (context) => const ChartPartsFixture(),
  ),
  'display/chart_pick': FixtureEntry(
    builder: (context) => const ChartPickFixture(),
  ),
  'display/chart_pie_pick': FixtureEntry(
    builder: (context) => const ChartPiePickFixture(),
  ),
  'display/chart_read': FixtureEntry(
    builder: (context) => const ChartReadFixture(),
  ),
  'display/media_preview': FixtureEntry(
    builder: (context) => const MediaPreviewFixture(),
  ),
  'display/media_viewer': FixtureEntry(
    builder: (context) => const MediaViewerFixture(),
  ),
  'display/shortcut': FixtureEntry(
    builder: (context) => const ShortcutFixture(),
  ),
  'display/tag': FixtureEntry(builder: (context) => const TagFixture()),
  'feedback/alert_first': FixtureEntry(
    builder: (context) => const AlertAnnounceFixture(showAtStart: true),
  ),
  'feedback/alert_later': FixtureEntry(
    builder: (context) => const AlertAnnounceFixture(),
  ),
  'feedback/alert_later_info': FixtureEntry(
    builder: (context) =>
        const AlertAnnounceFixture(feedbackState: FeedbackState.info),
  ),
  'feedback/alert_later_error': FixtureEntry(
    builder: (context) =>
        const AlertAnnounceFixture(feedbackState: FeedbackState.negative),
  ),
  'feedback/alert_later_success': FixtureEntry(
    builder: (context) =>
        const AlertAnnounceFixture(feedbackState: FeedbackState.positive),
  ),
  'feedback/alert_modal': FixtureEntry(
    builder: (context) => const AlertModalFixture(),
  ),
  'feedback/loading_bar': FixtureEntry(
    builder: (context) => const LoadingBarFixture(),
  ),
  'feedback/loading_buffering_bar': FixtureEntry(
    builder: (context) =>
        const LoadingBarFixture(kind: LoadingBarKind.buffering),
  ),
  'feedback/loading_indeterminate_bar': FixtureEntry(
    builder: (context) =>
        const LoadingBarFixture(kind: LoadingBarKind.indeterminate),
  ),
  'feedback/loading_more': FixtureEntry(
    builder: (context) => const LoadingMoreFixture(),
  ),
  'feedback/loading_segmented_bar': FixtureEntry(
    builder: (context) =>
        const LoadingBarFixture(kind: LoadingBarKind.segmented),
  ),
  'feedback/loading_spinner': FixtureEntry(
    builder: (context) => const LoadingSpinnerFixture(),
  ),
  'feedback/toast_shortcut': FixtureEntry(
    builder: (context) => const ToastShortcutFixture(),
  ),
  'feedback/unsaved_changes_guard': FixtureEntry(
    builder: (context) => const UnsavedChangesGuardFixture(),
  ),
  'feedback/update_gate': FixtureEntry(
    builder: (context) => const UpdateGateFixture(),
  ),
  'form/combobox': FixtureEntry(builder: (context) => const ComboboxFixture()),
  'form/drop_zone': FixtureEntry(builder: (context) => const DropZoneFixture()),
  'form/field_frame': FixtureEntry(
    builder: (context) => const FieldFrameFixture(),
  ),
  'form/inline_editable_text': FixtureEntry(
    builder: (context) => const InlineEditableTextFixture(),
  ),
  'form/number_input': FixtureEntry(
    builder: (context) => const NumberInputFixture(),
  ),
  'form/pin_input': FixtureEntry(builder: (context) => const PinInputFixture()),
  'form/stepper': FixtureEntry(builder: (context) => const StepperFixture()),
  'form/tag_dropdown': FixtureEntry(
    builder: (context) => const TagDropdownFixture(),
  ),
  'form/tag_input': FixtureEntry(builder: (context) => const TagInputFixture()),
  'form/text_area': FixtureEntry(builder: (context) => const TextAreaFixture()),
  'form/text_input': FixtureEntry(
    builder: (context) => const TextInputFixture(),
  ),
  'navigation/tabs': FixtureEntry(builder: (context) => const TabsFixture()),
  'navigation/tree_view': FixtureEntry(
    builder: (context) => const TreeViewFixture(),
  ),
  'overlay/select_tooltip': FixtureEntry(
    builder: (context) => const SelectTooltipFixture(),
  ),
  'smoke/semantics_id': FixtureEntry(
    builder: (context) => const SmokeSemanticsIdFixture(),
  ),
  'themes/system_style': FixtureEntry(
    builder: (context) => const SystemStyleFixture(),
    edgeToEdge: true,
  ),
};
