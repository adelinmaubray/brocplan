import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/models/translation.dart';

class Category {
  final String id;
  final int displayOrder;
  final bool displayInListView;
  bool displayOnMap = true;
  final Translation title;
  final String icon;
  final String color;
  final List<PointOfInterest> pointsOfInterests;

  Category({
    required this.id,
    required this.displayOrder,
    required this.displayInListView,
    required this.title,
    required this.icon,
    required this.color,
    required this.pointsOfInterests,
  });

  static List<Category> preserveMapVisibility(
    Iterable<Category> refreshedCategories,
    Iterable<Category> currentCategories,
  ) {
    final visibilityById = {
      for (final category in currentCategories)
        category.id: category.displayOnMap,
    };

    return refreshedCategories.map((category) {
      category.displayOnMap =
          visibilityById[category.id] ?? category.displayOnMap;
      return category;
    }).toList();
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      displayOrder: json['displayOrder'],
      displayInListView: json['displayInListView'],
      title: Translation.fromJson(json['title']),
      icon: json['icon'],
      color: json['color'],
      pointsOfInterests: json['pointsOfInterests'] == null
          ? []
          : List<PointOfInterest>.from(
              json['pointsOfInterests'].map(
                (poi) => PointOfInterest.fromJson(poi),
              ),
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayOrder': displayOrder,
      'displayInListView': displayInListView,
      'displayOnMap': displayOnMap,
      'title': title.toJson(),
      'icon': icon,
      'color': color,
      'pointsOfInterests': pointsOfInterests
          .map((poi) => poi.toJson())
          .toList(),
    };
  }

  @override
  String toString() =>
      'Category{id: $id, displayOrder: $displayOrder, title: ${title.en}}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pointsOfInterests.length == other.pointsOfInterests.length;

  @override
  int get hashCode => Object.hash(id, pointsOfInterests.length);
}
