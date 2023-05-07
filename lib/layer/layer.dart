import 'package:flutter/foundation.dart';

import 'placemark.dart';

class Layer {
  String name;
  List<PlaceMark> placeMarks;
  bool display;

  Layer({
    required this.name,
    required this.placeMarks,
    this.display = true
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Layer &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          listEquals(placeMarks, other.placeMarks);

  @override
  int get hashCode => name.hashCode ^ placeMarks.hashCode;
}
