import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/intl.dart';
import 'snackbar_utils.dart';

class LocationUtils {
  static Future<void> askForLocationPermission(
    SnackBarUtils snackBarUtils,
    Function(LocationPermission) updateStatus,
    BuildContext context,
  ) async {
    final localizations = AppLocalizations.of(context);
    if (!await Geolocator.isLocationServiceEnabled()) {
      // Location disable on the device
      snackBarUtils.openLongSnackBar(localizations?.location_activate);
    } else {
      LocationPermission permissionStatus = await Geolocator.checkPermission();
      updateStatus(permissionStatus);

      if (permissionStatus == LocationPermission.denied) {
        // Request for permission
        permissionStatus = await Geolocator.requestPermission();
        updateStatus(permissionStatus);
        if (permissionStatus == LocationPermission.denied) {
          snackBarUtils.openSnackBarOpenSettings(
            localizations?.location_accept_all_functionalities,
            localizations?.settings,
          );
        }
      }

      if (permissionStatus == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        snackBarUtils.openSnackBarOpenSettings(
          localizations?.location_accept_all_functionalities,
          localizations?.settings,
        );
      }
    }
  }
}
