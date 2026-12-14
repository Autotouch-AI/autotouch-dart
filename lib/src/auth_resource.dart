/// Authentication endpoints for the Autotouch AI REST API.
library;

import 'client.dart';
import 'models.dart';

/// Endpoints for verifying API credentials and inspecting granted scopes.
class AuthResource {
  /// Creates an [AuthResource] bound to [_client].
  const AuthResource(this._client);

  final AutotouchClient _client;

  /// Verifies the configured API key via `GET /auth/check`.
  ///
  /// Returns authentication metadata, organization ID, and granted scopes.
  Future<AuthCheckResult> check() async {
    final json = await _client.requestJsonObject('GET', '/auth/check');
    return AuthCheckResult.fromJson(json);
  }
}
