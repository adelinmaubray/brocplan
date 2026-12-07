import 'package:brocplan/config/backend_config.dart';
import 'package:brocplan/constants/colors.dart';
import 'package:brocplan/l10n/intl.dart';
import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/personal_marker.dart';
import 'package:brocplan/utils/http_utils.dart';
import 'package:brocplan/widgets/subwidgets/marker_popup.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/brocplan_icon.dart';
import '../models/map_type.dart';
import '../models/markable.dart';
import '../utils/colors.utils.dart';
import '../utils/location_utils.dart';
import '../utils/osrm_utils.dart';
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
  // zoom used when centering on a marker / my location
  static const _markerZoom = 19.0;

  // map controller
  final _mapController = MapController();
  final _popupController = PopupController();
  final _initialCenter = LatLng(50.55082, 3.503725);

  // display buttons on map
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

  // increments on every routing request so that a slow, stale response
  // cannot overwrite the route of the marker tapped last
  int _routeRequestId = 0;

  // tile failures are reported once per session
  bool _tileErrorReported = false;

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
    final canZoomIn = _currentZoom < mapType.maxZoom;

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
            // Recreate the layer when the map type changes: tileDimension and
            // zoomOffset change with it, and reusing the same layer state left
            // the map gray until the camera was moved.
            key: ValueKey(mapType),
            urlTemplate: getTilesUrlTemplate(mapType),
            userAgentPackageName: 'be.ami.maubray.brocantedumarais',
            tileDimension: getTileDimension(mapType),
            zoomOffset: getZoomOffset(mapType),
            maxNativeZoom: getMaxNativeZoom(mapType),
            tileProvider: NetworkTileProvider(
              cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(),
            ),
            errorTileCallback: _handleTileError,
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
                  FloatingActionButton(
                          backgroundColor: BrocplanColor.light,
                    onPressed: canZoomIn
                        ? () {
                            _currentZoom += 1;
                            _mapController.move(_currentCenter, _currentZoom);
                          }
                        : null,
                    child: Icon(
                      Icons.add,
                      color: canZoomIn ? BrocplanColor.primary : Colors.grey,
                    ),
                  ),
                  FloatingActionButton(
                          backgroundColor: BrocplanColor.light,
                    onPressed: _displayZoomOutButton
                        ? () {
                            _currentZoom -= 1;
                            _mapController.move(_currentCenter, _currentZoom);
                          }
                        : null,
                    child: Icon(
                      Icons.remove,
                      color: _displayZoomOutButton
                          ? BrocplanColor.primary
                          : Colors.grey,
                    ),
                  ),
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

  void _handleMarkerTap(
    PopupSpec popupSpec,
    PopupState popupState,
    PopupController popupController,
  ) {
    HapticFeedback.lightImpact();

    setState(() {
      routeDistance = null;
    });
    _getRouteFromOSRM(popupSpec.markerPoint);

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
      _displayZoomOutButton = _currentZoom != _minZoom;
    });
  }

  Future<void> _getRouteFromOSRM(LatLng destination) async {
    final requestId = ++_routeRequestId;

    if (!await HttpUtils.connectivityCheck()) {
      if (!mounted) return;
      snackBarUtils.openSnackBar(
        AppLocalizations.of(context)?.internet_connection,
      );
      return;
    }

    if (!mounted) return;
    if (!await LocationUtils.askForLocationPermission(context)) {
      return;
    }

    final currentLocation = await Geolocator.getCurrentPosition();
    final from = LatLng(currentLocation.latitude, currentLocation.longitude);

    OsrmRoute? route;
    try {
      final response = await HttpUtils.client
          .get(BackendConfig.osrmRouteUrl(from, destination))
          .timeout(BackendConfig.routingTimeout);
      if (response.statusCode == 200) {
        route = parseOsrmRoute(response.body);
      }
    } catch (e) {
      debugPrint('OSRM request failed: $e');
    }

    // another marker was tapped in the meantime: this result is obsolete
    if (!mounted || requestId != _routeRequestId) return;

    if (route == null) {
      snackBarUtils.openSnackBar(
        AppLocalizations.of(context)?.route_unavailable,
        duration: 3,
      );
      return;
    }

    setState(() {
      routePoints = route!.points;
      routeDistance = route.distance;
    });
  }

  void _handleTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (_tileErrorReported || !mounted) return;
    _tileErrorReported = true;
    snackBarUtils.openSnackBar(AppLocalizations.of(context)?.tiles_unavailable);
  }
}
