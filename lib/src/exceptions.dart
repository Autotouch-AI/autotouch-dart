/// Exception hierarchy for the Autotouch AI Dart SDK.
library;

/// Base exception thrown by the Autotouch SDK.
class AutotouchException implements Exception {
  /// Creates an [AutotouchException] with a human-readable [message] and
  /// optional underlying [cause].
  const AutotouchException(this.message, {this.cause});

  /// Human-readable error description.
  final String message;

  /// Underlying error or exception that caused this failure, if any.
  final Object? cause;

  @override
  String toString() => 'AutotouchException: $message';
}

/// Exception thrown when the Autotouch API responds with a non-2xx HTTP status.
class AutotouchApiException extends AutotouchException {
  /// Creates an [AutotouchApiException] from an HTTP error response.
  const AutotouchApiException(
    super.message, {
    required this.statusCode,
    this.reasonPhrase,
    this.body,
    this.requestId,
    super.cause,
  });

  /// HTTP status code returned by the API.
  final int statusCode;

  /// HTTP reason phrase returned by the server, if present.
  final String? reasonPhrase;

  /// Parsed JSON body or raw response text, if available.
  final Object? body;

  /// Server request ID from the `x-request-id` header, if present.
  final String? requestId;

  @override
  String toString() => 'AutotouchApiException ($statusCode): $message';
}

/// Exception thrown when authentication or authorization fails (missing API
/// key, HTTP 401, or HTTP 403).
class AutotouchAuthException extends AutotouchApiException {
  /// Creates an [AutotouchAuthException].
  const AutotouchAuthException(
    super.message, {
    super.statusCode = 401,
    super.reasonPhrase = 'Unauthorized',
    super.body,
    super.requestId,
    super.cause,
  });

  @override
  String toString() => 'AutotouchAuthException ($statusCode): $message';
}

/// Formats a readable error message from an Autotouch API error response.
String formatApiErrorMessage(
  int statusCode,
  String? reasonPhrase,
  Object? body,
) {
  final detail = _extractErrorDetail(body);
  if (detail != null) {
    return 'Autotouch API error ($statusCode): $detail';
  }
  final suffix = reasonPhrase != null && reasonPhrase.isNotEmpty
      ? ' $reasonPhrase'
      : '';
  return 'Autotouch API error ($statusCode$suffix)';
}

String? _extractErrorDetail(Object? body) {
  if (body is String) {
    final trimmed = body.trim();
    return trimmed.isNotEmpty ? trimmed : null;
  }
  if (body is! Map) {
    return null;
  }

  final detail = body['detail'];
  if (detail is String && detail.trim().isNotEmpty) {
    return detail.trim();
  }
  if (detail is List && detail.isNotEmpty) {
    final parts = <String>[];
    for (final item in detail) {
      if (item is String && item.trim().isNotEmpty) {
        parts.add(item.trim());
      } else if (item is Map) {
        final msg = item['msg'];
        final loc = item['loc'];
        final locText = loc is List
            ? loc.map((part) => part.toString()).join('.')
            : null;
        if (locText != null &&
            locText.isNotEmpty &&
            msg is String &&
            msg.isNotEmpty) {
          parts.add('$locText: $msg');
        } else if (msg is String && msg.isNotEmpty) {
          parts.add(msg);
        }
      }
    }
    if (parts.isNotEmpty) {
      return parts.join('; ');
    }
  }

  final message = body['message'];
  if (message is String && message.trim().isNotEmpty) {
    return message.trim();
  }

  final error = body['error'];
  if (error is String && error.trim().isNotEmpty) {
    return error.trim();
  }

  return null;
}
