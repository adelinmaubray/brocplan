import 'dart:async';
import 'dart:convert';

import 'package:brocplan/models/category.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'connectivity_utils.dart';

class HttpUtils {
  static Future<List<Category>> getCategories() async {
    // check if the device has connectivity
    if (!await checkConnectivity()) {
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
        return _convertJson(jsonDecode(response.body));
      } else {
        return _getEmbeddedCategories();
      }
    } on TimeoutException catch (_) {
      return _getEmbeddedCategories();
    }
  }

  static Future<List<Category>> _getEmbeddedCategories() async {
    final String jsonString = await rootBundle.loadString(
      'assets/layers/layers.json',
    );
    return _convertJson(jsonDecode(jsonString));
  }

  static List<Category> _convertJson(List<dynamic> jsonList) {
    return jsonList.map((item) => Category.fromJson(item)).toList();
  }
}
