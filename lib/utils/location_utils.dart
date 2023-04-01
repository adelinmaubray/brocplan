

import 'package:geolocator/geolocator.dart';

import 'snackbar_utils.dart';

class LocationUtils {
  static Future<void> askForLocationPermission(
    SnackBarUtils snackBarUtils,
    Function(LocationPermission) updateStatus,
  ) async {

    if (!await Geolocator.isLocationServiceEnabled()) {

      // Location disable on the device
      snackBarUtils.openLongSnackBar(
        'Veuillez activer la localisation !',
      );

    } else {

      LocationPermission permissionStatus = await Geolocator.checkPermission();
      updateStatus(permissionStatus);

      if (permissionStatus == LocationPermission.denied) {

        // Request for permission
        permissionStatus = await Geolocator.requestPermission();
        updateStatus(permissionStatus);
        if (permissionStatus == LocationPermission.denied) {
          snackBarUtils.openSnackBarOpenSettings(
            'Veuillez autoriser la localisation afin de profiter de toutes les fonctionnalités',
          );
        }
      }

      if (permissionStatus == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        snackBarUtils.openSnackBarOpenSettings(
          'Veuillez autoriser la localisation afin de profiter de toutes les fonctionnalités',
        );
      }
    }
  }
}
