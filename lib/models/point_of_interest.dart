import 'package:brocplan/models/coordinates.dart';
import 'package:brocplan/models/translation.dart';

class PointOfInterest {
  String? id;
  Translation? title;
  Translation? description;
  String? icon;
  String? color;
  Coordinates? coordinates;

  PointOfInterest({
    this.id,
    this.title,
    this.description,
    this.icon,
    this.color,
    this.coordinates,
  });

  PointOfInterest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'] != null ? Translation.fromJson(json['title']) : null;
    description = json['description'] != null
        ? Translation.fromJson(json['description'])
        : null;
    icon = json['icon'];
    color = json['color'] == '' ? null : json['color'];
    coordinates = json['coordinates'] != null
        ? Coordinates.fromJson(json['coordinates'])
        : null;
  }

  @override
  String toString() => 'PointOfInterest{id: $id, title: ${title?.en}}';
}
