import 'dart:convert';
import 'dart:io';

import 'package:brocplan_flutter/layer/utils/layer_utils.dart';
import 'package:brocplan_flutter/utils/file_utils.dart';
import 'package:brocplan_flutter/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_archive/flutter_archive.dart';
import 'package:ftpconnect/ftpconnect.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:xml/xml.dart';

import '../constants/ftp.dart';
import '../layer/layer.dart';

class MapWidget extends StatefulWidget {
  final MapType mapType;
  final Set<Marker> customMarkers;

  MapWidget({Key? key, required this.mapType, required this.customMarkers})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _MapState();
}

class _MapState extends State<MapWidget> {
  PermissionStatus _locationPermissionStatus = PermissionStatus.denied;

  late GoogleMapController mapController;
  late SnackBarUtils snackBarUtils;
  late Set<Marker> markers = {};
  late Map<String, Layer> layers = {};
  late String mapStyle;

  @override
  void initState() {
    super.initState();
    getKmzFiles();
    setMapStyle();
  }

  getKmzFiles() async {
    // Get the file name in the assets
    final Map<String, dynamic> manifestMap =
        jsonDecode(await rootBundle.loadString('AssetManifest.json'));

    // Get only kmz layer files
    final List<String> assetsKmzFilesName = manifestMap.keys
        .where((String key) => key.contains('layer_'))
        .where((String key) => key.endsWith('.kmz'))
        .map((filePath) => filePath.split('/').last)
        .toList();

    // Establish connection to FTP
    final FTPConnect ftpClient = FTPConnect(
      BrocplanFtp.server,
      user: BrocplanFtp.user,
      pass: BrocplanFtp.password,
    );

    // Local path of application storage
    final String localPath = await FileUtils.appLocalPath();

    await ftpClient.connect();
    await ftpClient.downloadDirectory('/', Directory(localPath));

    final Set<Marker> markersFromServer = {};

    for (String layerFileName in assetsKmzFilesName) {
      final File kmzFile = File("$localPath/$layerFileName");

      // Unzip the KMZ file
      final String layerName = layerFileName.split('.').first;
      final Directory kmlDirectory = Directory("$localPath/$layerName");

      await ZipFile.extractToDirectory(
        zipFile: kmzFile,
        destinationDir: kmlDirectory,
      );

      // Get the KML file
      final String kmlDirectoryPath = kmlDirectory.path;
      final File kmlFile = File('$kmlDirectoryPath/doc.kml');
      final XmlDocument kmlDocument =
          XmlDocument.parse(kmlFile.readAsStringSync());

      final Layer layer = LayerUtils.kmlToLayer(kmlDocument, kmlDirectoryPath);
      layers[layerName] = layer;
      markersFromServer.addAll(await LayerUtils.layerToMarkers(layer));
    }

    await ftpClient.disconnect();
    setState(() {
      markers = markersFromServer;
    });
  }

  setMapStyle() async {
    mapStyle = await rootBundle.loadString('assets/layers/map_style.txt');
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    mapController.setMapStyle(mapStyle);
  }

  @override
  Widget build(BuildContext context) {
    print('map built');
    snackBarUtils = SnackBarUtils(context);
    _askForLocationPermission();

    return GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: const CameraPosition(
        target: LatLng(50.551200, 3.499936),
        zoom: 15.0,
      ),
      mapType: widget.mapType,
      markers: markers,
      myLocationEnabled: _locationPermissionStatus.isGranted,
      myLocationButtonEnabled: _locationPermissionStatus.isGranted,
      mapToolbarEnabled: false,
    );
  }

  void _askForLocationPermission() async {
    if (await Permission.locationWhenInUse.serviceStatus.isEnabled) {
      var status = await Permission.location.status;
      _updateStatus(status);

      if (status.isGranted) {
        // Location is granted, nothing to do
      } else if (status.isDenied) {
        // Request for permission
        var locationStatus = await Permission.locationWhenInUse.request();

        // The permission has been granted
        if (locationStatus.isGranted) {
          _updateStatus(locationStatus);
        } else {
          // The permission has not been granted)
          snackBarUtils.openSnackBarOpenSettings(
            'Veuillez autoriser la localisation afin de profiter de toutes les fonctionnalités',
          );
        }
      }
    } else {
      // Location disable on the device
      snackBarUtils.openLongSnackBar(
        'Veuillez activer la localisation !',
      );
    }
  }

  void _updateStatus(PermissionStatus status) {
    if (status != _locationPermissionStatus) {
      setState(() {
        _locationPermissionStatus = status;
      });
    }
  }
}
