import 'package:material_ui/material_ui.dart';
import 'package:stratum_ui_example/font_licenses.dart';
import 'package:stratum_ui_example/recipes_home.dart';

void main() {
  registerGoogleFontLicenses();
  runApp(const RecipesHomeApp());
}
