import 'dart:convert';

import 'package:dio/dio.dart';

/// The ONE Dio client for the whole app.
/// Base URL, timeouts and headers are written here and nowhere else.
class ApiClient {
  ApiClient._()
      : dio = Dio(
          BaseOptions(
            baseUrl: 'https://kitsu.app/api/edge',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 10),
            headers: const {
              'Accept': 'application/vnd.api+json',
              'Content-Type': 'application/vnd.api+json',
            },
          ),
        );

  static final ApiClient instance = ApiClient._();

  final Dio dio;

  /// Dio does not always decode JSON:API bodies, so we decode strings ourselves.
  static dynamic decodeBody(dynamic data) {
    if (data is String) return jsonDecode(data);
    return data;
  }
}
