/// Internal parsing, validation, and serialization utilities.
library;

import 'models.dart';

/// Validates and trims a single non-empty identifier string.
String normalizeId(String value, String label) {
  final cleaned = value.trim();
  if (cleaned.isEmpty) {
    throw ArgumentError.value(
        value, label, '$label must be a non-empty string.');
  }
  return cleaned;
}

/// Validates, trims, and deduplicates a collection of identifier strings.
List<String> normalizeIds(Iterable<String> values, String label) {
  final result = <String>[];
  final seen = <String>{};
  for (final item in values) {
    final trimmed = item.trim();
    if (trimmed.isEmpty || !seen.add(trimmed)) {
      continue;
    }
    result.add(trimmed);
  }
  if (result.isEmpty) {
    throw ArgumentError.value(
      values,
      label,
      '$label must contain at least one non-empty ID.',
    );
  }
  return result;
}

/// Converts a dynamic [Map] into a string-keyed JSON map.
Map<String, Object?> asJsonMap(Object? value) {
  if (value is! Map) {
    return const <String, Object?>{};
  }
  return <String, Object?>{
    for (final entry in value.entries) entry.key.toString(): entry.value,
  };
}

/// Safely extracts a [String] value.
String? asString(Object? value) => value is String ? value : null;

/// Safely extracts a [bool] value.
bool? asBool(Object? value) => value is bool ? value : null;

/// Safely extracts an [int] value.
int? asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

/// Safely extracts a list of strings.
List<String> asStringList(Object? value) {
  if (value is! List) {
    return const <String>[];
  }
  return List<String>.unmodifiable(
    value.whereType<String>(),
  );
}

/// Serializes an employee count (`String` or `num`) as a string.
String serializeEmployeeCount(Object value) {
  if (value is String) {
    return value;
  }
  if (value is num) {
    return value.toString();
  }
  throw ArgumentError.value(
    value,
    'employeeCount',
    'employeeCount must be a String or num.',
  );
}

/// Serializes a contact-channel item (`String`, [EmailAddressEntry],
/// [PhoneNumberEntry], or `Map<String, Object?>`) for JSON transport.
Object serializeContactChannel(Object item) {
  if (item is String) {
    return item;
  }
  if (item is EmailAddressEntry) {
    return item.toJson();
  }
  if (item is PhoneNumberEntry) {
    return item.toJson();
  }
  if (item is Map) {
    return asJsonMap(item);
  }
  throw ArgumentError.value(
    item,
    'item',
    'Contact channel items must be a String, EmailAddressEntry, '
        'PhoneNumberEntry, or Map.',
  );
}

/// Returns `true` if [lead] matches [targetEmailLower] on its top-level email
/// or any entry in `email_addresses`.
bool leadMatchesEmail(Lead lead, String targetEmailLower) {
  final topEmail = lead.email;
  if (topEmail != null && topEmail.trim().toLowerCase() == targetEmailLower) {
    return true;
  }
  for (final entry in lead.emailAddresses) {
    for (final candidate in <String?>[
      entry.address,
      entry.email,
      entry.value
    ]) {
      if (candidate != null &&
          candidate.trim().toLowerCase() == targetEmailLower) {
        return true;
      }
    }
  }
  return false;
}
