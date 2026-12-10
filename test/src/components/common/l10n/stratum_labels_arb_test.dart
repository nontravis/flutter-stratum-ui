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
  'chartNoData': (labels) => labels.chartNoData,
  'chartTypeLine': (labels) => labels.chartTypeLine,
  'chartTypeBar': (labels) => labels.chartTypeBar,
  'chartTypePie': (labels) => labels.chartTypePie,
  'chartSummaryPeriod': (labels) => labels.chartSummaryPeriod(
    _placeholders['from']! as String,
    _placeholders['to']! as String,
  ),
  'chartLatest': (labels) =>
      labels.chartLatest(_placeholders['value']! as String),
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

/// [arbText] with each `{name}` placeholder filled from [_placeholders],
/// after a plural takes its branch; any other value, such as a missing
/// entry's null, passes unchanged.
Object? _filled(Object? arbText) => switch (arbText) {
  final String text => _pluralBranch(text).replaceAllMapped(
    RegExp(r'\{(\w+)\}'),
    (match) => '${_placeholders[match[1]] ?? match[0]}',
  ),
  _ => arbText,
};

void main() {
  final en = _messages('stratum_labels_en.arb');
  final th = _messages('stratum_labels_th.arb');

  test('the table holds exactly the 121 built-in string kinds', () {
    expect(en.keys.toSet(), _getters.keys.toSet());
    expect(_getters, hasLength(121));
  });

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
        expect(read(labels), _filled(entries[key]), reason: key);
      }
    });
  }
}
