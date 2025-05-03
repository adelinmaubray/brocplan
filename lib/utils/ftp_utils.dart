import 'dart:io';

import 'package:flutter_translate/flutter_translate.dart';
import 'package:ftpconnect/ftpconnect.dart';
import 'package:path/path.dart';

import '../constants/ftp.dart';
import '../layer/layer.dart';
import 'connectivity_utils.dart';
import 'layer_utils.dart';
import 'snackbar_utils.dart';

class FtpUtils {
  static Future<Map<String, Layer>> downloadKmzFileFromServer(
    Map<String, Layer> existingLayers,
    String localPath,
    List<String> assetsKmzFilesName,
    SnackBarUtils snackBarUtils,
  ) async {
    // If there is no internet connection, return the existing layers
    if (!await ConnectivityUtil.checkConnectivity(snackBarUtils)) {
      return existingLayers;
    }

    // Temp directory
    final Directory tempDirectory = Directory('$localPath/temp');

    // The download is NOT successful
    if (!await FtpUtils.downloadFiles(tempDirectory, snackBarUtils)) {
      return existingLayers;
    }

    // Copy all files from temp file and delete it
    tempDirectory.listSync().forEach((file) {
      if (file is File) {
        file.copySync('$localPath/${basename(file.path)}');
      }
    });
    tempDirectory.delete(recursive: true);

    // Compute the layers
    final Map<String, Layer> ret = {};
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

  static Future<bool> downloadFiles(
    Directory destinationDirectory,
    SnackBarUtils snackBarUtils,
  ) async {
    // Create the FTP client
    final FTPConnect ftpClient = FTPConnect(BrocplanFtp.server,
        user: BrocplanFtp.user, pass: BrocplanFtp.password, timeout: 3);

    // Establish connection to FTP
    if (!await ftpClient.connect()) {
      snackBarUtils.openSimpleSnackBar(translate('ftp.connection'));
      return false;
    }

    // Set binary mode to avoid '0b 0a' sequence to appear
    await ftpClient.setTransferType(TransferType.binary);

    // Download the folder
    if (!await ftpClient.downloadDirectory(
      '/',
      destinationDirectory,
      pRetryCount: 3,
    )) {
      snackBarUtils.openSimpleSnackBar(translate('ftp.download'));
      return false;
    }

    // Disconnect the client
    if (!await ftpClient.disconnect()) {
      snackBarUtils.openSimpleSnackBar(translate('ftp.disconnection'));
      return false;
    }

    // The download is successful
    return true;
  }
}
