import 'dart:convert';

/// The only data format version this app knows.
const supportedSchemaVersion = 1;

/// Decodes [text] as a JSON object, or throws [FormatException].
Map<String, Object?> decodeObject(String text) {
  final Object? value;
  try {
    value = jsonDecode(text);
  } on FormatException catch (e) {
    throw FormatException('Not valid JSON: ${e.message}');
  }
  return asObject(value, 'document');
}

Map<String, Object?> asObject(Object? value, String what) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('$what must be a JSON object.');
}

/// Typed access to a JSON object; every problem is a [FormatException].
extension type const JsonReader(Map<String, Object?> map) {
  T _get<T>(String key, String typeName) {
    final value = map[key];
    if (value is T) return value;
    throw FormatException('"$key" must be $typeName.');
  }

  String string(String key) => _get<String>(key, 'text');
  int integer(String key) => _get<int>(key, 'an integer');
  bool boolean(String key) => _get<bool>(key, 'true or false');
  List<Object?> list(String key) => _get<List<Object?>>(key, 'a list');

  List<String> strings(String key) => [
        for (final item in list(key))
          item is String
              ? item
              : throw FormatException('"$key" must hold only text.'),
      ];

  List<JsonReader> objects(String key) => [
        for (final item in list(key)) JsonReader(asObject(item, '"$key" item')),
      ];

  JsonReader? optionalObject(String key) =>
      map[key] == null ? null : JsonReader(asObject(map[key], '"$key"'));

  void checkSchemaVersion() {
    final version = integer('schemaVersion');
    if (version != supportedSchemaVersion) {
      throw FormatException(
        'Schema version $version is not supported '
        '(this app knows $supportedSchemaVersion).',
      );
    }
  }
}

/// Runs [build] and turns the domain's [ArgumentError] into a
/// [FormatException], since bad data is a data problem here.
T guard<T>(T Function() build) {
  try {
    return build();
  } on ArgumentError catch (e) {
    throw FormatException('Invalid value: ${e.message}');
  }
}
