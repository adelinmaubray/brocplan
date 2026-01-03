import 'package:brocplan/models/translation.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

class PointOfInterest {
  late Key id;
  late Translation title;
  late Translation description;
  late String icon;
  late String? color;
  late LatLng coordinates;

  PointOfInterest({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.coordinates,
  });

  PointOfInterest.fromJson(Map<String, dynamic> json) {
    id = Key(json['id']);
    title = Translation.fromJson(json['title']);
    description = Translation.fromJson(json['description']);
    icon = json['icon'];
    color = json['color'] == '' ? null : json['color'];

    final jsonCoordinates = json['coordinates'];
    coordinates = LatLng(
      jsonCoordinates['latitude'],
      jsonCoordinates['longitude'],
    );
  }

  @override
  String toString() => 'PointOfInterest{id: $id, title: ${title.en}}';
}
