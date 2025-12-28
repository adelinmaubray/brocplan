// import 'dart:async';
// import 'dart:math' as math;
//
// import 'package:brocplan/models/category.dart';
// import 'package:brocplan/models/coordinates.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_compass/flutter_compass.dart';
// import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../constants/colors.dart';
// import '../l10n/intl.dart';
// import '../models/layer.dart';
// import '../models/map_type.dart';
// import '../utils/location_utils.dart';
// import '../utils/snackbar_utils.dart';
//
// class MapWidget extends StatefulWidget {
//   final List<Category> categories;
//   final Function(Map<String, Layer>, MapType) updateAppState;
//
//   const MapWidget({
//     required Key key,
//     required this.categories,
//     required this.updateAppState,
//   }) : super(key: key);
//
//   @override
//   State<StatefulWidget> createState() => MapState();
// }
//
// class MapState extends State<MapWidget> {
//   // Location Permission
//   LocationPermission locationPermissionStatus = LocationPermission.denied;
//
//   // Map
//   late MapController mapController;
//
//   MapType mapType = MapType.normal;
//   Map<String, Layer> layers = {};
//   List<dynamic> personalMarkers = [];
//   Set<dynamic> markers = {};
//   List<dynamic> polylines = [];
//   TextEditingController personalMarkerController = TextEditingController();
//
//   // Manual Tracking
//   StreamSubscription<Position>? _locationSubscription;
//   StreamSubscription<CompassEvent>? _compassSubscription;
//   GeoPoint? _currentUserPosition;
//   double _heading = 0;
//   bool _isMapReady = false;
//   final String userMarkerId = "user_location_marker";
//   static final GeoPoint _startLocation =
//       GeoPoint(latitude: 50.550829, longitude: 3.503725); // Brocante location
//
//   // SharedPreferences
//   late SharedPreferences sharedPreferences;
//   final String sharedPreferenceMarkersKey = 'personal_markers';
//
//   // SharedPreferences
//
//   // Utils
//   late SnackBarUtils snackBarUtils;
//
//   @override
//   void initState() {
//     super.initState();
//
//     mapController = MapController.withPosition(
//       initPosition: _startLocation,
//     );
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       snackBarUtils =
//           SnackBarUtils(context); // Initialize here as context is stable
//       LocationUtils.askForLocationPermission(
//           snackBarUtils, updateLocationStatus, context);
//     });
//   }
//
//   @override
//   @override
//   void dispose() {
//     _locationSubscription?.cancel();
//     _compassSubscription?.cancel();
//     mapController.dispose();
//     personalMarkerController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // snackBarUtils = SnackBarUtils(context); // valid backup init
//     // LocationUtils.askForLocationPermission moved to initState
//
//     final categories = widget.categories;
//
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Hide map until it's fully ready and positioned to prevent "world view" flash
//           Opacity(
//             opacity: _isMapReady ? 1.0 : 0.0,
//             child: OSMFlutter(
//                 controller: mapController,
//                 onMapIsReady: (isReady) async {
//                   if (isReady) {
//                     await mapController.moveTo(_startLocation, animate: false);
//                     setState(() {
//                       _isMapReady = true;
//                     });
//
//                     if (locationPermissionStatus ==
//                             LocationPermission.whileInUse ||
//                         locationPermissionStatus == LocationPermission.always) {
//                       _startLocationUpdates();
//                     }
//                   }
//                 },
//                 osmOption: OSMOption(
//                     userTrackingOption: const UserTrackingOption(
//                         enableTracking: false, unFollowUser: false),
//                     zoomOption: const ZoomOption(
//                         initZoom: 14, minZoomLevel: 14, maxZoomLevel: 19),
//                     enableRotationByGesture: false)),
//           ),
//           Positioned(
//             top: MediaQuery.of(context).padding.top + 16,
//             right: 16,
//             child: Column(
//               children: [
//                 FloatingActionButton(
//                   heroTag: "zoom_in",
//                   backgroundColor: BrocplanColor.light,
//                   child: const Icon(Icons.add, color: BrocplanColor.primary),
//                   onPressed: () async {
//                     await mapController.zoomIn();
//                   },
//                 ),
//                 const SizedBox(height: 16),
//                 FloatingActionButton(
//                   heroTag: "zoom_out",
//                   backgroundColor: BrocplanColor.light,
//                   child: const Icon(Icons.remove, color: BrocplanColor.primary),
//                   onPressed: () async {
//                     await mapController.zoomOut();
//                   },
//                 ),
//               ],
//             ),
//           ),
//           if (!_isMapReady)
//             Container(
//               color: BrocplanColor.light,
//               child: const Center(
//                 child: CircularProgressIndicator(
//                   color: BrocplanColor.primary,
//                 ),
//               ),
//             ),
//         ],
//       ),
//       floatingActionButton: _isMapReady
//           ? FloatingActionButton(
//               onPressed: () async {
//                 if (_currentUserPosition != null) {
//                   await mapController.moveTo(_currentUserPosition!);
//                   await mapController.setZoom(zoomLevel: 19);
//                 }
//               },
//               backgroundColor: BrocplanColor.light,
//               child: const Icon(
//                 Icons.my_location,
//                 color: BrocplanColor.primary,
//               ),
//             )
//           : null,
//     );
//   }
//
// /*
//  * Getters
//  */
//   // void getPolylines(LatLng destination) async {
//   // // Check for Internet connection and return if not available
//   // if (!await ConnectivityUtil.checkConnectivity(snackBarUtils)) {
//   //   removePolyline();
//   //   return;
//   // }
//   //
//   // // Ask for location permissions
//   // await LocationUtils.askForLocationPermission(
//   //   snackBarUtils,
//   //   updateLocationStatus,
//   // );
//   //
//   // // Return if the location is not accepted
//   // if (locationPermissionStatus != LocationPermission.whileInUse) {
//   //   removePolyline();
//   //   return;
//   // }
//   //
//   // // Get the current location
//   // final currentLocation = await Geolocator.getCurrentPosition();
//   // PolylinePoints polylinePoints = PolylinePoints();
//   //
//   // // Get the route (Google Direction API calls)
//   // PolylineRequest request = PolylineRequest(
//   //   origin: PointLatLng(currentLocation.latitude, currentLocation.longitude),
//   //   destination: PointLatLng(destination.latitude, destination.longitude),
//   //   mode: TravelMode.walking,
//   // );
//   //
//   // PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
//   //     request: request, googleApiKey: GoogleApiKey.value);
//   //
//   // if (result.points.isNotEmpty) {
//   //   setState(() {
//   //     polylines = result.points
//   //         .map((point) => LatLng(point.latitude, point.longitude))
//   //         .toList();
//   //   });
//   // }
//   // }
//
// /*
//  * Setters
//  */
//   // Future<void> setMarkers() async {
//   //   final Set<Marker> newMarkers = Set.from(personalMarkers);
//   //   // for (Layer layer in layers.values) {
//   //   //   newMarkers.addAll(await LayerUtils.layerToMarkers(layer, getPolylines));
//   //   // }
//   //
//   //   widget.updateAppState(layers, mapType);
//   //
//   //   setState(() {
//   //     markers = newMarkers;
//   //   });
//   // }
//   //
//   void setMapType(BuildContext context, MapType newMapType) {
//     HapticFeedback.lightImpact();
//     Navigator.pop(context);
//
//     if (mapType != newMapType) {
//       widget.updateAppState(layers, newMapType);
//
//       setState(() {
//         mapType = newMapType;
//       });
//
//       if (newMapType == MapType.satellite) {
//         mapController.changeTileLayer(
//           tileLayer: CustomTile(
//             sourceName: "esri",
//             tileExtension: "",
//             urlsServers: [
//               TileURLs(
//                 url:
//                     "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
//               )
//             ],
//             tileSize: 256,
//           ),
//         );
//       } else {
//         mapController.changeTileLayer(tileLayer: null);
//       }
//     }
//   }
//
// /*
//  * Removers
//  */
//   void removePolyline() {
//     setState(() {
//       polylines = [];
//     });
//   }
//
// /*
//  * Actions
//  */
//   void displayList(BuildContext context) {
//     HapticFeedback.lightImpact();
//     Layer? foodTrucksLayer = layers['layer_foodtruck'];
//     Layer? tentsLayer = layers['layer_chapiteaux'];
//     if (foodTrucksLayer == null || tentsLayer == null) {
//       return;
//     }
//
//     // final List<PlaceMark> placeMakers = [
//     //   ...tentsLayer.placeMarks,
//     //   ...foodTrucksLayer.placeMarks,
//     // ];
//
//     final placemarks = snackBarUtils
//         .openSimpleSnackBar(AppLocalizations.of(context)!.menu_eat_click);
//
//     showGeneralDialog(
//       context: context,
//       barrierDismissible: false,
//       // should dialog be dismissed when tapped outside
//       barrierLabel: "Modal",
//       // label for barrier
//       pageBuilder: (_, __, ___) => Scaffold(
//         appBar: AppBar(
//           backgroundColor: BrocplanColor.light,
//           centerTitle: true,
//           leading: IconButton(
//             icon: const Icon(
//               Icons.close,
//               color: Colors.black,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//           title: Text(
//             AppLocalizations.of(context)!.menu_eat,
//             style: const TextStyle(
//               color: Colors.black,
//               fontSize: 25,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           systemOverlayStyle: const SystemUiOverlayStyle(
//             statusBarColor: Colors.black,
//             statusBarIconBrightness: Brightness.light, // Android
//             statusBarBrightness: Brightness.light, // iOS
//           ),
//         ),
//         backgroundColor: BrocplanColor.light,
//         body: Container(
//           padding: const EdgeInsets.all(20),
//           child: ListView.separated(
//             separatorBuilder: (context, _) => const Divider(
//               thickness: 1.5,
//               height: 25,
//             ),
//             itemCount: 10, // FIXME
//             itemBuilder: (context, index) => ListTile(
//               dense: true,
//               title: Text(
//                 'Text', // FIXME
//                 style: const TextStyle(
//                   color: BrocplanColor.secondary,
//                   fontSize: 20,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               subtitle: Text(
//                 'Subtitle', // FIXME
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               onTap: () => foodTruckTapped(context, index),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void addMarker(BuildContext context) async {
//     HapticFeedback.lightImpact();
//     Navigator.pop(context);
//
//     await LocationUtils.askForLocationPermission(
//         snackBarUtils, updateLocationStatus, context);
//
//     if (locationPermissionStatus == LocationPermission.whileInUse) {
//       showFullScreenDialog(context);
//     } else {
//       snackBarUtils.openSimpleSnackBar(
//           AppLocalizations.of(context)!.location_accept_marker);
//     }
//   }
//
//   void removeMarkers(BuildContext context) {
//     HapticFeedback.lightImpact();
//     Navigator.pop(context);
//     personalMarkers = [];
//     sharedPreferences.remove(sharedPreferenceMarkersKey);
//     // setMarkers();
//   }
//
//   void layerTap(String layerName) {
//     HapticFeedback.lightImpact();
//     layers[layerName]!.display = !layers[layerName]!.display;
//     removePolyline();
//     // setMarkers();
//   }
//
//   void displayAllLayers() {
//     HapticFeedback.lightImpact();
//     for (Layer layer in layers.values) {
//       layer.display = true;
//     }
//     // setMarkers();
//   }
//
//   void hideAllLayers() {
//     HapticFeedback.lightImpact();
//     for (Layer layer in layers.values) {
//       layer.display = false;
//     }
//
//     removePolyline();
//     // setMarkers();
//   }
//
// /*
//  * Subactions
//  */
//   void foodTruckTapped(BuildContext context, int index) async {
//     Navigator.pop(context);
//     Navigator.pop(context);
//
//     Layer? foodTrucksLayer = layers['layer_foodtruck'];
//     Layer? tentsLayer = layers['layer_chapiteaux'];
//     if (foodTrucksLayer == null || tentsLayer == null) {
//       return;
//     }
//
//     layers['layer_foodtruck']?.display = true;
//     layers['layer_chapiteaux']?.display = true;
//
//     // await setMarkers();
//
//     // final PlaceMark selectedFoodTruck = [
//     //   ...tentsLayer.placeMarks,
//     //   ...foodTrucksLayer.placeMarks,
//     // ][index];
//
//     // WidgetsBinding.instance
//     //     .addPostFrameCallback((_) => moveCamera(selectedFoodTruck.position));
//   }
//
//   void addPersonalMarker() async {
//     final currentLocation = await Geolocator.getCurrentPosition();
//     final location = Coordinates(
//         latitude: currentLocation.latitude,
//         longitude: currentLocation.longitude);
//     // personalMarkers.add(
//     //   Marker(
//     //     markerId: MarkerId('custom-${const Uuid().v4()}'),
//     //     infoWindow: InfoWindow(
//     //       title: personalMarkerController.text,
//     //     ),
//     //     position: location,
//     //     icon: BitmapDescriptor.defaultMarkerWithHue(46),
//     //     onTap: () => MarkerUtils.markerTapped(getPolylines, location),
//     //   ),
//     // );
//
//     // setMarkers();
//
//     // Save markers to SharedPreferences
//     final List<String> encodedMarkers = [];
//
//     sharedPreferences.setStringList(
//       sharedPreferenceMarkersKey,
//       encodedMarkers,
//     );
//
//     personalMarkerController.text = '';
//   }
//
//   void updateLocationStatus(LocationPermission status) {
//     if (status != locationPermissionStatus) {
//       setState(() {
//         locationPermissionStatus = status;
//         if ((status == LocationPermission.whileInUse ||
//                 status == LocationPermission.always) &&
//             _isMapReady) {
//           _startLocationUpdates();
//         }
//       });
//     }
//   }
//
//   void _startLocationUpdates() async {
//     // Cancel existing subscription if any
//     await _locationSubscription?.cancel();
//
//     const locationSettings = LocationSettings(
//       accuracy: LocationAccuracy.bestForNavigation,
//       distanceFilter: 0,
//       timeLimit: Duration(seconds: 10), // Optional timeout
//     );
//
//     // Initial position to show something immediately
//     try {
//       Position position = await Geolocator.getCurrentPosition(
//           locationSettings: locationSettings);
//       _updateUserMarker(position);
//     } catch (e) {
//       debugPrint("Error getting initial position: $e");
//     }
//
//     // High frequency stream
//     _locationSubscription =
//         Geolocator.getPositionStream(locationSettings: locationSettings)
//             .listen((Position position) {
//       _updateUserMarker(position);
//     });
//
//     // Compass stream
//     _compassSubscription = FlutterCompass.events?.listen((CompassEvent event) {
//       final double? direction = event.heading;
//
//       if (direction != null) {
//         if ((direction - _heading).abs() > 0.1) {
//           _heading = direction;
//           // print(direction);
//           // Only update marker if we have a position
//           if (_currentUserPosition != null) {
//             _redrawMarker();
//           }
//         }
//       }
//     });
//   }
//
//   // Marker Rendering State
//   // Marker Rendering State
//   GeoPoint? _lastUserMarkerPosition;
//   bool _isReplacingMarker = false; // Lock for Add/Remove
//
//   // 1. Position Updates (Low Frequency, Critical, Needs Clean Add/Remove)
//   void _updateUserMarker(Position position) async {
//     // If we are already replacing the marker, we might want to queue or just drop?
//     // Given GPS is 1Hz, collision is rare. Let's wait if locked.
//     while (_isReplacingMarker && mounted) {
//       await Future.delayed(const Duration(milliseconds: 50));
//     }
//     if (!mounted) return;
//
//     _isReplacingMarker = true;
//
//     try {
//       final newGeoPoint =
//           GeoPoint(latitude: position.latitude, longitude: position.longitude);
//
//       // Only perform expensive operation if position actually changed
//       if (_currentUserPosition == null ||
//           _currentUserPosition!.latitude != newGeoPoint.latitude ||
//           _currentUserPosition!.longitude != newGeoPoint.longitude) {
//         if (_lastUserMarkerPosition != null) {
//           // Update existing marker in-place to prevent flickering (magic apparition)
//           await mapController.changeLocationMarker(
//             oldLocation: _lastUserMarkerPosition!,
//             newLocation: newGeoPoint,
//             markerIcon: MarkerIcon(
//               iconWidget: _buildUserMarkerWidget(),
//             ),
//           );
//         } else {
//           // First time add
//           await mapController.addMarker(
//             newGeoPoint,
//             markerIcon: MarkerIcon(
//               iconWidget: _buildUserMarkerWidget(),
//             ),
//           );
//         }
//
//         _currentUserPosition = newGeoPoint;
//         _lastUserMarkerPosition = newGeoPoint;
//       }
//     } catch (e) {
//       debugPrint("Error updating user marker position: $e");
//     } finally {
//       _isReplacingMarker = false;
//     }
//   }
//
//   // 2. Compass Updates (High Frequency, Needs Fluidity)
//   void _redrawMarker() {
//     // If we are currently replacing the marker (Add/Remove), do NOT try to update icon
//     // as the marker reference might be invalid or being removed.
//     if (_isReplacingMarker || _lastUserMarkerPosition == null) return;
//
//     _fireIconUpdate();
//   }
//
//   void _fireIconUpdate() async {
//     try {
//       // Fire and forget (don't strictly await in a loop)
//       // But we await here to catch errors, just don't block the next call from entering.
//       await mapController.setMarkerIcon(
//         _lastUserMarkerPosition!,
//         MarkerIcon(
//           iconWidget: _buildUserMarkerWidget(),
//         ),
//       );
//     } catch (e) {
//       // Ignore errors possibly due to race with remove
//     }
//   }
//
//   Widget _buildUserMarkerWidget() {
//     return SizedBox(
//       width: 120,
//       height: 120,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           // Arrow (Beam)
//           // Since rotation is blocked, Screen Heading = True Compass Heading
//           Transform.rotate(
//             angle: (_heading * math.pi) / 180,
//             child: CustomPaint(
//               painter: BeamPainter(
//                 color: BrocplanColor.primary,
//               ),
//               size: const Size(100, 100),
//             ),
//           ),
//           // White Border + Dot
//           Container(
//             width: 36,
//             height: 36,
//             decoration: BoxDecoration(
//               color: BrocplanColor.primary,
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 3),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.2),
//                   blurRadius: 4,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void showFullScreenDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       useSafeArea: true,
//       builder: (context) => AlertDialog(
//         backgroundColor: BrocplanColor.light,
//         title: Text(
//           AppLocalizations.of(context)!.add_marker_popup_title,
//           style: const TextStyle(color: BrocplanColor.secondary),
//         ),
//         content: TextField(
//           controller: personalMarkerController,
//           autofocus: true,
//           cursorColor: BrocplanColor.secondary,
//           decoration: const InputDecoration(
//               focusedBorder: UnderlineInputBorder(
//                   borderSide: BorderSide(color: BrocplanColor.secondary))),
//         ),
//         actions: [
//           TextButton(
//             child: Text(
//               AppLocalizations.of(context)!.cancel.toUpperCase(),
//               style: const TextStyle(color: BrocplanColor.secondary),
//             ),
//             onPressed: () {
//               HapticFeedback.lightImpact();
//               Navigator.pop(context);
//               personalMarkerController.text = '';
//             },
//           ),
//           TextButton(
//             child: Text(
//               AppLocalizations.of(context)!.ok.toUpperCase(),
//               style: const TextStyle(color: BrocplanColor.secondary),
//             ),
//             onPressed: () {
//               HapticFeedback.lightImpact();
//               Navigator.pop(context);
//               addPersonalMarker();
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }
//
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

class BeamPainter extends CustomPainter {
  final Color color;

  BeamPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final Path path = Path();
    final double radius = 40;
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    // Angle of the beam wedge (e.g. 70 degrees)
    final double angle = 70 * (math.pi / 180);

    // Draw arc centered at (centerX, centerY)
    // Pointing UP means centered at -PI/2
    path.moveTo(centerX, centerY);
    path.arcTo(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      -math.pi / 2 - (angle / 2),
      angle,
      false,
    );
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
