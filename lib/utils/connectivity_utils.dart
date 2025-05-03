import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_translate/flutter_translate.dart';

import 'snackbar_utils.dart';

class ConnectivityUtil {
  static Future<bool> checkConnectivity(SnackBarUtils snackBarUtils) async {
    final connectivityResults = await (Connectivity().checkConnectivity());
    if (connectivityResults.contains(ConnectivityResult.mobile) ||
        connectivityResults.contains(ConnectivityResult.wifi) ||
        connectivityResults.contains(ConnectivityResult.ethernet)) {
      return true;
    } else {
      snackBarUtils.openSimpleSnackBar(translate('internet.connection'));
      return false;
    }
  }
}
