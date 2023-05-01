import 'package:flutter_translate/flutter_translate.dart';
import 'package:geolocator/geolocator.dart';

import 'snackbar_utils.dart';

class LocationUtils {
  static Future<void> askForLocationPermission(
    SnackBarUtils snackBarUtils,
    Function(LocationPermission) updateStatus,
  ) async {

    if (!await Geolocator.isLocationServiceEnabled()) {

      // Location disable on the device
      snackBarUtils.openLongSnackBar(translate('location.activate'));

    } else {

      LocationPermission permissionStatus = await Geolocator.checkPermission();
      updateStatus(permissionStatus);

      if (permissionStatus == LocationPermission.denied) {

        // Request for permission
        permissionStatus = await Geolocator.requestPermission();
        updateStatus(permissionStatus);
        if (permissionStatus == LocationPermission.denied) {
          snackBarUtils.openSnackBarOpenSettings(translate('location.accept.all-functionalities'));
        }
      }

      if (permissionStatus == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        snackBarUtils.openSnackBarOpenSettings(translate('location.accept.all-functionalities'));
      }
    }
  }
}
