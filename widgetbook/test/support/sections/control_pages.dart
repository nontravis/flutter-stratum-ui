import 'package:stratum_ui_widgetbook/control/emoji_rating.stories.dart'
    show StratumEmojiRatingComponent;
import 'package:stratum_ui_widgetbook/control/icon_button.stories.dart'
    show StratumIconButtonComponent;
import 'package:stratum_ui_widgetbook/control/link_text.stories.dart'
    show StratumLinkTextComponent;
import 'package:stratum_ui_widgetbook/control/linkified_text.stories.dart'
    show LinkifiedTextComponent;
import 'package:stratum_ui_widgetbook/control/rating.stories.dart'
    show StratumRatingComponent;
import 'package:stratum_ui_widgetbook/control/scrollbar.stories.dart'
    show StratumScrollbarComponent;
import 'package:widgetbook/widgetbook.dart' show Component;

/// The Control pages of the catalog, in catalog order.
final List<Component> controlPages = [
  StratumEmojiRatingComponent,
  StratumIconButtonComponent,
  StratumLinkTextComponent,
  LinkifiedTextComponent,
  StratumRatingComponent,
  StratumScrollbarComponent,
];
