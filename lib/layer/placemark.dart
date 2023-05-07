import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:path/path.dart';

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaceMark &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          description == other.description &&
          position == other.position &&
          basename(icon.path) == basename(other.icon.path);

  @override
  int get hashCode =>
      name.hashCode ^ description.hashCode ^ position.hashCode ^ icon.hashCode;
}
