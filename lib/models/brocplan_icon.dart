import 'package:flutter/material.dart';
import 'package:material_icons_named/material_icons_named.dart';

class BrocplanIcon extends Icon {
  BrocplanIcon(
    String? iconName, {
    Key? key,
    double? size,
    Color? color,
    List<Shadow>? shadows,
    String? semanticLabel,
    TextDirection? textDirection,
  }) : super(
          materialIcons[iconName] ?? Icons.question_mark,
          key: key,
          size: size,
          color: color,
          shadows: shadows,
          semanticLabel: semanticLabel,
          textDirection: textDirection,
        );
}
