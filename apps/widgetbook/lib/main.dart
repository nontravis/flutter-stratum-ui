import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu;
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'components.g.dart';
import 'shell/catalog_config.dart';
import 'shell/catalog_focus_mode.dart';
import 'shell/catalog_themes.dart';

/// Runs the component catalog under the shared toolbar; pages arrive as
/// `*.stories.dart` files in later tasks.
Future<void> main() async {
  // The catalog is a Developer tool, so a release build of it shows every slot.
  StratumSlot.alwaysVisible = true;
  WidgetsFlutterBinding.ensureInitialized();
  // Hooks the focus ring rule now, so it sees a press that comes before the
  // first focusable component mounts.
  FocusVisibility.instance;
  final themes = await loadCatalogThemes();
  CatalogFocusMode.install();
  // The catalog runs outside the app wrapper, so it turns the browser's own
  // menu off itself; a secondary click then reaches the select tooltip.
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  runWidgetbook(catalogConfig(components: components, themes: themes));
}
