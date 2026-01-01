import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/models/translation.dart';

class Category {
  String? id;
  int? displayOrder;
  bool? displayInListView;
  Translation? title;
  String? icon;
  String? color;
  List<PointOfInterest>? pointsOfInterests;

  Category({
    this.id,
    this.displayOrder,
    this.title,
    this.icon,
    this.color,
    this.pointsOfInterests,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    displayOrder = json['displayOrder'];
    displayInListView = json['displayInListView'];
    title = json['title'] != null ? Translation.fromJson(json['title']) : null;
    icon = json['icon'];
    color = json['color'];
    if (json['pointsOfInterests'] != null) {
      pointsOfInterests = List<PointOfInterest>.from(
        json['pointsOfInterests'].map((poi) => PointOfInterest.fromJson(poi)),
      );
    }
  }

  @override
  String toString() =>
      'Category{id: $id, displayOrder: $displayOrder, title: ${title?.en}}';
}
