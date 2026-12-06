import 'package:brocplan/constants/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class SnackBarUtils {
  final BuildContext _context;

  SnackBarUtils(this._context);

  void openSnackBar(String? text, {int duration = 5}) {
    if (text == null) {
      return;
    }

    ScaffoldMessenger.of(_context).removeCurrentSnackBar();

    final snackBar = SnackBar(
      content: Text(text),
      duration: Duration(seconds: duration),
      persist: false,
      action: SnackBarAction(
        label: 'OK',
        textColor: BrocplanColor.light,
        onPressed: () => {},
      ),
    );
    ScaffoldMessenger.of(_context).showSnackBar(snackBar);
  }

  void openSnackBarOpenSettings(String? text, String? settingsLabel) {
    if (text == null || settingsLabel == null) {
      return;
    }

    ScaffoldMessenger.of(_context).removeCurrentSnackBar();

    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 15),
      persist: false,
      action: SnackBarAction(label: settingsLabel, onPressed: openAppSettings),
    );
    ScaffoldMessenger.of(_context).showSnackBar(snackBar);
  }
}
