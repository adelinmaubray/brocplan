import 'package:latlong2/latlong.dart';

class Spot {
  final String spotNumber;
  final LatLng coordinates;

  Spot({required this.spotNumber, required this.coordinates});

  factory Spot.fromJson(Map<String, dynamic> json) {
    return Spot(
      spotNumber: json['spotNumber'],
      coordinates: LatLng(json['latitude'], json['longitude']),
    );
  }
}
