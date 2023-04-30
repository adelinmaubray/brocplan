import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';

class MarkerUtils {
  static Map<String, dynamic> toJson(Marker marker) => {
        'title': marker.infoWindow.title,
        'latitude': marker.position.latitude,
        'longitude': marker.position.longitude
      };

  static Marker fromJson(Map<String, dynamic> information) => Marker(
        markerId: MarkerId(const Uuid().v4()),
        infoWindow: InfoWindow(title: information['title']),
        position: LatLng(information['latitude'], information['longitude']),
        icon: BitmapDescriptor.defaultMarkerWithHue(46),
        onTap: () => HapticFeedback.vibrate(),
      );

  static void markerTapped(void Function(LatLng)? onTap, LatLng destination) {
    HapticFeedback.lightImpact();
    if (onTap != null) {
      onTap(destination);
    }
  }
}
