import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// The folder that holds the ARB files and the Dart generated from them.
const _dir = 'lib/src/components/common/l10n';

/// The value each ARB placeholder takes: a getter with arguments passes
/// it, and the ARB text is filled with it before the generated compare.
const _placeholders = <String, Object>{
  'position': 2,
  'n': 2,
  'count': 5,
  'key': 'F8',
  'completed': 3,
  'total': 7,
  'label': 'Design',
  'percent': '1.54',
  'from': '1 Mar',
  'to': '31 Mar',
  'value': '5',
  'series': 'Orders',
  'low': '1',
  'high': '9',
  'last': '5',
  'latest': '5',
  'index': 2,
  'target': 'guests',
  'name': 'Apple',
  'names': 'Apple and Pear',
  'sender': 'Jane',
  'text': 'Hello',
  'author': 'Jane Cooper',
  'thread': 'Support team',
  'page': 2,
  'action': 'Download',
  'length': 6,
  'filled': 3,
  'reference': 'A1B2',
  'past': '25 seconds',
};

/// The values of an entry whose placeholder shares a name with another
/// entry's but takes a different type.
const _ownPlaceholders = <String, Map<String, Object>>{
  'mediaSeekReading': {'total': '51 seconds'},
};

/// Each built-in string kind's ARB key and the generated getter that
/// reads it.
final _getters = <String, String Function(StratumLabels)>{
  'closeButtonLabel': (labels) => labels.closeButtonLabel,
  'externalLinkLabel': (labels) => labels.externalLinkLabel,
  'expanded': (labels) => labels.expanded,
  'collapsed': (labels) => labels.collapsed,
  'removeItemLabel': (labels) =>
      labels.removeItemLabel(_placeholders['label']! as String),
  'increaseLabel': (labels) =>
      labels.increaseLabel(_placeholders['target']! as String),
  'decreaseLabel': (labels) =>
      labels.decreaseLabel(_placeholders['target']! as String),
  'removedItemLabel': (labels) =>
      labels.removedItemLabel(_placeholders['label']! as String),
  'loadingLabel': (labels) => labels.loadingLabel,
  'doneLabel': (labels) => labels.doneLabel,
  'failedLabel': (labels) => labels.failedLabel,
  'loadingMoreLabel': (labels) => labels.loadingMoreLabel,
  'progressCountLabel': (labels) => labels.progressCountLabel(
    _placeholders['completed']! as int,
    _placeholders['total']! as int,
  ),
  'requiredMarker': (labels) => labels.requiredMarker,
  'showMenuLabel': (labels) => labels.showMenuLabel,
  'retryLabel': (labels) => labels.retryLabel,
  'placeholderPageTitle': (labels) => labels.placeholderPageTitle,
  'reorderMoveAnnouncement': (labels) => labels.reorderMoveAnnouncement(
    _placeholders['position']! as int,
    _placeholders['count']! as int,
  ),
  'reorderAtStartAnnouncement': (labels) => labels.reorderAtStartAnnouncement,
  'reorderAtEndAnnouncement': (labels) => labels.reorderAtEndAnnouncement,
  'drawerLabel': (labels) => labels.drawerLabel,
  'dismissLabel': (labels) => labels.dismissLabel,
  'backLabel': (labels) => labels.backLabel,
  'dialogLabel': (labels) => labels.dialogLabel,
  'sheetLabel': (labels) => labels.sheetLabel,
  'dividerLabel': (labels) => labels.dividerLabel,
  'noticePositiveLabel': (labels) => labels.noticePositiveLabel,
  'noticeInfoLabel': (labels) => labels.noticeInfoLabel,
  'noticeWarningLabel': (labels) => labels.noticeWarningLabel,
  'noticeNegativeLabel': (labels) => labels.noticeNegativeLabel,
  'noticeShortcutHint': (labels) => labels.noticeShortcutHint('F8'),
  'removePhotoLabel': (labels) => labels.removePhotoLabel,
  'removeVideoLabel': (labels) => labels.removeVideoLabel,
  'imageUnavailableLabel': (labels) => labels.imageUnavailableLabel,
  'videoUnavailableLabel': (labels) => labels.videoUnavailableLabel,
  'videoKindLabel': (labels) => labels.videoKindLabel,
  'shiftKeyName': (labels) => labels.shiftKeyName,
  'controlKeyName': (labels) => labels.controlKeyName,
  'optionKeyName': (labels) => labels.optionKeyName,
  'commandKeyName': (labels) => labels.commandKeyName,
  'escapeKeyName': (labels) => labels.escapeKeyName,
  'spaceKeyName': (labels) => labels.spaceKeyName,
  'upArrowKeyName': (labels) => labels.upArrowKeyName,
  'downArrowKeyName': (labels) => labels.downArrowKeyName,
  'leftArrowKeyName': (labels) => labels.leftArrowKeyName,
  'rightArrowKeyName': (labels) => labels.rightArrowKeyName,
  'returnKeyName': (labels) => labels.returnKeyName,
  'backspaceKeyName': (labels) => labels.backspaceKeyName,
  'avatarNewCountLabel': (labels) =>
      labels.avatarNewCountLabel(_placeholders['count']! as int),
  'avatarLabel': (labels) => labels.avatarLabel,
  'breadcrumbLabel': (labels) => labels.breadcrumbLabel,
  'currentPageMarker': (labels) => labels.currentPageMarker,
  'tabPositionLabel': (labels) => labels.tabPositionLabel(
    _placeholders['n']! as int,
    _placeholders['count']! as int,
  ),
  'treeLevelLabel': (labels) =>
      labels.treeLevelLabel(_placeholders['n']! as int),
  'treePositionLabel': (labels) => labels.treePositionLabel(
    _placeholders['n']! as int,
    _placeholders['count']! as int,
  ),
  'fileKindImage': (labels) => labels.fileKindImage,
  'fileKindVectorImage': (labels) => labels.fileKindVectorImage,
  'fileKindVideo': (labels) => labels.fileKindVideo,
  'fileKindAudio': (labels) => labels.fileKindAudio,
  'fileKindDocument': (labels) => labels.fileKindDocument,
  'fileKindSpreadsheet': (labels) => labels.fileKindSpreadsheet,
  'fileKindPresentation': (labels) => labels.fileKindPresentation,
  'fileKindText': (labels) => labels.fileKindText,
  'fileKindCode': (labels) => labels.fileKindCode,
  'fileKindArchive': (labels) => labels.fileKindArchive,
  'fileKindFile': (labels) => labels.fileKindFile,
  'stepStatusNotStarted': (labels) => labels.stepStatusNotStarted,
  'stepStatusCurrent': (labels) => labels.stepStatusCurrent,
  'stepStatusCompleted': (labels) => labels.stepStatusCompleted,
  'stepStatusUnavailable': (labels) => labels.stepStatusUnavailable,
  'stepStatusWarning': (labels) => labels.stepStatusWarning,
  'stepStatusError': (labels) => labels.stepStatusError,
  'stepPosition': (labels) => labels.stepPosition(
    _placeholders['position']! as int,
    _placeholders['total']! as int,
  ),
  'chartUpPercent': (labels) =>
      labels.chartUpPercent(_placeholders['percent']! as String),
  'chartDownPercent': (labels) =>
      labels.chartDownPercent(_placeholders['percent']! as String),
  'chartNoChange': (labels) => labels.chartNoChange,
  'chartToday': (labels) => labels.chartToday,
  'noDataLabel': (labels) => labels.noDataLabel,
  'chartTypeLine': (labels) => labels.chartTypeLine,
  'chartTypeBar': (labels) => labels.chartTypeBar,
  'chartTypePie': (labels) => labels.chartTypePie,
  'chartTypeShareBar': (labels) => labels.chartTypeShareBar,
  'chartSummaryPeriod': (labels) => labels.chartSummaryPeriod(
    _placeholders['from']! as String,
    _placeholders['to']! as String,
  ),
  'chartLatest': (labels) =>
      labels.chartLatest(_placeholders['value']! as String),
  'chartThreshold': (labels) =>
      labels.chartThreshold(_placeholders['value']! as String),
  'chartPoint': (labels) => labels.chartPoint(
    _placeholders['label']! as String,
    _placeholders['value']! as String,
  ),
  'chartSeriesPoint': (labels) => labels.chartSeriesPoint(
    _placeholders['series']! as String,
    _placeholders['label']! as String,
    _placeholders['value']! as String,
  ),
  'chartBucket': (labels) => labels.chartBucket(
    _placeholders['from']! as String,
    _placeholders['to']! as String,
    _placeholders['low']! as String,
    _placeholders['high']! as String,
    _placeholders['last']! as String,
  ),
  'chartSeriesBucket': (labels) => labels.chartSeriesBucket(
    _placeholders['series']! as String,
    _placeholders['from']! as String,
    _placeholders['to']! as String,
    _placeholders['low']! as String,
    _placeholders['high']! as String,
    _placeholders['last']! as String,
  ),
  'chartSeriesSummary': (labels) => labels.chartSeriesSummary(
    _placeholders['series']! as String,
    _placeholders['count']! as int,
    _placeholders['low']! as String,
    _placeholders['high']! as String,
    _placeholders['latest']! as String,
  ),
  'chartSeriesNumbered': (labels) =>
      labels.chartSeriesNumbered(_placeholders['index']! as int),
  'chartReaderLabel': (labels) => labels.chartReaderLabel,
  'avatarGroupLabel': (labels) =>
      labels.avatarGroupLabel(_placeholders['count']! as int),
  'avatarGroupOverflowLabel': (labels) =>
      labels.avatarGroupOverflowLabel(_placeholders['count']! as int),
  'noResultsLabel': (labels) => labels.noResultsLabel,
  'resultCountLabel': (labels) => labels.resultCountLabel(5),
  'clearLabel': (labels) => labels.clearLabel,
  'showOptionsLabel': (labels) =>
      labels.showOptionsLabel(_placeholders['target']! as String),
  'editHint': (labels) => labels.editHint,
  'numberValueLabel': (labels) => labels.numberValueLabel,
  'numberMinusLabel': (labels) => labels.numberMinusLabel,
  'numberPlusLabel': (labels) => labels.numberPlusLabel,
  'numberUpLabel': (labels) => labels.numberUpLabel,
  'numberDownLabel': (labels) => labels.numberDownLabel,
  'numberAboutLabel': (labels) => labels.numberAboutLabel,
  'numberRangeLabel': (labels) => labels.numberRangeLabel,
  'numberPercentLabel': (labels) => labels.numberPercentLabel,
  'amountHiddenLabel': (labels) => labels.amountHiddenLabel,
  'partlyOnLabel': (labels) => labels.partlyOnLabel,
  'savingLabel': (labels) => labels.savingLabel,
  'escHintLabel': (labels) => labels.escHintLabel,
  'themeToggleLabel': (labels) => labels.themeToggleLabel,
  'lightModeName': (labels) => labels.lightModeName,
  'darkModeName': (labels) => labels.darkModeName,
  'systemModeName': (labels) => labels.systemModeName,
  'socialButtonLabel': (labels) =>
      labels.socialButtonLabel(_placeholders['name']! as String),
  'walletButtonLabel': (labels) =>
      labels.walletButtonLabel(_placeholders['name']! as String),
  'connectWalletLabel': (labels) =>
      labels.connectWalletLabel(_placeholders['name']! as String),
  'googlePlayBadgeLabel': (labels) => labels.googlePlayBadgeLabel,
  'appStoreBadgeLabel': (labels) => labels.appStoreBadgeLabel,
  'macAppStoreBadgeLabel': (labels) => labels.macAppStoreBadgeLabel,
  'galaxyStoreBadgeLabel': (labels) => labels.galaxyStoreBadgeLabel,
  'appGalleryBadgeLabel': (labels) => labels.appGalleryBadgeLabel,
  'ratingShownLabel': (labels) =>
      labels.ratingShownLabel(_placeholders['label']! as String),
  'ratingStarLabel': (labels) =>
      labels.ratingStarLabel(_placeholders['count']! as int),
  'ratingHeartLabel': (labels) =>
      labels.ratingHeartLabel(_placeholders['count']! as int),
  'ratingDotLabel': (labels) =>
      labels.ratingDotLabel(_placeholders['position']! as int),
  'ratingFaceAngryLabel': (labels) => labels.ratingFaceAngryLabel,
  'ratingFaceFrowningLabel': (labels) => labels.ratingFaceFrowningLabel,
  'ratingFaceNeutralLabel': (labels) => labels.ratingFaceNeutralLabel,
  'ratingFaceSmilingLabel': (labels) => labels.ratingFaceSmilingLabel,
  'ratingFaceGrinningLabel': (labels) => labels.ratingFaceGrinningLabel,
  'ratingNotRatedLabel': (labels) => labels.ratingNotRatedLabel,
  'yesterdayLabel': (labels) => labels.yesterdayLabel,
  'relativeMinutesAgo': (labels) =>
      labels.relativeMinutesAgo(_placeholders['count']! as int),
  'relativeHoursAgo': (labels) =>
      labels.relativeHoursAgo(_placeholders['count']! as int),
  'editedLabel': (labels) => labels.editedLabel,
  'messageDeletedLabel': (labels) => labels.messageDeletedLabel,
  'sendFailedAnnouncement': (labels) => labels.sendFailedAnnouncement,
  'newMessagesLabel': (labels) =>
      labels.newMessagesLabel(_placeholders['count']! as int),
  'incomingMessageLabel': (labels) => labels.incomingMessageLabel(
    _placeholders['sender']! as String,
    _placeholders['text']! as String,
  ),
  'commentCountLabel': (labels) =>
      labels.commentCountLabel(_placeholders['count']! as int),
  'noCommentsLabel': (labels) => labels.noCommentsLabel,
  'commentPostedAnnouncement': (labels) => labels.commentPostedAnnouncement,
  'showMoreRepliesLabel': (labels) =>
      labels.showMoreRepliesLabel(_placeholders['count']! as int),
  'loadMoreCommentsLabel': (labels) => labels.loadMoreCommentsLabel,
  'replyToLabel': (labels) =>
      labels.replyToLabel(_placeholders['author']! as String),
  'likeCommentLabel': (labels) => labels.likeCommentLabel(
    _placeholders['author']! as String,
    _placeholders['count']! as int,
  ),
  'dislikeCommentLabel': (labels) => labels.dislikeCommentLabel(
    _placeholders['author']! as String,
    _placeholders['count']! as int,
  ),
  'highlightedLabel': (labels) => labels.highlightedLabel,
  'emptyChatLabel': (labels) => labels.emptyChatLabel,
  'postErrorText': (labels) => labels.postErrorText,
  'jumpToLatestLabel': (labels) => labels.jumpToLatestLabel,
  'typingLabel': (labels) =>
      labels.typingLabel(_placeholders['name']! as String),
  'typingManyLabel': (labels) =>
      labels.typingManyLabel(_placeholders['names']! as String),
  'messageOptionsLabel': (labels) => labels.messageOptionsLabel,
  'originalMessageLabel': (labels) => labels.originalMessageLabel,
  'sendingStatus': (labels) => labels.sendingStatus,
  'sentStatus': (labels) => labels.sentStatus,
  'readStatus': (labels) => labels.readStatus,
  'discardLabel': (labels) => labels.discardLabel,
  'replyLabel': (labels) => labels.replyLabel,
  'stopLabel': (labels) => labels.stopLabel,
  'copyLabel': (labels) => labels.copyLabel,
  'copyItemLabel': (labels) =>
      labels.copyItemLabel(_placeholders['name']! as String),
  'copiedLabel': (labels) => labels.copiedLabel,
  'copyFailedLabel': (labels) => labels.copyFailedLabel,
  'cutLabel': (labels) => labels.cutLabel,
  'pasteLabel': (labels) => labels.pasteLabel,
  'selectAllLabel': (labels) => labels.selectAllLabel,
  'textActionsLabel': (labels) => labels.textActionsLabel,
  'regenerateLabel': (labels) => labels.regenerateLabel,
  'alertNoteLabel': (labels) => labels.alertNoteLabel,
  'alertTipLabel': (labels) => labels.alertTipLabel,
  'alertImportantLabel': (labels) => labels.alertImportantLabel,
  'alertWarningLabel': (labels) => labels.alertWarningLabel,
  'alertCautionLabel': (labels) => labels.alertCautionLabel,
  'editLabel': (labels) => labels.editLabel,
  'deleteLabel': (labels) => labels.deleteLabel,
  'saveLabel': (labels) => labels.saveLabel,
  'cancelLabel': (labels) => labels.cancelLabel,
  'chatLoadErrorText': (labels) => labels.chatLoadErrorText,
  'sendLabel': (labels) => labels.sendLabel,
  'attachFileLabel': (labels) => labels.attachFileLabel,
  'takePhotoLabel': (labels) => labels.takePhotoLabel,
  'addMediaLabel': (labels) => labels.addMediaLabel,
  'addEmojiLabel': (labels) => labels.addEmojiLabel,
  'messageFieldLabel': (labels) =>
      labels.messageFieldLabel(_placeholders['thread']! as String),
  'messagePlaceholder': (labels) => labels.messagePlaceholder,
  'commentPlaceholder': (labels) => labels.commentPlaceholder,
  'replyPlaceholder': (labels) => labels.replyPlaceholder,
  'commentLabel': (labels) => labels.commentLabel,
  'moreImagesLabel': (labels) =>
      labels.moreImagesLabel(_placeholders['count']! as int),
  'moreFilesLabel': (labels) =>
      labels.moreFilesLabel(_placeholders['count']! as int),
  'noOptionsLabel': (labels) => labels.noOptionsLabel,
  'pickedCountPhrase': (labels) =>
      labels.pickedCountPhrase(_placeholders['count']! as int),
  'moreItemsPhrase': (labels) =>
      labels.moreItemsPhrase(_placeholders['count']! as int),
  'mediaViewerLabel': (labels) => labels.mediaViewerLabel,
  'zoomInLabel': (labels) => labels.zoomInLabel,
  'zoomOutLabel': (labels) => labels.zoomOutLabel,
  'nextLabel': (labels) => labels.nextLabel,
  'previousLabel': (labels) => labels.previousLabel,
  'moreLabel': (labels) => labels.moreLabel,
  'mediaPositionPhrase': (labels) => labels.mediaPositionPhrase(
    _placeholders['position']! as int,
    _placeholders['count']! as int,
  ),
  'mediaImagePhrase': (labels) => labels.mediaImagePhrase(
    _placeholders['position']! as int,
    _placeholders['count']! as int,
  ),
  'mediaVideoPhrase': (labels) => labels.mediaVideoPhrase(
    _placeholders['position']! as int,
    _placeholders['count']! as int,
  ),
  'mediaFilePhrase': (labels) => labels.mediaFilePhrase(
    _placeholders['position']! as int,
    _placeholders['count']! as int,
  ),
  'mediaViewerShare': (labels) => labels.mediaViewerShare,
  'mediaViewerDownload': (labels) => labels.mediaViewerDownload,
  'mediaViewerCopy': (labels) => labels.mediaViewerCopy,
  'mediaViewerOpenWith': (labels) => labels.mediaViewerOpenWith,
  'mediaViewerOpenInNewTab': (labels) => labels.mediaViewerOpenInNewTab,
  'mediaViewerSaved': (labels) => labels.mediaViewerSaved,
  'mediaViewerNoApp': (labels) => labels.mediaViewerNoApp,
  'mediaViewerActionFailed': (labels) =>
      labels.mediaViewerActionFailed(_placeholders['action']! as String),
  'mediaViewerActionUnsupported': (labels) =>
      labels.mediaViewerActionUnsupported(_placeholders['action']! as String),
  'mediaViewerDeletePrompt': (labels) => labels.mediaViewerDeletePrompt,
  'mediaViewerEmptyFile': (labels) => labels.mediaViewerEmptyFile,
  'mediaViewerTooLong': (labels) => labels.mediaViewerTooLong,
  'mediaViewerCannotPreview': (labels) => labels.mediaViewerCannotPreview,
  'mediaViewerFileFailed': (labels) => labels.mediaViewerFileFailed,
  'mediaViewerLoadFailed': (labels) => labels.mediaViewerLoadFailed,
  'mediaViewerPdfPage': (labels) => labels.mediaViewerPdfPage(
    _placeholders['page']! as int,
    _placeholders['count']! as int,
  ),
  'mediaPreviewPicture': (labels) => labels.mediaPreviewPicture,
  'mediaPreviewAudio': (labels) => labels.mediaPreviewAudio,
  'mediaPreviewFile': (labels) => labels.mediaPreviewFile,
  'mediaPreviewOpenPicture': (labels) => labels.mediaPreviewOpenPicture,
  'mediaPreviewOpenPictureNamed': (labels) =>
      labels.mediaPreviewOpenPictureNamed(_placeholders['name']! as String),
  'mediaPreviewOpenVideo': (labels) => labels.mediaPreviewOpenVideo,
  'mediaPreviewOpenVideoNamed': (labels) =>
      labels.mediaPreviewOpenVideoNamed(_placeholders['name']! as String),
  'mediaPreviewOpenAudio': (labels) => labels.mediaPreviewOpenAudio,
  'mediaPreviewOpenAudioNamed': (labels) =>
      labels.mediaPreviewOpenAudioNamed(_placeholders['name']! as String),
  'mediaPreviewOpenFile': (labels) => labels.mediaPreviewOpenFile,
  'mediaPreviewOpenFileNamed': (labels) =>
      labels.mediaPreviewOpenFileNamed(_placeholders['name']! as String),
  'mediaPreviewPlayVideo': (labels) => labels.mediaPreviewPlayVideo,
  'mediaPreviewPlayVideoNamed': (labels) =>
      labels.mediaPreviewPlayVideoNamed(_placeholders['name']! as String),
  'mediaPreviewPlayAudio': (labels) => labels.mediaPreviewPlayAudio,
  'mediaPreviewPlayAudioNamed': (labels) =>
      labels.mediaPreviewPlayAudioNamed(_placeholders['name']! as String),
  'mediaPreviewRemoveFile': (labels) => labels.mediaPreviewRemoveFile,
  'qrCodeLabel': (labels) => labels.qrCodeLabel,
  'barcodeLabel': (labels) => labels.barcodeLabel,
  'codeExpiredText': (labels) => labels.codeExpiredText,
  'codeRefreshLabel': (labels) => labels.codeRefreshLabel,
  'codeErrorText': (labels) => labels.codeErrorText,
  'tagAddedLabel': (labels) =>
      labels.tagAddedLabel(_placeholders['label']! as String),
  'tagDuplicateLabel': (labels) =>
      labels.tagDuplicateLabel(_placeholders['label']! as String),
  'selectedTagLabel': (labels) =>
      labels.selectedTagLabel(_placeholders['label']! as String),
  'dropZoneLabel': (labels) => labels.dropZoneLabel,
  'dropZoneDragLabel': (labels) => labels.dropZoneDragLabel,
  'dropZoneFilesAdded': (labels) =>
      labels.dropZoneFilesAdded(_placeholders['count']! as int),
  'reorderHandleLabel': (labels) => labels.reorderHandleLabel,
  'sliderMinimumLabel': (labels) => labels.sliderMinimumLabel,
  'sliderMaximumLabel': (labels) => labels.sliderMaximumLabel,
  'pinCodeLengthLabel': (labels) =>
      labels.pinCodeLengthLabel(_placeholders['length']! as int),
  'pinReferenceLabel': (labels) =>
      labels.pinReferenceLabel(_placeholders['reference']! as String),
  'pinFilledCountLabel': (labels) => labels.pinFilledCountLabel(
    _placeholders['filled']! as int,
    _placeholders['length']! as int,
  ),
  'playLabel': (labels) => labels.playLabel,
  'pauseLabel': (labels) => labels.pauseLabel,
  'replayLabel': (labels) => labels.replayLabel,
  'muteLabel': (labels) => labels.muteLabel,
  'unmuteLabel': (labels) => labels.unmuteLabel,
  'volumeLabel': (labels) => labels.volumeLabel,
  'playbackPositionLabel': (labels) => labels.playbackPositionLabel,
  'mediaSeekReading': (labels) => labels.mediaSeekReading(
    _placeholders['past']! as String,
    _ownPlaceholders['mediaSeekReading']!['total']! as String,
  ),
  'durationHours': (labels) =>
      labels.durationHours(_placeholders['count']! as int),
  'durationMinutes': (labels) =>
      labels.durationMinutes(_placeholders['count']! as int),
  'durationSeconds': (labels) =>
      labels.durationSeconds(_placeholders['count']! as int),
  'settingsLabel': (labels) => labels.settingsLabel,
  'speedLabel': (labels) => labels.speedLabel,
  'normalSpeedLabel': (labels) => labels.normalSpeedLabel,
  'captionsLabel': (labels) => labels.captionsLabel,
  'captionsOffLabel': (labels) => labels.captionsOffLabel,
  'fullScreenLabel': (labels) => labels.fullScreenLabel,
  'exitFullScreenLabel': (labels) => labels.exitFullScreenLabel,
  'audioUnavailableLabel': (labels) => labels.audioUnavailableLabel,
  'unsavedChangesTitle': (labels) => labels.unsavedChangesTitle,
  'unsavedChangesDescription': (labels) => labels.unsavedChangesDescription,
  'unsavedChangesLeaveLabel': (labels) => labels.unsavedChangesLeaveLabel,
  'unsavedChangesStayLabel': (labels) => labels.unsavedChangesStayLabel,
};

/// The message entries of the ARB file [name]: every key not starting
/// with `@`.
Map<String, Object?> _messages(String name) {
  final arb = jsonDecode(
    File('$_dir/$name').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value) in arb.entries)
      if (!key.startsWith('@')) key: value,
  };
}

/// An ICU plural: the placeholder's name, then its branches' text.
final _pluralPattern = RegExp(r'^\{(\w+), plural, (.*)\}$');

/// One branch of an ICU plural: `=1` or `other`, then its text.
final _branchPattern = RegExp(r'(=\d+|other)\{((?:[^{}]|\{\w+\})*)\}');

/// The branch of the plural [text] that its placeholder's value in
/// [_placeholders] takes, else the whole [text].
String _pluralBranch(String text) {
  final plural = _pluralPattern.firstMatch(text);
  if (plural == null) return text;
  final value = _placeholders[plural[1]]! as int;
  final branches = {
    for (final branch in _branchPattern.allMatches(plural[2]!))
      branch[1]!: branch[2]!,
  };
  return branches['=$value'] ?? branches['other']!;
}

/// [arbText] with each `{name}` placeholder filled from the value
/// [_ownPlaceholders] holds for [key], else from [_placeholders], after a
/// plural takes its branch; any other value, such as a missing entry's null,
/// passes unchanged.
Object? _filled(Object? arbText, {String? key}) => switch (arbText) {
  final String text => _pluralBranch(text).replaceAllMapped(
    RegExp(r'\{(\w+)\}'),
    (match) {
      final name = match[1];
      final own = _ownPlaceholders[key]?[name];
      return '${own ?? _placeholders[name] ?? match[0]}';
    },
  ),
  _ => arbText,
};

void main() {
  final en = _messages('stratum_labels_en.arb');
  final th = _messages('stratum_labels_th.arb');

  test('the table holds exactly the 279 built-in string kinds', () {
    expect(en.keys.toSet(), _getters.keys.toSet());
    expect(_getters, hasLength(279));
  });

  test('the back label reads in English and Thai', () {
    expect(lookupStratumLabels(const Locale('en')).backLabel, 'Back');
    expect(lookupStratumLabels(const Locale('th')).backLabel, 'ย้อนกลับ');
  });

  test('the chat status words read in English and Thai', () {
    final en = lookupStratumLabels(const Locale('en'));
    final th = lookupStratumLabels(const Locale('th'));
    expect(
      [en.sendingStatus, en.sentStatus, en.readStatus],
      ['Sending', 'Sent', 'Read'],
    );
    expect(
      [th.sendingStatus, th.sentStatus, th.readStatus],
      ['กำลังส่ง', 'ส่งแล้ว', 'อ่านแล้ว'],
    );
    expect(en.yesterdayLabel, 'Yesterday');
    expect(th.yesterdayLabel, 'เมื่อวาน');
    expect(en.editedLabel, 'Edited');
    expect(th.editedLabel, 'แก้ไขแล้ว');
    expect(en.messageDeletedLabel, 'Message deleted');
    expect(th.messageDeletedLabel, 'ข้อความถูกลบแล้ว');
    expect(en.sendFailedAnnouncement, 'Message not sent. Retry');
    expect(th.sendFailedAnnouncement, 'ส่งข้อความไม่สำเร็จ ลองอีกครั้ง');
    expect(en.emptyChatLabel, 'No messages yet');
    expect(th.emptyChatLabel, 'ยังไม่มีข้อความ');
    expect(en.jumpToLatestLabel, 'Jump to latest');
    expect(th.jumpToLatestLabel, 'ไปที่ข้อความล่าสุด');
    expect(en.chatLoadErrorText, "Couldn't load the messages.");
    expect(th.chatLoadErrorText, 'โหลดข้อความไม่สำเร็จ');
  });

  test('the comment words and reaction labels read in English and Thai', () {
    final en = lookupStratumLabels(const Locale('en'));
    final th = lookupStratumLabels(const Locale('th'));
    expect(en.noCommentsLabel, 'No comments yet');
    expect(th.noCommentsLabel, 'ยังไม่มีความคิดเห็น');
    expect(en.commentPostedAnnouncement, 'Comment posted');
    expect(th.commentPostedAnnouncement, 'โพสต์ความคิดเห็นแล้ว');
    expect(en.loadMoreCommentsLabel, 'Load more comments');
    expect(th.loadMoreCommentsLabel, 'โหลดความคิดเห็นเพิ่มเติม');
    expect(en.highlightedLabel, 'Highlighted');
    expect(th.highlightedLabel, 'ไฮไลต์');
    expect(en.postErrorText, "Couldn't post your comment.");
    expect(th.postErrorText, 'โพสต์ความคิดเห็นไม่สำเร็จ');
    expect(en.replyToLabel('Jane Cooper'), 'Reply to Jane Cooper');
    expect(th.replyToLabel('Jane Cooper'), 'ตอบกลับ Jane Cooper');
    expect(
      en.likeCommentLabel('Jane Cooper', 324),
      "Like Jane Cooper's comment, 324 likes",
    );
    expect(
      en.likeCommentLabel('Jane Cooper', 1),
      "Like Jane Cooper's comment, 1 like",
    );
    expect(
      th.likeCommentLabel('Jane Cooper', 324),
      'ถูกใจความคิดเห็นของ Jane Cooper, 324 ถูกใจ',
    );
    expect(
      en.dislikeCommentLabel('Jane Cooper', 12),
      "Dislike Jane Cooper's comment, 12 dislikes",
    );
    expect(
      en.dislikeCommentLabel('Jane Cooper', 1),
      "Dislike Jane Cooper's comment, 1 dislike",
    );
    expect(
      th.dislikeCommentLabel('Jane Cooper', 12),
      'ไม่ถูกใจความคิดเห็นของ Jane Cooper, 12 ไม่ถูกใจ',
    );
  });

  test('the composer labels read in English and Thai', () {
    final en = lookupStratumLabels(const Locale('en'));
    final th = lookupStratumLabels(const Locale('th'));
    expect(
      [
        en.discardLabel,
        en.replyLabel,
        en.stopLabel,
        en.copyLabel,
        en.regenerateLabel,
        en.editLabel,
        en.deleteLabel,
        en.saveLabel,
        en.cancelLabel,
        en.sendLabel,
        en.attachFileLabel,
        en.takePhotoLabel,
        en.addMediaLabel,
        en.addEmojiLabel,
        en.commentLabel,
      ],
      [
        'Discard',
        'Reply',
        'Stop',
        'Copy',
        'Regenerate',
        'Edit',
        'Delete',
        'Save',
        'Cancel',
        'Send',
        'Attach file',
        'Take photo',
        'Add media',
        'Add emoji',
        'Comment',
      ],
    );
    expect(
      [
        th.discardLabel,
        th.replyLabel,
        th.stopLabel,
        th.copyLabel,
        th.regenerateLabel,
        th.editLabel,
        th.deleteLabel,
        th.saveLabel,
        th.cancelLabel,
        th.sendLabel,
        th.attachFileLabel,
        th.takePhotoLabel,
        th.addMediaLabel,
        th.addEmojiLabel,
        th.commentLabel,
      ],
      [
        'ทิ้ง',
        'ตอบกลับ',
        'หยุด',
        'คัดลอก',
        'สร้างใหม่',
        'แก้ไข',
        'ลบ',
        'บันทึก',
        'ยกเลิก',
        'ส่ง',
        'แนบไฟล์',
        'ถ่ายรูป',
        'เพิ่มสื่อ',
        'เพิ่มอีโมจิ',
        'แสดงความคิดเห็น',
      ],
    );
    expect(en.messageFieldLabel('Support team'), 'Message Support team');
    expect(th.messageFieldLabel('Support team'), 'ส่งข้อความถึง Support team');
    expect(en.messagePlaceholder, 'Send a message…');
    expect(th.messagePlaceholder, 'ส่งข้อความ…');
    expect(en.commentPlaceholder, 'Write a comment…');
    expect(th.commentPlaceholder, 'เขียนความคิดเห็น…');
    expect(en.replyPlaceholder, 'Write a reply…');
    expect(th.replyPlaceholder, 'เขียนคำตอบกลับ…');
  });

  test('the chat and comment phrases read one and many in English', () {
    final en = lookupStratumLabels(const Locale('en'));
    expect(en.newMessagesLabel(1), '1 new message');
    expect(en.newMessagesLabel(3), '3 new messages');
    expect(en.commentCountLabel(1), '1 comment');
    expect(en.commentCountLabel(5), '5 comments');
    expect(en.showMoreRepliesLabel(1), 'Show 1 more reply');
    expect(en.showMoreRepliesLabel(3), 'Show 3 more replies');
    expect(en.moreImagesLabel(1), '1 more image');
    expect(en.moreImagesLabel(2), '2 more images');
    expect(en.moreFilesLabel(1), '1 more file');
    expect(en.moreFilesLabel(3), '3 more files');
    expect(en.pickedCountPhrase(3), '3 selected');
    expect(en.moreItemsPhrase(2), '2 more');
    expect(en.relativeMinutesAgo(5), '5 min ago');
    expect(en.relativeHoursAgo(2), '2 hr ago');
    expect(en.typingLabel('Jane'), 'Jane is typing');
    expect(en.typingManyLabel('Jane, Sam'), 'Jane, Sam are typing');
    expect(en.incomingMessageLabel('Jane', 'Hello'), 'Jane: Hello');
  });

  test(
    'the chat and comment phrases read the same form for any count in Thai',
    () {
      final th = lookupStratumLabels(const Locale('th'));
      expect(th.newMessagesLabel(1), 'ข้อความใหม่ 1 ข้อความ');
      expect(th.newMessagesLabel(3), 'ข้อความใหม่ 3 ข้อความ');
      expect(th.commentCountLabel(1), '1 ความคิดเห็น');
      expect(th.commentCountLabel(5), '5 ความคิดเห็น');
      expect(th.showMoreRepliesLabel(3), 'ดูการตอบกลับอีก 3 รายการ');
      expect(th.moreImagesLabel(2), 'รูปภาพอีก 2 รูป');
      expect(th.moreFilesLabel(3), 'ไฟล์อีก 3 ไฟล์');
      expect(th.pickedCountPhrase(3), 'เลือกแล้ว 3 รายการ');
      expect(th.moreItemsPhrase(2), 'อีก 2 รายการ');
      expect(th.relativeMinutesAgo(5), '5 นาทีที่แล้ว');
      expect(th.relativeHoursAgo(2), '2 ชั่วโมงที่แล้ว');
      expect(th.typingLabel('Jane'), 'Jane กำลังพิมพ์');
      expect(th.typingManyLabel('Jane, Sam'), 'Jane, Sam กำลังพิมพ์');
      expect(th.incomingMessageLabel('Jane', 'Hello'), 'Jane: Hello');
    },
  );

  test('the theme toggle label and three mode names stand in both tables', () {
    for (final key in [
      'themeToggleLabel',
      'lightModeName',
      'darkModeName',
      'systemModeName',
    ]) {
      expect(en[key], isA<String>().having((s) => s, key, isNotEmpty));
      expect(th[key], isA<String>().having((s) => s, key, isNotEmpty));
      expect(th[key], isNot(en[key]), reason: key);
    }
  });

  test('the brand button labels stand in both tables, each template with '
      'its name placeholder', () {
    const templates = [
      'socialButtonLabel',
      'walletButtonLabel',
      'connectWalletLabel',
    ];
    const badges = [
      'googlePlayBadgeLabel',
      'appStoreBadgeLabel',
      'macAppStoreBadgeLabel',
      'galaxyStoreBadgeLabel',
      'appGalleryBadgeLabel',
    ];
    for (final key in [...templates, ...badges]) {
      expect(en[key], isA<String>().having((s) => s, key, isNotEmpty));
      expect(th[key], isA<String>().having((s) => s, key, isNotEmpty));
    }
    for (final key in templates) {
      expect(en[key], contains('{name}'), reason: key);
      expect(th[key], contains('{name}'), reason: key);
    }
    for (final key in templates) {
      final arb = jsonDecode(
        File('$_dir/stratum_labels_en.arb').readAsStringSync(),
      ) as Map<String, Object?>;
      final meta = arb['@$key']! as Map<String, Object?>;
      expect((meta['placeholders']! as Map<String, Object?>).keys, [
        'name',
      ], reason: key);
    }
  });

  test('the retry label stays in both tables', () {
    expect(en, contains('retryLabel'));
    expect(th, contains('retryLabel'));
  });

  test('the remove and removed labels read as a sentence in each language', () {
    final en = lookupStratumLabels(const Locale('en'));
    final th = lookupStratumLabels(const Locale('th'));
    expect(en.removeItemLabel('Design'), 'Remove Design');
    expect(en.removedItemLabel('Design'), 'Removed Design');
    expect(th.removeItemLabel('Design'), 'ลบ Design');
    expect(th.removedItemLabel('Design'), 'ลบ Design แล้ว');
  });

  test('the English avatar group names read one person and many people', () {
    final en = lookupStratumLabels(const Locale('en'));
    expect(en.avatarGroupLabel(1), '1 person');
    expect(en.avatarGroupLabel(5), '5 people');
    expect(en.avatarGroupOverflowLabel(1), 'Show 1 more person');
    expect(en.avatarGroupOverflowLabel(5), 'Show 5 more people');
  });

  test('the English rating item names read one and many', () {
    final en = lookupStratumLabels(const Locale('en'));
    expect(en.ratingStarLabel(1), '1 star');
    expect(en.ratingStarLabel(4), '4 stars');
    expect(en.ratingHeartLabel(1), '1 heart');
    expect(en.ratingHeartLabel(5), '5 hearts');
    expect(en.ratingDotLabel(3), '3 of 5');
  });

  test('the Thai rating item names carry the position', () {
    final th = lookupStratumLabels(const Locale('th'));
    expect(th.ratingStarLabel(1), '1 ดาว');
    expect(th.ratingHeartLabel(4), '4 หัวใจ');
    expect(th.ratingDotLabel(3), '3 จาก 5');
  });

  test(
    'the English face names read from very dissatisfied to very satisfied',
    () {
      final en = lookupStratumLabels(const Locale('en'));
      expect(
        [
          en.ratingFaceAngryLabel,
          en.ratingFaceFrowningLabel,
          en.ratingFaceNeutralLabel,
          en.ratingFaceSmilingLabel,
          en.ratingFaceGrinningLabel,
        ],
        [
          'Very dissatisfied',
          'Dissatisfied',
          'Neutral',
          'Satisfied',
          'Very satisfied',
        ],
      );
      expect(en.ratingNotRatedLabel, 'Not rated');
    },
  );

  test('the Thai face names read from very dissatisfied to very satisfied', () {
    final th = lookupStratumLabels(const Locale('th'));
    expect(
      [
        th.ratingFaceAngryLabel,
        th.ratingFaceFrowningLabel,
        th.ratingFaceNeutralLabel,
        th.ratingFaceSmilingLabel,
        th.ratingFaceGrinningLabel,
      ],
      ['ไม่พอใจมาก', 'ไม่พอใจ', 'เฉย ๆ', 'พอใจ', 'พอใจมาก'],
    );
    expect(th.ratingNotRatedLabel, 'ยังไม่ได้ให้คะแนน');
  });

  test('the media player words read in English', () {
    final en = lookupStratumLabels(const Locale('en'));
    expect(en.playLabel, 'Play');
    expect(en.pauseLabel, 'Pause');
    expect(en.replayLabel, 'Replay');
    expect(en.muteLabel, 'Mute');
    expect(en.unmuteLabel, 'Unmute');
    expect(en.volumeLabel, 'Volume');
    expect(en.playbackPositionLabel, 'Playback position');
    expect(
      en.mediaSeekReading('25 seconds', '51 seconds'),
      '25 seconds of 51 seconds',
    );
    expect(en.durationHours(1), '1 hour');
    expect(en.durationHours(2), '2 hours');
    expect(en.durationMinutes(1), '1 minute');
    expect(en.durationMinutes(2), '2 minutes');
    expect(en.durationSeconds(1), '1 second');
    expect(en.durationSeconds(2), '2 seconds');
    expect(en.settingsLabel, 'Settings');
    expect(en.speedLabel, 'Speed');
    expect(en.normalSpeedLabel, 'Normal');
    expect(en.captionsLabel, 'Captions');
    expect(en.captionsOffLabel, 'Off');
    expect(en.fullScreenLabel, 'Full screen');
    expect(en.exitFullScreenLabel, 'Exit full screen');
    expect(en.audioUnavailableLabel, 'Audio unavailable');
  });

  test('the media player words read in Thai', () {
    final th = lookupStratumLabels(const Locale('th'));
    expect(th.playLabel, 'เล่น');
    expect(th.pauseLabel, 'หยุดชั่วคราว');
    expect(th.replayLabel, 'เล่นอีกครั้ง');
    expect(th.muteLabel, 'ปิดเสียง');
    expect(th.unmuteLabel, 'เปิดเสียง');
    expect(th.volumeLabel, 'ระดับเสียง');
    expect(th.playbackPositionLabel, 'ตำแหน่งการเล่น');
    expect(
      th.mediaSeekReading('25 วินาที', '51 วินาที'),
      '25 วินาที จาก 51 วินาที',
    );
    expect(th.durationHours(1), '1 ชั่วโมง');
    expect(th.durationHours(2), '2 ชั่วโมง');
    expect(th.durationMinutes(1), '1 นาที');
    expect(th.durationMinutes(2), '2 นาที');
    expect(th.durationSeconds(1), '1 วินาที');
    expect(th.durationSeconds(2), '2 วินาที');
    expect(th.settingsLabel, 'การตั้งค่า');
    expect(th.speedLabel, 'ความเร็ว');
    expect(th.normalSpeedLabel, 'ปกติ');
    expect(th.captionsLabel, 'คำบรรยาย');
    expect(th.captionsOffLabel, 'ปิด');
    expect(th.fullScreenLabel, 'เต็มจอ');
    expect(th.exitFullScreenLabel, 'ออกจากเต็มจอ');
    expect(th.audioUnavailableLabel, 'เล่นเสียงไม่ได้');
  });

  test('every English entry is non-empty', () {
    for (final MapEntry(:key, :value) in en.entries) {
      expect(value, isA<String>().having((s) => s, key, isNotEmpty));
    }
  });

  test('every English key has a non-empty Thai entry', () {
    for (final key in en.keys) {
      expect(th[key], isA<String>().having((s) => s, key, isNotEmpty));
    }
  });

  test('the Thai file holds no key the English file lacks', () {
    expect(th.keys.toSet().difference(en.keys.toSet()), isEmpty);
  });

  test('the generated table supports exactly en and th', () {
    expect(
      StratumLabels.supportedLocales.map((locale) => locale.languageCode),
      unorderedEquals(['en', 'th']),
    );
  });

  for (final (language, entries) in [('en', en), ('th', th)]) {
    test('the generated $language table matches its ARB file', () {
      final labels = lookupStratumLabels(Locale(language));
      for (final MapEntry(:key, value: read) in _getters.entries) {
        // A plural entry has its own test: its forms are not one filled text.
        if ('${entries[key]}'.contains(', plural,')) continue;
        expect(read(labels), _filled(entries[key], key: key), reason: key);
      }
    });
  }
}
