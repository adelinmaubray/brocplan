import 'category.dart';

class Layer {
  String? id;
  Category category;
  late bool display;

  Layer(this.category, this.display) {
    id = category.id;
  }
}
