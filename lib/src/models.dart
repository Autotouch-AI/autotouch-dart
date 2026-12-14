/// Typed data models returned by the Autotouch AI REST API.
library;

import 'internal.dart';

/// Response returned by `GET /auth/check`.
class AuthCheckResult {
  /// Creates an [AuthCheckResult].
  const AuthCheckResult({
    required this.ok,
    this.authType,
    this.userId,
    this.email,
    this.organizationId,
    this.apiKeyId,
    this.apiKeyName,
    this.grantedScopes = const <String>[],
    this.missingSalesScopes,
    this.raw = const <String, Object?>{},
  });

  /// Parses an [AuthCheckResult] from a JSON object.
  factory AuthCheckResult.fromJson(Map<String, Object?> json) {
    final rawMissing = json['missing_sales_scopes'];
    return AuthCheckResult(
      ok: asBool(json['ok']) ?? false,
      authType: asString(json['auth_type']),
      userId: asString(json['user_id']),
      email: asString(json['email']),
      organizationId: asString(json['organization_id']),
      apiKeyId: asString(json['api_key_id']),
      apiKeyName: asString(json['api_key_name']),
      grantedScopes: asStringList(json['granted_scopes']),
      missingSalesScopes: rawMissing == null ? null : asStringList(rawMissing),
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Whether the API key was validated successfully.
  final bool ok;

  /// Authentication mechanism (for example, `developer_api_key`).
  final String? authType;

  /// Authenticated user identifier.
  final String? userId;

  /// Email address associated with the authenticated principal.
  final String? email;

  /// Organization / workspace identifier.
  final String? organizationId;

  /// Developer API key identifier.
  final String? apiKeyId;

  /// Developer API key name.
  final String? apiKeyName;

  /// Scopes granted to the API key.
  final List<String> grantedScopes;

  /// Sales scopes missing from the API key, if reported by the server.
  final List<String>? missingSalesScopes;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;

  /// Converts this result to a JSON-serializable map.
  Map<String, Object?> toJson() => <String, Object?>{
        ...raw,
        'ok': ok,
        if (authType != null) 'auth_type': authType,
        if (userId != null) 'user_id': userId,
        if (email != null) 'email': email,
        if (organizationId != null) 'organization_id': organizationId,
        if (apiKeyId != null) 'api_key_id': apiKeyId,
        if (apiKeyName != null) 'api_key_name': apiKeyName,
        'granted_scopes': grantedScopes,
        if (missingSalesScopes != null)
          'missing_sales_scopes': missingSalesScopes,
      };
}

/// Email address entry on a lead record or contact-channel payload.
class EmailAddressEntry {
  /// Creates an [EmailAddressEntry].
  const EmailAddressEntry({
    this.address,
    this.email,
    this.value,
    this.type,
    this.provider,
    this.primary,
    this.isPrimary,
    this.verified,
    this.discoveredAt,
    this.raw = const <String, Object?>{},
  });

  /// Parses an [EmailAddressEntry] from a JSON object or bare email string.
  factory EmailAddressEntry.fromJson(Object? json) {
    if (json is String) {
      return EmailAddressEntry(
        address: json,
        raw: Map<String, Object?>.unmodifiable(<String, Object?>{
          'address': json,
        }),
      );
    }
    final map = asJsonMap(json);
    return EmailAddressEntry(
      address: asString(map['address']),
      email: asString(map['email']),
      value: asString(map['value']),
      type: asString(map['type']),
      provider: asString(map['provider']),
      primary: asBool(map['primary']),
      isPrimary: asBool(map['is_primary']),
      verified: asBool(map['verified']),
      discoveredAt: asString(map['discovered_at']),
      raw: Map<String, Object?>.unmodifiable(map),
    );
  }

  /// Email address returned by `POST /leads/query` and lead endpoints.
  final String? address;

  /// Alternative `email` key when present.
  final String? email;

  /// Alternative `value` key when present.
  final String? value;

  /// Optional label or type (for example, `work` or `personal`).
  final String? type;

  /// Source provider that supplied this email.
  final String? provider;

  /// Whether this is the primary email address.
  final bool? primary;

  /// Alias for [primary] when present.
  final bool? isPrimary;

  /// Whether this email address has been verified.
  final bool? verified;

  /// ISO-8601 timestamp when this email was recorded.
  final String? discoveredAt;

  /// Full decoded JSON payload for this entry.
  final Map<String, Object?> raw;

  /// Best available email address string across `address`, `email`, and
  /// `value`.
  String? get resolvedAddress {
    for (final candidate in <String?>[address, email, value]) {
      if (candidate != null && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  /// Converts this entry to a JSON-serializable map.
  Map<String, Object?> toJson() => <String, Object?>{
        ...raw,
        if (address != null) 'address': address,
        if (email != null) 'email': email,
        if (value != null) 'value': value,
        if (type != null) 'type': type,
        if (provider != null) 'provider': provider,
        if (primary != null) 'primary': primary,
        if (isPrimary != null) 'is_primary': isPrimary,
        if (verified != null) 'verified': verified,
        if (discoveredAt != null) 'discovered_at': discoveredAt,
      };
}

/// Phone number entry on a lead record or contact-channel payload.
class PhoneNumberEntry {
  /// Creates a [PhoneNumberEntry].
  const PhoneNumberEntry({
    this.number,
    this.phone,
    this.value,
    this.type,
    this.primary,
    this.isPrimary,
    this.raw = const <String, Object?>{},
  });

  /// Parses a [PhoneNumberEntry] from a JSON object or bare phone string.
  factory PhoneNumberEntry.fromJson(Object? json) {
    if (json is String) {
      return PhoneNumberEntry(
        number: json,
        raw: Map<String, Object?>.unmodifiable(<String, Object?>{
          'number': json,
        }),
      );
    }
    final map = asJsonMap(json);
    return PhoneNumberEntry(
      number: asString(map['number']),
      phone: asString(map['phone']),
      value: asString(map['value']),
      type: asString(map['type']),
      primary: asBool(map['primary']),
      isPrimary: asBool(map['is_primary']),
      raw: Map<String, Object?>.unmodifiable(map),
    );
  }

  /// Phone number string.
  final String? number;

  /// Alternative `phone` key when present.
  final String? phone;

  /// Alternative `value` key when present.
  final String? value;

  /// Optional phone type (for example, `mobile`, `direct`, or `work`).
  final String? type;

  /// Whether this is the primary phone number.
  final bool? primary;

  /// Alias for [primary] when present.
  final bool? isPrimary;

  /// Full decoded JSON payload for this entry.
  final Map<String, Object?> raw;

  /// Best available phone number string across `number`, `phone`, and `value`.
  String? get resolvedNumber {
    for (final candidate in <String?>[number, phone, value]) {
      if (candidate != null && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  /// Converts this entry to a JSON-serializable map.
  Map<String, Object?> toJson() => <String, Object?>{
        ...raw,
        if (number != null) 'number': number,
        if (phone != null) 'phone': phone,
        if (value != null) 'value': value,
        if (type != null) 'type': type,
        if (primary != null) 'primary': primary,
        if (isPrimary != null) 'is_primary': isPrimary,
      };
}

/// Lead record returned by the Autotouch API.
class Lead {
  /// Creates a [Lead].
  const Lead({
    this.id,
    this.email,
    this.emailAddresses = const <EmailAddressEntry>[],
    this.phoneNumbers = const <PhoneNumberEntry>[],
    this.firstName,
    this.lastName,
    this.title,
    this.companyName,
    this.companyDomain,
    this.linkedinUrl,
    this.city,
    this.state,
    this.country,
    this.location,
    this.leadStatus,
    this.notes,
    this.customFields,
    this.raw = const <String, Object?>{},
  });

  /// Parses a [Lead] from a JSON object.
  factory Lead.fromJson(Map<String, Object?> json) {
    final rawEmails = json['email_addresses'];
    final parsedEmails = rawEmails is List
        ? List<EmailAddressEntry>.unmodifiable(
            rawEmails.map(EmailAddressEntry.fromJson),
          )
        : const <EmailAddressEntry>[];

    final rawPhones = json['phone_numbers'];
    final parsedPhones = rawPhones is List
        ? List<PhoneNumberEntry>.unmodifiable(
            rawPhones.map(PhoneNumberEntry.fromJson),
          )
        : const <PhoneNumberEntry>[];

    final rawCustom = json['custom_fields'];
    final parsedCustom = rawCustom is Map
        ? Map<String, Object?>.unmodifiable(asJsonMap(rawCustom))
        : null;

    return Lead(
      id: asString(json['id']) ?? asString(json['_id']),
      email: asString(json['email']),
      emailAddresses: parsedEmails,
      phoneNumbers: parsedPhones,
      firstName: asString(json['first_name']),
      lastName: asString(json['last_name']),
      title: asString(json['title']),
      companyName: asString(json['company_name']),
      companyDomain: asString(json['company_domain']),
      linkedinUrl: asString(json['linkedin_url']),
      city: asString(json['city']),
      state: asString(json['state']),
      country: asString(json['country']),
      location: asString(json['location']),
      leadStatus: asString(json['lead_status']),
      notes: asString(json['notes']),
      customFields: parsedCustom,
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Lead identifier (`id` or fallback `_id`).
  final String? id;

  /// Top-level email address, when present.
  final String? email;

  /// Structured email addresses returned by lead endpoints and
  /// `POST /leads/query`.
  final List<EmailAddressEntry> emailAddresses;

  /// Structured phone numbers associated with the lead.
  final List<PhoneNumberEntry> phoneNumbers;

  /// Lead first name.
  final String? firstName;

  /// Lead last name.
  final String? lastName;

  /// Job title.
  final String? title;

  /// Associated company name.
  final String? companyName;

  /// Associated company domain.
  final String? companyDomain;

  /// LinkedIn profile URL.
  final String? linkedinUrl;

  /// City.
  final String? city;

  /// State or region.
  final String? state;

  /// Country.
  final String? country;

  /// Combined location string.
  final String? location;

  /// Lead lifecycle status.
  final String? leadStatus;

  /// Free-form notes.
  final String? notes;

  /// Custom field values.
  final Map<String, Object?>? customFields;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;

  /// Returns [email] when present, otherwise the first non-empty address in
  /// [emailAddresses].
  String? get primaryEmail {
    if (email != null && email!.trim().isNotEmpty) {
      return email!.trim();
    }
    for (final entry in emailAddresses) {
      final resolved = entry.resolvedAddress;
      if (resolved != null) {
        return resolved;
      }
    }
    return null;
  }

  /// Converts this lead to a JSON-serializable map.
  Map<String, Object?> toJson() => <String, Object?>{
        ...raw,
        if (id != null) 'id': id,
        if (email != null) 'email': email,
        if (emailAddresses.isNotEmpty)
          'email_addresses': emailAddresses.map((e) => e.toJson()).toList(),
        if (phoneNumbers.isNotEmpty)
          'phone_numbers': phoneNumbers.map((p) => p.toJson()).toList(),
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (title != null) 'title': title,
        if (companyName != null) 'company_name': companyName,
        if (companyDomain != null) 'company_domain': companyDomain,
        if (linkedinUrl != null) 'linkedin_url': linkedinUrl,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (country != null) 'country': country,
        if (location != null) 'location': location,
        if (leadStatus != null) 'lead_status': leadStatus,
        if (notes != null) 'notes': notes,
        if (customFields != null) 'custom_fields': customFields,
      };
}

/// Response returned by `POST /leads/query`.
class LeadQueryResult {
  /// Creates a [LeadQueryResult].
  const LeadQueryResult({
    this.leads = const <Lead>[],
    this.nextCursor,
    this.hasMore = false,
    this.totalCount,
    this.raw = const <String, Object?>{},
  });

  /// Parses a [LeadQueryResult] from a JSON object.
  factory LeadQueryResult.fromJson(Map<String, Object?> json) {
    final rawLeads = json['leads'];
    final leads = rawLeads is List
        ? List<Lead>.unmodifiable(
            rawLeads
                .whereType<Map>()
                .map((item) => Lead.fromJson(asJsonMap(item))),
          )
        : const <Lead>[];
    return LeadQueryResult(
      leads: leads,
      nextCursor: asString(json['next_cursor']),
      hasMore: asBool(json['has_more']) ?? false,
      totalCount: asInt(json['total_count']),
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Matching lead records for this page.
  final List<Lead> leads;

  /// Cursor for requesting the next page, if available.
  final String? nextCursor;

  /// Whether additional leads exist beyond this page.
  final bool hasMore;

  /// Total matching lead count, when requested.
  final int? totalCount;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;
}

/// Response returned by `POST /leads/{id}/contact-channels`.
class AddContactChannelsResult {
  /// Creates an [AddContactChannelsResult].
  const AddContactChannelsResult({
    this.lead,
    this.raw = const <String, Object?>{},
  });

  /// Parses an [AddContactChannelsResult] from a JSON object.
  factory AddContactChannelsResult.fromJson(Map<String, Object?> json) {
    final rawLead = json['lead'];
    return AddContactChannelsResult(
      lead: rawLead is Map ? Lead.fromJson(asJsonMap(rawLead)) : null,
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Updated lead record returned by the API.
  final Lead? lead;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;
}

/// Company record returned by the Autotouch API.
class Company {
  /// Creates a [Company].
  const Company({
    this.id,
    this.name,
    this.domain,
    this.industry,
    this.employeeCount,
    this.phone,
    this.linkedinUrl,
    this.location,
    this.city,
    this.state,
    this.country,
    this.zipCode,
    this.timezone,
    this.customFields,
    this.raw = const <String, Object?>{},
  });

  /// Parses a [Company] from a JSON object.
  factory Company.fromJson(Map<String, Object?> json) {
    final rawEmployeeCount = json['employee_count'];
    final employeeCount =
        rawEmployeeCount == null ? null : rawEmployeeCount.toString();

    final rawCustom = json['custom_fields'];
    final parsedCustom = rawCustom is Map
        ? Map<String, Object?>.unmodifiable(asJsonMap(rawCustom))
        : null;

    return Company(
      id: asString(json['id']) ?? asString(json['_id']),
      name: asString(json['name']),
      domain: asString(json['domain']),
      industry: asString(json['industry']),
      employeeCount: employeeCount,
      phone: asString(json['phone']),
      linkedinUrl: asString(json['linkedin_url']),
      location: asString(json['location']),
      city: asString(json['city']),
      state: asString(json['state']),
      country: asString(json['country']),
      zipCode: asString(json['zip_code']),
      timezone: asString(json['timezone']),
      customFields: parsedCustom,
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Company identifier (`id` or fallback `_id`).
  final String? id;

  /// Company name.
  final String? name;

  /// Company domain (for example, `acme.com`).
  final String? domain;

  /// Industry classification.
  final String? industry;

  /// Employee count or range string.
  final String? employeeCount;

  /// Company phone number.
  final String? phone;

  /// LinkedIn company page URL.
  final String? linkedinUrl;

  /// Combined location string.
  final String? location;

  /// City.
  final String? city;

  /// State or region.
  final String? state;

  /// Country.
  final String? country;

  /// Postal or ZIP code.
  final String? zipCode;

  /// IANA timezone identifier.
  final String? timezone;

  /// Custom field values.
  final Map<String, Object?>? customFields;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;

  /// Converts this company to a JSON-serializable map.
  Map<String, Object?> toJson() => <String, Object?>{
        ...raw,
        if (id != null) 'id': id,
        if (name != null) 'name': name,
        if (domain != null) 'domain': domain,
        if (industry != null) 'industry': industry,
        if (employeeCount != null) 'employee_count': employeeCount,
        if (phone != null) 'phone': phone,
        if (linkedinUrl != null) 'linkedin_url': linkedinUrl,
        if (location != null) 'location': location,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (country != null) 'country': country,
        if (zipCode != null) 'zip_code': zipCode,
        if (timezone != null) 'timezone': timezone,
        if (customFields != null) 'custom_fields': customFields,
      };
}

/// Response returned by `POST /companies/query`.
class CompanyQueryResult {
  /// Creates a [CompanyQueryResult].
  const CompanyQueryResult({
    this.companies = const <Company>[],
    this.nextCursor,
    this.hasMore = false,
    this.totalCount,
    this.raw = const <String, Object?>{},
  });

  /// Parses a [CompanyQueryResult] from a JSON object.
  factory CompanyQueryResult.fromJson(Map<String, Object?> json) {
    final rawCompanies = json['companies'];
    final companies = rawCompanies is List
        ? List<Company>.unmodifiable(
            rawCompanies
                .whereType<Map>()
                .map((item) => Company.fromJson(asJsonMap(item))),
          )
        : const <Company>[];
    return CompanyQueryResult(
      companies: companies,
      nextCursor: asString(json['next_cursor']),
      hasMore: asBool(json['has_more']) ?? false,
      totalCount: asInt(json['total_count']),
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Matching company records for this page.
  final List<Company> companies;

  /// Cursor for requesting the next page, if available.
  final String? nextCursor;

  /// Whether additional companies exist beyond this page.
  final bool hasMore;

  /// Total matching company count, when available.
  final int? totalCount;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;
}

/// Response returned by bulk delete endpoints (`POST /leads/delete` and
/// `POST /companies/delete`).
class BulkDeleteResult {
  /// Creates a [BulkDeleteResult].
  const BulkDeleteResult({
    this.success,
    this.status,
    this.jobId,
    this.taskId,
    this.operationRunId,
    this.selectionResolved,
    this.matchedCount,
    this.queuedCount,
    this.message,
    this.raw = const <String, Object?>{},
  });

  /// Parses a [BulkDeleteResult] from a JSON object.
  factory BulkDeleteResult.fromJson(Map<String, Object?> json) {
    return BulkDeleteResult(
      success: asBool(json['success']),
      status: asString(json['status']),
      jobId: asString(json['job_id']),
      taskId: asString(json['task_id']),
      operationRunId: asString(json['operation_run_id']),
      selectionResolved: asBool(json['selection_resolved']),
      matchedCount: asInt(json['matched_count']),
      queuedCount: asInt(json['queued_count']),
      message: asString(json['message']),
      raw: Map<String, Object?>.unmodifiable(json),
    );
  }

  /// Whether the delete request succeeded.
  final bool? success;

  /// Operation status (for example, `queued` or `completed`).
  final String? status;

  /// Backing bulk job identifier, when queued asynchronously.
  final String? jobId;

  /// Background task identifier, when present.
  final String? taskId;

  /// Operation run identifier, when present.
  final String? operationRunId;

  /// Whether the selection was resolved immediately.
  final bool? selectionResolved;

  /// Number of matched records, when known.
  final int? matchedCount;

  /// Number of queued records, when known.
  final int? queuedCount;

  /// Human-readable status message.
  final String? message;

  /// Full decoded JSON payload returned by the API.
  final Map<String, Object?> raw;
}
