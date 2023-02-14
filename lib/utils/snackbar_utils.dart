import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SnackBarUtils {
  static openSimpleSnackBar(BuildContext context, String text) {
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 5),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static openLongSnackBar(BuildContext context, String text) {
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 15),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static openSnackBarOpenSettings(BuildContext context, String text) {
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 20),
      action: const SnackBarAction(
        label: 'Paramètres',
        onPressed: openAppSettings,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
