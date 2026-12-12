import 'package:stratum_ui_widgetbook/form/combobox.stories.dart'
    show StratumComboboxComponent;
import 'package:stratum_ui_widgetbook/form/inline_editable_text.stories.dart'
    show StratumInlineEditableTextComponent;
import 'package:stratum_ui_widgetbook/form/number_input.stories.dart'
    show StratumNumberInputComponent;
import 'package:stratum_ui_widgetbook/form/stepper.stories.dart'
    show StratumStepperComponent;
import 'package:stratum_ui_widgetbook/form/text_area.stories.dart'
    show StratumTextAreaComponent;
import 'package:stratum_ui_widgetbook/form/text_input.stories.dart'
    show StratumTextInputComponent;
import 'package:widgetbook/widgetbook.dart' show Component;

/// The Form pages of the catalog, in catalog order.
final List<Component> formPages = [
  StratumComboboxComponent,
  StratumInlineEditableTextComponent,
  StratumNumberInputComponent,
  StratumStepperComponent,
  StratumTextAreaComponent,
  StratumTextInputComponent,
];
