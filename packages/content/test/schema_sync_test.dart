import 'dart:convert';
import 'dart:io';

import 'package:content/content.dart';
import 'package:test/test.dart';

/// The JSON Schema in content/schema/ is for editors; the validator is the
/// source of truth. This test keeps the field names of both in sync.
const schemaDir = '../../content/schema';

Map<String, Set<String>> schemaObjects() {
  final objects = <String, Set<String>>{};
  for (final file in Directory(schemaDir).listSync().whereType<File>()) {
    final schema = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final defs =
        (schema[r'$defs'] ?? <String, Object?>{}) as Map<String, Object?>;
    for (final MapEntry(:key, :value) in defs.entries) {
      final properties = (value! as Map<String, Object?>)['properties'];
      if (properties is Map<String, Object?>) {
        objects[key] = properties.keys.where((k) => k != r'$schema').toSet();
      }
    }
  }
  return objects;
}

void main() {
  test('every object in the schema has the same fields as the validator', () {
    final schema = schemaObjects();
    expect(schema.keys.toSet(), schemaObjectFields.keys.toSet());
    for (final MapEntry(:key, :value) in schemaObjectFields.entries) {
      expect(schema[key], value, reason: 'fields of "$key"');
    }
  });

  test('the limits in the schema match the validator', () {
    final module = File('$schemaDir/module.schema.json').readAsStringSync();
    expect(module, contains('"const": $supportedSchemaVersion'));
  });
}
