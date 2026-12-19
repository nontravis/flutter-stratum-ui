import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart'
    show TriggerClaim, TriggerSemanticsScope;

/// Reads the box of a field dropdown as a menu button, on the node of the
/// frame around it.
///
/// It takes the name of the popup trigger above it, so the trigger forms no
/// node of its own, and adds the button role, the expanded state, the tap, the
/// required state, and the [value]. The frame already reads the field's label,
/// hint, and tags, so [label] holds only what the frame lacks: the name a field
/// with no label takes from its screen-reader name, and the busy words. The
/// [keyPhrase] ends that name.
///
/// Internal: no barrel exports this file.
class DropdownTriggerSemantics extends StatefulWidget {
  const new({
    super.key,
    this.label,
    this.keyPhrase,
    this.value,
    this.isRequired = false,
    required this.child,
  });

  /// The words to add to the name the frame reads; null adds none.
  final String? label;

  /// The key names that end the name; null adds none.
  ///
  /// It follows [label] after a comma. A field with a label passes none here,
  /// as the frame's name already ends with them.
  final String? keyPhrase;

  /// What the field holds, such as the picked option's label; null reads none.
  final String? value;

  /// Reads the field as required, as the text input does.
  final bool isRequired;

  final Widget child;

  @override
  State<DropdownTriggerSemantics> createState() =>
      _DropdownTriggerSemanticsState();
}

class _DropdownTriggerSemanticsState extends State<DropdownTriggerSemantics> {
  TriggerSemanticsScope? _scope;
  TriggerClaim? _claim;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = TriggerSemanticsScope.maybeOf(context);
    _claimTrigger();
  }

  @override
  void activate() {
    super.activate();
    _claimTrigger();
  }

  @override
  void deactivate() {
    _releaseTrigger();
    super.deactivate();
  }

  void _claimTrigger() {
    final claim = _scope?.claim;
    if (claim != _claim) _releaseTrigger();
    _claim = claim;
    claim?.take(this);
  }

  void _releaseTrigger() {
    _claim?.release(this);
    _claim = null;
  }

  String? get _name {
    final phrase = widget.keyPhrase;
    if (phrase == null) return widget.label;
    final label = widget.label;
    return label == null ? phrase : '$label, $phrase';
  }

  @override
  Widget build(BuildContext context) {
    final scope = _scope;
    return Semantics(
      button: true,
      label: _name,
      value: widget.value,
      isRequired: widget.isRequired ? true : null,
      expanded: scope?.isExpanded,
      onTap: scope?.onTap,
      child: widget.child,
    );
  }
}
