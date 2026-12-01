import 'package:dio/dio.dart';
import 'package:myanime_1/core/api_client.dart';

/// Our own error type. The UI never sees DioException, only a clear message.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    if (e.type == DioExceptionType.badResponse) {
      final code = e.response?.statusCode;
      // 1) The server explained itself: show its own message (errors[0].detail).
      // 2) Otherwise, use our message for the status code.
      return ApiException(
        _detailFromBody(e.response?.data) ?? _messageForStatus(code),
        statusCode: code,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException('Sending the request took too long.');
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed (bad certificate).');
      default:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  /// Reads "errors": [{"detail": "..."}] from a JSON:API error body.
  static String? _detailFromBody(dynamic data) {
    try {
      final body = ApiClient.decodeBody(data);
      if (body is! Map) return null;
      final errors = body['errors'];
      if (errors is! List || errors.isEmpty) return null;
      final first = errors.first;
      if (first is! Map) return null;
      final detail = first['detail'];
      return detail is String && detail.trim().isNotEmpty ? detail : null;
    } catch (_) {
      return null; // not JSON: fall back to the status message
    }
  }

  static String _messageForStatus(int? code) {
    switch (code) {
      case 400:
        return 'Bad request. Please check your search or filters.';
      case 401:
        return 'Unauthorized. Please log in again.';
      case 403:
        return "You don't have permission to do this.";
      case 404:
        return 'Requested data was not found.';
      case 406:
        return 'The server does not accept this request format.';
      case 429:
        return 'Too many requests. Slow down a little.';
      case 500:
      case 502:
      case 503:
        return 'Server error. Please try again later.';
      default:
        return 'Unexpected error (${code ?? 'unknown'}).';
    }
  }

  @override
  String toString() => message;
}
