import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'stratum_labels_en.dart';
import 'stratum_labels_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of StratumLabels
/// returned by `StratumLabels.of(context)`.
///
/// Applications need to include `StratumLabels.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/stratum_labels.dart';
///
/// return MaterialApp(
///   localizationsDelegates: StratumLabels.localizationsDelegates,
///   supportedLocales: StratumLabels.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the StratumLabels.supportedLocales
/// property.
abstract class StratumLabels {
  StratumLabels(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static StratumLabels? of(BuildContext context) {
    return Localizations.of<StratumLabels>(context, StratumLabels);
  }

  static const LocalizationsDelegate<StratumLabels> delegate =
      _StratumLabelsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// Close button label.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButtonLabel;

  /// Announced when a section expands.
  ///
  /// In en, this message translates to:
  /// **'Expanded'**
  String get expanded;

  /// Announced when a section collapses.
  ///
  /// In en, this message translates to:
  /// **'Collapsed'**
  String get collapsed;

  /// Remove item label: the screen-reader name of a control that removes an item, such as the close button of a removable badge or tag or the minus button of a stepper in delete mode, naming the item it removes.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String removeItemLabel(String label);

  /// Increase label: the screen-reader name of the button that raises a number field's value, naming what the value counts.
  ///
  /// In en, this message translates to:
  /// **'Increase {target}'**
  String increaseLabel(String target);

  /// Decrease label: the screen-reader name of the button that lowers a number field's value, naming what the value counts.
  ///
  /// In en, this message translates to:
  /// **'Decrease {target}'**
  String decreaseLabel(String target);

  /// Removed item label: announced when a removable tag is removed, naming the item.
  ///
  /// In en, this message translates to:
  /// **'Removed {label}'**
  String removedItemLabel(String label);

  /// Loading label.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// Done label: announced when a loading indicator ends in success and the caller gave no success message.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// Failed label: announced when a loading indicator ends in error and the caller gave no error message.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failedLabel;

  /// Loading more label: what a screen reader reads and announces for the row at a list end that fetches its next items.
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get loadingMoreLabel;

  /// Progress count: how many steps are completed out of the total.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total}'**
  String progressCountLabel(int completed, int total);

  /// Required marker.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredMarker;

  /// Show menu label: the last fallback of the tap surface's menu action label.
  ///
  /// In en, this message translates to:
  /// **'Show menu'**
  String get showMenuLabel;

  /// Retry label.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// Placeholder page title.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get placeholderPageTitle;

  /// Announced after the user moves a list item: its new position, counted from 1, and the item count.
  ///
  /// In en, this message translates to:
  /// **'Moved to position {position} of {count}'**
  String reorderMoveAnnouncement(int position, int count);

  /// Announced when a reorder key would move the first list item before the start.
  ///
  /// In en, this message translates to:
  /// **'Already at the start of the list'**
  String get reorderAtStartAnnouncement;

  /// Announced when a reorder key would move the last list item past the end.
  ///
  /// In en, this message translates to:
  /// **'Already at the end of the list'**
  String get reorderAtEndAnnouncement;

  /// Drawer label: a page drawer's screen-reader name.
  ///
  /// In en, this message translates to:
  /// **'Navigation menu'**
  String get drawerLabel;

  /// Dismiss label: the modal layout's scrim-closing control fallback.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissLabel;

  /// Dialog label: the modal layout's screen-reader name when it opens as a dialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get dialogLabel;

  /// Sheet label: the modal layout's screen-reader name when it opens as a sheet.
  ///
  /// In en, this message translates to:
  /// **'Sheet'**
  String get sheetLabel;

  /// Back label: the screen-reader name of the Back button in the header of a modal layout page past the first.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// Divider label: a resizable split's divider.
  ///
  /// In en, this message translates to:
  /// **'Resize panes'**
  String get dividerLabel;

  /// Notice kind name: the notice host's announcement and the icon's accessible name for the positive kind.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get noticePositiveLabel;

  /// Notice kind name: the notice host's announcement and the icon's accessible name for the info kind.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get noticeInfoLabel;

  /// Notice kind name: the notice host's announcement and the icon's accessible name for the warning kind.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get noticeWarningLabel;

  /// Notice kind name: the notice host's announcement and the icon's accessible name for the negative kind.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get noticeNegativeLabel;

  /// Notice shortcut hint: the end of the notice host's announcement, naming the first key of the host's shortcut into the newest notice.
  ///
  /// In en, this message translates to:
  /// **'Press {key} to reach it'**
  String noticeShortcutHint(String key);

  /// Remove photo label: the image's close button name when the caller passes none.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhotoLabel;

  /// Remove video label: the video's close button name when the caller passes none.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get removeVideoLabel;

  /// Image unavailable: the failed image's text when the caller passes no label.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageUnavailableLabel;

  /// Video unavailable: the failed video's text when the caller passes no label.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable'**
  String get videoUnavailableLabel;

  /// Video label prefix: the word a screen reader reads before the video's name.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoKindLabel;

  /// Media preview picture word: the name a screen reader reads for a picture preview that has none.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get mediaPreviewPicture;

  /// Media preview audio word: the name a screen reader reads for an audio preview that has none.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get mediaPreviewAudio;

  /// Media preview file word: the name a screen reader reads for a file preview that has none.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get mediaPreviewFile;

  /// Open picture text: the name a screen reader reads for the button of a picture preview that has no name.
  ///
  /// In en, this message translates to:
  /// **'Open picture'**
  String get mediaPreviewOpenPicture;

  /// Open named picture text: the name a screen reader reads for the button of a picture preview, with its name.
  ///
  /// In en, this message translates to:
  /// **'Open picture, {name}'**
  String mediaPreviewOpenPictureNamed(String name);

  /// Open video text: the name a screen reader reads for the button of a video preview that has no name.
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get mediaPreviewOpenVideo;

  /// Open named video text: the name a screen reader reads for the button of a video preview, with its name.
  ///
  /// In en, this message translates to:
  /// **'Open video, {name}'**
  String mediaPreviewOpenVideoNamed(String name);

  /// Open audio text: the name a screen reader reads for the button of an audio preview that has no name.
  ///
  /// In en, this message translates to:
  /// **'Open audio'**
  String get mediaPreviewOpenAudio;

  /// Open named audio text: the name a screen reader reads for the button of an audio preview, with its name.
  ///
  /// In en, this message translates to:
  /// **'Open audio, {name}'**
  String mediaPreviewOpenAudioNamed(String name);

  /// Open file text: the name a screen reader reads for the button of a file preview that has no name.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get mediaPreviewOpenFile;

  /// Open named file text: the name a screen reader reads for the button of a file preview, with its name.
  ///
  /// In en, this message translates to:
  /// **'Open file, {name}'**
  String mediaPreviewOpenFileNamed(String name);

  /// Play video text: the name a screen reader reads for the button of a video preview that plays on a press and has no name.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get mediaPreviewPlayVideo;

  /// Play named video text: the name a screen reader reads for the button of a video preview that plays on a press, with its name.
  ///
  /// In en, this message translates to:
  /// **'Play video, {name}'**
  String mediaPreviewPlayVideoNamed(String name);

  /// Play audio text: the name a screen reader reads for the button of an audio preview that plays on a press and has no name.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get mediaPreviewPlayAudio;

  /// Play named audio text: the name a screen reader reads for the button of an audio preview that plays on a press, with its name.
  ///
  /// In en, this message translates to:
  /// **'Play audio, {name}'**
  String mediaPreviewPlayAudioNamed(String name);

  /// Media preview remove file text: the name a screen reader reads for the remove button of a file preview that has no name.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get mediaPreviewRemoveFile;

  /// Shift key name: the word a screen reader reads for the Shift key, and the word a large shortcut cap shows in lower case.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shiftKeyName;

  /// Control key name: the word a screen reader reads for the Control key, and the word a large shortcut cap shows in lower case.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get controlKeyName;

  /// Option key name: the word a screen reader reads for the Option (Alt) key, and the word a large shortcut cap shows in lower case.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get optionKeyName;

  /// Command key name: the word a screen reader reads for the Command (Meta) key, and the word a large shortcut cap shows in lower case.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get commandKeyName;

  /// Escape key name: the word a screen reader reads for the Escape key.
  ///
  /// In en, this message translates to:
  /// **'Escape'**
  String get escapeKeyName;

  /// Space key name: the word a screen reader reads for the Space bar.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get spaceKeyName;

  /// Up arrow key name: the word a screen reader reads for the Up arrow key.
  ///
  /// In en, this message translates to:
  /// **'Up arrow'**
  String get upArrowKeyName;

  /// Down arrow key name: the word a screen reader reads for the Down arrow key.
  ///
  /// In en, this message translates to:
  /// **'Down arrow'**
  String get downArrowKeyName;

  /// Left arrow key name: the word a screen reader reads for the Left arrow key.
  ///
  /// In en, this message translates to:
  /// **'Left arrow'**
  String get leftArrowKeyName;

  /// Right arrow key name: the word a screen reader reads for the Right arrow key.
  ///
  /// In en, this message translates to:
  /// **'Right arrow'**
  String get rightArrowKeyName;

  /// Return key name: the word a screen reader reads for the Return (Enter) key.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnKeyName;

  /// Backspace key name: the word a screen reader reads for the Backspace key.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get backspaceKeyName;

  /// Avatar new count: what a screen reader reads for the number of new items on an avatar's count badge.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String avatarNewCountLabel(int count);

  /// Avatar label: the name a screen reader reads for a pressable avatar that has no name of its own.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatarLabel;

  /// ESC hint label: the text a modal close button draws on a desktop host, shown only on screen and never read by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'ESC'**
  String get escHintLabel;

  /// Breadcrumb label: the name a screen reader reads for the navigation region of a breadcrumb.
  ///
  /// In en, this message translates to:
  /// **'Breadcrumb'**
  String get breadcrumbLabel;

  /// Current page marker: what a screen reader adds to the last breadcrumb section, which is the page shown.
  ///
  /// In en, this message translates to:
  /// **'current page'**
  String get currentPageMarker;

  /// Tab position label: what a screen reader reads for a tab's place among the tabs.
  ///
  /// In en, this message translates to:
  /// **'tab {n} of {count}'**
  String tabPositionLabel(int n, int count);

  /// Tree level label: what a screen reader reads for the depth of a tree row.
  ///
  /// In en, this message translates to:
  /// **'level {n}'**
  String treeLevelLabel(int n);

  /// Tree position label: what a screen reader reads for a tree row's place among its siblings.
  ///
  /// In en, this message translates to:
  /// **'{n} of {count}'**
  String treePositionLabel(int n, int count);

  /// External link label: what a screen reader reads after a link's text when the link opens outside the app.
  ///
  /// In en, this message translates to:
  /// **'opens in a new tab'**
  String get externalLinkLabel;

  /// File kind image: the word a screen reader reads for a raster image file.
  ///
  /// In en, this message translates to:
  /// **'image'**
  String get fileKindImage;

  /// File kind vector image: the word a screen reader reads for a vector image file.
  ///
  /// In en, this message translates to:
  /// **'vector image'**
  String get fileKindVectorImage;

  /// File kind video: the word a screen reader reads for a video file.
  ///
  /// In en, this message translates to:
  /// **'video'**
  String get fileKindVideo;

  /// File kind audio: the word a screen reader reads for an audio file.
  ///
  /// In en, this message translates to:
  /// **'audio'**
  String get fileKindAudio;

  /// File kind document: the word a screen reader reads for a document file such as a PDF or a word-processor file.
  ///
  /// In en, this message translates to:
  /// **'document'**
  String get fileKindDocument;

  /// File kind spreadsheet: the word a screen reader reads for a spreadsheet file.
  ///
  /// In en, this message translates to:
  /// **'spreadsheet'**
  String get fileKindSpreadsheet;

  /// File kind presentation: the word a screen reader reads for a presentation file.
  ///
  /// In en, this message translates to:
  /// **'presentation'**
  String get fileKindPresentation;

  /// File kind text: the word a screen reader reads for a plain text file.
  ///
  /// In en, this message translates to:
  /// **'text'**
  String get fileKindText;

  /// File kind code: the word a screen reader reads for a source code or markup file.
  ///
  /// In en, this message translates to:
  /// **'code'**
  String get fileKindCode;

  /// File kind archive: the word a screen reader reads for a compressed archive file.
  ///
  /// In en, this message translates to:
  /// **'archive'**
  String get fileKindArchive;

  /// File kind file: the word a screen reader reads for a file of any other kind.
  ///
  /// In en, this message translates to:
  /// **'file'**
  String get fileKindFile;

  /// Step status not started: the word a screen reader reads for a step that has not begun.
  ///
  /// In en, this message translates to:
  /// **'not started'**
  String get stepStatusNotStarted;

  /// Step status current: the word a screen reader reads for the step the user is on.
  ///
  /// In en, this message translates to:
  /// **'current'**
  String get stepStatusCurrent;

  /// Step status completed: the word a screen reader reads for a finished step.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get stepStatusCompleted;

  /// Step status unavailable: the word a screen reader reads for a step the user cannot reach.
  ///
  /// In en, this message translates to:
  /// **'unavailable'**
  String get stepStatusUnavailable;

  /// Step status warning: the word a screen reader reads for a step that carries a warning.
  ///
  /// In en, this message translates to:
  /// **'warning'**
  String get stepStatusWarning;

  /// Step status error: the word a screen reader reads for a step that failed.
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get stepStatusError;

  /// Step position: where a step sits in its list, counted from 1.
  ///
  /// In en, this message translates to:
  /// **'Step {position} of {total}'**
  String stepPosition(int position, int total);

  /// Chart up percent: what a screen reader reads for a chart change that rose, with the size of the rise.
  ///
  /// In en, this message translates to:
  /// **'Up {percent} percent'**
  String chartUpPercent(String percent);

  /// Chart down percent: what a screen reader reads for a chart change that fell, with the size of the fall.
  ///
  /// In en, this message translates to:
  /// **'Down {percent} percent'**
  String chartDownPercent(String percent);

  /// Chart no change: what a screen reader reads for a chart change of zero.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get chartNoChange;

  /// Chart today: the word on the chart marker that shows today's place in the period.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chartToday;

  /// No data label: what a screen reader reads in place of a value or a drawing that has no data.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noDataLabel;

  /// Chart type line: the word a screen reader reads first for a line chart.
  ///
  /// In en, this message translates to:
  /// **'Line chart'**
  String get chartTypeLine;

  /// Chart type bar: the word a screen reader reads first for a bar chart.
  ///
  /// In en, this message translates to:
  /// **'Bar chart'**
  String get chartTypeBar;

  /// Chart type pie: the word a screen reader reads first for a pie chart.
  ///
  /// In en, this message translates to:
  /// **'Pie chart'**
  String get chartTypePie;

  /// Chart type share bar: the word a screen reader reads first for a share bar, one low bar split into parts by share.
  ///
  /// In en, this message translates to:
  /// **'Share bar'**
  String get chartTypeShareBar;

  /// Chart summary period: the span a line or bar chart covers, read from its first date to its last.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String chartSummaryPeriod(String from, String to);

  /// Chart latest: the last value of a line or bar chart, as the value text the chart shows.
  ///
  /// In en, this message translates to:
  /// **'Latest {value}'**
  String chartLatest(String value);

  /// Chart threshold: what a screen reader reads last for a line or bar chart with a threshold line that has no label, the value of the line as the value text the chart shows.
  ///
  /// In en, this message translates to:
  /// **'Threshold {value}'**
  String chartThreshold(String value);

  /// Chart point: what a screen reader reads for one point or bar of a chart that has one series, its name or date then its value.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String chartPoint(String label, String value);

  /// Chart series point: what a screen reader reads for one point of a line chart with two or more series, the series name, the date, then the value.
  ///
  /// In en, this message translates to:
  /// **'{series}, {label}, {value}'**
  String chartSeriesPoint(String series, String label, String value);

  /// Chart bucket: what a screen reader reads for a run of points or bars a chart with many of them groups into one stop, its first and last name or date and the values in it.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}, low {low}, high {high}, last {last}'**
  String chartBucket(
    String from,
    String to,
    String low,
    String high,
    String last,
  );

  /// Chart series bucket: what a screen reader reads for a run of points of one series of a line chart with two or more series.
  ///
  /// In en, this message translates to:
  /// **'{series}, {from} to {to}, low {low}, high {high}, last {last}'**
  String chartSeriesBucket(
    String series,
    String from,
    String to,
    String low,
    String high,
    String last,
  );

  /// Chart series summary: what a screen reader reads for one series of a line chart with two or more series, before its points.
  ///
  /// In en, this message translates to:
  /// **'{series}, points: {count}, low {low}, high {high}, latest {latest}'**
  String chartSeriesSummary(
    String series,
    int count,
    String low,
    String high,
    String latest,
  );

  /// Chart series numbered: the name a screen reader reads for a line series that has no label, counted from 1.
  ///
  /// In en, this message translates to:
  /// **'Series {index}'**
  String chartSeriesNumbered(int index);

  /// Chart reader label: the name of the one node of a line or bar chart that a screen reader user swipes up and down on to hear each point or bar.
  ///
  /// In en, this message translates to:
  /// **'Read values'**
  String get chartReaderLabel;

  /// Avatar group label: the name a screen reader reads for a group of avatars, with the number of people in it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String avatarGroupLabel(int count);

  /// Avatar group overflow label: the name a screen reader reads for the button or text that counts the people an avatar group does not show.
  ///
  /// In en, this message translates to:
  /// **'Show {count, plural, =1{1 more person} other{{count} more people}}'**
  String avatarGroupOverflowLabel(int count);

  /// No results label: the row a combobox list shows, and what a screen reader announces, when no option matches the typed text.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResultsLabel;

  /// Result count label: what a screen reader announces when a combobox list changes to this many matching options.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String resultCountLabel(int count);

  /// Clear label: the name a screen reader reads for the button that empties a field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearLabel;

  /// Show options label: the name a screen reader reads for a combobox's arrow button, after what the list changes.
  ///
  /// In en, this message translates to:
  /// **'Show {target} options'**
  String showOptionsLabel(String target);

  /// Edit hint: what a screen reader reads after the name and text of an inline editable text, telling the user the text can be changed in place.
  ///
  /// In en, this message translates to:
  /// **'Press to edit'**
  String get editHint;

  /// Number value label: the name a screen reader reads for a number field or stepper that has no label of its own, and what its increase and decrease buttons name.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get numberValueLabel;

  /// Number minus label: the word a screen reader reads before a number below zero, such as "Minus 12.00 baht".
  ///
  /// In en, this message translates to:
  /// **'Minus'**
  String get numberMinusLabel;

  /// Number plus label: the word a screen reader reads before a number that shows a plus sign, such as "Plus 12.00 baht".
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get numberPlusLabel;

  /// Number up label: the word a screen reader reads before a number with an up arrow, in place of plus, such as "Up 1.25 percent".
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get numberUpLabel;

  /// Number down label: the word a screen reader reads before a number with a down arrow, in place of minus, such as "Down 1.25 percent".
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get numberDownLabel;

  /// Number about label: the word a screen reader reads first for a number marked as an estimate, such as "About 10,000 baht".
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get numberAboutLabel;

  /// Number range label: the word a screen reader reads between the two ends of a range, such as "10,000 to 20,000 baht".
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get numberRangeLabel;

  /// Number percent label: the word a screen reader reads for a percent sign after a number, such as "1.25 percent".
  ///
  /// In en, this message translates to:
  /// **'percent'**
  String get numberPercentLabel;

  /// Amount hidden label: what a screen reader reads for a number the app hides, in place of its value.
  ///
  /// In en, this message translates to:
  /// **'Amount hidden'**
  String get amountHiddenLabel;

  /// Partly on label: what a screen reader reads as the value of a toggle that is neither on nor off, when the caller gave no mixed label.
  ///
  /// In en, this message translates to:
  /// **'Partly on'**
  String get partlyOnLabel;

  /// Saving label: what a screen reader reads as the value of a toggle while its change is being saved, when the caller gave no loading label.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get savingLabel;

  /// Theme toggle label: the name a screen reader reads for the button that chooses the app theme, before the current mode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeToggleLabel;

  /// Light mode name: what a screen reader reads as the theme toggle's value while the app is in the light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightModeName;

  /// Dark mode name: what a screen reader reads as the theme toggle's value while the app is in the dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkModeName;

  /// System mode name: what a screen reader reads as the theme toggle's value while the app follows the system theme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemModeName;

  /// Social button label: the text a sign-in button shows and a screen reader reads, naming the identity provider, which stays in its own spelling.
  ///
  /// In en, this message translates to:
  /// **'Continue with {name}'**
  String socialButtonLabel(String name);

  /// Wallet button label: the text a connect-wallet button shows, the wallet's own name alone.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String walletButtonLabel(String name);

  /// Connect wallet label: what a screen reader reads for a connect-wallet button that has no label of its own, naming the wallet.
  ///
  /// In en, this message translates to:
  /// **'Connect {name}'**
  String connectWalletLabel(String name);

  /// Google Play badge label: the words the badge draws, which a screen reader reads in every language.
  ///
  /// In en, this message translates to:
  /// **'Get it on Google Play'**
  String get googlePlayBadgeLabel;

  /// App Store badge label: the words the badge draws, which a screen reader reads in every language.
  ///
  /// In en, this message translates to:
  /// **'Download on the App Store'**
  String get appStoreBadgeLabel;

  /// Mac App Store badge label: the words the badge draws, which a screen reader reads in every language.
  ///
  /// In en, this message translates to:
  /// **'Download on the Mac App Store'**
  String get macAppStoreBadgeLabel;

  /// Galaxy Store badge label: the words the badge draws, which a screen reader reads in every language.
  ///
  /// In en, this message translates to:
  /// **'Available on Galaxy Store'**
  String get galaxyStoreBadgeLabel;

  /// AppGallery badge label: the words the badge draws, which a screen reader reads in every language.
  ///
  /// In en, this message translates to:
  /// **'Explore it on AppGallery'**
  String get appGalleryBadgeLabel;

  /// Rating shown label: what a screen reader reads for a rating row that only shows a score, after the caller's label or else the score.
  ///
  /// In en, this message translates to:
  /// **'Rated {label} out of 5'**
  String ratingShownLabel(String label);

  /// Rating star label: the name a screen reader reads for the star at this position of a rating row that collects a score.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String ratingStarLabel(int count);

  /// Rating heart label: the name a screen reader reads for the heart at this position of a rating row that collects a score.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 heart} other{{count} hearts}}'**
  String ratingHeartLabel(int count);

  /// Rating dot label: the name a screen reader reads for the dot at this position of a rating row that collects a score.
  ///
  /// In en, this message translates to:
  /// **'{position} of 5'**
  String ratingDotLabel(int position);

  /// Rating angry face label: the name a screen reader reads for the angry face, the lowest of the five faces of an emoji rating.
  ///
  /// In en, this message translates to:
  /// **'Very dissatisfied'**
  String get ratingFaceAngryLabel;

  /// Rating frowning face label: the name a screen reader reads for the frowning face, the second of the five faces of an emoji rating.
  ///
  /// In en, this message translates to:
  /// **'Dissatisfied'**
  String get ratingFaceFrowningLabel;

  /// Rating neutral face label: the name a screen reader reads for the neutral face, the middle of the five faces of an emoji rating.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get ratingFaceNeutralLabel;

  /// Rating smiling face label: the name a screen reader reads for the smiling face, the fourth of the five faces of an emoji rating.
  ///
  /// In en, this message translates to:
  /// **'Satisfied'**
  String get ratingFaceSmilingLabel;

  /// Rating grinning face label: the name a screen reader reads for the grinning face, the highest of the five faces of an emoji rating.
  ///
  /// In en, this message translates to:
  /// **'Very satisfied'**
  String get ratingFaceGrinningLabel;

  /// Rating not rated label: what a screen reader reads for an emoji rating that only shows and has no face picked.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get ratingNotRatedLabel;

  /// Yesterday label: the divider of a chat where the day changes.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// Relative minutes ago: the time of a message or comment sent this many minutes ago.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String relativeMinutesAgo(int count);

  /// Relative hours ago: the time of a message or comment sent this many hours ago.
  ///
  /// In en, this message translates to:
  /// **'{count} hr ago'**
  String relativeHoursAgo(int count);

  /// Edited label: the word beside the time of an edited comment or message.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get editedLabel;

  /// Message deleted label: the text that stands in place of a deleted message.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get messageDeletedLabel;

  /// Send failed announcement: what a screen reader announces when a message fails to send.
  ///
  /// In en, this message translates to:
  /// **'Message not sent. Retry'**
  String get sendFailedAnnouncement;

  /// New messages label: the text of a chat's unread pill, with the number of new messages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new message} other{{count} new messages}}'**
  String newMessagesLabel(int count);

  /// Incoming message label: what a screen reader announces for a message that arrives, with its sender and text.
  ///
  /// In en, this message translates to:
  /// **'{sender}: {text}'**
  String incomingMessageLabel(String sender, String text);

  /// Comment count label: the header of a comment list, with the number of comments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String commentCountLabel(int count);

  /// No comments label: the text of a comment list that holds no comment.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noCommentsLabel;

  /// Comment posted announcement: what a screen reader announces when a comment posts.
  ///
  /// In en, this message translates to:
  /// **'Comment posted'**
  String get commentPostedAnnouncement;

  /// Show more replies label: the button that reveals the replies of a comment that are hidden, with their number.
  ///
  /// In en, this message translates to:
  /// **'Show {count, plural, =1{1 more reply} other{{count} more replies}}'**
  String showMoreRepliesLabel(int count);

  /// Load more comments label: the button that loads the next comments of a comment list.
  ///
  /// In en, this message translates to:
  /// **'Load more comments'**
  String get loadMoreCommentsLabel;

  /// Reply to label: the name of a reply form's field, with the author the reply answers.
  ///
  /// In en, this message translates to:
  /// **'Reply to {author}'**
  String replyToLabel(String author);

  /// Like comment label: the name of a comment's like button, with the comment's author and its number of likes.
  ///
  /// In en, this message translates to:
  /// **'Like {author}\'s comment, {count, plural, =1{1 like} other{{count} likes}}'**
  String likeCommentLabel(String author, int count);

  /// Dislike comment label: the name of a comment's dislike button, with the comment's author and its number of dislikes.
  ///
  /// In en, this message translates to:
  /// **'Dislike {author}\'s comment, {count, plural, =1{1 dislike} other{{count} dislikes}}'**
  String dislikeCommentLabel(String author, int count);

  /// Highlighted label: the text label of a highlighted comment.
  ///
  /// In en, this message translates to:
  /// **'Highlighted'**
  String get highlightedLabel;

  /// Empty chat label: the text above the composer of a chat that holds no message.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get emptyChatLabel;

  /// Post error text: the error text of a comment whose post failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post your comment.'**
  String get postErrorText;

  /// Jump to latest label: the name of a chat's jump-to-latest button.
  ///
  /// In en, this message translates to:
  /// **'Jump to latest'**
  String get jumpToLatestLabel;

  /// Typing label: the text of a chat's typing indicator, with the name of who types.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing'**
  String typingLabel(String name);

  /// Typing many label: the text of a chat's typing indicator when two or more people type, with their names.
  ///
  /// In en, this message translates to:
  /// **'{names} are typing'**
  String typingManyLabel(String names);

  /// Message options label: the name of the screen reader action and key that ask the app to open the menu of a chat message.
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get messageOptionsLabel;

  /// Original message label: the author a quote shows while the quoted chat message is not loaded.
  ///
  /// In en, this message translates to:
  /// **'Original message'**
  String get originalMessageLabel;

  /// Sending status: the status text of an own message that is on its way.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sendingStatus;

  /// Sent status: the status text of an own message that reached the chat.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentStatus;

  /// Read status: the status text of an own message that the other side read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readStatus;

  /// Discard label: the name of a failed message's discard button.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardLabel;

  /// Reply label: the name of a message's Reply button and Reply action, and the text of a comment's Reply button.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyLabel;

  /// Stop label: the name the send button takes while a response streams.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopLabel;

  /// Copy label: the name of an assistant message's copy button and of a code block's copy button.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// Copy item label: the action a screen reader reads on a code that a press copies, naming the code.
  ///
  /// In en, this message translates to:
  /// **'Copy {name}'**
  String copyItemLabel(String name);

  /// Copied label: the notice after a copy, shown and announced by a code and by the media viewer.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedLabel;

  /// Copy failed label: the notice when the clipboard refuses a code, shown and announced.
  ///
  /// In en, this message translates to:
  /// **'Copy failed'**
  String get copyFailedLabel;

  /// Cut label: the name of the text toolbar's Cut action.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cutLabel;

  /// Paste label: the name of the text toolbar's Paste action.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get pasteLabel;

  /// Select all label: the name of the text toolbar's Select all action.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAllLabel;

  /// Text actions label: the name a screen reader reads for the text toolbar's row of actions, read when the app gives none.
  ///
  /// In en, this message translates to:
  /// **'Text actions'**
  String get textActionsLabel;

  /// Regenerate label: the name of an assistant message's regenerate button.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get regenerateLabel;

  /// Alert note label: the title of a note alert in an assistant message.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get alertNoteLabel;

  /// Alert tip label: the title of a tip alert in an assistant message.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get alertTipLabel;

  /// Alert important label: the title of an important alert in an assistant message.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get alertImportantLabel;

  /// Alert warning label: the title of a warning alert in an assistant message.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get alertWarningLabel;

  /// Alert caution label: the title of a caution alert in an assistant message.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get alertCautionLabel;

  /// Edit label: the text of a comment's own Edit action.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabel;

  /// Delete label: the text of a comment's own Delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// Save label: the text of the Save button of a comment's edit form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// Cancel label: the text of the Cancel button of a comment's forms.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// Chat load error text: the error text of a chat whose first load failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the messages.'**
  String get chatLoadErrorText;

  /// Send label: the name of a chat composer's send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendLabel;

  /// Attach file label: the name of a chat composer's attach file button.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get attachFileLabel;

  /// Take photo label: the name of a chat composer's take photo button.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhotoLabel;

  /// Add media label: the name of a chat composer's add media button.
  ///
  /// In en, this message translates to:
  /// **'Add media'**
  String get addMediaLabel;

  /// Add emoji label: the name of a chat composer's add emoji button.
  ///
  /// In en, this message translates to:
  /// **'Add emoji'**
  String get addEmojiLabel;

  /// Message field label: the name of a chat composer's field, with the name of the thread.
  ///
  /// In en, this message translates to:
  /// **'Message {thread}'**
  String messageFieldLabel(String thread);

  /// Message placeholder: the placeholder of a chat composer's field.
  ///
  /// In en, this message translates to:
  /// **'Send a message…'**
  String get messagePlaceholder;

  /// Comment placeholder: the placeholder of a top-level comment form.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get commentPlaceholder;

  /// Reply placeholder: the placeholder of a reply form.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get replyPlaceholder;

  /// Comment label: the text of a top-level comment form's button.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentLabel;

  /// More images label: the name of a media attachment's overflow badge, with the number of images it hides.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more image} other{{count} more images}}'**
  String moreImagesLabel(int count);

  /// More files label: the name of a file attachment's overflow count, with the number of files it hides.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more file} other{{count} more files}}'**
  String moreFilesLabel(int count);

  /// No options label: the text of a dropdown's empty row.
  ///
  /// In en, this message translates to:
  /// **'No options'**
  String get noOptionsLabel;

  /// Picked count phrase: the announcement of a tag dropdown's picked set, with the number of picked values.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} selected}}'**
  String pickedCountPhrase(int count);

  /// More items phrase: the reading of a tag dropdown's overflow count, with the number of hidden items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} more}}'**
  String moreItemsPhrase(int count);

  /// Media viewer label: the name of the media viewer's modal route.
  ///
  /// In en, this message translates to:
  /// **'Media viewer'**
  String get mediaViewerLabel;

  /// Zoom in label: the name of the media viewer's zoom in button.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomInLabel;

  /// Zoom out label: the name of the media viewer's zoom out button.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOutLabel;

  /// Next label: the name of the media viewer's next side button.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// Previous label: the name of the media viewer's previous side button.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousLabel;

  /// More label: the name of the media viewer's button that opens its menu of further actions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreLabel;

  /// Media position phrase: the media viewer's counter, with the one-based item number and the item total.
  ///
  /// In en, this message translates to:
  /// **'{position} of {count}'**
  String mediaPositionPhrase(int position, int count);

  /// Media image phrase: the label of a media viewer image with none of its own, with the one-based item number and the item total.
  ///
  /// In en, this message translates to:
  /// **'Image {position} of {count}'**
  String mediaImagePhrase(int position, int count);

  /// Media video phrase: the label of a media viewer video with none of its own, with the one-based item number and the item total.
  ///
  /// In en, this message translates to:
  /// **'Video {position} of {count}'**
  String mediaVideoPhrase(int position, int count);

  /// Media file phrase: the label of a media viewer file with none of its own, with the one-based item number and the item total.
  ///
  /// In en, this message translates to:
  /// **'File {position} of {count}'**
  String mediaFilePhrase(int position, int count);

  /// Share label: the name of the media viewer's share action.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get mediaViewerShare;

  /// Download label: the name of the media viewer's download action.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get mediaViewerDownload;

  /// Copy label: the name of the media viewer's copy action.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get mediaViewerCopy;

  /// Open with label: the name of the media viewer's open with action and of its file card's button.
  ///
  /// In en, this message translates to:
  /// **'Open with'**
  String get mediaViewerOpenWith;

  /// Open in new tab label: the name of the media viewer's open with action on the web, where the file opens in a browser tab.
  ///
  /// In en, this message translates to:
  /// **'Open in new tab'**
  String get mediaViewerOpenInNewTab;

  /// Saved text: the media viewer's notice after a file is downloaded.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get mediaViewerSaved;

  /// No app text: the media viewer's notice when no app opens a file.
  ///
  /// In en, this message translates to:
  /// **'No app opens this file'**
  String get mediaViewerNoApp;

  /// Action failed text: the media viewer's error notice, with the name of the action that failed.
  ///
  /// In en, this message translates to:
  /// **'{action} failed. Try again.'**
  String mediaViewerActionFailed(String action);

  /// Action unsupported text: the media viewer's error notice for a file an action cannot take, with the name of the action.
  ///
  /// In en, this message translates to:
  /// **'{action} doesn\'t work with this file.'**
  String mediaViewerActionUnsupported(String action);

  /// Delete prompt: the question of the media viewer's delete confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get mediaViewerDeletePrompt;

  /// Empty file text: the media viewer's text page for a file with no text.
  ///
  /// In en, this message translates to:
  /// **'Empty file'**
  String get mediaViewerEmptyFile;

  /// Too long text: the line under the start of a text file the media viewer cuts short.
  ///
  /// In en, this message translates to:
  /// **'Showing the start only. This file is too long to show in full.'**
  String get mediaViewerTooLong;

  /// Cannot preview text: the line of the media viewer's card for a file it cannot show.
  ///
  /// In en, this message translates to:
  /// **'Cannot preview'**
  String get mediaViewerCannotPreview;

  /// File failed text: the line of the media viewer's card for a file that arrived and could not be opened.
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be opened.'**
  String get mediaViewerFileFailed;

  /// Load failed text: the line of the media viewer's card, over Retry, for a file whose load failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the file. Try again.'**
  String get mediaViewerLoadFailed;

  /// PDF page name: the name of a media viewer PDF page, with the one-based page number and the page total.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String mediaViewerPdfPage(int page, int count);

  /// QR code label: the name a screen reader reads for a QR code when the app gives none.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCodeLabel;

  /// Barcode label: the name a screen reader reads for a barcode when the app gives none.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcodeLabel;

  /// Code expired text: the text of an expired QR code or barcode, also announced to a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get codeExpiredText;

  /// Code refresh label: the name of an expired QR code or barcode's refresh button.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get codeRefreshLabel;

  /// Code error text: the text of a QR code or barcode whose data does not fit.
  ///
  /// In en, this message translates to:
  /// **'Can\'t show code'**
  String get codeErrorText;

  /// Tag added label: announced when a tag input holds a newly committed value, naming the value.
  ///
  /// In en, this message translates to:
  /// **'Added {label}'**
  String tagAddedLabel(String label);

  /// Tag duplicate label: announced when a tag input skips a value it already holds, naming the value.
  ///
  /// In en, this message translates to:
  /// **'{label} already added'**
  String tagDuplicateLabel(String label);

  /// Selected tag label: announced when a tag input tag becomes selected, naming the value and the key that removes it.
  ///
  /// In en, this message translates to:
  /// **'{label}, press Backspace to remove'**
  String selectedTagLabel(String label);

  /// Drop zone label: the line a file drop zone shows to tell the user what to do, until the app passes its own.
  ///
  /// In en, this message translates to:
  /// **'Drop files here or click to upload'**
  String get dropZoneLabel;

  /// Drop zone drag label: the line a file drop zone shows in place of its label while a drag is over it, until the app passes its own.
  ///
  /// In en, this message translates to:
  /// **'Drop to start uploading'**
  String get dropZoneDragLabel;

  /// Drop zone files added: what a screen reader announces when files are dropped on a file drop zone, naming how many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file added} other{{count} files added}}'**
  String dropZoneFilesAdded(int count);

  /// Reorder handle label: the name of the button in a reorderable list item that drags the item or opens its menu of moves.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorderHandleLabel;

  /// Slider minimum label: the word a range slider's start handle takes after the slider's name, such as "Price Minimum".
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get sliderMinimumLabel;

  /// Slider maximum label: the word a range slider's end handle takes after the slider's name, such as "Price Maximum".
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get sliderMaximumLabel;

  /// Pin code length label: the part of a PinInput field's accessibility name after the app's label, naming how many digits the code has.
  ///
  /// In en, this message translates to:
  /// **'{length}-digit code'**
  String pinCodeLengthLabel(int length);

  /// Pin reference label: the text of a PinInput's reference line, naming the reference.
  ///
  /// In en, this message translates to:
  /// **'Reference: {reference}'**
  String pinReferenceLabel(String reference);

  /// Pin filled count label: the part of a secure PinInput field's accessibility hint on iOS that says how many cells are filled.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {length}'**
  String pinFilledCountLabel(int filled, int length);

  /// Play label: the name of a media player's play button while it is paused.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playLabel;

  /// Pause label: the name of a media player's play button while it plays.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// Replay label: the name of a media player's play button once the clip has ended.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replayLabel;

  /// Mute label: the name of a media player's volume button while the sound is on.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteLabel;

  /// Unmute label: the name of a media player's volume button while the sound is off.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteLabel;

  /// Volume label: the name of a media player's volume slider.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volumeLabel;

  /// Playback position label: the name of a media player's scrubber.
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get playbackPositionLabel;

  /// Media seek reading: the value a screen reader reads for a media player's scrubber, naming the past and the total time in words.
  ///
  /// In en, this message translates to:
  /// **'{past} of {total}'**
  String mediaSeekReading(String past, String total);

  /// Duration hours: the hours part of a time in a media player's seek reading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String durationHours(int count);

  /// Duration minutes: the minutes part of a time in a media player's seek reading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String durationMinutes(int count);

  /// Duration seconds: the seconds part of a time in a media player's seek reading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String durationSeconds(int count);

  /// Settings label: the name of a video player's settings button and menu.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsLabel;

  /// Speed label: the playback speed choice in a video player's settings menu.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speedLabel;

  /// Normal speed label: the unchanged playback speed in a video player's settings menu.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normalSpeedLabel;

  /// Captions label: the caption choice in a video player's settings menu.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get captionsLabel;

  /// Captions off label: the choice of no captions in a video player's caption choice.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get captionsOffLabel;

  /// Full screen label: the name of a video player's full screen button.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreenLabel;

  /// Exit full screen label: the name of a video player's full screen button while it fills the screen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreenLabel;

  /// Audio unavailable label: the message an audio player shows when it cannot play.
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable'**
  String get audioUnavailableLabel;

  /// Unsaved changes title: the question of the alert that asks before a page with unsaved changes closes.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get unsavedChangesTitle;

  /// Unsaved changes description: what leaving costs, under the question of the unsaved changes alert.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get unsavedChangesDescription;

  /// Unsaved changes leave label: the destructive button of the unsaved changes alert, which closes the page.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get unsavedChangesLeaveLabel;

  /// Unsaved changes stay label: the button of the unsaved changes alert that keeps the page.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get unsavedChangesStayLabel;
}

class _StratumLabelsDelegate extends LocalizationsDelegate<StratumLabels> {
  const _StratumLabelsDelegate();

  @override
  Future<StratumLabels> load(Locale locale) {
    return SynchronousFuture<StratumLabels>(lookupStratumLabels(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_StratumLabelsDelegate old) => false;
}

StratumLabels lookupStratumLabels(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StratumLabelsEn();
    case 'th':
      return StratumLabelsTh();
  }

  throw FlutterError(
    'StratumLabels.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
