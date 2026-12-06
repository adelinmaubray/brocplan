import 'package:brocplan/models/brocplan_icon.dart';
import 'package:brocplan/models/category.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/colors.dart';

List<ListTile> getDrawerCategories(
  List<Category> categories,
  String currentLang,
  void Function(String categoryId) onCategoryTap,
) {
  return categories
      .map<ListTile>(
        (category) => getDrawerListTile(
          text: category.title[currentLang],
          icon: BrocplanIcon(category.icon),
          onTapFunction: () => onCategoryTap(category.id),
          isSelected: category.displayOnMap,
        ),
      )
      .toList();
}

ListTile getDrawerListTile({
  required String text,
  required GestureTapCallback onTapFunction,
  Icon? icon,
  IconData? iconData,
  bool isSelected = false,
}) {
  return ListTile(
    leading: icon ?? Icon(iconData),
    title: Text(text),
    selected: isSelected,
    selectedColor: BrocplanColor.secondary,
    selectedTileColor: BrocplanColor.selectedColor,
    onTap: onTapFunction,
  );
}
