import 'package:material_icons_named/material_icons_named.dart';
import 'package:material_ui/material_ui.dart';

class BrocplanIcon extends Icon {
  BrocplanIcon(
    String iconName, {
    super.key,
    super.size,
    super.color,
    super.shadows,
    super.semanticLabel,
    super.textDirection,
  }) : super(materialIcons[iconName] ?? Icons.question_mark);
}
