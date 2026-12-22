@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

/// Every value model file on the shared annotation. A change that moves a
/// model onto `@valueModel` adds its file here before the switch, so the
/// pins below fail until it lands.
const _valueModelFiles = [
  'lib/src/themes/animation.dart',
  'lib/src/themes/config/animation_config.dart',
  'lib/src/themes/config/format_error.dart',
  'lib/src/themes/config/illustration_file.dart',
  'lib/src/themes/config/illustration_roles_config.dart',
  'lib/src/themes/config/schema_version.dart',
  'lib/src/themes/config/shadow_layer.dart',
  'lib/src/themes/config/theme_asset.dart',
  'lib/src/themes/config/theme_config.dart',
  'lib/src/themes/config/theme_source.dart',
  'lib/src/themes/focus_tokens.dart',
  'lib/src/themes/illustration/illustration_roles.dart',
  'lib/src/themes/remote/remote_theme.dart',
  'lib/src/themes/system/system_bars.dart',
  'lib/src/themes/system/system_style.dart',
  'lib/src/themes/theme_data.dart',
  'lib/src/themes/theme_set.dart',
  'lib/src/themes/typography/dimension.dart',
  'lib/src/themes/typography/typography.dart',
  'lib/src/themes/typography/typography_models.dart',
  'lib/src/application/app_config.dart',
  'lib/src/themes/font_data.dart',
  'lib/src/components/common/style/text_style_builder.dart',
  'lib/src/animations/theme_transitions.dart',
  'lib/src/components/common/model/image_blur_filter.dart',
  'lib/src/components/common/model/widget_style.dart',
  'lib/src/components/common/model/interaction.dart',
  'lib/src/components/common/model/interaction_state.dart',
  'lib/src/components/common/model/scroll.dart',
  'lib/src/components/common/model/focus_group.dart',
  'lib/src/components/common/model/modal_layout/modal_layout_style.dart',
  'lib/src/components/common/model/page_layout/page_areas.dart',
  'lib/src/components/common/model/page_layout/page_layout_style.dart',
  'lib/src/components/common/model/page_layout/page_safe_area.dart',
  'lib/src/components/common/model/page_layout/page_side.dart',
  'lib/src/components/common/model/responsive/responsive.dart',
  'lib/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart',
  'lib/src/components/common/model/keyboard_shortcuts/stratum_shortcut_choice_result.dart',
  'lib/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart',
  'lib/src/components/common/model/shortcut/stratum_key.dart',
  'lib/src/components/common/model/split_layout/split_divider_state.dart',
  'lib/src/components/common/model/split_layout/split_pane.dart',
  'lib/src/components/common/model/web_view/web_view_error.dart',
  'lib/src/components/common/model/web_view/web_view_message.dart',
  'lib/src/components/common/model/web_view/web_view_source.dart',
  'lib/src/components/common/model/web_view/web_view_configuration.dart',
  'lib/src/components/common/model/toast/stratum_toast_metrics.dart',
  'lib/src/components/feedback/toast/toast_notice.dart',
  'lib/src/components/common/model/toast/stratum_toast_placement.dart',
  'lib/src/components/feedback/toast/toast_request.dart',
  'lib/src/components/common/model/focus_border/stratum_focus_border_style.dart',
  'lib/src/components/common/model/ink_well/stratum_ink_well_style.dart',
  'lib/src/components/common/model/scroll_focus/scroll_focus_style.dart',
  'lib/src/components/common/model/setting_layout_item/setting_layout_item_style.dart',
  'lib/src/components/common/model/split_layout/split_layout_style.dart',
  'lib/src/components/common/model/split_button/stratum_split_button_custom_style.dart',
  'lib/src/components/common/model/split_button/stratum_split_button_metrics.dart',
  'lib/src/components/common/model/vertical_button/stratum_vertical_button_custom_style.dart',
  'lib/src/components/common/model/vertical_button/stratum_vertical_button_metrics.dart',
  'lib/src/components/common/model/button/stratum_button_custom_style.dart',
  'lib/src/components/common/model/button/stratum_button_metrics.dart',
  'lib/src/components/common/model/caret/stratum_caret_metrics.dart',
  'lib/src/components/common/model/caret/stratum_caret_style.dart',
  'lib/src/components/common/model/chip_style/stratum_chip_style.dart',
  'lib/src/components/common/model/illustration/stratum_illustration_name.dart',
  'lib/src/components/common/model/widget_setting/widget_setting_key.dart',
  'lib/src/components/common/model/page_view_layout/implicit_scrolling.dart',
  'lib/src/components/common/model/icon_logo/stratum_artwork.dart',
  'lib/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart',
  'lib/src/components/common/model/icon/stratum_icon_content.dart',
  'lib/src/components/common/model/icon/stratum_icon_custom_style.dart',
  'lib/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart',
  'lib/src/components/common/model/media/stratum_media_style.dart',
  'lib/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart',
  'lib/src/components/common/model/app_store_button/stratum_app_store_button_metrics.dart',
  'lib/src/components/common/model/rating/stratum_emoji_rating_custom_style.dart',
  'lib/src/components/common/model/rating/stratum_rating_custom_style.dart',
  'lib/src/components/common/model/rating/stratum_rating_metrics.dart',
  'lib/src/components/common/model/avatar/stratum_avatar_metrics.dart',
  'lib/src/components/common/model/avatar_group/stratum_avatar_group_member.dart',
  'lib/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart',
  'lib/src/components/common/model/avatar_group/stratum_avatar_group_style.dart',
  'lib/src/components/common/model/avatar_overflow_button/stratum_avatar_overflow_button_metrics.dart',
  'lib/src/components/common/model/badge/stratum_badge_metrics.dart',
  'lib/src/components/common/model/badge_close_button/stratum_badge_close_button_metrics.dart',
  'lib/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart',
  'lib/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart',
  'lib/src/components/common/model/brand_button/stratum_brand_button_metrics.dart',
  'lib/src/components/common/model/brand_button/stratum_brand_mark_layer.dart',
  'lib/src/components/common/model/brand_button/stratum_social_brand.dart',
  'lib/src/components/common/model/brand_button/stratum_wallet_brand.dart',
  'lib/src/components/common/model/counter/stratum_counter_metrics.dart',
  'lib/src/components/common/model/icon_button/stratum_icon_button_metrics.dart',
  'lib/src/components/common/model/icon/stratum_icon_metrics.dart',
  'lib/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart',
  'lib/src/components/common/model/checkbox/stratum_checkbox_metrics.dart',
  'lib/src/components/common/model/radio/stratum_radio_custom_style.dart',
  'lib/src/components/common/model/radio/stratum_radio_metrics.dart',
  'lib/src/components/common/model/toggle/stratum_toggle_custom_style.dart',
  'lib/src/components/common/model/toggle/stratum_toggle_metrics.dart',
  'lib/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart',
  'lib/src/components/common/model/media/stratum_media_metrics.dart',
  'lib/src/components/common/model/spinner/stratum_spinner_metrics.dart',
  'lib/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart',
  'lib/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart',
  'lib/src/components/common/model/shortcut/stratum_shortcut_metrics.dart',
  'lib/src/components/common/model/status_dot/stratum_status_dot_metrics.dart',
  'lib/src/components/common/model/status_indicator/stratum_status_indicator_metrics.dart',
  'lib/src/components/common/model/tag/stratum_tag_metrics.dart',
  'lib/src/components/common/model/text_skeleton/stratum_text_skeleton_metrics.dart',
  'lib/src/components/common/model/link_text/stratum_link_text_metrics.dart',
  'lib/src/components/common/model/link_text/stratum_link_text_style.dart',
  'lib/src/components/common/model/linkified_text/link_run.dart',
  'lib/src/components/common/model/accordion/stratum_accordion_metrics.dart',
  'lib/src/components/common/model/accordion/stratum_accordion_custom_style.dart',
  'lib/src/components/common/model/chart/chart_compare.dart',
  'lib/src/components/common/model/chart/stratum_bar.dart',
  'lib/src/components/common/model/chart/stratum_chart_metrics.dart',
  'lib/src/components/common/model/chart/stratum_line_point.dart',
  'lib/src/components/common/model/chart/stratum_line_series.dart',
  'lib/src/components/common/model/chart/stratum_pie_slice.dart',
  'lib/src/components/common/model/divider/stratum_divider_addon.dart',
  'lib/src/components/common/model/feedback_action/stratum_feedback_action.dart',
  'lib/src/components/common/model/state_section/stratum_state_actions.dart',
  'lib/src/components/common/model/file/stratum_file_metrics.dart',
  'lib/src/components/common/model/step/stratum_steps_metrics.dart',
  'lib/src/components/common/model/field/stratum_field_frame_state.dart',
  'lib/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart',
  'lib/src/components/common/model/scrollbar/stratum_scrollbar_style.dart',
  'lib/src/components/common/model/combobox/stratum_combobox_metrics.dart',
  'lib/src/components/common/model/dropdown/stratum_dropdown_metrics.dart',
  'lib/src/components/common/model/dropdown/stratum_dropdown_option.dart',
  'lib/src/components/common/model/menu/stratum_menu_item.dart',
  'lib/src/components/common/model/menu/stratum_menu_item_badge.dart',
  'lib/src/components/common/model/menu/stratum_menu_item_lead.dart',
  'lib/src/components/common/model/menu/stratum_menu_item_metrics.dart',
  'lib/src/components/common/model/number_input/stratum_number_input_metrics.dart',
  'lib/src/components/common/model/stepper/stratum_stepper_metrics.dart',
  'lib/src/components/common/model/tag_input/stratum_tag_input_metrics.dart',
  'lib/src/components/common/model/text_area/stratum_text_area_metrics.dart',
  'lib/src/components/common/model/text_input/stratum_text_input_left_item.dart',
  'lib/src/components/common/model/text_input/stratum_text_input_metrics.dart',
  'lib/src/components/common/model/text_input/stratum_text_input_right_item.dart',
  'lib/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart',
  'lib/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart',
  'lib/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart',
  'lib/src/components/common/model/tabs/stratum_tab_item.dart',
  'lib/src/components/common/model/tabs/stratum_tabs_metrics.dart',
  'lib/src/components/common/model/tree_view/stratum_tree_node.dart',
  'lib/src/components/common/model/tree_view/stratum_tree_view_metrics.dart',
  'lib/src/components/common/model/alert/stratum_alert_custom_style.dart',
  'lib/src/components/common/model/alert/stratum_alert_metrics.dart',
  'lib/src/components/common/model/alert/stratum_inline_alert_custom_style.dart',
  'lib/src/components/common/model/alert/stratum_inline_alert_metrics.dart',
  'lib/src/components/common/model/callout/stratum_callout_custom_style.dart',
  'lib/src/components/common/model/callout/stratum_callout_metrics.dart',
  'lib/src/components/common/model/callout/stratum_inline_callout_custom_style.dart',
  'lib/src/components/common/model/callout/stratum_inline_callout_metrics.dart',
  'lib/src/components/common/model/state_section/stratum_state_section_custom_style.dart',
  'lib/src/components/common/model/state_section/stratum_state_section_metrics.dart',
  'lib/src/components/common/model/empty_state_section/stratum_empty_state_section_custom_style.dart',
  'lib/src/components/common/model/empty_state_section/stratum_empty_state_section_metrics.dart',
  'lib/src/components/common/model/chat_divider/stratum_chat_divider_custom_style.dart',
  'lib/src/components/common/model/chat_message_input/stratum_chat_message_input_custom_style.dart',
  'lib/src/components/common/model/chat_message/stratum_chat_message_custom_style.dart',
  'lib/src/components/common/model/chat_status/stratum_chat_status_custom_style.dart',
  'lib/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart',
  'lib/src/components/common/model/chat_view/stratum_chat_view_custom_style.dart',
  'lib/src/components/common/model/chat/stratum_chat_attachment.dart',
  'lib/src/components/common/model/chat/stratum_chat_message_data.dart',
  'lib/src/components/common/model/chat/stratum_chat_reaction.dart',
  'lib/src/components/common/model/chat/stratum_chat_upload.dart',
  'lib/src/components/common/model/chat/stratum_chat_user.dart',
  'lib/src/components/common/model/comment/comment_row_key.dart',
  'lib/src/components/common/model/comment/stratum_comment_custom_style.dart',
  'lib/src/components/common/model/comment/stratum_comment_data.dart',
  'lib/src/components/common/model/comment/stratum_comment_form_custom_style.dart',
  'lib/src/components/common/model/comment/stratum_comments_block_custom_style.dart',
  'lib/src/components/common/model/file_attachment/stratum_file_attachment_custom_style.dart',
  'lib/src/components/common/model/media_attachment/stratum_media_attachment_custom_style.dart',
  'lib/src/components/common/model/media_viewer/media_viewer_action.dart',
  'lib/src/components/common/model/media_viewer/media_viewer_item.dart',
  'lib/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart',
  'lib/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart',
];

/// The generated file of [source]: `generated/<name>.freezed.dart` beside
/// it, as `build.yaml` writes it.
String _generatedOf(String source) {
  final slash = source.lastIndexOf('/');
  final name = source.substring(slash + 1, source.length - '.dart'.length);
  return '${source.substring(0, slash)}/generated/$name.freezed.dart';
}

final _plainFreezed = RegExp(r'^@freezed\b', multiLine: true);
final _patterns = RegExp(r'^extension \w+Patterns\b', multiLine: true);

void main() {
  test('valueModel turns map and when off', () {
    expect(valueModel.map, same(FreezedMapOptions.none));
    expect(valueModel.when, same(FreezedWhenOptions.none));
  });

  for (final file in _valueModelFiles) {
    test('$file takes @valueModel, never a plain @freezed', () {
      final source = File(file).readAsStringSync();

      expect(source, contains('@valueModel'));
      expect(source, isNot(matches(_plainFreezed)));
      expect(source, isNot(contains('@themeModel')));
    });

    test('the generated file of $file has no map or when', () {
      final generated = File(_generatedOf(file)).readAsStringSync();

      expect(generated, isNot(matches(_patterns)));
    });
  }

  test('every freezed model file under lib/src is listed above, '
      'and StratumByWindowSize alone keeps its own @Freezed', () {
    final part = RegExp(
      r"^part 'generated/\w+\.freezed\.dart';",
      multiLine: true,
    );
    final withFreezedPart = [
      for (final entity in Directory('lib/src').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            !entity.path.contains('/generated/') &&
            part.hasMatch(entity.readAsStringSync()))
          entity.path,
    ];

    expect(withFreezedPart.toSet(), {
      ..._valueModelFiles,
      'lib/src/themes/config/by_window_size.dart',
    });
  });

  test('no generated file under lib/src holds a map or when '
      'extension', () {
    final generated = [
      for (final entity in Directory('lib/src').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.freezed.dart')) entity,
    ];

    expect(generated, isNotEmpty);
    for (final file in generated) {
      expect(
        file.readAsStringSync(),
        isNot(matches(_patterns)),
        reason: file.path,
      );
    }
  });
}
