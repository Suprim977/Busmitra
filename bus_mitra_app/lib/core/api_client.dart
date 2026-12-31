import 'package:dio/dio.dart';

import 'api_config.dart';

/// A failed request, with a message that can be shown to the user.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// Null when the server could not be reached.
  final int? statusCode;

  @override
  String toString() => message;
}

/// Sends requests to the backend and unwraps { success, data, error }.
class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  /// The login token. While set, it is sent with every request.
  String? token;

  /// Called when the server rejects [token], for example after it expires.
  void Function()? onUnauthorized;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final sentToken = token;
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        options: Options(
          method: method,
          headers: {
            if (sentToken != null) 'Authorization': 'Bearer $sentToken',
          },
        ),
      );
      final json = response.data;
      if (json is Map && json['data'] is Map<String, dynamic>) {
        return json['data'] as Map<String, dynamic>;
      }
      throw ApiException(
        'Unexpected response from the server.',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      final response = e.response;
      if (response == null) {
        throw const ApiException(
          'Cannot reach the server. Check your connection and try again.',
        );
      }
      if (response.statusCode == 401 &&
          sentToken != null &&
          sentToken == token) {
        onUnauthorized?.call();
      }
      final json = response.data;
      final message = json is Map ? json['error'] : null;
      throw ApiException(
        message is String ? message : 'Something went wrong. Please try again.',
        statusCode: response.statusCode,
      );
    }
  }
}
