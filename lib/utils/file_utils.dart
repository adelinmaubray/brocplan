import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class FileUtils {
  static Future<List<String>> getLayerNames() async {
    // Get the file name in the assets
    final Map<String, dynamic> manifestMap =
        jsonDecode(await rootBundle.loadString('AssetManifest.json'));

    // Get only kmz layer files
    return manifestMap.keys
        .where((String key) => key.contains('layer_'))
        .where((String key) => key.endsWith('.kmz'))
        .map((filePath) => filePath.split('/').last)
        .toList();
  }

  static Future<String> appLocalPath() async {
    return (await getApplicationSupportDirectory()).path;
  }
}
