import 'package:brocplan_flutter/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class MapWidget extends StatefulWidget {
  final MapType mapType;
  final Set<Marker> markers;

  const MapWidget({Key? key, required this.mapType, required this.markers})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _MapState();
}

class _MapState extends State<MapWidget> {
  PermissionStatus _locationPermissionStatus = PermissionStatus.denied;

  late GoogleMapController mapController;
  late SnackBarUtils snackBarUtils;
  late String mapStyle;

  @override
  void initState() {
    super.initState();
    setMapStyle();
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
      markers: widget.markers,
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
