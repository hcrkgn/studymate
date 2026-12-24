import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'api_exception.dart';

/// Reusable REST API client handling JSON serialization, JWT headers,
/// request timeouts, and structured error mapping.
class ApiClient {
  final http.Client _client;
  final String? Function() _tokenProvider;
  final void Function()? _onUnauthorized;

  ApiClient({
    required this._tokenProvider,
    this._onUnauthorized,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = _tokenProvider();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (queryParams == null || queryParams.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParams);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) {
    return _send(
      () => _client.get(_buildUri(path, queryParams), headers: _headers()),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(
      () => _client.post(
        _buildUri(path),
        headers: _headers(),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(
      () => _client.put(
        _buildUri(path),
        headers: _headers(),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _send(
      () => _client.patch(
        _buildUri(path),
        headers: _headers(),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> delete(String path) {
    return _send(
      () => _client.delete(_buildUri(path), headers: _headers()),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(ApiConfig.requestTimeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Server timed out. Please verify the backend is running.',
        isNetworkError: true,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Cannot connect to StudyMate server (${ApiConfig.baseUrl}). '
        'Make sure the Node.js backend is running.',
        isNetworkError: true,
      );
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic>) {
          decoded = jsonBody;
        }
      } catch (_) {
        // Non-JSON response fallback
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = (decoded['message'] ?? 'Request failed (${response.statusCode}).')
        .toString();

    if (response.statusCode == 401 && _onUnauthorized != null) {
      final hasToken = (_tokenProvider() ?? '').isNotEmpty;
      if (hasToken) {
        _onUnauthorized();
      }
    }

    throw ApiException(message, statusCode: response.statusCode);
  }
}
