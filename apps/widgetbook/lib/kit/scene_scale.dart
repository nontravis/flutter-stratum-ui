import 'package:flutter/widgets.dart';

/// The font size the text scale is read at.
const _textBase = 16.0;

/// How much larger than the default the toolbar draws text; a scene's fixed
/// heights and extents grow by it, so its text never runs out of its box.
double sceneTextScale(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(_textBase) / _textBase;
