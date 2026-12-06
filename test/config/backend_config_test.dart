import 'package:brocplan/config/backend_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('BackendConfig', () {
    test('default base URL is an absolute https URL without trailing slash', () {
      expect(BackendConfig.baseUrl, startsWith('https://'));
      expect(BackendConfig.baseUrl, isNot(endsWith('/')));
    });

    test('every URL is built on the base URL without a double slash', () {
      final urls = [
        BackendConfig.pointsOfInterestsUrl.toString(),
        BackendConfig.spotCoordinatesUrl('A12').toString(),
        BackendConfig.osrmRouteUrl(
          const LatLng(50.55, 3.50),
          const LatLng(50.56, 3.51),
        ).toString(),
        BackendConfig.osmTileUrlTemplate,
      ];

      for (final url in urls) {
        expect(url, startsWith('${BackendConfig.baseUrl}/'));
        // strip the scheme before looking for accidental "//"
        expect(url.substring('https://'.length), isNot(contains('//')));
      }
    });

    test('OSRM URL uses lon,lat order, foot profile and GeoJSON', () {
      final url = BackendConfig.osrmRouteUrl(
        const LatLng(50.55, 3.50),
        const LatLng(50.56, 3.51),
      );

      expect(url.path, endsWith('/osrm/route/v1/foot/3.5,50.55;3.51,50.56'));
      expect(url.queryParameters, {
        'overview': 'full',
        'geometries': 'geojson',
      });
    });

    test('spot number is trimmed and percent-encoded', () {
      final url = BackendConfig.spotCoordinatesUrl(' A 12/3 ');

      expect(url.path, endsWith('/spot-coordinates/A%2012%2F3'));
    });

    test('tile template keeps the flutter_map placeholders', () {
      expect(BackendConfig.osmTileUrlTemplate, endsWith('/{z}/{x}/{y}.png'));
    });
  });
}
