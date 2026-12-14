/// Leads endpoints for the Autotouch AI REST API.
library;

import 'client.dart';
import 'internal.dart';
import 'models.dart';

const Set<String> _nonPutUpsertKeys = <String>{
  'email',
  'phone_number',
  'primary_phone',
  'custom_fields',
};

/// Endpoints for creating, fetching, updating, merging contact channels on,
/// querying, upserting, and deleting leads.
class LeadsResource {
  /// Creates a [LeadsResource] bound to [_client].
  const LeadsResource(this._client);

  final AutotouchClient _client;

  /// Creates a new lead via `POST /leads/`.
  Future<Lead> create({
    String? email,
    String? firstName,
    String? lastName,
    String? title,
    String? companyName,
    String? companyDomain,
    String? linkedinUrl,
    String? phoneNumber,
    String? primaryPhone,
    String? city,
    String? state,
    String? country,
    String? location,
    String? leadStatus,
    String? notes,
    Map<String, Object?>? customFields,
    Map<String, Object?>? extra,
  }) async {
    final body = <String, Object?>{
      if (extra != null) ...extra,
      if (email != null) 'email': email,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (title != null) 'title': title,
      if (companyName != null) 'company_name': companyName,
      if (companyDomain != null) 'company_domain': companyDomain,
      if (linkedinUrl != null) 'linkedin_url': linkedinUrl,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (primaryPhone != null) 'primary_phone': primaryPhone,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (location != null) 'location': location,
      if (leadStatus != null) 'lead_status': leadStatus,
      if (notes != null) 'notes': notes,
      if (customFields != null) 'custom_fields': customFields,
    };

    final json = await _client.requestJsonObject(
      'POST',
      '/leads/',
      body: body,
    );
    return Lead.fromJson(json);
  }

  /// Fetches a single lead by ID via `GET /leads/{id}`.
  Future<Lead> get(String leadId) async {
    final normalizedId = normalizeId(leadId, 'leadId');
    final json = await _client.requestJsonObject(
      'GET',
      '/leads/${Uri.encodeComponent(normalizedId)}',
    );
    return Lead.fromJson(json);
  }

  /// Updates scalar profile fields on an existing lead via `PUT /leads/{id}`.
  ///
  /// Contact channels (additional email addresses and phone numbers) are
  /// managed through [addContactChannels] (`POST /leads/{id}/contact-channels`).
  Future<Lead> update(
    String leadId, {
    String? firstName,
    String? lastName,
    String? title,
    String? companyName,
    String? companyDomain,
    String? linkedinUrl,
    String? city,
    String? state,
    String? country,
    String? location,
    String? leadStatus,
    String? notes,
    Map<String, Object?>? extra,
  }) async {
    final normalizedId = normalizeId(leadId, 'leadId');
    final body = <String, Object?>{
      if (extra != null) ...extra,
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
    };

    final json = await _client.requestJsonObject(
      'PUT',
      '/leads/${Uri.encodeComponent(normalizedId)}',
      body: body,
    );
    return Lead.fromJson(json);
  }

  /// Merges email addresses and/or phone numbers into an existing lead via
  /// `POST /leads/{id}/contact-channels` without overwriting existing entries.
  ///
  /// Each item in [emails], [emailAddresses], [phones], or [phoneNumbers] may
  /// be a `String`, [EmailAddressEntry], [PhoneNumberEntry], or
  /// `Map<String, Object?>`. At least one channel list must be provided.
  Future<AddContactChannelsResult> addContactChannels(
    String leadId, {
    List<Object>? emails,
    List<Object>? emailAddresses,
    List<Object>? phones,
    List<Object>? phoneNumbers,
  }) async {
    final normalizedId = normalizeId(leadId, 'leadId');
    final body = <String, Object?>{
      if (emails != null)
        'emails': emails.map(serializeContactChannel).toList(),
      if (emailAddresses != null)
        'email_addresses': emailAddresses.map(serializeContactChannel).toList(),
      if (phones != null)
        'phones': phones.map(serializeContactChannel).toList(),
      if (phoneNumbers != null)
        'phone_numbers': phoneNumbers.map(serializeContactChannel).toList(),
    };

    if (body.isEmpty) {
      throw ArgumentError(
        'Provide at least one of emails, emailAddresses, phones, or '
        'phoneNumbers.',
      );
    }

    final json = await _client.requestJsonObject(
      'POST',
      '/leads/${Uri.encodeComponent(normalizedId)}/contact-channels',
      body: body,
    );
    return AddContactChannelsResult.fromJson(json);
  }

  /// Queries leads via `POST /leads/query`.
  ///
  /// Lead emails returned by this endpoint appear in
  /// `email_addresses[].address` (accessible through [Lead.emailAddresses] and
  /// [Lead.primaryEmail]).
  Future<LeadQueryResult> query({
    String? search,
    Map<String, Object?>? filter,
    List<Map<String, Object?>>? sort,
    int limit = 25,
    String? cursor,
    bool? includeCount,
    bool? includeResearchData,
    List<String>? visibleColumns,
    Map<String, Object?>? extra,
  }) async {
    if (limit < 1) {
      throw RangeError.value(
        limit,
        'limit',
        'limit must be an integer greater than or equal to 1.',
      );
    }

    final pagination = <String, Object?>{
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    };

    final body = <String, Object?>{
      if (extra != null) ...extra,
      'pagination': pagination,
      if (search != null) 'search': search,
      if (filter != null) 'filter': filter,
      if (sort != null) 'sort': sort,
      if (includeCount != null) 'include_count': includeCount,
      if (includeResearchData != null)
        'include_research_data': includeResearchData,
      if (visibleColumns != null) 'visible_columns': visibleColumns,
    };

    final json = await _client.requestJsonObject(
      'POST',
      '/leads/query',
      body: body,
    );
    return LeadQueryResult.fromJson(json);
  }

  /// Finds a lead by exact case-insensitive email match (checking both `email`
  /// and `email_addresses[].address`) and updates its scalar profile fields via
  /// `PUT /leads/{id}`, or creates a new lead via `POST /leads/` when no match
  /// exists.
  Future<Lead> upsertByEmail(
    String email, {
    String? firstName,
    String? lastName,
    String? title,
    String? companyName,
    String? companyDomain,
    String? linkedinUrl,
    String? phoneNumber,
    String? primaryPhone,
    String? city,
    String? state,
    String? country,
    String? location,
    String? leadStatus,
    String? notes,
    Map<String, Object?>? customFields,
    Map<String, Object?>? extra,
  }) async {
    final normalizedEmail = normalizeId(email, 'email');
    final targetLower = normalizedEmail.toLowerCase();

    final page = await query(search: normalizedEmail, limit: 25);

    Lead? existingLead;
    String? existingId;
    for (final candidate in page.leads) {
      if (leadMatchesEmail(candidate, targetLower)) {
        final rawId = candidate.id?.trim();
        if (rawId != null && rawId.isNotEmpty) {
          existingLead = candidate;
          existingId = rawId;
          break;
        }
      }
    }

    if (existingId != null) {
      final filteredExtra = <String, Object?>{};
      if (extra != null) {
        for (final entry in extra.entries) {
          if (entry.value != null && !_nonPutUpsertKeys.contains(entry.key)) {
            filteredExtra[entry.key] = entry.value;
          }
        }
      }

      final hasScalarFields = firstName != null ||
          lastName != null ||
          title != null ||
          companyName != null ||
          companyDomain != null ||
          linkedinUrl != null ||
          city != null ||
          state != null ||
          country != null ||
          location != null ||
          leadStatus != null ||
          notes != null ||
          filteredExtra.isNotEmpty;

      if (hasScalarFields) {
        return update(
          existingId,
          firstName: firstName,
          lastName: lastName,
          title: title,
          companyName: companyName,
          companyDomain: companyDomain,
          linkedinUrl: linkedinUrl,
          city: city,
          state: state,
          country: country,
          location: location,
          leadStatus: leadStatus,
          notes: notes,
          extra: filteredExtra.isEmpty ? null : filteredExtra,
        );
      }

      return existingLead ?? await get(existingId);
    }

    return create(
      email: normalizedEmail,
      firstName: firstName,
      lastName: lastName,
      title: title,
      companyName: companyName,
      companyDomain: companyDomain,
      linkedinUrl: linkedinUrl,
      phoneNumber: phoneNumber,
      primaryPhone: primaryPhone,
      city: city,
      state: state,
      country: country,
      location: location,
      leadStatus: leadStatus,
      notes: notes,
      customFields: customFields,
      extra: extra,
    );
  }

  /// Deletes one or more leads by ID via `POST /leads/delete`.
  Future<BulkDeleteResult> delete(Iterable<String> leadIds) async {
    final ids = normalizeIds(leadIds, 'leadIds');
    final json = await _client.requestJsonObject(
      'POST',
      '/leads/delete',
      body: <String, Object?>{
        'selection': <String, Object?>{'mode': 'ids', 'ids': ids},
      },
    );
    return BulkDeleteResult.fromJson(json);
  }
}
