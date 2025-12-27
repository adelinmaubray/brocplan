import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/colors.dart';
import '../l10n/intl.dart';
import '../models/layer.dart';
import '../models/map_type.dart';
import '../utils/location_utils.dart';
import '../utils/snackbar_utils.dart';

class MapWidget extends StatefulWidget {
  final List<Category> categories;
  final Function(Map<String, Layer>, MapType) updateAppState;

  const MapWidget({
    required Key key,
    required this.categories,
    required this.updateAppState,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => MapState();
}

class MapState extends State<MapWidget> {
  // Location Permission
  LocationPermission locationPermissionStatus = LocationPermission.denied;

  // Map
  late MapController mapController;

  MapType mapType = MapType.normal;
  Map<String, Layer> layers = {};
  List<dynamic> personalMarkers = [];
  Set<dynamic> markers = {};
  List<dynamic> polylines = [];
  TextEditingController personalMarkerController = TextEditingController();

  // SharedPreferences
  late SharedPreferences sharedPreferences;
  final String sharedPreferenceMarkersKey = 'personal_markers';

  // Utils
  late SnackBarUtils snackBarUtils;

  @override
  void initState() {
    super.initState();

    mapController = MapController.withPosition(
      initPosition: GeoPoint(latitude: 50.550829, longitude: 3.503725),
    );
  }

  @override
  Widget build(BuildContext context) {
    snackBarUtils = SnackBarUtils(context);
    LocationUtils.askForLocationPermission(
        snackBarUtils, updateLocationStatus, context);

    final categories = widget.categories;

    return OSMFlutter(
        controller: mapController,
        osmOption: OSMOption(
            userTrackingOption: const UserTrackingOption(
                enableTracking: true, unFollowUser: false),
            zoomOption: const ZoomOption(
                initZoom: 14, minZoomLevel: 14, maxZoomLevel: 19),
            userLocationMarker: UserLocationMaker(
              personMarker: const MarkerIcon(
                icon: Icon(Icons.location_history_rounded,
                    color: Colors.red, size: 48),
              ),
              directionArrowMarker: const MarkerIcon(
                icon: Icon(Icons.double_arrow, size: 48),
              ),
            )));
  }

/*
 * Getters
 */
  // void getPolylines(LatLng destination) async {
  // // Check for Internet connection and return if not available
  // if (!await ConnectivityUtil.checkConnectivity(snackBarUtils)) {
  //   removePolyline();
  //   return;
  // }
  //
  // // Ask for location permissions
  // await LocationUtils.askForLocationPermission(
  //   snackBarUtils,
  //   updateLocationStatus,
  // );
  //
  // // Return if the location is not accepted
  // if (locationPermissionStatus != LocationPermission.whileInUse) {
  //   removePolyline();
  //   return;
  // }
  //
  // // Get the current location
  // final currentLocation = await Geolocator.getCurrentPosition();
  // PolylinePoints polylinePoints = PolylinePoints();
  //
  // // Get the route (Google Direction API calls)
  // PolylineRequest request = PolylineRequest(
  //   origin: PointLatLng(currentLocation.latitude, currentLocation.longitude),
  //   destination: PointLatLng(destination.latitude, destination.longitude),
  //   mode: TravelMode.walking,
  // );
  //
  // PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
  //     request: request, googleApiKey: GoogleApiKey.value);
  //
  // if (result.points.isNotEmpty) {
  //   setState(() {
  //     polylines = result.points
  //         .map((point) => LatLng(point.latitude, point.longitude))
  //         .toList();
  //   });
  // }
  // }

/*
 * Setters
 */
  // Future<void> setMarkers() async {
  //   final Set<Marker> newMarkers = Set.from(personalMarkers);
  //   // for (Layer layer in layers.values) {
  //   //   newMarkers.addAll(await LayerUtils.layerToMarkers(layer, getPolylines));
  //   // }
  //
  //   widget.updateAppState(layers, mapType);
  //
  //   setState(() {
  //     markers = newMarkers;
  //   });
  // }
  //
  void setMapType(BuildContext context, MapType newMapType) {
    //   HapticFeedback.lightImpact();
    //   Navigator.pop(context);
    //
    //   widget.updateAppState(layers, newMapType);
    //
    //   setState(() {
    //     mapType = newMapType;
    //   });
  }

/*
 * Removers
 */
  void removePolyline() {
    setState(() {
      polylines = [];
    });
  }

/*
 * Actions
 */
  void displayList(BuildContext context) {
    HapticFeedback.lightImpact();
    Layer? foodTrucksLayer = layers['layer_foodtruck'];
    Layer? tentsLayer = layers['layer_chapiteaux'];
    if (foodTrucksLayer == null || tentsLayer == null) {
      return;
    }

    // final List<PlaceMark> placeMakers = [
    //   ...tentsLayer.placeMarks,
    //   ...foodTrucksLayer.placeMarks,
    // ];

    final placemarks = snackBarUtils
        .openSimpleSnackBar(AppLocalizations.of(context)!.menu_eat_click);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      // should dialog be dismissed when tapped outside
      barrierLabel: "Modal",
      // label for barrier
      pageBuilder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          backgroundColor: BrocplanColor.light,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.close,
              color: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text(
            AppLocalizations.of(context)!.menu_eat,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.black,
            statusBarIconBrightness: Brightness.light, // Android
            statusBarBrightness: Brightness.light, // iOS
          ),
        ),
        backgroundColor: BrocplanColor.light,
        body: Container(
          padding: const EdgeInsets.all(20),
          child: ListView.separated(
            separatorBuilder: (context, _) => const Divider(
              thickness: 1.5,
              height: 25,
            ),
            itemCount: 10, // FIXME
            itemBuilder: (context, index) => ListTile(
              dense: true,
              title: Text(
                'Text', // FIXME
                style: const TextStyle(
                  color: BrocplanColor.secondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Subtitle', // FIXME
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => foodTruckTapped(context, index),
            ),
          ),
        ),
      ),
    );
  }

  void addMarker(BuildContext context) async {
    HapticFeedback.lightImpact();
    Navigator.pop(context);

    await LocationUtils.askForLocationPermission(
        snackBarUtils, updateLocationStatus, context);

    if (locationPermissionStatus == LocationPermission.whileInUse) {
      showFullScreenDialog(context);
    } else {
      snackBarUtils.openSimpleSnackBar(
          AppLocalizations.of(context)!.location_accept_marker);
    }
  }

  void removeMarkers(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
    personalMarkers = [];
    sharedPreferences.remove(sharedPreferenceMarkersKey);
    // setMarkers();
  }

  void layerTap(String layerName) {
    HapticFeedback.lightImpact();
    layers[layerName]!.display = !layers[layerName]!.display;
    removePolyline();
    // setMarkers();
  }

  void displayAllLayers() {
    HapticFeedback.lightImpact();
    for (Layer layer in layers.values) {
      layer.display = true;
    }
    // setMarkers();
  }

  void hideAllLayers() {
    HapticFeedback.lightImpact();
    for (Layer layer in layers.values) {
      layer.display = false;
    }

    removePolyline();
    // setMarkers();
  }

/*
 * Subactions
 */
  void foodTruckTapped(BuildContext context, int index) async {
    Navigator.pop(context);
    Navigator.pop(context);

    Layer? foodTrucksLayer = layers['layer_foodtruck'];
    Layer? tentsLayer = layers['layer_chapiteaux'];
    if (foodTrucksLayer == null || tentsLayer == null) {
      return;
    }

    layers['layer_foodtruck']?.display = true;
    layers['layer_chapiteaux']?.display = true;

    // await setMarkers();

    // final PlaceMark selectedFoodTruck = [
    //   ...tentsLayer.placeMarks,
    //   ...foodTrucksLayer.placeMarks,
    // ][index];

    // WidgetsBinding.instance
    //     .addPostFrameCallback((_) => moveCamera(selectedFoodTruck.position));
  }

  void addPersonalMarker() async {
    final currentLocation = await Geolocator.getCurrentPosition();
    final location = Coordinates(
        latitude: currentLocation.latitude,
        longitude: currentLocation.longitude);
    // personalMarkers.add(
    //   Marker(
    //     markerId: MarkerId('custom-${const Uuid().v4()}'),
    //     infoWindow: InfoWindow(
    //       title: personalMarkerController.text,
    //     ),
    //     position: location,
    //     icon: BitmapDescriptor.defaultMarkerWithHue(46),
    //     onTap: () => MarkerUtils.markerTapped(getPolylines, location),
    //   ),
    // );

    // setMarkers();

    // Save markers to SharedPreferences
    final List<String> encodedMarkers = [];

    sharedPreferences.setStringList(
      sharedPreferenceMarkersKey,
      encodedMarkers,
    );

    personalMarkerController.text = '';
  }

  void updateLocationStatus(LocationPermission status) {
    if (status != locationPermissionStatus) {
      setState(() {
        locationPermissionStatus = status;
      });
    }
  }

  void showFullScreenDialog(BuildContext context) {
    showDialog(
      context: context,
      useSafeArea: true,
      builder: (context) => AlertDialog(
        backgroundColor: BrocplanColor.light,
        title: Text(
          AppLocalizations.of(context)!.add_marker_popup_title,
          style: const TextStyle(color: BrocplanColor.secondary),
        ),
        content: TextField(
          controller: personalMarkerController,
          autofocus: true,
          cursorColor: BrocplanColor.secondary,
          decoration: const InputDecoration(
              focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: BrocplanColor.secondary))),
        ),
        actions: [
          TextButton(
            child: Text(
              AppLocalizations.of(context)!.cancel.toUpperCase(),
              style: const TextStyle(color: BrocplanColor.secondary),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
              personalMarkerController.text = '';
            },
          ),
          TextButton(
            child: Text(
              AppLocalizations.of(context)!.ok.toUpperCase(),
              style: const TextStyle(color: BrocplanColor.secondary),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
              addPersonalMarker();
            },
          ),
        ],
      ),
    );
  }
}
