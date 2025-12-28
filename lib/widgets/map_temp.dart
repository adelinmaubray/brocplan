import 'dart:async';

import 'package:brocplan/constants/colors.dart';
import 'package:brocplan/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';

import '../models/map_type.dart';
import '../utils/tiles_utils.dart';

class MapWidget extends StatefulWidget {
  final List<Category> categories;

  const MapWidget({required Key key, required this.categories})
    : super(key: key);

  @override
  State<StatefulWidget> createState() => MapState();
}

class MapState extends State<MapWidget> {
  MapType mapType = MapType.normal;
  AlignOnUpdate _alignPositionOnUpdate = AlignOnUpdate.never;
  final StreamController<double?> _alignPositionStreamController =
      StreamController<double?>();

  @override
  void dispose() {
    _alignPositionStreamController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(50.55082, 3.503725),
        initialZoom: 14,
        minZoom: 2,
        maxZoom: 19,
        // Stop aligning the location marker to the center of the map widget
        // if user interacted with the map.
        onPositionChanged: (MapCamera camera, bool hasGesture) {
          if (hasGesture && _alignPositionOnUpdate != AlignOnUpdate.never) {
            setState(() => _alignPositionOnUpdate = AlignOnUpdate.never);
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: getTilesUrlTemplate(mapType),
          tileProvider: NetworkTileProvider(
            cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(),
          ),
        ),
        CurrentLocationLayer(
          alignPositionStream: _alignPositionStreamController.stream,
          alignPositionOnUpdate: _alignPositionOnUpdate,
          style: LocationMarkerStyle(
            marker: const DefaultLocationMarker(color: BrocplanColor.primary),
            markerSize: const Size.square(18),
            accuracyCircleColor: BrocplanColor.light.withValues(alpha: 0.15),
            headingSectorColor: BrocplanColor.primary.withValues(alpha: 0.85),
            headingSectorRadius: 50,
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: FloatingActionButton(
              onPressed: () {
                // Align the location marker to the center of the map widget
                // on location update until user interact with the map.
                setState(() => _alignPositionOnUpdate = AlignOnUpdate.always);
                // Align the location marker to the center of the map widget
                // and zoom the map to level 18.
                _alignPositionStreamController.add(18);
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
    );
  }

  void setMapType(BuildContext context, MapType newMapType) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);

    setState(() {
      mapType = newMapType;
    });
  }

  void displayList(BuildContext context) {}

  void layerTap(String layerName) {}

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
}

class BeamPainter extends CustomPainter {
  final Color color;

  BeamPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // final Path path = Path()
    // final double radius = 40;
    // final double centerX = size.width / 2;
    // final double centerY = size.height / 2;
    // // Angle of the beam wedge (e.g. 70 degrees)
    // final double angle = 70 * (math.pi / 180);
    //
    // // Draw arc centered at (centerX, centerY)
    // // Pointing UP means centered at -PI/2
    // path.moveTo(centerX, centerY);
    // path.arcTo(
    //   Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
    //   -math.pi / 2 - (angle / 2),
    //   angle,
    //   false,
    // );
    // path.close();
    //
    // canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
