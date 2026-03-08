import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

abstract class Markable {
  abstract final ValueKey<String> id;
  abstract final LatLng coordinates;
}
