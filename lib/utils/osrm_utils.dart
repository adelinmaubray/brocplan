import 'dart:convert';

import 'package:latlong2/latlong.dart';

typedef OsrmRoute = ({List<LatLng> points, num distance});

/// Parses an OSRM `route` response body.
///
/// Returns `null` when the body is not a successful route (`code != "Ok"`,
/// empty `routes`, malformed JSON or unexpected shapes). Never throws, so the
/// caller only has to handle the "no route" case.
OsrmRoute? parseOsrmRoute(String body) {
  try {
    final data = json.decode(body);
    if (data is! Map || data['code'] != 'Ok') {
      return null;
    }

    final routes = data['routes'];
    if (routes is! List || routes.isEmpty) {
      return null;
    }

    final route = routes.first as Map;
    final coordinates = (route['geometry'] as Map)['coordinates'] as List;
    final distance = route['distance'] as num;

    // GeoJSON uses [lng, lat] order
    final points = coordinates
        .map((coord) => LatLng((coord[1] as num).toDouble(), (coord[0] as num).toDouble()))
        .toList();

    return (points: points, distance: distance);
  } catch (_) {
    return null;
  }
}
