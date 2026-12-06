import 'package:brocplan/utils/osrm_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseOsrmRoute', () {
    test('parses a successful route, converting [lon, lat] to LatLng', () {
      const body = '''
      {"code":"Ok","routes":[{"distance":1234.5,
        "geometry":{"type":"LineString","coordinates":[[3.50,50.55],[3.51,50.56]]}}],
       "waypoints":[]}''';

      final route = parseOsrmRoute(body);

      expect(route, isNotNull);
      expect(route!.distance, 1234.5);
      expect(route.points, hasLength(2));
      expect(route.points.first.latitude, 50.55);
      expect(route.points.first.longitude, 3.50);
    });

    test('accepts integer coordinates and distance', () {
      const body =
          '{"code":"Ok","routes":[{"distance":100,"geometry":{"coordinates":[[3,50]]}}]}';

      final route = parseOsrmRoute(body);

      expect(route?.distance, 100);
      expect(route?.points.single.latitude, 50.0);
    });

    test('NoRoute → null', () {
      const body = '{"code":"NoRoute","message":"Impossible route between points"}';

      expect(parseOsrmRoute(body), isNull);
    });

    test('Ok with empty routes → null', () {
      expect(parseOsrmRoute('{"code":"Ok","routes":[]}'), isNull);
    });

    test('server error JSON → null', () {
      const body =
          '{"timestamp":"2026-09-13T14:56:02.702Z","path":"/osrm/route/v1/foot/…","status":500,"error":"Internal Server Error"}';

      expect(parseOsrmRoute(body), isNull);
    });

    test('malformed JSON or HTML → null, never throws', () {
      expect(parseOsrmRoute('<html>502 Bad Gateway</html>'), isNull);
      expect(parseOsrmRoute(''), isNull);
      expect(parseOsrmRoute('[]'), isNull);
      expect(parseOsrmRoute('{"code":"Ok","routes":[{"distance":"x"}]}'), isNull);
    });
  });
}
