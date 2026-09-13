import 'dart:async';
import 'dart:convert';

import 'package:brocplan/models/category.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/spot.dart';

typedef CategoriesResult = ({
  bool noInternetConnection,
  List<Category> categories,
});

typedef SpotResult = ({bool noInternetConnection, Spot? spot});

class HttpUtils {
  static const String sharedPreferenceCategoriesKey = 'categories';

  static Future<SpotResult> getSpot(String spotNumber) async {
    // check if the device has connectivity
    if (!await checkConnectivity()) {
      return (noInternetConnection: true, spot: null);
    }

    try {
      // make the request
      final response = await http
          .get(
            Uri.parse(
              'https://event.is-very-good.org/brocvation/api/brocplan/spot-coordinates/$spotNumber',
            ),
          )
          .timeout(const Duration(seconds: 2));

      final body = response.body;
      // check the spot has been found
      if (body.isEmpty) {
        return (noInternetConnection: false, spot: null);
      } else {
        return (
          noInternetConnection: false,
          spot: Spot.fromJson(jsonDecode(body)),
        );
      }
    } on Exception catch (_) {
      // timeout, DNS failure, TLS handshake error (e.g. an intercepted or
      // mismatched certificate)... treat all of them as "no connection"
      return (noInternetConnection: true, spot: null);
    }
  }

  static Future<CategoriesResult> getCategories() async {
    // check if the device has connectivity
    if (!await checkConnectivity()) {
      // if not, get the categories from saved in the assets
      return _getEmbeddedCategories();
    }

    // make HTTP request with timeout
    try {
      final response = await http
          .get(
            Uri.parse(
              'https://event.is-very-good.org/brocvation/api/brocplan/point-of-interests',
            ),
          )
          .timeout(const Duration(seconds: 2));

      // if the request is successful, then parse the categories
      if (response.statusCode == 200) {
        final categories = _convertJson(jsonDecode(response.body));
        final List<String> encodedCategories = categories
            .map((category) => jsonEncode(category.toJson()))
            .toList();
        final sharedPreferences = await SharedPreferences.getInstance();
        sharedPreferences.setStringList(
          sharedPreferenceCategoriesKey,
          encodedCategories,
        );

        return (noInternetConnection: false, categories: categories);
      } else {
        return _getEmbeddedCategories();
      }
    } on Exception catch (_) {
      // timeout, DNS failure, TLS handshake error (e.g. an intercepted or
      // mismatched certificate)... fall back to the cached/embedded categories
      // instead of blocking the app on an error screen
      return _getEmbeddedCategories();
    }
  }

  static Future<bool> checkConnectivity() async {
    final connectivityResults = await (Connectivity().checkConnectivity());
    return (connectivityResults.contains(ConnectivityResult.mobile) ||
        connectivityResults.contains(ConnectivityResult.wifi) ||
        connectivityResults.contains(ConnectivityResult.ethernet));
  }

  static Future<CategoriesResult> _getEmbeddedCategories() async {
    // check first in shared preferences if newer categories exist
    final sharedPreferences = await SharedPreferences.getInstance();
    final retrievedCategories = sharedPreferences.getStringList(
      sharedPreferenceCategoriesKey,
    );

    if (retrievedCategories != null) {
      return (
        noInternetConnection: true,
        categories: _convertJson(
          retrievedCategories.map((item) => jsonDecode(item)).toList(),
        ),
      );
    }

    // if not, get the get categories from assets
    final String jsonString = await rootBundle.loadString(
      'assets/categories/categories.json',
    );

    return (
      noInternetConnection: true,
      categories: _convertJson(jsonDecode(jsonString)),
    );
  }

  static List<Category> _convertJson(List<dynamic> jsonList) {
    return jsonList.map((item) => Category.fromJson(item)).toList();
  }
}
