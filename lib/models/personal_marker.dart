import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'markable.dart';

class PersonalMarker extends Markable {
  @override
  final ValueKey<String> id;
  final String title;
  @override
  final LatLng coordinates;

  PersonalMarker({
    required this.title,
    required this.coordinates,
    required this.id,
  });

  factory PersonalMarker.fromJson(Map<String, dynamic> json) {
    return PersonalMarker(
      id: ValueKey(json['id']),
      title: json['title'],
      coordinates: LatLng(
        json['coordinates']['latitude'],
        json['coordinates']['longitude'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.value,
      'title': title,
      'coordinates': {
        'latitude': coordinates.latitude,
        'longitude': coordinates.longitude,
      },
    };
  }

  @override
  String toString() => 'PersonalMarker(title: $title)';
}
