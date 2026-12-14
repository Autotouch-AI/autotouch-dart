# Autotouch Dart & Flutter SDK (`autotouch`)

Official Dart and Flutter SDK for [Autotouch AI](https://www.autotouch.ai).

Autotouch is the AI-first sales engagement platform for growing sales teams. AI agents research accounts, find verified emails and mobiles, build sequences and queue parallel-dialer calls. Reps approve every email and message before it goes out, and have the conversations.

- **All 6 Dart & Flutter platforms** — built on the official `package:http` client with no `dart:io` dependency, supporting Android, iOS, Linux, macOS, Web, and Windows.
- **Typed models & resources** — strongly typed responses for authentication, leads, and companies while preserving full raw JSON payloads for workspace-specific fields.
- **Structured exception hierarchy** — distinguishes authentication failures (`401`/`403`), API errors (`4xx`/`5xx`), and client/network/timeout errors.
- **Testable by default** — inject any `http.Client` (such as `MockClient` from `package:http/testing.dart`).

## Installation

### Dart

```bash
dart pub add autotouch
```

### Flutter

```bash
flutter pub add autotouch
```

## Authentication

Generate a scoped Developer API Key in [Autotouch](https://app.autotouch.ai) (**Settings → Developer API Keys**; see the [REST API Quickstart](https://www.autotouch.ai/docs/api/quickstart) for required scopes such as `leads:read`, `leads:write`, `companies:read`, and `companies:write`).

Pass your API key directly to `AutotouchClient`:

```dart
import 'package:autotouch/autotouch.dart';

Future<void> main() async {
  final client = AutotouchClient(apiKey: 'your-api-key');
  try {
    final auth = await client.auth.check();
    print('${auth.email} — scopes: ${auth.grantedScopes}');
  } finally {
    client.close();
  }
}
```

You can also customize `baseUrl`, `timeout`, `defaultHeaders`, or inject a custom `http.Client`:

```dart
import 'package:autotouch/autotouch.dart';
import 'package:http/http.dart' as http;

final httpClient = http.Client();
final client = AutotouchClient(
  apiKey: 'your-api-key',
  baseUrl: 'https://app.autotouch.ai/api',
  timeout: const Duration(seconds: 30),
  httpClient: httpClient,
);
```

## Quickstart

### Leads

```dart
import 'package:autotouch/autotouch.dart';

Future<void> manageLeads(AutotouchClient client) async {
  // Create a lead
  final lead = await client.leads.create(
    email: 'alex@acme.com',
    firstName: 'Alex',
    lastName: 'Rivera',
    title: 'VP of Sales',
    companyName: 'Acme Corp',
    companyDomain: 'acme.com',
    leadStatus: 'qualified',
  );
  final leadId = lead.id!;

  // Fetch a lead by ID
  final fetched = await client.leads.get(leadId);
  print(fetched.primaryEmail);

  // Query leads (emails are returned in email_addresses[].address)
  final page = await client.leads.query(search: 'acme.com', limit: 25);
  for (final item in page.leads) {
    print('${item.id}: ${item.emailAddresses.map((e) => e.address).toList()}');
  }

  // Update scalar profile fields on a lead
  await client.leads.update(
    leadId,
    title: 'SVP of Sales',
  );

  // Merge additional email addresses or phone numbers on a lead
  await client.leads.addContactChannels(
    leadId,
    emails: <Object>['alex.rivera@acme.com'],
    phones: <Object>['+14155550199'],
  );

  // Upsert a lead by email (updates on exact match, creates otherwise)
  await client.leads.upsertByEmail(
    'alex@acme.com',
    title: 'CRO',
    companyName: 'Acme Corp',
  );

  // Delete one or more leads
  await client.leads.delete(<String>[leadId]);
}
```

### Companies

```dart
import 'package:autotouch/autotouch.dart';

Future<void> manageCompanies(AutotouchClient client) async {
  // Create a company (numeric employeeCount is serialized to a string)
  final company = await client.companies.create(
    name: 'Acme Corp',
    domain: 'acme.com',
    industry: 'Software',
    employeeCount: 120,
    city: 'New York',
    country: 'United States',
  );
  final companyId = company.id!;

  // Fetch a company by ID
  final fetched = await client.companies.get(companyId);
  print('${fetched.name} (${fetched.domain})');

  // Query companies
  final page = await client.companies.query(
    search: 'acme.com',
    qualifiedOnly: false,
    limit: 25,
  );
  for (final item in page.companies) {
    print('${item.id}: ${item.name}');
  }

  // Update mutable company fields (domain cannot be changed via PATCH)
  await client.companies.update(
    companyId,
    industry: 'B2B SaaS',
  );

  // Delete one or more companies
  await client.companies.delete(<String>[companyId]);
}
```

### Error Handling

```dart
import 'package:autotouch/autotouch.dart';

Future<void> checkAuth(AutotouchClient client) async {
  try {
    await client.auth.check();
  } on AutotouchAuthException catch (error) {
    // HTTP 401 or 403 — invalid, expired, revoked, or under-scoped API key
    print('Authentication failed (${error.statusCode}): ${error.message}');
  } on AutotouchApiException catch (error) {
    // Any other HTTP 4xx/5xx API error
    print(
      'API error (${error.statusCode}): ${error.message} '
      '(requestId: ${error.requestId})',
    );
  } on AutotouchException catch (error) {
    // Configuration, timeout, or network error
    print('Client error: ${error.message}');
  }
}
```

## API Reference

| Method | HTTP Endpoint | Description |
| --- | --- | --- |
| `client.auth.check()` | `GET /auth/check` | Verify credentials and inspect granted scopes |
| `client.leads.create(...)` | `POST /leads/` | Create a lead |
| `client.leads.get(leadId)` | `GET /leads/{id}` | Retrieve a lead by ID |
| `client.leads.update(leadId, ...)` | `PUT /leads/{id}` | Update scalar profile fields on a lead |
| `client.leads.addContactChannels(leadId, ...)` | `POST /leads/{id}/contact-channels` | Merge email addresses and/or phone numbers into a lead |
| `client.leads.query(...)` | `POST /leads/query` | Search, filter, and paginate leads |
| `client.leads.upsertByEmail(email, ...)` | `POST /leads/query` + `PUT`/`POST` | Update matching lead by email or create a new lead |
| `client.leads.delete(leadIds)` | `POST /leads/delete` | Delete one or more leads by ID |
| `client.companies.create(...)` | `POST /companies/` | Create a company |
| `client.companies.get(companyId)` | `GET /companies/{id}` | Retrieve a company by ID |
| `client.companies.update(companyId, ...)` | `PATCH /companies/{id}` | Update mutable fields on a company (excludes `domain`) |
| `client.companies.query(...)` | `POST /companies/query` | Search, filter, and paginate companies |
| `client.companies.delete(companyIds)` | `POST /companies/delete` | Delete one or more companies by ID |

## Related Resources

- [Autotouch AI](https://www.autotouch.ai)
- [Autotouch Web App](https://app.autotouch.ai)
- [REST API Quickstart](https://www.autotouch.ai/docs/api/quickstart)
- [Integrations](https://www.autotouch.ai/integrations)
- [Autotouch CLI (`pipx install autotouch-cli`)](https://www.autotouch.ai/docs/api/cli)
- [Connect ChatGPT, Claude & MCP Clients](https://www.autotouch.ai/docs/api/connect-chatgpt-claude)

## License

MIT — see [LICENSE](https://github.com/Autotouch-AI/autotouch-dart/blob/main/LICENSE).
