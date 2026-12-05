import 'dart:convert';

import 'fields.dart';
import 'issue.dart';

final _idPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Parses [text] as a JSON object, or reports why it cannot.
Map<String, Object?>? parseJsonObject(String text, IssueSink sink) {
  final Object? value;
  try {
    value = jsonDecode(text);
  } on FormatException catch (e) {
    sink.error(IssueCode.invalidJson, '', 'Not valid JSON: ${e.message}.');
    return null;
  }
  if (value is! Map<String, Object?>) {
    sink.error(IssueCode.wrongType, '', 'Expected a JSON object.');
    return null;
  }
  return value;
}

/// A JSON object being read: each getter reports problems to [sink] and
/// returns null when the value cannot be used.
class JsonObject {
  /// Reads [map] as an object of [kind] (a key of [schemaObjectFields]).
  /// With a null [kind], unknown fields are not checked.
  JsonObject(this.sink, this.pointer, this.map, String? kind) {
    final known = kind == null ? null : schemaObjectFields[kind]!;
    if (known == null) return;
    for (final key in map.keys) {
      if (key != r'$schema' && !known.contains(key)) {
        sink.error(
          IssueCode.unknownField,
          at(key),
          'Unknown field "$key". Known fields: ${known.join(', ')}.',
        );
      }
    }
  }

  final IssueSink sink;
  final String pointer;
  final Map<String, Object?> map;

  String at(String key) => '$pointer/$key';

  static JsonObject? from(
    IssueSink sink,
    String pointer,
    Object? value,
    String? kind,
  ) {
    if (value is Map<String, Object?>) {
      return JsonObject(sink, pointer, value, kind);
    }
    sink.error(IssueCode.wrongType, pointer, 'Expected an object.');
    return null;
  }

  bool has(String key) => map[key] != null;

  /// The raw value, or null after reporting a missing required field.
  Object? _value(String key, {required bool required}) {
    final value = map[key];
    if (value == null && required) {
      sink.error(IssueCode.missingField, at(key), 'Missing field "$key".');
    }
    return value;
  }

  T? _typed<T>(String key, String typeName, {required bool required}) {
    final value = _value(key, required: required);
    if (value == null) return null;
    if (value is T) return value as T;
    sink.error(IssueCode.wrongType, at(key), '"$key" must be $typeName.');
    return null;
  }

  String? text(String key, {bool required = true, int? maxLength}) {
    final value = _typed<String>(key, 'text', required: required);
    if (value == null) return null;
    return checkText(sink, at(key), value, maxLength: maxLength);
  }

  int? integer(String key, {bool required = true}) =>
      _typed<int>(key, 'an integer', required: required);

  bool? boolean(String key, {bool required = true}) =>
      _typed<bool>(key, 'true or false', required: required);

  String? oneOf(String key, Set<String> values) {
    final value = _typed<String>(key, 'text', required: true);
    if (value == null) return null;
    if (values.contains(value)) return value;
    sink.error(
      IssueCode.invalidValue,
      at(key),
      '"$value" is not allowed. Use one of: ${values.join(', ')}.',
    );
    return null;
  }

  String? id(String key) {
    final value = _typed<String>(key, 'text', required: true);
    if (value == null) return null;
    return checkId(sink, at(key), value);
  }

  String? date(String key, {bool required = true}) {
    final value = _typed<String>(key, 'text', required: required);
    if (value == null) return null;
    final match = _datePattern.firstMatch(value);
    if (match != null) {
      final [y, m, d] = [for (var i = 1; i <= 3; i++) int.parse(match[i]!)];
      final parsed = DateTime.utc(y, m, d);
      if (parsed.year == y && parsed.month == m && parsed.day == d) {
        return value;
      }
    }
    sink.error(
      IssueCode.invalidDate,
      at(key),
      '"$value" is not a valid date in the YYYY-MM-DD format.',
    );
    return null;
  }

  String? url(String key) {
    final value = text(key, required: false);
    if (value == null) return null;
    final uri = Uri.tryParse(value);
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
      return value;
    }
    sink.error(IssueCode.invalidValue, at(key), '"$value" is not a web link.');
    return null;
  }

  /// A list; [nonEmpty] reports an empty one.
  List<Object?>? list(
    String key, {
    bool required = true,
    bool nonEmpty = false,
  }) {
    final value = _typed<List<Object?>>(key, 'a list', required: required);
    if (value != null && nonEmpty && value.isEmpty) {
      sink.error(IssueCode.emptyList, at(key), '"$key" cannot be empty.');
    }
    return value;
  }

  JsonObject? object(String key, String kind, {bool required = true}) {
    final value = _value(key, required: required);
    if (value == null) return null;
    return JsonObject.from(sink, at(key), value, kind);
  }

  /// Objects of a list, with their pointers. Bad items are skipped.
  List<JsonObject> objects(
    String key,
    String? kind, {
    bool required = true,
    bool nonEmpty = false,
  }) {
    final items = list(key, required: required, nonEmpty: nonEmpty) ?? [];
    return [
      for (var i = 0; i < items.length; i++)
        ?JsonObject.from(sink, '${at(key)}/$i', items[i], kind),
    ];
  }

  /// Non-blank texts of a list, as (pointer, value). Bad items are skipped.
  List<(String, String)> texts(
    String key, {
    bool required = true,
    bool nonEmpty = false,
  }) {
    final items = list(key, required: required, nonEmpty: nonEmpty) ?? [];
    final result = <(String, String)>[];
    for (var i = 0; i < items.length; i++) {
      final pointer = '${at(key)}/$i';
      final item = items[i];
      if (item is! String) {
        sink.error(IssueCode.wrongType, pointer, 'Expected text.');
      } else if (checkText(sink, pointer, item) case final text?) {
        result.add((pointer, text));
      }
    }
    return result;
  }
}

String? checkText(
  IssueSink sink,
  String pointer,
  String value, {
  int? maxLength,
}) {
  if (value.trim().isEmpty) {
    sink.error(IssueCode.emptyText, pointer, 'The text cannot be empty.');
    return null;
  }
  if (maxLength != null && value.length > maxLength) {
    sink.error(
      IssueCode.textTooLong,
      pointer,
      'Use at most $maxLength characters (found ${value.length}).',
    );
    return null;
  }
  return value;
}

String? checkId(IssueSink sink, String pointer, String value) {
  if (_idPattern.hasMatch(value)) return value;
  sink.error(
    IssueCode.invalidId,
    pointer,
    '"$value" is not a valid id: use lowercase letters, digits and hyphens, '
    'such as "computer-history".',
  );
  return null;
}
