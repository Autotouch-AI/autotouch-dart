/// Companies endpoints for the Autotouch AI REST API.
library;

import 'client.dart';
import 'internal.dart';
import 'models.dart';

/// Endpoints for creating, fetching, updating, querying, and deleting
/// companies.
class CompaniesResource {
  /// Creates a [CompaniesResource] bound to [_client].
  const CompaniesResource(this._client);

  final AutotouchClient _client;

  /// Creates a new company via `POST /companies/`.
  ///
  /// Numeric [employeeCount] values are automatically serialized to a `String`
  /// as required by the Autotouch REST API.
  Future<Company> create({
    String? name,
    String? domain,
    String? industry,
    Object? employeeCount,
    String? phone,
    String? linkedinUrl,
    String? location,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    String? timezone,
    Map<String, Object?>? customFields,
    Map<String, Object?>? extra,
  }) async {
    final body = <String, Object?>{
      if (extra != null) ...extra,
      if (name != null) 'name': name,
      if (domain != null) 'domain': domain,
      if (industry != null) 'industry': industry,
      if (employeeCount != null)
        'employee_count': serializeEmployeeCount(employeeCount),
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

    if (body['employee_count'] != null && body['employee_count'] is! String) {
      body['employee_count'] =
          serializeEmployeeCount(body['employee_count'] as Object);
    }

    final json = await _client.requestJsonObject(
      'POST',
      '/companies/',
      body: body,
    );
    return Company.fromJson(json);
  }

  /// Fetches a single company by ID via `GET /companies/{id}`.
  Future<Company> get(String companyId) async {
    final normalizedId = normalizeId(companyId, 'companyId');
    final json = await _client.requestJsonObject(
      'GET',
      '/companies/${Uri.encodeComponent(normalizedId)}',
    );
    return Company.fromJson(json);
  }

  /// Updates mutable fields on an existing company via `PATCH /companies/{id}`.
  ///
  /// Note that `domain` cannot be updated through `PATCH /companies/{id}`;
  /// passing `domain` in [extra] throws an [ArgumentError].
  Future<Company> update(
    String companyId, {
    String? name,
    String? industry,
    Object? employeeCount,
    String? phone,
    String? linkedinUrl,
    String? location,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    String? timezone,
    Map<String, Object?>? extra,
  }) async {
    final normalizedId = normalizeId(companyId, 'companyId');
    if (extra != null && extra['domain'] != null) {
      throw ArgumentError(
        'domain cannot be updated via PATCH /companies/{id}.',
      );
    }

    final body = <String, Object?>{
      if (extra != null) ...extra,
      if (name != null) 'name': name,
      if (industry != null) 'industry': industry,
      if (employeeCount != null)
        'employee_count': serializeEmployeeCount(employeeCount),
      if (phone != null) 'phone': phone,
      if (linkedinUrl != null) 'linkedin_url': linkedinUrl,
      if (location != null) 'location': location,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (zipCode != null) 'zip_code': zipCode,
      if (timezone != null) 'timezone': timezone,
    };

    if (body['employee_count'] != null && body['employee_count'] is! String) {
      body['employee_count'] =
          serializeEmployeeCount(body['employee_count'] as Object);
    }

    final json = await _client.requestJsonObject(
      'PATCH',
      '/companies/${Uri.encodeComponent(normalizedId)}',
      body: body,
    );
    return Company.fromJson(json);
  }

  /// Queries companies via `POST /companies/query`.
  Future<CompanyQueryResult> query({
    String? search,
    bool qualifiedOnly = false,
    Map<String, Object?>? filter,
    String? sort,
    String? order,
    int limit = 25,
    int? offset,
    String? cursor,
    bool? includeMemory,
    List<String>? columns,
    Map<String, Object?>? extra,
  }) async {
    if (limit < 1) {
      throw RangeError.value(
        limit,
        'limit',
        'limit must be an integer greater than or equal to 1.',
      );
    }

    final body = <String, Object?>{
      if (extra != null) ...extra,
      'qualified_only': qualifiedOnly,
      'limit': limit,
      if (search != null) 'search': search,
      if (filter != null) 'filter': filter,
      if (sort != null) 'sort': sort,
      if (order != null) 'order': order,
      if (offset != null) 'offset': offset,
      if (cursor != null) 'cursor': cursor,
      if (includeMemory != null) 'include_memory': includeMemory,
      if (columns != null) 'columns': columns,
    };

    final json = await _client.requestJsonObject(
      'POST',
      '/companies/query',
      body: body,
    );
    return CompanyQueryResult.fromJson(json);
  }

  /// Deletes one or more companies by ID via `POST /companies/delete`.
  Future<BulkDeleteResult> delete(Iterable<String> companyIds) async {
    final ids = normalizeIds(companyIds, 'companyIds');
    final json = await _client.requestJsonObject(
      'POST',
      '/companies/delete',
      body: <String, Object?>{
        'selection': <String, Object?>{'mode': 'ids', 'ids': ids},
      },
    );
    return BulkDeleteResult.fromJson(json);
  }
}
