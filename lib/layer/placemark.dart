import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class PlaceMark {
  String name;
  String description;
  LatLng position;
  File icon;

  PlaceMark({
    required this.name,
    required this.description,
    required this.position,
    required this.icon,
  });
}
