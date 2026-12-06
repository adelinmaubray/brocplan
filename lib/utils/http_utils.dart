import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:brocplan/config/backend_config.dart';
import 'package:brocplan/models/category.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/spot.dart';

/// Outcome of a backend call, so the UI can tell the user what actually
/// happened instead of blaming the Internet connection for every failure.
enum FetchStatus {
  /// The server answered and the data comes from it.
  online,

  /// No network link at all (airplane mode, no Wi-Fi, no mobile data).
  offline,

  /// A link exists but the server could not be reached (DNS failure, TLS
  /// handshake error, connection refused, filtered domain...).
  unreachable,

  /// The server was reached but did not answer in time.
  timeout,

  /// The server was reached but answered with an error or unusable data.
  serverError,
}

typedef CategoriesResult = ({FetchStatus status, List<Category> categories});

typedef SpotResult = ({FetchStatus status, Spot? spot});

class HttpUtils {
  HttpUtils._();

  static const String sharedPreferenceCategoriesKey = 'categories';
  static const String _categoriesAsset = 'assets/categories/categories.json';

  /// Shared client for every backend call. Replaceable in tests.
  static http.Client client = http.Client();

  /// Replaceable in tests, where the connectivity plugin is not available.
  static Future<bool> Function() connectivityCheck = _checkConnectivity;

  static Future<SpotResult> getSpot(String spotNumber) async {
    if (!await connectivityCheck()) {
      return (status: FetchStatus.offline, spot: null);
    }

    final http.Response response;
    try {
      response = await client
          .get(BackendConfig.spotCoordinatesUrl(spotNumber))
          .timeout(BackendConfig.apiTimeout);
    } on TimeoutException {
      return (status: FetchStatus.timeout, spot: null);
    } catch (e) {
      return (status: _statusForException(e), spot: null);
    }

    if (response.statusCode == 404) {
      return (status: FetchStatus.online, spot: null);
    }
    if (response.statusCode != 200) {
      return (status: FetchStatus.serverError, spot: null);
    }
    if (response.body.isEmpty) {
      return (status: FetchStatus.online, spot: null);
    }

    try {
      return (
        status: FetchStatus.online,
        spot: Spot.fromJson(jsonDecode(response.body)),
      );
    } catch (_) {
      // not JSON, or not the expected shape
      return (status: FetchStatus.serverError, spot: null);
    }
  }

  /// Fetches the categories from the server and caches them on success.
  /// On any failure the result carries the cached or bundled categories, so
  /// the caller always gets something to display.
  static Future<CategoriesResult> getCategories() async {
    if (!await connectivityCheck()) {
      return _fallback(FetchStatus.offline);
    }

    http.Response? response;
    FetchStatus failure = FetchStatus.serverError;

    // one retry, only after a timeout: this call feeds the cache
    for (var attempt = 0; attempt < 2 && response == null; attempt++) {
      try {
        response = await client
            .get(BackendConfig.pointsOfInterestsUrl)
            .timeout(BackendConfig.apiTimeout);
      } on TimeoutException {
        failure = FetchStatus.timeout;
      } catch (e) {
        failure = _statusForException(e);
        break;
      }
    }

    if (response == null) {
      return _fallback(failure);
    }
    if (response.statusCode != 200) {
      return _fallback(FetchStatus.serverError);
    }

    final List<Category> categories;
    try {
      categories = _convertJson(jsonDecode(response.body));
    } catch (_) {
      // not JSON, or the schema changed: keep the last good data
      return _fallback(FetchStatus.serverError);
    }

    final sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setStringList(
      sharedPreferenceCategoriesKey,
      categories.map((category) => jsonEncode(category.toJson())).toList(),
    );

    return (status: FetchStatus.online, categories: categories);
  }

  /// Categories without any network access: the last successfully fetched
  /// ones if any, otherwise the ones bundled with the app. Used at startup so
  /// the first frame does not wait for the backend.
  static Future<List<Category>> getCachedCategories() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final cached = sharedPreferences.getStringList(
      sharedPreferenceCategoriesKey,
    );

    if (cached != null) {
      try {
        return _convertJson(cached.map(jsonDecode).toList());
      } catch (_) {
        // a corrupt cache must not brick the app: drop it
        await sharedPreferences.remove(sharedPreferenceCategoriesKey);
      }
    }

    final jsonString = await rootBundle.loadString(_categoriesAsset);
    return _convertJson(jsonDecode(jsonString));
  }

  static Future<CategoriesResult> _fallback(FetchStatus status) async =>
      (status: status, categories: await getCachedCategories());

  static Future<bool> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    return results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet) ||
        results.contains(ConnectivityResult.vpn);
  }

  /// Anything that prevented reaching the server counts as unreachable;
  /// anything else (unexpected client-side failure) is reported as a server
  /// error so that it is at least visible.
  static FetchStatus _statusForException(Object e) {
    if (e is SocketException ||
        e is HandshakeException ||
        e is http.ClientException) {
      return FetchStatus.unreachable;
    }
    debugPrint('Unexpected error while calling the backend: $e');
    return FetchStatus.serverError;
  }

  static List<Category> _convertJson(List<dynamic> jsonList) {
    return jsonList.map((item) => Category.fromJson(item)).toList();
  }
}
