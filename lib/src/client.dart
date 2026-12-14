/// HTTP client for the Autotouch AI REST API.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_resource.dart';
import 'companies_resource.dart';
import 'exceptions.dart';
import 'internal.dart';
import 'leads_resource.dart';

/// Default base URL for the Autotouch REST API.
const String defaultBaseUrl = 'https://app.autotouch.ai/api';

/// Default HTTP request timeout.
const Duration defaultTimeout = Duration(seconds: 30);

/// Package version included in the `User-Agent` request header.
const String sdkVersion = '0.1.0';

/// Client for the [Autotouch AI](https://www.autotouch.ai) REST API.
///
/// Uses `package:http` with no `dart:io` dependency, so it works across
/// Android, iOS, Linux, macOS, Windows, and Web.
class AutotouchClient {
  /// Creates an [AutotouchClient] configured with a Developer [apiKey].
  ///
  /// Throws an [AutotouchAuthException] when [apiKey] is blank, or an
  /// [AutotouchException] when [baseUrl] or [timeout] is invalid.
  ///
  /// Pass a custom [httpClient] (such as `MockClient` from
  /// `package:http/testing.dart`) for testing or custom transport settings.
  /// When [httpClient] is supplied by the caller, [close] does not close it.
  AutotouchClient({
    required String apiKey,
    String baseUrl = defaultBaseUrl,
    Duration timeout = defaultTimeout,
    http.Client? httpClient,
    Map<String, String>? defaultHeaders,
  })  : _apiKey = _validateApiKey(apiKey),
        _baseUrl = _validateBaseUrl(baseUrl),
        _timeout = _validateTimeout(timeout),
        _httpClient = httpClient ?? http.Client(),
        _ownsHttpClient = httpClient == null,
        _defaultHeaders = Map<String, String>.unmodifiable(
          defaultHeaders ?? const <String, String>{},
        ) {
    auth = AuthResource(this);
    leads = LeadsResource(this);
    companies = CompaniesResource(this);
  }

  final String _apiKey;
  final String _baseUrl;
  final Duration _timeout;
  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Map<String, String> _defaultHeaders;

  /// Authentication and API key scope verification endpoints.
  late final AuthResource auth;

  /// Lead management endpoints.
  late final LeadsResource leads;

  /// Company management endpoints.
  late final CompaniesResource companies;

  /// Base URL used for outgoing requests (without a trailing slash).
  String get baseUrl => _baseUrl;

  /// Timeout applied to each outgoing HTTP request.
  Duration get timeout => _timeout;

  /// Executes an authenticated HTTP request against the Autotouch REST API.
  ///
  /// Throws [AutotouchAuthException] on HTTP 401/403, [AutotouchApiException]
  /// on other non-2xx responses, and [AutotouchException] on timeout or
  /// network errors.
  Future<Object?> request(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final req = http.Request(method.toUpperCase(), uri);

    req.headers['Accept'] = 'application/json';
    req.headers['Authorization'] = 'Bearer $_apiKey';
    req.headers['User-Agent'] = 'autotouch-dart/$sdkVersion';

    for (final entry in _defaultHeaders.entries) {
      req.headers[entry.key] = entry.value;
    }
    if (headers != null) {
      for (final entry in headers.entries) {
        req.headers[entry.key] = entry.value;
      }
    }

    if (body != null) {
      final hasContentType = req.headers.keys
          .any((key) => key.toLowerCase() == 'content-type');
      if (!hasContentType) {
        req.headers['Content-Type'] = 'application/json';
      }
      req.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      final streamed = await _httpClient.send(req).timeout(_timeout);
      response = await http.Response.fromStream(streamed).timeout(_timeout);
    } on TimeoutException catch (error) {
      throw AutotouchException(
        'Autotouch API request timed out after ${_timeout.inMilliseconds}ms.',
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw AutotouchException(
        'Autotouch API network error: ${error.message}',
        cause: error,
      );
    } on AutotouchException {
      rethrow;
    } catch (error) {
      throw AutotouchException(
        'Autotouch API request failed: $error',
        cause: error,
      );
    }

    final parsedBody = _parseResponseBody(response);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final requestId = response.headers['x-request-id'];
      final message = formatApiErrorMessage(
        response.statusCode,
        response.reasonPhrase,
        parsedBody,
      );
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw AutotouchAuthException(
          message,
          statusCode: response.statusCode,
          reasonPhrase: response.reasonPhrase,
          body: parsedBody,
          requestId: requestId,
        );
      }
      throw AutotouchApiException(
        message,
        statusCode: response.statusCode,
        reasonPhrase: response.reasonPhrase,
        body: parsedBody,
        requestId: requestId,
      );
    }

    return parsedBody;
  }

  /// Executes an authenticated request and verifies the decoded response is a
  /// JSON object map.
  Future<Map<String, Object?>> requestJsonObject(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final decoded = await request(
      method,
      path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
    );
    if (decoded == null) {
      return const <String, Object?>{};
    }
    if (decoded is Map) {
      return asJsonMap(decoded);
    }
    throw AutotouchException(
      'Expected a JSON object response from $method $path.',
    );
  }

  /// Closes the underlying `http.Client` if it was created by this instance.
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }

  Uri _buildUri(String path, Map<String, Object?>? queryParameters) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final baseUri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return baseUri;
    }
    final merged = <String, String>{...baseUri.queryParameters};
    for (final entry in queryParameters.entries) {
      if (entry.value != null) {
        merged[entry.key] = entry.value.toString();
      }
    }
    return baseUri.replace(queryParameters: merged);
  }

  static Object? _parseResponseBody(http.Response response) {
    if (response.statusCode == 204 || response.statusCode == 205) {
      return null;
    }
    final text = response.body;
    if (text.trim().isEmpty) {
      return null;
    }
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }

  static String _validateApiKey(String apiKey) {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      throw const AutotouchAuthException(
        'Missing Autotouch API key. Pass a non-empty apiKey to '
        'AutotouchClient.',
      );
    }
    return trimmed;
  }

  static String _validateBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final parsed = Uri.tryParse(trimmed);
    if (trimmed.isEmpty ||
        parsed == null ||
        (parsed.scheme != 'https' && parsed.scheme != 'http') ||
        parsed.host.isEmpty) {
      throw const AutotouchException(
        'baseUrl must be a valid http:// or https:// URL.',
      );
    }
    return trimmed;
  }

  static Duration _validateTimeout(Duration timeout) {
    if (timeout <= Duration.zero) {
      throw const AutotouchException('timeout must be a positive duration.');
    }
    return timeout;
  }
}
