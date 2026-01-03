import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/models/translation.dart';

class Category {
  late final String id;
  late final int displayOrder;
  late final bool displayInListView;
  bool displayOnMap = true;
  late final Translation title;
  late final String icon;
  late final String color;
  late List<PointOfInterest> pointsOfInterests = [];

  Category({
    required this.id,
    required this.displayOrder,
    required this.displayInListView,
    required this.title,
    required this.icon,
    required this.color,
    required this.pointsOfInterests,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    displayOrder = json['displayOrder'];
    displayInListView = json['displayInListView'];
    title = Translation.fromJson(json['title']);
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
      'Category{id: $id, displayOrder: $displayOrder, title: ${title.en}}';
}
