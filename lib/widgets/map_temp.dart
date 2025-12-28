import 'package:brocplan/models/category.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/layer.dart';
import '../models/map_type.dart';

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
  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(50.55082, 3.503725),
        initialZoom: 14,
        minZoom: 14,
        maxZoom: 19,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          tileProvider: NetworkTileProvider(
            cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(),
          ),
        ),
      ],
    );
  }

  void setMapType(BuildContext context, MapType newMapType) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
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
