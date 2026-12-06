import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/translation.dart';
import 'package:flutter_test/flutter_test.dart';

Category category(String id) => Category(
  id: id,
  displayOrder: 1,
  displayInListView: true,
  title: Translation(fr: id, en: id, nl: id),
  icon: 'star',
  color: '#000000',
  pointsOfInterests: [],
);

void main() {
  test('preserves map visibility for matching IDs only', () {
    final hiddenCategory = category('hidden')..displayOnMap = false;
    final currentCategories = [hiddenCategory, category('visible')];
    final refreshedCategories = [
      category('hidden'),
      category('visible'),
      category('new'),
    ];

    final result = Category.preserveMapVisibility(
      refreshedCategories,
      currentCategories,
    );

    expect(result.map((category) => category.id), ['hidden', 'visible', 'new']);
    expect(result[0].displayOnMap, isFalse);
    expect(result[1].displayOnMap, isTrue);
    expect(result[2].displayOnMap, isTrue);
  });
}
