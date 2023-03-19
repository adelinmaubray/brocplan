import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class FileUtils {

  static Future<String> appLocalPath() async {
    final directory = await getApplicationDocumentsDirectory();
    if (kDebugMode) {
      for (var file in directory.listSync()) {
        file.deleteSync(recursive: true);
      }
    }
    return directory.path;
  }

}
