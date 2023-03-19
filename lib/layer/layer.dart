import 'placemark.dart';

class Layer {
  String name;
  List<PlaceMark> placeMarks;

  Layer({
    required this.name,
    required this.placeMarks,
  });
}
