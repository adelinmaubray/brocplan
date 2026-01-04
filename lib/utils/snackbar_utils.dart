import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SnackBarUtils {
  final BuildContext _context;

  SnackBarUtils(this._context);

  openSimpleSnackBar(String? text) {
    if (text == null) {
      return;
    }
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 5),
    );
    ScaffoldMessenger.of(_context).showSnackBar(snackBar);
  }

  openLongSnackBar(String? text) {
    if (text == null) {
      return;
    }
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 15),
    );
    ScaffoldMessenger.of(_context).showSnackBar(snackBar);
  }

  openSnackBarOpenSettings(String? text, String? settingsLabel) {
    if (text == null || settingsLabel == null) {
      return;
    }
    final snackBar = SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 20),
      action: SnackBarAction(label: settingsLabel, onPressed: openAppSettings),
    );
    ScaffoldMessenger.of(_context).showSnackBar(snackBar);
  }
}
