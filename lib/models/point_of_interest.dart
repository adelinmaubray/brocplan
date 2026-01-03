import 'package:brocplan/models/translation.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

class PointOfInterest {
  Key? id;
  Translation? title;
  Translation? description;
  String? icon;
  String? color;
  LatLng? coordinates;

  PointOfInterest({
    this.id,
    this.title,
    this.description,
    this.icon,
    this.color,
    this.coordinates,
  });

  PointOfInterest.fromJson(Map<String, dynamic> json) {
    id = Key(json['id']);
    title = json['title'] != null ? Translation.fromJson(json['title']) : null;
    description = json['description'] != null
        ? Translation.fromJson(json['description'])
        : null;
    icon = json['icon'];
    color = json['color'] == '' ? null : json['color'];

    final jsonCoordinates = json['coordinates'];
    coordinates = json['coordinates'] != null
        ? LatLng(jsonCoordinates['latitude'], jsonCoordinates['longitude'])
        : null;
  }

  @override
  String toString() => 'PointOfInterest{id: $id, title: ${title?.en}}';
}
