import 'package:autotouch/autotouch.dart';

/// Run with:
/// `dart run --define=AUTOTOUCH_API_KEY=your-api-key example/autotouch_example.dart`
Future<void> main() async {
  const apiKey = String.fromEnvironment(
    'AUTOTOUCH_API_KEY',
    defaultValue: 'your-api-key',
  );

  final client = AutotouchClient(apiKey: apiKey);
  try {
    // 1. Verify credentials and inspect granted scopes.
    final auth = await client.auth.check();
    print('Authenticated as ${auth.email} (scopes: ${auth.grantedScopes})');

    // 2. Create and query companies.
    final company = await client.companies.create(
      name: 'Acme Corp',
      domain: 'acme.com',
      industry: 'Software',
      employeeCount: 120,
      city: 'New York',
      country: 'United States',
    );
    print('Created company ${company.id}: ${company.name}');

    // 3. Create, update, and enrich a lead's contact channels.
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

    await client.leads.update(leadId, title: 'SVP of Sales');
    await client.leads.addContactChannels(
      leadId,
      emails: <Object>['alex.rivera@acme.com'],
      phones: <Object>['+14155550199'],
    );

    final page = await client.leads.query(search: 'acme.com', limit: 25);
    for (final item in page.leads) {
      print('Lead ${item.id}: ${item.primaryEmail}');
    }
  } on AutotouchAuthException catch (error) {
    print('Authentication error (${error.statusCode}): ${error.message}');
  } on AutotouchApiException catch (error) {
    print('API error (${error.statusCode}): ${error.message}');
  } on AutotouchException catch (error) {
    print('Client error: ${error.message}');
  } finally {
    client.close();
  }
}
