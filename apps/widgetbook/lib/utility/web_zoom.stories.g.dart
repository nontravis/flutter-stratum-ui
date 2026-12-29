// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'web_zoom.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumWebZoom, StoryArgs<StratumWebZoom>>;
typedef _Scenario = StratumWebZoomScenario;
typedef _Defaults = StratumWebZoomDefaults;
typedef _Story = StratumWebZoomStory;
typedef _Args = WebZoomKnobsArgs;
final StratumWebZoomComponent =
    Component<StratumWebZoom, StoryArgs<StratumWebZoom>>(
      name: componentMeta.name ?? 'StratumWebZoom',
      path: componentMeta.path ?? 'utility',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Lets the EndUser pinch to zoom a web app between [minScale] and
[maxScale], pan it, and see it clipped to this widget's bounds; on
Android, iOS, macOS, Windows, and Linux it builds [child] alone.

- A touch or stylus double tap on a spot where nothing inside [child]
  takes a tap, a gesture detector or a control such as a slider, zooms
  in to twice [minScale], at most [maxScale], about the tapped point, or
  back out to [minScale] from any zoomed scale; the zoom eases over the
  theme's default motion and jumps under reduced motion, like the limit
  ease below. Only the innermost of nested web zooms acts.
- A tap handler above this widget, such as a keyboard-dismiss
  `GestureDetector` or a page-wide `SelectionArea`, still gets each tap.
  It never blocks the zoom on a spot where only a scroll view, or nothing,
  lies inside [child]: a scroll view's drag takes no tap. Over a tap
  target inside [child], such as a button, it keeps the tap and the zoom
  stays. Under any gesture detector above this widget, such as that
  handler, a scroll view around the zoom, or an outer web zoom, a control
  that adds its own recognizer, such as a slider, no longer blocks the
  zoom.
- A tap a child takes reaches it with no added delay, and a mouse double
  click stays with the child. While the app is not zoomed in, so does every
  mouse drag, and a click that slips still presses its button.
- In debug builds on every platform the constructor asserts that
  [minScale] is above 0 and [maxScale] is at least [minScale].
- New limits that leave the zoom outside them ease it to the nearest
  limit about the viewport's center, at once under reduced motion; the
  center stays fixed only as far as the app's bounds allow, as a pinch
  does.
- It extends no component base, as [StratumSlot] does.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumWebZoomScenario = Scenario<StratumWebZoom, WebZoomKnobsArgs>;
typedef StratumWebZoomDefaults = Defaults<StratumWebZoom, WebZoomKnobsArgs>;

class StratumWebZoomStory extends Story<StratumWebZoom, WebZoomKnobsArgs> {
  StratumWebZoomStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    WebZoomKnobsArgs? args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(args: args ?? WebZoomKnobsArgs());
}

class WebZoomKnobsArgs extends StoryArgs<StratumWebZoom> {
  WebZoomKnobsArgs({
    Arg<double>? minScale,
    Arg<double>? maxScale,
    Arg<SlotPreset>? child,
  }) : this.minScaleArg = $initArg('minScale', minScale, DoubleArg(1.0))!,
       this.maxScaleArg = $initArg('maxScale', maxScale, DoubleArg(2.5))!,
       this.childArg = $initArg(
         'child',
         child,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!;

  WebZoomKnobsArgs.fixed({
    double minScale = 1.0,
    double maxScale = 2.5,
    SlotPreset child = SlotPreset.slot,
  }) : this.minScaleArg = $initArg('minScale', Arg.fixed(minScale), null)!,
       this.maxScaleArg = $initArg('maxScale', Arg.fixed(maxScale), null)!,
       this.childArg = $initArg('child', Arg.fixed(child), null)!;

  final Arg<double> minScaleArg;

  final Arg<double> maxScaleArg;

  final Arg<SlotPreset> childArg;

  double get minScale => minScaleArg.value;

  double get maxScale => maxScaleArg.value;

  SlotPreset get child => childArg.value;

  @override
  List<Arg?> get list => [minScaleArg, maxScaleArg, childArg];
}
