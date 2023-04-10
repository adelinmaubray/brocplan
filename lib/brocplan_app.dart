import 'dart:convert';
import 'dart:io';

import 'package:brocplan_flutter/utils/location_utils.dart';
import 'package:brocplan_flutter/utils/marker_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'constants/colors.dart';
import 'layer/layer.dart';
import 'layer/placemark.dart';
import 'utils/divider_utils.dart';
import 'utils/file_utils.dart';
import 'utils/ftp_utils.dart';
import 'utils/layer_utils.dart';
import 'utils/list_tite_utils.dart';
import 'utils/snackbar_utils.dart';
import 'widgets/contact.dart';
import 'widgets/map.dart';
import 'widgets/webview.dart';

class BrocplanApp extends StatefulWidget {
  const BrocplanApp({Key? key}) : super(key: key);

  @override
  BrocplanAppState createState() => BrocplanAppState();
}

class BrocplanAppState extends State<BrocplanApp> {
  // Widgets
  int selectedPageIndex = 0;
  String appBarTitle = 'Map';
  bool displayAppBar = true;

  // Maps
  MapType mapType = MapType.normal;
  Map<String, Layer> layers = {};
  Set<Marker> markers = {};
  List<Marker> personalMarkers = [];
  TextEditingController personalMarkerController = TextEditingController();
  LocationPermission locationPermissionStatus = LocationPermission.denied;
  late SharedPreferences sharedPreferences;
  final String sharedPreferenceMarkersKey = 'personal_markers';
  final GlobalKey<MapState> mapKey = GlobalKey();

  // Utils
  late SnackBarUtils snackBarUtils;

  @override
  void initState() {
    super.initState();
    getKmzFiles();
  }

  @override
  Widget build(BuildContext context) {
    snackBarUtils = SnackBarUtils(context);

    List<Widget> pages = <Widget>[
      MapWidget(key: mapKey, mapType: mapType, markers: markers),
      const WebviewWidget(),
      ContactWidget(),
    ];

    return Scaffold(
      appBar: displayAppBar
          ? AppBar(
              title: Text(
                appBarTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              iconTheme: const IconThemeData(color: Colors.white),
              backgroundColor: BrocplanColor.primary,
              systemOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.black,
                statusBarIconBrightness: Brightness.light, // Android
                statusBarBrightness: Brightness.light, // iOS
              ),
            )
          : null,
      body: IndexedStack(
        index: selectedPageIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.shifting,
        selectedItemColor: Theme.of(context).primaryColorDark,
        unselectedItemColor: Theme.of(context).primaryColorLight,
        showUnselectedLabels: false,
        currentIndex: selectedPageIndex,
        onTap: onBottomNavigationBarTap,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.map_rounded),
            label: 'Map',
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.web_rounded),
            label: 'Booking',
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline_rounded),
            label: 'Contact',
            backgroundColor: BrocplanColor.primary,
          ),
        ],
      ),
      drawer: selectedPageIndex != 0
          ? null
          : Drawer(
              backgroundColor: BrocplanColor.light,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(
                    height: 300.0,
                    child: DrawerHeader(
                      decoration: BoxDecoration(
                          color: BrocplanColor.light,
                          image: DecorationImage(
                            scale: 1.85,
                            image: AssetImage(
                                'assets/images/logo_yellow_transparent.png'),
                            fit: BoxFit.scaleDown,
                          )),
                      child: null,
                    ),
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Roadmap',
                    icon: Icons.map_rounded,
                    isSelected: mapType == MapType.normal,
                    onTapFunction: () => setMapType(context, MapType.normal),
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Satellite',
                    icon: Icons.satellite_rounded,
                    isSelected: mapType == MapType.satellite,
                    onTapFunction: () => setMapType(context, MapType.satellite),
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Se restaurer',
                    icon: Icons.list_rounded,
                    onTapFunction: () => displayList(context),
                  ),
                  DividerUtils.getDrawerDivider(),
                  ListTileUtils.getDrawerListTile(
                    text: 'Add a marker',
                    icon: Icons.add_location_alt_rounded,
                    onTapFunction: () => addMarker(context),
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Remove all makers',
                    icon: Icons.location_off_rounded,
                    onTapFunction: () => removeMarkers(context),
                  ),
                  DividerUtils.getDrawerDivider(),
                  ListTileUtils.getDrawerListTile(
                    text: 'Tent',
                    icon: Icons.local_drink_rounded,
                    onTapFunction: () => layerTap('layer_chapiteaux'),
                    isSelected: layers['layer_chapiteaux'] != null
                        ? layers['layer_chapiteaux']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Food Trucks',
                    icon: Icons.restaurant_rounded,
                    onTapFunction: () => layerTap('layer_foodtruck'),
                    isSelected: layers['layer_foodtruck'] != null
                        ? layers['layer_foodtruck']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Parking',
                    icon: Icons.local_parking_rounded,
                    onTapFunction: () => layerTap('layer_parking'),
                    isSelected: layers['layer_parking'] != null
                        ? layers['layer_parking']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Toilets',
                    icon: Icons.family_restroom_rounded,
                    onTapFunction: () => layerTap('layer_toilettes'),
                    isSelected: layers['layer_toilettes'] != null
                        ? layers['layer_toilettes']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Rescue Squad',
                    icon: Icons.local_hospital_rounded,
                    onTapFunction: () => layerTap('layer_secours'),
                    isSelected: layers['layer_secours'] != null
                        ? layers['layer_secours']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Info',
                    icon: Icons.info_rounded,
                    onTapFunction: () => layerTap('layer_info'),
                    isSelected: layers['layer_info'] != null
                        ? layers['layer_info']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Entries',
                    icon: Icons.exit_to_app_rounded,
                    onTapFunction: () => layerTap('layer_entrees'),
                    isSelected: layers['layer_entrees'] != null
                        ? layers['layer_entrees']!.display
                        : false,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Activities',
                    icon: Icons.smart_toy_rounded,
                    onTapFunction: () => layerTap('layer_activitees'),
                    isSelected: layers['layer_activitees'] != null
                        ? layers['layer_activitees']!.display
                        : false,
                  ),
                  DividerUtils.getDrawerDivider(),
                  ListTileUtils.getDrawerListTile(
                    text: 'Display all layers',
                    icon: Icons.layers_rounded,
                    onTapFunction: displayAllLayers,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Hide all layers',
                    icon: Icons.layers_clear_rounded,
                    onTapFunction: hideAllLayers,
                  ),
                  DividerUtils.getDrawerDivider(),
                ],
              ),
            ),
    );
  }

  void onBottomNavigationBarTap(int index) {
    HapticFeedback.vibrate();
    setState(() {
      selectedPageIndex = index;
      switch (index) {
        case 0:
          appBarTitle = 'Map';
          displayAppBar = true;
          break;
        case 1:
          displayAppBar = false;
          break;
        case 2:
          appBarTitle = 'Contact';
          displayAppBar = true;
          break;
        default:
          throw UnimplementedError('No Widget for $index');
      }
    });
  }

  getKmzFiles() async {
    // Get the previously
    sharedPreferences = await SharedPreferences.getInstance();
    final retrievedMarkers =
        sharedPreferences.getStringList(sharedPreferenceMarkersKey);
    if (retrievedMarkers != null) {
      personalMarkers = retrievedMarkers
          .map((marker) => MarkerUtils.fromJson(jsonDecode(marker)))
          .toList();
    }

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
        final ByteData kmzFileFromAsset =
            await rootBundle.load('assets/layers/$layerFileName');

        await kmzFile.writeAsBytes(kmzFileFromAsset.buffer.asUint8List(
          kmzFileFromAsset.offsetInBytes,
          kmzFileFromAsset.lengthInBytes,
        ));
      }

      // Compute the layers
      layers[layerName] = await LayerUtils.extractOneLayerFromKmzFile(
        localPath,
        layerName,
        kmzFile,
      );
    }
    setMarkers();

    // Download the KMZ from the server to update the existing ones
    layers = await FtpUtils.downloadKmzFileFromServer(
      layers,
      localPath,
      assetsKmzFilesName,
    );
    snackBarUtils.openSimpleSnackBar('Points d\'intérêt mis à jour');
    setMarkers();
  }

  setMapType(BuildContext context, MapType newMapType) {
    HapticFeedback.vibrate();
    Navigator.pop(context);
    setState(() {
      mapType = newMapType;
    });
  }

  displayList(BuildContext context) {
    Layer? foodTrucksLayer = layers['layer_foodtruck'];
    if (foodTrucksLayer == null) {
      return;
    }

    final List<PlaceMark> foodTrucks = foodTrucksLayer.placeMarks;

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
          title: const Text(
            "Se restaurer",
            style: TextStyle(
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
            itemCount: foodTrucks.length,
            itemBuilder: (context, index) => ListTile(
              dense: true,
              title: Text(
                foodTrucks[index].name,
                style: const TextStyle(
                  color: BrocplanColor.secondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                foodTrucks[index].description,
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

  addMarker(BuildContext context) async {
    HapticFeedback.vibrate();
    Navigator.pop(context);

    await LocationUtils.askForLocationPermission(
      snackBarUtils,
      updateLocationStatus,
    );

    if (locationPermissionStatus == LocationPermission.whileInUse) {
      showDialog(
        context: context,
        useSafeArea: true,
        builder: (context) => AlertDialog(
          backgroundColor: BrocplanColor.light,
          title: const Text(
            'Quel est le nom de votre pin ?',
            style: TextStyle(color: BrocplanColor.secondary),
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
              child: const Text(
                'ANNULER',
                style: TextStyle(color: BrocplanColor.secondary),
              ),
              onPressed: () {
                HapticFeedback.vibrate();
                Navigator.pop(context);
                personalMarkerController.text = '';
              },
            ),
            TextButton(
              child: const Text(
                'OK',
                style: TextStyle(color: BrocplanColor.secondary),
              ),
              onPressed: () {
                HapticFeedback.vibrate();
                Navigator.pop(context);
                addPersonalMarker();
              },
            ),
          ],
        ),
      );
    } else {
      snackBarUtils.openSimpleSnackBar(
          'Veuillez activer et accepter la localisation pour ajouter un point');
    }
  }

  removeMarkers(BuildContext context) {
    HapticFeedback.vibrate();
    Navigator.pop(context);
    personalMarkers = [];
    sharedPreferences.remove(sharedPreferenceMarkersKey);
    setMarkers();
  }

  layerTap(String layerName) {
    HapticFeedback.vibrate();
    layers[layerName]!.display = !layers[layerName]!.display;
    setMarkers();
  }

  displayAllLayers() {
    HapticFeedback.vibrate();
    for (Layer layer in layers.values) {
      layer.display = true;
    }
    setMarkers();
  }

  hideAllLayers() {
    HapticFeedback.vibrate();
    for (Layer layer in layers.values) {
      layer.display = false;
    }

    mapKey.currentState?.removePolyline();
    setMarkers();
  }

  void setMarkers() async {
    final Set<Marker> newMarkers = Set.from(personalMarkers);
    for (Layer layer in layers.values) {
      newMarkers.addAll(await LayerUtils.layerToMarkers(layer, mapKey.currentState?.getPolylines));
    }

    setState(() {
      markers = newMarkers;
    });
  }

  addPersonalMarker() async {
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
          onTap: () => MarkerUtils.markerTapped(mapKey.currentState?.getPolylines, location)),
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

  void foodTruckTapped(BuildContext context, int index) {
    HapticFeedback.vibrate();
    Navigator.pop(context);
    Navigator.pop(context);

    final PlaceMark? selectedFoodTruck =
        layers['layer_foodtruck']?.placeMarks[index];
    if (selectedFoodTruck != null) {
      mapKey.currentState?.moveCamera(selectedFoodTruck.position);
    }
  }

  void updateLocationStatus(LocationPermission status) {
    locationPermissionStatus = status;
  }
}
