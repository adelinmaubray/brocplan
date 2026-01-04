import 'dart:async';
import 'dart:convert';

import 'package:brocplan/models/category.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

typedef CategoriesResult = ({
  bool noInternetConnection,
  List<Category> categories,
});

class HttpUtils {
  static Future<CategoriesResult> getCategories() async {
    // check if the device has connectivity
    if (!await _checkConnectivity()) {
      // if not, get the categories from saved in the assets
      return _getEmbeddedCategories();
    }

    // make HTTP request with timeout
    try {
      final response = await http
          .get(
            Uri.parse('https://event.is-very-good.org/acceptance/api/brocplan'),
          )
          .timeout(const Duration(seconds: 2));

      // if the request is successful, then parse the categories
      if (response.statusCode == 200) {
        return (
          noInternetConnection: false,
          categories: _convertJson(jsonDecode(response.body)),
        );
      } else {
        return _getEmbeddedCategories();
      }
    } on TimeoutException catch (_) {
      return _getEmbeddedCategories();
    }
  }

  static Future<bool> _checkConnectivity() async {
    final connectivityResults = await (Connectivity().checkConnectivity());
    return (connectivityResults.contains(ConnectivityResult.mobile) ||
        connectivityResults.contains(ConnectivityResult.wifi) ||
        connectivityResults.contains(ConnectivityResult.ethernet));
  }

  static Future<CategoriesResult> _getEmbeddedCategories() async {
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
