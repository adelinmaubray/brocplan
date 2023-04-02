import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../constants/colors.dart';
import '../utils/location_utils.dart';
import '../utils/snackbar_utils.dart';

class MapWidget extends StatefulWidget {
  final MapType mapType;
  final Set<Marker> markers;
  final List<LatLng> polylines;

  const MapWidget({
    Key? key,
    required this.mapType,
    required this.markers,
    required this.polylines,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _MapState();
}

class _MapState extends State<MapWidget> {
  LocationPermission locationPermissionStatus = LocationPermission.denied;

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
    snackBarUtils = SnackBarUtils(context);
    LocationUtils.askForLocationPermission(snackBarUtils, updateStatus);

    return GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: const CameraPosition(
        target: LatLng(50.551200, 3.499936),
        zoom: 15.0,
      ),
      mapType: widget.mapType,
      myLocationEnabled:
          locationPermissionStatus == LocationPermission.whileInUse,
      myLocationButtonEnabled:
          locationPermissionStatus == LocationPermission.whileInUse,
      mapToolbarEnabled: false,
      polylines: {
        Polyline(
          polylineId: const PolylineId('routeTo'),
          points: widget.polylines,
          color: BrocplanColor.primaryDark,
          width: 5,
        ),
      },
      markers: widget.markers,
    );
  }

  void updateStatus(LocationPermission status) {
    if (status != locationPermissionStatus) {
      setState(() {
        locationPermissionStatus = status;
      });
    }
  }
}
