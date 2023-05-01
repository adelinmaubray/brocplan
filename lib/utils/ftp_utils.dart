import 'dart:io';

import 'package:brocplan_flutter/utils/connectivity_utils.dart';
import 'package:brocplan_flutter/utils/snackbar_utils.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:ftpconnect/ftpconnect.dart';

import '../constants/ftp.dart';
import '../layer/layer.dart';
import 'layer_utils.dart';

class FtpUtils {
  static Future<Map<String, Layer>> downloadKmzFileFromServer(
    Map<String, Layer> existingLayers,
    String localPath,
    List<String> assetsKmzFilesName,
    SnackBarUtils snackBarUtils,
  ) async {
    final Map<String, Layer> ret = {};

    // Check the internet connexion. If so, download the KMZ file
    if (await ConnectivityUtil.checkConnectivity(snackBarUtils)) {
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

    snackBarUtils.openSimpleSnackBar(translate('map.poi-updated'));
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
