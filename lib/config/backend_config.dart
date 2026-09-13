import 'package:latlong2/latlong.dart';

/// Single source of truth for every backend URL used by the app.
///
/// The base URL can be overridden at build time, e.g. to target a staging
/// server or to simulate an unreachable backend:
///
/// ```shell
/// flutter run --dart-define=BROCPLAN_BASE_URL=https://staging.example.org/brocvation
/// ```
class BackendConfig {
  BackendConfig._();

  static const String baseUrl = String.fromEnvironment(
    'BROCPLAN_BASE_URL',
    defaultValue: 'https://event.is-very-good.org/brocvation',
  );

  /// Timeouts. Mobile networks routinely need more than 2 s for DNS + TLS +
  /// a round trip, so the API calls get 6 s and the heavier routing call 8 s.
  static const Duration apiTimeout = Duration(seconds: 6);
  static const Duration routingTimeout = Duration(seconds: 8);

  static Uri get pointsOfInterestsUrl =>
      Uri.parse('$baseUrl/api/brocplan/point-of-interests');

  static Uri spotCoordinatesUrl(String spotNumber) => Uri.parse(
    '$baseUrl/api/brocplan/spot-coordinates/'
    '${Uri.encodeComponent(spotNumber.trim())}',
  );

  /// OSRM expects `lon,lat;lon,lat` and returns GeoJSON in `[lon, lat]` order.
  static Uri osrmRouteUrl(LatLng from, LatLng to) => Uri.parse(
    '$baseUrl/osrm/route/v1/foot/'
    '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
    '?overview=full&geometries=geojson',
  );

  static String get osmTileUrlTemplate =>
      '$baseUrl/osm-tiles/tile/{z}/{x}/{y}.png';
  // 'https://tile.openstreetmap.be/osmbe/{z}/{x}/{y}.png';
  // 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
}
