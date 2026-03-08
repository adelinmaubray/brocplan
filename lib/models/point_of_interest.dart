import 'package:brocplan/models/markable.dart';
import 'package:brocplan/models/translation.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

class PointOfInterest extends Markable {
  @override
  late final ValueKey<String> id;
  late final Translation title;
  late final Translation description;
  late final String icon;
  late final String? color;
  @override
  late final LatLng coordinates;

  PointOfInterest({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.coordinates,
  });

  factory PointOfInterest.fromJson(Map<String, dynamic> json) {
    return PointOfInterest(
      id: ValueKey(json['id']),
      title: Translation.fromJson(json['title']),
      description: Translation.fromJson(json['description']),
      icon: json['icon'],
      color: json['color'] == '' ? null : json['color'],
      coordinates: LatLng(
        json['coordinates']['latitude'],
        json['coordinates']['longitude'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.value,
      'title': title.toJson(),
      'description': description.toJson(),
      'icon': icon,
      'color': color,
      'coordinates': {
        'latitude': coordinates.latitude,
        'longitude': coordinates.longitude,
      },
    };
  }

  @override
  String toString() => 'PointOfInterest{id: $id, title: ${title.en}}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PointOfInterest &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
