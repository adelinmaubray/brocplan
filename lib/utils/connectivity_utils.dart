import 'package:connectivity_plus/connectivity_plus.dart';

import 'snackbar_utils.dart';

class ConnectivityUtil {
  static Future<bool> checkConnectivity(
      SnackBarUtils snackBarUtils, String issueMessage) async {
    final connectivityResults = await (Connectivity().checkConnectivity());
    if (connectivityResults.contains(ConnectivityResult.mobile) ||
        connectivityResults.contains(ConnectivityResult.wifi) ||
        connectivityResults.contains(ConnectivityResult.ethernet)) {
      return true;
    } else {
      snackBarUtils.openSimpleSnackBar(issueMessage);
      return false;
    }
  }
}
