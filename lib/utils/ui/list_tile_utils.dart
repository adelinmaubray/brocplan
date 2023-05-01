import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class ListTileUtils {
  static getDrawerListTile({
    required String text,
    required IconData icon,
    required GestureTapCallback onTapFunction,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(text),
      selected: isSelected,
      selectedColor: BrocplanColor.secondary,
      selectedTileColor: BrocplanColor.selectedColor,
      onTap: onTapFunction,
    );
  }
}
