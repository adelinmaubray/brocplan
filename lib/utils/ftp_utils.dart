import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ftpconnect/ftpconnect.dart';

import '../constants/ftp.dart';
import '../layer/layer.dart';
import '../layer/utils/layer_utils.dart';

class FtpUtils {
  static Future<Map<String, Layer>> downloadKmzFileFromServer(
    Map<String, Layer> existingLayers,
    String localPath,
    List<String> assetsKmzFilesName,
  ) async {

    final Map<String, Layer> ret = {};

    // Check the internet connexion. If so, download the KMZ file
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile ||
        connectivityResult == ConnectivityResult.wifi) {
      await FtpUtils.downloadFiles(localPath);
    } else {
      return existingLayers;
    }

    for (String layerFileName in assetsKmzFilesName) {
      final layerName = layerFileName.split('.').first;
      final File kmzFile = File("$localPath/$layerFileName");

      ret[layerName] = await LayerUtils.extractOneLayerFromKmzFile(
        localPath,
        layerName,
        kmzFile,
      );
    }

    return ret;
  }

  static downloadFiles(String path) async {
    // Create the FTP client
    final FTPConnect ftpClient = FTPConnect(
      BrocplanFtp.server,
      user: BrocplanFtp.user,
      pass: BrocplanFtp.password,
    );

    // Establish connection to FTP
    await ftpClient.connect();

    // Download the folder
    await ftpClient.downloadDirectory('/', Directory(path));

    // Disconnect the client
    await ftpClient.disconnect();
  }
}
