import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../constants/colors.dart';
import '../constants/ftp.dart';
import '../utils/location_utils.dart';
import '../utils/snackbar_utils.dart';

class MapWidget extends StatefulWidget {
  final MapType mapType;
  final Set<Marker> markers;

  const MapWidget({
    required Key key,
    required this.mapType,
    required this.markers,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => MapState();
}

class MapState extends State<MapWidget> {
  LocationPermission locationPermissionStatus = LocationPermission.denied;

  late GoogleMapController mapController;
  late SnackBarUtils snackBarUtils;
  late String mapStyle;


  List<LatLng> polylines = [];

  @override
  void initState() {
    super.initState();
    setMapStyle();
  }

  setMapStyle() async {
    mapStyle = await rootBundle.loadString('assets/layers/map_style.txt');
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    mapController.setMapStyle(mapStyle);
  }

  @override
  Widget build(BuildContext context) {
    snackBarUtils = SnackBarUtils(context);
    LocationUtils.askForLocationPermission(snackBarUtils, updateStatus);

    return GoogleMap(
      onMapCreated: onMapCreated,
      initialCameraPosition: const CameraPosition(
        target: LatLng(50.550829, 3.503725),
        zoom: 14.5,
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
          points: polylines,
          color: BrocplanColor.primaryDark,
          width: 5,
        ),
      },
      markers: widget.markers,
    );
  }

  void getPolylines(LatLng destination) async {
    await LocationUtils.askForLocationPermission(
      snackBarUtils,
      updateStatus,
    );

    if (locationPermissionStatus == LocationPermission.whileInUse) {
      final currentLocation = await Geolocator.getCurrentPosition();
      PolylinePoints polylinePoints = PolylinePoints();

      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        GoogleApiKey.value,
        PointLatLng(currentLocation.latitude, currentLocation.longitude),
        PointLatLng(destination.latitude, destination.longitude),
        travelMode: TravelMode.walking,
      );

      if (result.points.isNotEmpty) {
        setState(() {
          polylines = result.points
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList();
        });
      }
    }
  }

  void removePolyline() {
    setState(() {
      polylines = [];
    });
  }

  void moveCamera(LatLng newPosition) {
    Marker selectedMarker =
        widget.markers.where((marker) => marker.position == newPosition).first;

    selectedMarker.onTap!();
    mapController.showMarkerInfoWindow(selectedMarker.markerId);

    mapController.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: newPosition,
          zoom: 19,
        ),
      ),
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
