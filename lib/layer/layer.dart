import 'package:flutter/foundation.dart';

import 'placemark.dart';

class Layer {
  String name;
  List<PlaceMark> placeMarks;
  late bool display;

  Layer(this.name, this.placeMarks) {
    var doNotDisplay = ["layer_sorties", "layer_parking", "layer_info"];
    display = doNotDisplay.contains(name) ? false : true;
  }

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
