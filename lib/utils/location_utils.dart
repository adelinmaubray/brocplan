import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/app_localizations.dart';
import 'snackbar_utils.dart';

class LocationUtils {
  static Future<void> askForLocationPermission(
    SnackBarUtils snackBarUtils,
    Function(LocationPermission) updateStatus,
    BuildContext context,
  ) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      // Location disable on the device
      snackBarUtils
          .openLongSnackBar(AppLocalizations.of(context)!.location_activate);
    } else {
      LocationPermission permissionStatus = await Geolocator.checkPermission();
      updateStatus(permissionStatus);

      if (permissionStatus == LocationPermission.denied) {
        // Request for permission
        permissionStatus = await Geolocator.requestPermission();
        updateStatus(permissionStatus);
        if (permissionStatus == LocationPermission.denied) {
          snackBarUtils.openSnackBarOpenSettings(
              AppLocalizations.of(context)!.location_accept_all_functionalities,
              AppLocalizations.of(context)!.settings);
        }
      }

      if (permissionStatus == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        snackBarUtils.openSnackBarOpenSettings(
            AppLocalizations.of(context)!.location_accept_all_functionalities,
            AppLocalizations.of(context)!.settings);
      }
    }
  }
}
