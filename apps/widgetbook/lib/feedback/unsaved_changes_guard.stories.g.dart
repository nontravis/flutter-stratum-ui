// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'unsaved_changes_guard.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<UnsavedChangesGuard, StoryArgs<UnsavedChangesGuard>>;
typedef _Scenario = UnsavedChangesGuardScenario;
typedef _Defaults = UnsavedChangesGuardDefaults;
typedef _Story = UnsavedChangesGuardStory;
typedef _Args = UnsavedChangesGuardKnobsArgs;
final UnsavedChangesGuardComponent =
    Component<UnsavedChangesGuard, StoryArgs<UnsavedChangesGuard>>(
      name: componentMeta.name ?? 'UnsavedChangesGuard',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Asks the EndUser before the page around [child] closes while [controller]
holds unsaved changes.

A back button, the system back, Esc, and the close button, a drag, or a tap
outside of a modal around the guard keep the page and open one
[StratumAlertModal]. Leave goes on the way the EndUser asked, with the pop
result; Stay, Esc, back, and the alert's close button keep the page. With
nothing unsaved every way out works as without the guard. A drag down on
Flutter's `showCupertinoSheet` closes it unasked, unless its `enableDrag` is
false.

It sits inside a page, below the app's [Navigator]. Put it around a scroll
view, never in an item of a lazy list: one scrolled away guards nothing.

On the web, closing or reloading the tab, or going to another site, shows
the browser's own question while there are unsaved changes; its text is
fixed, and some phone browsers close with none.

On a desktop, closing the last window of the app, or quitting it on macOS,
keeps the app and opens the alert; Leave closes the app. The red button of a
macOS window asks only with lines in the app's runner, which the setup guide
of the package's usage skill gives.

Guards on one page ask once, with the text of the deepest one that has
unsaved changes. A back that would only close a drawer or another local
history entry closes it and asks nothing. Nor does it ask while something
else on the page refuses the pop, such as an open popover, a
[NavigatorPopHandler] with an inner page to leave, or a `PopScope` of
yours. A way out that closes a page asks for the changes in every navigator
inside it too, once, and one Leave covers them all.

In a modal layout of several pages it asks only for a way out that closes
the page it is in: Esc and back leave a page over it with no alert, while
the close button, a drag, and a tap outside ask, and Leave closes the whole
modal. Of guards on several closing pages, one on the topmost page asks. Put
one guard on each page: a guard around the whole layout counts as on its
first page, so leaving a later page drops what was typed there unasked.

A router runs its own leave check, which this guard cannot hear: wire it to
[UnsavedChangesController.confirmLeave].

The app's own `Navigator.pop` closes the page with no alert, unless a
router's leave check runs on it. While changes are unsaved, an iOS swipe
from the screen edge moves nothing and asks nothing, so draw a back button
on the page: on iOS nothing else leaves it. A null text reads the built-in
one in English or Thai. It paints nothing.

## Use when

- A form or editor page can lose what the EndUser typed when it closes

## Don't use when

- The page saves as the EndUser types
- The confirm is for an action on the page, not for leaving it; use a
  [StratumAlertModal]''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef UnsavedChangesGuardScenario =
    Scenario<UnsavedChangesGuard, UnsavedChangesGuardKnobsArgs>;
typedef UnsavedChangesGuardDefaults =
    Defaults<UnsavedChangesGuard, UnsavedChangesGuardKnobsArgs>;

class UnsavedChangesGuardStory
    extends Story<UnsavedChangesGuard, UnsavedChangesGuardKnobsArgs> {
  UnsavedChangesGuardStory({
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

class UnsavedChangesGuardKnobsArgs extends StoryArgs<UnsavedChangesGuard> {
  UnsavedChangesGuardKnobsArgs({
    required Arg<Preset<String>> title,
    required Arg<Preset<String>> description,
    required Arg<Preset<String>> leaveLabel,
    required Arg<Preset<String>> stayLabel,
    Arg<SlotPreset>? child,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.leaveLabelArg = $initArg('leaveLabel', leaveLabel, null)!,
       this.stayLabelArg = $initArg('stayLabel', stayLabel, null)!,
       this.childArg = $initArg(
         'child',
         child,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!;

  UnsavedChangesGuardKnobsArgs.fixed({
    required Preset<String> title,
    required Preset<String> description,
    required Preset<String> leaveLabel,
    required Preset<String> stayLabel,
    SlotPreset child = SlotPreset.none,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.leaveLabelArg = $initArg(
         'leaveLabel',
         Arg.fixed(leaveLabel),
         null,
       )!,
       this.stayLabelArg = $initArg('stayLabel', Arg.fixed(stayLabel), null)!,
       this.childArg = $initArg('child', Arg.fixed(child), null)!;

  final Arg<Preset<String>> titleArg;

  final Arg<Preset<String>> descriptionArg;

  final Arg<Preset<String>> leaveLabelArg;

  final Arg<Preset<String>> stayLabelArg;

  final Arg<SlotPreset> childArg;

  Preset<String> get title => titleArg.value;

  Preset<String> get description => descriptionArg.value;

  Preset<String> get leaveLabel => leaveLabelArg.value;

  Preset<String> get stayLabel => stayLabelArg.value;

  SlotPreset get child => childArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    leaveLabelArg,
    stayLabelArg,
    childArg,
  ];
}
