## 0.1.0

- Initial release of the official Dart and Flutter SDK for Autotouch AI.
- Added `AutotouchClient` with bearer authentication, configurable base URL, timeout handling, and injectable `http.Client`.
- Added `auth.check()` (`GET /auth/check`).
- Added `leads` resource: `create`, `get`, `update`, `addContactChannels`, `query`, `upsertByEmail`, and `delete`.
- Added `companies` resource: `create`, `get`, `update`, `query`, and `delete`.
- Added typed exception hierarchy: `AutotouchException`, `AutotouchApiException`, and `AutotouchAuthException`.
