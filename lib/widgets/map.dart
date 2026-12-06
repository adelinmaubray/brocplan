import 'dart:convert';

import 'package:brocplan/constants/colors.dart';
import 'package:brocplan/l10n/intl.dart';
import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/personal_marker.dart';
import 'package:brocplan/utils/http_utils.dart';
import 'package:brocplan/widgets/subwidgets/marker_popup.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/brocplan_icon.dart';
import '../models/map_type.dart';
import '../models/markable.dart';
import '../utils/colors.utils.dart';
import '../utils/location_utils.dart';
import '../utils/snackbar_utils.dart';
import '../utils/tiles_utils.dart';

class MapWidget extends StatefulWidget {
  final MapType mapType;
  final List<Category> categories;
  final List<PersonalMarker> personalMarkers;

  const MapWidget({
    required Key key,
    required this.categories,
    required this.mapType,
    required this.personalMarkers,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => MapState();
}

class MapState extends State<MapWidget> {
  // initial map state
  static const _minZoom = 14.0;
  static const _markerZoom = 19.0; // zoom used when centering on a marker / my location

  // map controller
  final _mapController = MapController();
  final _popupController = PopupController();
  final _initialCenter = LatLng(50.55082, 3.503725);

  // display buttons on map
  bool _displayZoomInButton = true;
  bool _displayZoomOutButton = true;
  bool _displayNorthUpButton = false;

  // tracking map state
  late LatLng _currentCenter;
  late double _currentZoom;

  // all markers
  late List<Marker> allMarkers;

  // route feature
  List<LatLng> routePoints = [];
  num? routeDistance;

  // Utils
  late SnackBarUtils snackBarUtils;

  @override
  void initState() {
    super.initState();
    _currentCenter = _initialCenter;
    _currentZoom = _minZoom;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        snackBarUtils = SnackBarUtils(context);
      }
    });
  }

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Let the new MapOptions apply before moving the camera. Recheck the zoom
    // afterward in case it changed while the callback was waiting.
    if (oldWidget.mapType != widget.mapType &&
        _currentZoom > widget.mapType.maxZoom) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _currentZoom > widget.mapType.maxZoom) {
          _mapController.move(_currentCenter, widget.mapType.maxZoom);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapType = widget.mapType;
    final categories = widget.categories;
    final personalMarkers = widget.personalMarkers;

    final pois = categories
        .expand((category) => category.pointsOfInterests)
        .toList();
    final markers = _computeMarkers(categories);

    return PopupScope(
      popupController: _popupController,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialCenter,
          initialZoom: _minZoom,
          minZoom: _minZoom,
          maxZoom: mapType.maxZoom,
          onTap: (_, _) => _popupController.hideAllPopups(),
          onPositionChanged: _handlePositionChanged,
        ),
        children: [
          TileLayer(
            urlTemplate: getTilesUrlTemplate(mapType),
            tileDimension: getTileDimension(mapType),
            zoomOffset: getZoomOffset(mapType),
            maxNativeZoom: getMaxNativeZoom(mapType),
            tileProvider: NetworkTileProvider(
              cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(),
            ),
          ),
          if (routePoints.isNotEmpty)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: routePoints,
                  color: BrocplanColor.primaryDark,
                  strokeWidth: 4,
                ),
              ],
            ),
          CurrentLocationLayer(
            // Workaround for flutter_map_location_marker 10.4.0: the layer
            // stores the transient PermissionRequestingException and never
            // clears it once positions arrive, so after granting the
            // permission on first launch the marker stays hidden behind the
            // "Location Access Permission Requesting" debug text until the app
            // restarts. Treat that status as handled so it is never stored.
            errorHandler: (exception) =>
                exception is PermissionRequestingException ? null : exception,
            style: LocationMarkerStyle(
              marker: const DefaultLocationMarker(color: BrocplanColor.primary),
              markerSize: const Size.square(18),
              accuracyCircleColor: BrocplanColor.light.withValues(alpha: 0.15),
              headingSectorColor: BrocplanColor.primary.withValues(alpha: 0.85),
              headingSectorRadius: 50,
            ),
          ),
          PopupMarkerLayer(
            options: PopupMarkerLayerOptions(
              markerTapBehavior: MarkerTapBehavior.custom(_handleMarkerTap),
              markers: markers,
              markerCenterAnimation: const MarkerCenterAnimation(),
              popupDisplayOptions: PopupDisplayOptions(
                builder: (BuildContext context, Marker marker) {
                  final selectedPoi = pois.firstWhereOrNull(
                        (poi) => poi.id == marker.key,
                  );

                  if (selectedPoi != null) {
                    return MarkerPopup(
                      pointOfInterest: selectedPoi,
                      distance: routeDistance,
                    );
                  }

                  final selectedPersonalMarker = personalMarkers
                      .firstWhereOrNull(
                        (personalMarker) => personalMarker.id == marker.key,
                  );
                  return MarkerPopup(
                    text: selectedPersonalMarker?.title,
                    distance: routeDistance,
                  );
                },
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: EdgeInsetsGeometry.all(16.0),
              child: Column(
                spacing: 10,
                children: [
                  ?_displayZoomInButton
                      ? FloatingActionButton(
                    backgroundColor: BrocplanColor.light,
                    onPressed: () {
                      _currentZoom += 1;
                      _mapController.move(_currentCenter, _currentZoom);
                    },
                    child: const Icon(
                      Icons.add,
                      color: BrocplanColor.primary,
                    ),
                  )
                      : null,
                  ?_displayZoomOutButton
                      ? FloatingActionButton(
                    backgroundColor: BrocplanColor.light,
                    onPressed: () {
                      _currentZoom -= 1;
                      _mapController.move(_currentCenter, _currentZoom);
                    },
                    child: const Icon(
                      Icons.remove,
                      color: BrocplanColor.primary,
                    ),
                  )
                      : null,
                  ?_displayNorthUpButton
                      ? FloatingActionButton(
                    backgroundColor: BrocplanColor.light,
                    onPressed: () {
                      _mapController.rotate(0);
                      setState(() {
                        _displayNorthUpButton = false;
                      });
                    },
                    child: const Icon(
                      Icons.explore,
                      color: BrocplanColor.primary,
                    ),
                  )
                      : null,
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: FloatingActionButton(
                onPressed: () async {
                  if (await LocationUtils.askForLocationPermission(context)) {
                    final currentLocation =
                    await Geolocator.getCurrentPosition();
                    _mapController.move(
                      LatLng(
                        currentLocation.latitude,
                        currentLocation.longitude,
                      ),
                      _markerZoom,
                    );
                  }
                },
                backgroundColor: BrocplanColor.light,
                child: const Icon(
                  Icons.my_location,
                  color: BrocplanColor.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void selectMarker(Markable markable, {double zoom = _markerZoom}) {
    final selectedMarker = allMarkers
        .where((marker) => marker.key == markable.id)
        .toList();
    _mapController.move(markable.coordinates, zoom);
    _popupController.showPopupsOnlyFor(selectedMarker);
    _getRouteFromOSRM(selectedMarker[0].point);
  }

  void unselectMarker() {
    _popupController.hideAllPopups();
  }

  void clearRoute() {
    setState(() {
      routePoints = [];
      routeDistance = null;
    });
  }

  List<Marker> _computeMarkers(List<Category> categories) {
    allMarkers = [];
    for (var category in categories) {
      for (var poi in category.pointsOfInterests) {
        allMarkers.add(
          Marker(
            key: poi.id,
            point: poi.coordinates,
            width: 20,
            height: 20,
            rotate: true,
            child: Container(
              decoration: BoxDecoration(
                color: HexColor.fromHex(poi.color ?? category.color),
                shape: BoxShape.circle,
                border: BoxBorder.all(color: Colors.white, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey,
                    offset: const Offset(0, 1.5),
                  ), //BoxShadow
                ],
              ),
              child: BrocplanIcon(poi.icon, color: Colors.white, size: 13),
            ),
          ),
        );
      }
    }

    for (var personalMarker in widget.personalMarkers) {
      allMarkers.add(
        Marker(
          key: personalMarker.id,
          point: personalMarker.coordinates,
          width: 20,
          height: 20,
          rotate: true,
          child: const Icon(
            Icons.location_pin,
            color: BrocplanColor.primaryDark,
          ),
        ),
      );
    }

    return allMarkers;
  }

  void _handleMarkerTap(PopupSpec popupSpec,
      PopupState popupState,
      PopupController popupController,) {
    HapticFeedback.lightImpact();

    _getRouteFromOSRM(popupSpec.markerPoint);
    setState(() {
      routeDistance = null;
    });

    // This is the default behavior
    // found on https://github.com/rorystephenson/flutter_map_marker_popup/blob/8ebd7a9751a3b840c417d77377f84924eef968e8/lib/src/marker_tap_behavior.dart#L13
    if (popupState.selectedPopupSpecs.contains(popupSpec)) {
      popupController.hideAllPopups();
    } else {
      popupController.showPopupsOnlyForSpecs([popupSpec]);
    }
  }

  void _handlePositionChanged(MapCamera camera, _) {
    _currentZoom = camera.zoom;
    _currentCenter = camera.center;

    setState(() {
      _displayNorthUpButton = camera.rotation != 0;
      _displayZoomInButton = _currentZoom < widget.mapType.maxZoom;
      _displayZoomOutButton = _currentZoom != _minZoom;
    });
  }

  Future<void> _getRouteFromOSRM(LatLng destination) async {
    if (!await HttpUtils.checkConnectivity()) {
      snackBarUtils.openSnackBar(
        AppLocalizations
            .of(context)
            ?.internet_connection,
      );
      return;
    }

    if (!await LocationUtils.askForLocationPermission(context)) {
      return;
    }

    final currentLocation = await Geolocator.getCurrentPosition();

    // OSRM public API endpoint
    final String baseUrl =
        'https://event.is-very-good.org/brocvation/osrm/route/v1/';
    // final String baseUrl = 'https://routing.openstreetmap.de/routed-foot/route/v1';
    // final String baseUrl = 'https://router.project-osrm.org/route/v1';
    final String profile = 'foot';

    // Format coordinates (note: longitude,latitude order)
    final String coordinates =
        '${currentLocation.longitude},${currentLocation.latitude};${destination
        .longitude},${destination.latitude}';

    // API options
    final String options = 'overview=full&geometries=geojson';

    // Request URL
    final String url = '$baseUrl/$profile/$coordinates?$options';

    try {
      // API request
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['code'] == 'Ok') {
          // Extract points from GeoJSON
          final route = data['routes'][0];
          final geometry = route['geometry'];
          final coordinates = geometry['coordinates'] as List;

          // Extract route information
          final distance = route['distance'] as num;

          // Convert to LatLng list (note: GeoJSON uses [lng, lat] format)
          List<LatLng> points = coordinates.map((coord) {
            return LatLng(coord[1] as double, coord[0] as double);
          }).toList();

          setState(() {
            routePoints = points;
            routeDistance = distance;
          });
        } else {
          throw Exception('Route calculation error: ${data['message']}');
        }
      } else {
        throw Exception('API response error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('OSRM API error: $e');
    }
  }
}
