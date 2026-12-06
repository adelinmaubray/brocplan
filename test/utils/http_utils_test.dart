import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:brocplan/utils/http_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A minimal category as served by the backend.
Map<String, dynamic> category(String id) => {
  'id': id,
  'displayOrder': 1,
  'displayInListView': true,
  'title': {'fr': 'Entrées', 'en': 'Entrances', 'nl': 'Ingangen'},
  'icon': 'directions_car',
  'color': '#2e7d32',
  'pointsOfInterests': [
    {
      'id': '$id-poi',
      'title': {'fr': 'A', 'en': 'A', 'nl': 'A'},
      'description': {'fr': 'd', 'en': 'd', 'nl': 'd'},
      'icon': 'star',
      'color': '',
      'coordinates': {'latitude': 50.55, 'longitude': 3.51},
    },
  ],
};

const serverCategoryId = 'from-server';
const cachedCategoryId = 'from-cache';

/// The bundled asset is the last-resort fallback; its first category id.
const assetCategoryId = '84f521e3-1004-450d-84e1-a6b22e4047ce';

MockClient clientReturning(int status, String body) =>
    MockClient((_) async => http.Response(body, status));

MockClient clientThrowing(Object error) =>
    MockClient((_) async => throw error);

Future<void> seedCache() async {
  SharedPreferences.setMockInitialValues({
    HttpUtils.sharedPreferenceCategoriesKey: [
      jsonEncode(category(cachedCategoryId)),
    ],
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    HttpUtils.connectivityCheck = () async => true;
  });

  group('getCategories', () {
    test('200 → online, categories from server, cache written', () async {
      HttpUtils.client = clientReturning(
        200,
        jsonEncode([category(serverCategoryId)]),
      );

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.online);
      expect(result.categories.single.id, serverCategoryId);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList(HttpUtils.sharedPreferenceCategoriesKey),
        hasLength(1),
      );
    });

    test('no network link → offline, bundled asset when no cache', () async {
      HttpUtils.connectivityCheck = () async => false;
      HttpUtils.client = MockClient((_) async => fail('must not be called'));

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.offline);
      expect(result.categories.first.id, assetCategoryId);
    });

    test('500 → serverError, cached categories when available', () async {
      await seedCache();
      HttpUtils.client = clientReturning(500, 'Internal Server Error');

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.serverError);
      expect(result.categories.single.id, cachedCategoryId);
    });

    test('200 with unexpected JSON shape → serverError, fallback', () async {
      await seedCache();
      HttpUtils.client = clientReturning(200, '[{"foo": 1}]');

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.serverError);
      expect(result.categories.single.id, cachedCategoryId);
    });

    test('TLS handshake failure → unreachable, fallback', () async {
      await seedCache();
      HttpUtils.client = clientThrowing(
        const HandshakeException('Hostname mismatch'),
      );

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.unreachable);
      expect(result.categories.single.id, cachedCategoryId);
    });

    test('DNS / socket failure → unreachable, single attempt', () async {
      var calls = 0;
      HttpUtils.client = MockClient((_) async {
        calls++;
        throw const SocketException('Failed host lookup');
      });

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.unreachable);
      expect(calls, 1);
    });

    test('http.ClientException → unreachable', () async {
      HttpUtils.client = clientThrowing(http.ClientException('closed'));

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.unreachable);
    });

    test('timeout → retried once, then timeout status with fallback', () async {
      var calls = 0;
      HttpUtils.client = MockClient((_) async {
        calls++;
        throw TimeoutException('slow');
      });

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.timeout);
      expect(calls, 2);
      expect(result.categories.first.id, assetCategoryId);
    });

    test('timeout then success → online', () async {
      var calls = 0;
      HttpUtils.client = MockClient((_) async {
        calls++;
        if (calls == 1) throw TimeoutException('slow');
        return http.Response(jsonEncode([category(serverCategoryId)]), 200);
      });

      final result = await HttpUtils.getCategories();

      expect(result.status, FetchStatus.online);
      expect(calls, 2);
    });
  });

  group('getCachedCategories', () {
    test('uses the cache when present', () async {
      await seedCache();

      final categories = await HttpUtils.getCachedCategories();

      expect(categories.single.id, cachedCategoryId);
    });

    test('uses the bundled asset when no cache', () async {
      final categories = await HttpUtils.getCachedCategories();

      expect(categories, isNotEmpty);
      expect(categories.first.id, assetCategoryId);
    });

    test('corrupt cache → asset used and cache cleared', () async {
      SharedPreferences.setMockInitialValues({
        HttpUtils.sharedPreferenceCategoriesKey: ['{not json'],
      });

      final categories = await HttpUtils.getCachedCategories();

      expect(categories.first.id, assetCategoryId);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList(HttpUtils.sharedPreferenceCategoriesKey),
        isNull,
      );
    });
  });

  group('getSpot', () {
    const spotJson = '{"spotNumber":"A12","latitude":50.55,"longitude":3.5}';

    test('200 → spot', () async {
      HttpUtils.client = clientReturning(200, spotJson);

      final result = await HttpUtils.getSpot('A12');

      expect(result.status, FetchStatus.online);
      expect(result.spot?.spotNumber, 'A12');
      expect(result.spot?.coordinates.latitude, 50.55);
    });

    test('404 → online, no spot (not a connectivity problem)', () async {
      HttpUtils.client = clientReturning(404, '<html>Not found</html>');

      final result = await HttpUtils.getSpot('Z99');

      expect(result.status, FetchStatus.online);
      expect(result.spot, isNull);
    });

    test('200 with empty body → online, no spot', () async {
      HttpUtils.client = clientReturning(200, '');

      final result = await HttpUtils.getSpot('Z99');

      expect(result.status, FetchStatus.online);
      expect(result.spot, isNull);
    });

    test('500 → serverError', () async {
      HttpUtils.client = clientReturning(500, 'oops');

      final result = await HttpUtils.getSpot('A12');

      expect(result.status, FetchStatus.serverError);
      expect(result.spot, isNull);
    });

    test('empty 500 → serverError', () async {
      HttpUtils.client = clientReturning(500, '');

      final result = await HttpUtils.getSpot('A12');

      expect(result.status, FetchStatus.serverError);
      expect(result.spot, isNull);
    });

    test('200 with non-JSON body → serverError', () async {
      HttpUtils.client = clientReturning(200, '<html>login</html>');

      final result = await HttpUtils.getSpot('A12');

      expect(result.status, FetchStatus.serverError);
    });

    test('no network link → offline', () async {
      HttpUtils.connectivityCheck = () async => false;

      final result = await HttpUtils.getSpot('A12');

      expect(result.status, FetchStatus.offline);
    });

    test('timeout → timeout', () async {
      HttpUtils.client = clientThrowing(TimeoutException('slow'));

      final result = await HttpUtils.getSpot('A12');

      expect(result.status, FetchStatus.timeout);
    });

    test('spot number is URL-encoded in the path', () async {
      Uri? requested;
      HttpUtils.client = MockClient((request) async {
        requested = request.url;
        return http.Response(spotJson, 200);
      });

      await HttpUtils.getSpot(' A 12/3 ');

      expect(requested?.path, endsWith('/spot-coordinates/A%2012%2F3'));
    });
  });
}
