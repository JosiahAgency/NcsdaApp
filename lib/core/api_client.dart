import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  /// 0 when there was no HTTP response at all (offline, timeout, DNS).
  final int statusCode;
  final String message;

  bool get isOffline => statusCode == 0;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl, this.timeout = const Duration(seconds: 15)})
    : _client = client ?? http.Client(),
      baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            // Android emulator -> host machine. iOS simulator: http://localhost:8000/api/v1.
            // Real phone: http://<your LAN IP>:8000/api/v1.
            defaultValue: 'http://10.0.2.2:8000/api/v1',
          );

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  /// [lang] is the app's language code ('en' or 'sw'); the API falls back to English.
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
    String? lang,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: (queryParameters == null || queryParameters.isEmpty)
          ? null
          : queryParameters,
    );

    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {'Accept': 'application/json', if (lang != null) 'Accept-Language': lang},
          )
          .timeout(timeout);
    } on TimeoutException {
      throw ApiException(0, 'Request timed out');
    } on http.ClientException catch (e) {
      throw ApiException(0, e.message);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw ApiException(response.statusCode, 'Unexpected JSON response shape');
    }
    return decoded;
  }

  void close() => _client.close();
}
