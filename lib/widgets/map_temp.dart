import 'package:brocplan/constants/colors.dart';
import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/personal-marker.dart';
import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/widgets/subwidgets/marker_popup.dart';
import 'package:collection/collection.dart';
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
  static const _initialZoom = 13.0;
  static const _maxZoom = 19.0;
  static const _minZoom = 14.0;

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

  // created markers
  late List<Marker> markers;

  @override
  void initState() {
    super.initState();
    _currentCenter = _initialCenter;
    _currentZoom = _initialZoom;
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
              markerTapBehavior: _markerTap,
              markers: markers,
              markerCenterAnimation: const MarkerCenterAnimation(),
              popupDisplayOptions: PopupDisplayOptions(
                builder: (BuildContext context, Marker marker) {
                  final selectedPoi = pois.firstWhereOrNull(
                    (poi) => poi.id == marker.key,
                  );

                  if (selectedPoi != null) {
                    return MarkerPopup(pointOfInterest: selectedPoi);
                  }

                  final selectedPersonalMarker = personalMarkers
                      .firstWhereOrNull(
                        (personalMarker) => personalMarker.id == marker.key,
                      );
                  return MarkerPopup(text: selectedPersonalMarker?.title);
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

  selectMarker(PointOfInterest poi, {double zoom = _maxZoom}) {
    final selectedMarker = markers
        .where((marker) => marker.key == poi.id)
        .toList();
    _mapController.move(poi.coordinates, zoom);
    _popupController.showPopupsOnlyFor(selectedMarker);
  }

  unselectMarker() {
    _popupController.hideAllPopups();
  }

  List<Marker> _computeMarkers(List<Category> categories) {
    markers = [];
    for (var category in categories) {
      for (var poi in category.pointsOfInterests) {
        markers.add(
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
      markers.add(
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

    return markers;
  }

  final _markerTap = MarkerTapBehavior.custom((
    PopupSpec popupSpec,
    PopupState popupState,
    PopupController popupController,
  ) {
    HapticFeedback.lightImpact();

    // This is the default behavior
    // found on https://github.com/rorystephenson/flutter_map_marker_popup/blob/8ebd7a9751a3b840c417d77377f84924eef968e8/lib/src/marker_tap_behavior.dart#L13
    if (popupState.selectedPopupSpecs.contains(popupSpec)) {
      popupController.hideAllPopups();
    } else {
      popupController.showPopupsOnlyForSpecs([popupSpec]);
    }
  });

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
