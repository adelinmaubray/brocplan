import 'package:material_ui/material_ui.dart';

class DividerUtils {
  static Widget getDrawerDivider() {
    return const Divider(
      color: Colors.grey,
      thickness: 1.25,
      indent: 15,
      endIndent: 15,
    );
  }
}
