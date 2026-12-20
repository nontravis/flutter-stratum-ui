// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'select_tooltip.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumSelectTooltip, StoryArgs<StratumSelectTooltip>>;
typedef _Scenario = StratumSelectTooltipScenario;
typedef _Defaults = StratumSelectTooltipDefaults;
typedef _Story = StratumSelectTooltipStory;
typedef _Args = SelectTooltipKnobsArgs;
final StratumSelectTooltipComponent =
    Component<StratumSelectTooltip, StoryArgs<StratumSelectTooltip>>(
      name: componentMeta.name ?? 'StratumSelectTooltip',
      path: componentMeta.path ?? 'overlay',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws the edit actions of selected text: a row of buttons beside the
selection, or a list below the text line under the pointer.

Also called: Text Toolbar, Selection Toolbar. Every Stratum text field and
selectable text opens it by itself; place it directly only in an own
`contextMenuBuilder`. It draws, and opens and places nothing.

## Use when

- The EndUser selects text and needs cut, copy, paste, or select all

## Don't use when

- The actions work on anything but text; use a popup menu instead
- A hint names or explains an element; use a simple or rich tooltip instead

## Content

- The default constructor draws a button for each callback that is set, in
  the order cut, copy, paste, select all; an unset callback draws none
- [StratumSelectTooltip.items] draws the items it is given, in order
- Without any action it draws nothing

## Accessibility

- The row reads as a group named by [label], holding one button per action
  named by its label, and takes no Tab stop
- Each button keeps a touch target at least as large as the platform's
  touch minimum, reaching past the bar's top and bottom edges, while the
  bar keeps its drawn height
- Labels grow with the text scale and the bar grows in height, and a row
  wider than the width it is laid out in moves its extra actions to a next
  page behind a More button named by [moreLabel]; the list never pages
- Moves and resizes nothing itself, so reduced motion changes nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSelectTooltipScenario =
    Scenario<StratumSelectTooltip, SelectTooltipKnobsArgs>;
typedef StratumSelectTooltipDefaults =
    Defaults<StratumSelectTooltip, SelectTooltipKnobsArgs>;

class StratumSelectTooltipStory
    extends Story<StratumSelectTooltip, SelectTooltipKnobsArgs> {
  StratumSelectTooltipStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class SelectTooltipKnobsArgs extends StoryArgs<StratumSelectTooltip> {
  SelectTooltipKnobsArgs({
    Arg<StratumOverlaySide?>? tailSide,
    Arg<double>? tailOffset,
    Arg<StratumSelectTooltipLayout>? layout,
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> cutLabel,
    required Arg<Preset<String>> copyLabel,
    required Arg<Preset<String>> pasteLabel,
    required Arg<Preset<String>> selectAllLabel,
    required Arg<Preset<String>> moreLabel,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? showCut,
    Arg<bool>? showCopy,
    Arg<bool>? showPaste,
    Arg<bool>? showSelectAll,
  }) : this.tailSideArg = $initArg(
         'tailSide',
         tailSide,
         NullableEnumArg<StratumOverlaySide>(
           StratumOverlaySide.bottom,
           values: StratumOverlaySide.values,
         ),
       )!,
       this.tailOffsetArg = $initArg('tailOffset', tailOffset, DoubleArg(0.5))!,
       this.layoutArg = $initArg(
         'layout',
         layout,
         EnumArg<StratumSelectTooltipLayout>(
           StratumSelectTooltipLayout.horizontal,
           values: StratumSelectTooltipLayout.values,
         ),
       )!,
       this.labelArg = $initArg('label', label, null)!,
       this.cutLabelArg = $initArg('cutLabel', cutLabel, null)!,
       this.copyLabelArg = $initArg('copyLabel', copyLabel, null)!,
       this.pasteLabelArg = $initArg('pasteLabel', pasteLabel, null)!,
       this.selectAllLabelArg = $initArg(
         'selectAllLabel',
         selectAllLabel,
         null,
       )!,
       this.moreLabelArg = $initArg('moreLabel', moreLabel, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.showCutArg = $initArg('showCut', showCut, BoolArg(true))!,
       this.showCopyArg = $initArg('showCopy', showCopy, BoolArg(true))!,
       this.showPasteArg = $initArg('showPaste', showPaste, BoolArg(true))!,
       this.showSelectAllArg = $initArg(
         'showSelectAll',
         showSelectAll,
         BoolArg(true),
       )!;

  SelectTooltipKnobsArgs.fixed({
    StratumOverlaySide? tailSide = StratumOverlaySide.bottom,
    double tailOffset = 0.5,
    StratumSelectTooltipLayout layout = StratumSelectTooltipLayout.horizontal,
    required Preset<String> label,
    required Preset<String> cutLabel,
    required Preset<String> copyLabel,
    required Preset<String> pasteLabel,
    required Preset<String> selectAllLabel,
    required Preset<String> moreLabel,
    ThemeMode? themeMode = null,
    bool showCut = true,
    bool showCopy = true,
    bool showPaste = true,
    bool showSelectAll = true,
  }) : this.tailSideArg = $initArg(
         'tailSide',
         tailSide == null ? null : Arg.fixed(tailSide),
         null,
       ),
       this.tailOffsetArg = $initArg(
         'tailOffset',
         Arg.fixed(tailOffset),
         null,
       )!,
       this.layoutArg = $initArg('layout', Arg.fixed(layout), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.cutLabelArg = $initArg('cutLabel', Arg.fixed(cutLabel), null)!,
       this.copyLabelArg = $initArg('copyLabel', Arg.fixed(copyLabel), null)!,
       this.pasteLabelArg = $initArg(
         'pasteLabel',
         Arg.fixed(pasteLabel),
         null,
       )!,
       this.selectAllLabelArg = $initArg(
         'selectAllLabel',
         Arg.fixed(selectAllLabel),
         null,
       )!,
       this.moreLabelArg = $initArg('moreLabel', Arg.fixed(moreLabel), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.showCutArg = $initArg('showCut', Arg.fixed(showCut), null)!,
       this.showCopyArg = $initArg('showCopy', Arg.fixed(showCopy), null)!,
       this.showPasteArg = $initArg('showPaste', Arg.fixed(showPaste), null)!,
       this.showSelectAllArg = $initArg(
         'showSelectAll',
         Arg.fixed(showSelectAll),
         null,
       )!;

  final Arg<StratumOverlaySide?>? tailSideArg;

  final Arg<double> tailOffsetArg;

  final Arg<StratumSelectTooltipLayout> layoutArg;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> cutLabelArg;

  final Arg<Preset<String>> copyLabelArg;

  final Arg<Preset<String>> pasteLabelArg;

  final Arg<Preset<String>> selectAllLabelArg;

  final Arg<Preset<String>> moreLabelArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> showCutArg;

  final Arg<bool> showCopyArg;

  final Arg<bool> showPasteArg;

  final Arg<bool> showSelectAllArg;

  StratumOverlaySide? get tailSide => tailSideArg?.value;

  double get tailOffset => tailOffsetArg.value;

  StratumSelectTooltipLayout get layout => layoutArg.value;

  Preset<String> get label => labelArg.value;

  Preset<String> get cutLabel => cutLabelArg.value;

  Preset<String> get copyLabel => copyLabelArg.value;

  Preset<String> get pasteLabel => pasteLabelArg.value;

  Preset<String> get selectAllLabel => selectAllLabelArg.value;

  Preset<String> get moreLabel => moreLabelArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get showCut => showCutArg.value;

  bool get showCopy => showCopyArg.value;

  bool get showPaste => showPasteArg.value;

  bool get showSelectAll => showSelectAllArg.value;

  @override
  List<Arg?> get list => [
    tailSideArg,
    tailOffsetArg,
    layoutArg,
    labelArg,
    cutLabelArg,
    copyLabelArg,
    pasteLabelArg,
    selectAllLabelArg,
    moreLabelArg,
    themeModeArg,
    showCutArg,
    showCopyArg,
    showPasteArg,
    showSelectAllArg,
  ];
}
