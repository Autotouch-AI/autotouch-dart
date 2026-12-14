/// Official Dart and Flutter SDK for [Autotouch AI](https://www.autotouch.ai).
///
/// Manage authentication, leads, and companies via the Autotouch REST API.
library;

export 'src/auth_resource.dart' show AuthResource;
export 'src/client.dart'
    show AutotouchClient, defaultBaseUrl, defaultTimeout, sdkVersion;
export 'src/companies_resource.dart' show CompaniesResource;
export 'src/exceptions.dart'
    show AutotouchApiException, AutotouchAuthException, AutotouchException;
export 'src/leads_resource.dart' show LeadsResource;
export 'src/models.dart'
    show
        AddContactChannelsResult,
        AuthCheckResult,
        BulkDeleteResult,
        Company,
        CompanyQueryResult,
        EmailAddressEntry,
        Lead,
        LeadQueryResult,
        PhoneNumberEntry;
