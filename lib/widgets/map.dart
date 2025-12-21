import 'dart:convert';
import 'dart:io';

import 'package:brocplan/l10n/app_localizations.dart';
import 'package:brocplan/models/brocplan_icon.dart';
import 'package:brocplan/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../constants/colors.dart';
import '../layer/layer.dart';
import '../layer/placemark.dart';
import '../utils/file_utils.dart';
import '../utils/ftp_utils.dart';
import '../utils/layer_utils.dart';
import '../utils/location_utils.dart';
import '../utils/marker_utils.dart';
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
  late GoogleMapController mapController;
  MapType mapType = MapType.normal;
  Map<String, Layer> layers = {};
  List<Marker> personalMarkers = [];
  Set<Marker> markers = {};
  List<LatLng> polylines = [];
  TextEditingController personalMarkerController = TextEditingController();

  // SharedPreferences
  late SharedPreferences sharedPreferences;
  final String sharedPreferenceMarkersKey = 'personal_markers';

  // Utils
  late SnackBarUtils snackBarUtils;

  @override
  Widget build(BuildContext context) {
    snackBarUtils = SnackBarUtils(context);
    LocationUtils.askForLocationPermission(
        snackBarUtils, updateLocationStatus, context);

    final categories = widget.categories;

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return ListTile(
          leading: BrocplanIcon(category.icon),
          title: Text(category.title?.en ?? ""),
          subtitle: Text('ID: ${category.id}'),
        );
      },
    );
  }

  void onMapCreated(GoogleMapController controller) async {
    // final mapStyle = await rootBundle.loadString('assets/map/map_style.txt');
    // mapController = controller;
    // mapController.setMapStyle(mapStyle);
  }

/*
 * Getters
 */
  void getKmzFiles() async {
    // Get the previously saved markers
    sharedPreferences = await SharedPreferences.getInstance();
    // final retrievedMarkers =
    //     sharedPreferences.getStringList(sharedPreferenceMarkersKey);
    // if (retrievedMarkers != null) {
    //   personalMarkers = retrievedMarkers
    //       .map((marker) =>
    //           MarkerUtils.fromJson(jsonDecode(marker), getPolylines))
    //       .toList();
    // }

    // Get the name of the KMZ layer files
    final List<String> assetsKmzFilesName = await FileUtils.getLayerNames();

    // Local path of application storage
    final String localPath = await FileUtils.appLocalPath();

    // For each layer...
    for (String layerFileName in assetsKmzFilesName) {
      final layerName = layerFileName.split('.').first;
      final File kmzFile = File("$localPath/$layerFileName");

      // Check if KMZ file already exists
      // If not, copy from assets
      if (!kmzFile.existsSync()) {
        // final ByteData kmzFileFromAsset =
        //     await rootBundle.load('assets/layers/$layerFileName');
        //
        // await kmzFile.writeAsBytes(
        //   kmzFileFromAsset.buffer.asUint8List(
        //     kmzFileFromAsset.offsetInBytes,
        //     kmzFileFromAsset.lengthInBytes,
        //   ),
        //   flush: true,
        // );
      }

      // Compute the layers
      layers[layerName] = await LayerUtils.extractOneLayerFromKmzFile(
        localPath,
        layerName,
        kmzFile,
      );
    }
    // end for each layer...

    setMarkers();

    // Download the KMZ from the server to update the existing ones
    final updatedLayers = await FtpUtils.downloadKmzFileFromServer(
      layers,
      localPath,
      assetsKmzFilesName,
      snackBarUtils,
    );

    if (!LayerUtils.equals(layers, updatedLayers)) {
      layers = updatedLayers;
      snackBarUtils
          .openSimpleSnackBar(AppLocalizations.of(context)!.map_poi_updated);
      setMarkers();
    }
  }

  void getPolylines(LatLng destination) async {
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
  }

/*
 * Setters
 */
  Future<void> setMarkers() async {
    final Set<Marker> newMarkers = Set.from(personalMarkers);
    for (Layer layer in layers.values) {
      newMarkers.addAll(await LayerUtils.layerToMarkers(layer, getPolylines));
    }

    widget.updateAppState(layers, mapType);

    setState(() {
      markers = newMarkers;
    });
  }

  void setMapType(BuildContext context, MapType newMapType) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);

    widget.updateAppState(layers, newMapType);

    setState(() {
      mapType = newMapType;
    });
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

    final List<PlaceMark> placeMakers = [
      ...tentsLayer.placeMarks,
      ...foodTrucksLayer.placeMarks,
    ];

    snackBarUtils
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
            itemCount: placeMakers.length,
            itemBuilder: (context, index) => ListTile(
              dense: true,
              title: Text(
                placeMakers[index].name,
                style: const TextStyle(
                  color: BrocplanColor.secondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                placeMakers[index].description,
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
    setMarkers();
  }

  void layerTap(String layerName) {
    HapticFeedback.lightImpact();
    layers[layerName]!.display = !layers[layerName]!.display;
    removePolyline();
    setMarkers();
  }

  void displayAllLayers() {
    HapticFeedback.lightImpact();
    for (Layer layer in layers.values) {
      layer.display = true;
    }
    setMarkers();
  }

  void hideAllLayers() {
    HapticFeedback.lightImpact();
    for (Layer layer in layers.values) {
      layer.display = false;
    }

    removePolyline();
    setMarkers();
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

    await setMarkers();

    final PlaceMark selectedFoodTruck = [
      ...tentsLayer.placeMarks,
      ...foodTrucksLayer.placeMarks,
    ][index];

    WidgetsBinding.instance
        .addPostFrameCallback((_) => moveCamera(selectedFoodTruck.position));
  }

  void moveCamera(LatLng newPosition) {
    Marker selectedMarker =
        markers.where((marker) => marker.position == newPosition).first;

    selectedMarker.onTap!();
    // FIXME this is not working
    // Invalid markerId, showInfoWindow called with invalid markerId
    mapController.showMarkerInfoWindow(selectedMarker.markerId);

    mapController.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: newPosition,
          zoom: 18.5,
        ),
      ),
    );
  }

  void addPersonalMarker() async {
    final currentLocation = await Geolocator.getCurrentPosition();
    final location =
        LatLng(currentLocation.latitude, currentLocation.longitude);
    personalMarkers.add(
      Marker(
        markerId: MarkerId('custom-${const Uuid().v4()}'),
        infoWindow: InfoWindow(
          title: personalMarkerController.text,
        ),
        position: location,
        icon: BitmapDescriptor.defaultMarkerWithHue(46),
        onTap: () => MarkerUtils.markerTapped(getPolylines, location),
      ),
    );

    setMarkers();

    // Save markers to SharedPreferences
    final List<String> encodedMarkers = personalMarkers
        .map((marker) => jsonEncode(MarkerUtils.toJson(marker)))
        .toList();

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
