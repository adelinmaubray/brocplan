import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/intl.dart';
import 'snackbar_utils.dart';

class LocationUtils {
  static Future<bool> askForLocationPermission(BuildContext context) async {
    final localizations = AppLocalizations.of(context);
    final snackBarUtils = SnackBarUtils(context);
    if (!await Geolocator.isLocationServiceEnabled()) {
      // Location disable on the device
      snackBarUtils.openSnackBar(localizations?.location_activate);
      return false;
    } else {
      LocationPermission permissionStatus = await Geolocator.checkPermission();
      if (permissionStatus == LocationPermission.denied) {
        // Request for permission
        permissionStatus = await Geolocator.requestPermission();
        if (permissionStatus == LocationPermission.denied) {
          snackBarUtils.openSnackBarOpenSettings(
            localizations?.location_accept_all_functionalities,
            localizations?.settings,
          );
          return false;
        }
      }

      if (permissionStatus == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        snackBarUtils.openSnackBarOpenSettings(
          localizations?.location_accept_all_functionalities,
          localizations?.settings,
        );
        return false;
      }
    }

    return true;
  }
}
