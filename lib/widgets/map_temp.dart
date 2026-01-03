import 'package:brocplan/constants/colors.dart';
import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/widgets/subwidgets/marker_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_map_marker_popup/flutter_map_marker_popup.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/brocplan_icon.dart';
import '../models/map_type.dart';
import '../utils/colors.utils.dart';
import '../utils/tiles_utils.dart';

class MapWidget extends StatefulWidget {
  final List<Category> categories;

  const MapWidget({required Key key, required this.categories})
    : super(key: key);

  @override
  State<StatefulWidget> createState() => MapState();
}

class MapState extends State<MapWidget> {
  // map type defined in the drawer
  MapType mapType = MapType.normal;

  // initial map state
  final _initialZoom = 13.0;
  final _maxZoom = 19.0;
  final _minZoom = 14.0;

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

  @override
  void initState() {
    super.initState();
    _currentCenter = _initialCenter;
    _currentZoom = _initialZoom;
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories;
    final List<PointOfInterest> pois = categories
        .expand<PointOfInterest>((category) => category.pointsOfInterests ?? [])
        .toList();
    final markers = _computeMarkers(categories);

    return PopupScope(
      popupController: _popupController,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialCenter,
          initialZoom: _initialZoom,
          minZoom: _minZoom,
          maxZoom: _maxZoom,
          onTap: (_, _) => _popupController.hideAllPopups(),
          onPositionChanged: _handlePositionChanged,
        ),
        children: [
          TileLayer(
            urlTemplate: getTilesUrlTemplate(mapType),
            tileProvider: NetworkTileProvider(
              cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(),
            ),
          ),
          CurrentLocationLayer(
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
              markers: markers,
              markerCenterAnimation: const MarkerCenterAnimation(),
              popupDisplayOptions: PopupDisplayOptions(
                builder: (BuildContext context, Marker marker) {
                  final selectedPoi = pois.firstWhere(
                    (poi) => poi.id == marker.key,
                  );
                  return MarkerPopup(selectedPoi);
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
                  LocationPermission permissionStatus =
                      await Geolocator.checkPermission(); // TODO probably better to do
                  if ([
                    LocationPermission.always,
                    LocationPermission.whileInUse,
                  ].contains(permissionStatus)) {
                    final currentLocation =
                        await Geolocator.getCurrentPosition();
                    _mapController.move(
                      LatLng(
                        currentLocation.latitude,
                        currentLocation.longitude,
                      ),
                      19,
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

  void setMapType(BuildContext context, MapType newMapType) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);

    setState(() {
      mapType = newMapType;
    });
  }

  void displayList(BuildContext context) {
    HapticFeedback.lightImpact();
  }

  void layerTap(String layerName) {
    HapticFeedback.lightImpact();
  }

  void addMarker(BuildContext context) async {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
  }

  void removeMarkers(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
  }

  void displayAllLayers() {
    HapticFeedback.lightImpact();
  }

  void hideAllLayers() {
    HapticFeedback.lightImpact();
  }

  List<Marker> _computeMarkers(List<Category> categories) {
    final List<Marker> markers = [];

    for (var category in categories) {
      category.pointsOfInterests?.forEach((poi) {
        markers.add(
          Marker(
            key: poi.id,
            point: poi.coordinates!,
            width: 16,
            height: 16,
            rotate: true,
            child: Container(
              decoration: BoxDecoration(
                color: HexColor.fromHex(poi.color ?? category.color!),
                shape: BoxShape.circle,
                border: BoxBorder.all(color: Colors.white, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey,
                    offset: const Offset(0, 1.5),
                  ), //BoxShadow
                ],
              ),
              child: BrocplanIcon(poi.icon, color: Colors.white, size: 10),
            ),
          ),
        );
      });
    }

    return markers;
  }

  void _handlePositionChanged(MapCamera camera, _) {
    _currentZoom = camera.zoom;
    _currentCenter = camera.center;

    setState(() {
      _displayNorthUpButton = camera.rotation != 0;
      _displayZoomInButton = _currentZoom != _maxZoom;
      _displayZoomOutButton = _currentZoom != _minZoom;
    });
  }
}
