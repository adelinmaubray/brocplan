import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SnackBarUtils {
  final BuildContext context;

  SnackBarUtils(this.context);

  openSimpleSnackBar(String text) {
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 5),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  openLongSnackBar(String text) {
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 15),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  openSnackBarOpenSettings(String text, String settingsLabel) {
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 20),
      action: SnackBarAction(
        label: settingsLabel,
        onPressed: openAppSettings,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
