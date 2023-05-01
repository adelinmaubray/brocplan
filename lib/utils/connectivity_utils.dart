import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_translate/flutter_translate.dart';

import 'snackbar_utils.dart';

class ConnectivityUtil {
  static Future<bool> checkConnectivity(SnackBarUtils snackBarUtils) async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile
        || connectivityResult == ConnectivityResult.wifi) {
      return true;
    } else {
      snackBarUtils.openSimpleSnackBar(translate('internet.connection'));
      return false;
    }
  }
}
