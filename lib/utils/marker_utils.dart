import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';

class MarkerUtils {
  static Map<String, dynamic> toJson(Marker marker) => {
        'title': marker.infoWindow.title,
        'latitude': marker.position.latitude,
        'longitude': marker.position.longitude
      };

  static Marker fromJson(
    Map<String, dynamic> information,
    void Function(LatLng)? onTap,
  ) {
    final LatLng markerPosition = LatLng(
      information['latitude'],
      information['longitude'],
    );

    return Marker(
      markerId: MarkerId(const Uuid().v4()),
      infoWindow: InfoWindow(title: information['title']),
      position: markerPosition,
      icon: BitmapDescriptor.defaultMarkerWithHue(46),
      onTap: () => markerTapped(onTap, markerPosition),
    );
  }

  static void markerTapped(void Function(LatLng)? onTap, LatLng destination) {
    HapticFeedback.lightImpact();
    if (onTap != null) {
      onTap(destination);
    }
  }
}
