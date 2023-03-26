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
}
