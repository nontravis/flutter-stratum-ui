import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_tab.dart';

/// The stand-in off the web, where a file opens in another app.
MediaViewerBrowserTab? openBrowserTab() =>
    throw UnsupportedError('There is no browser tab off the web.');

/// The stand-in off the web, where no browser plays a file.
bool canPlayInBrowser(String mimeType) =>
    throw UnsupportedError('There is no browser off the web.');
