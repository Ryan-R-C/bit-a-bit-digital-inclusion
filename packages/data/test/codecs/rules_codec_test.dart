import 'dart:convert';

import 'package:data/data.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  test('RN-29 reads the rules of the example content', () {
    final rules = decodeRules(utf8.decode(loadExampleContent()['rules.json']!));

    expect(rules.passingPercent, 70);
    expect(rules.pointsPerCompletedLesson, 10);
    expect(rules.pointsPerCorrectAnswer, 1);
    expect(rules.pointsPerLevel, 50);
  });

  for (final (name, json) in [
    ('not JSON', '{'),
    ('not an object', '[]'),
    ('an unknown schema version', _rules(schemaVersion: 2)),
    ('a missing number', '{"schemaVersion": 1}'),
    ('a number out of range', _rules(passingPercent: 0)),
    ('a number that is text', _rules(passingPercent: '70')),
  ]) {
    test('rejects $name', () {
      expect(() => decodeRules(json), throwsFormatException);
    });
  }
}

String _rules({Object schemaVersion = 1, Object passingPercent = 70}) =>
    jsonEncode({
      'schemaVersion': schemaVersion,
      'passingPercent': passingPercent,
      'pointsPerCompletedLesson': 10,
      'pointsPerCorrectAnswer': 1,
      'pointsPerLevel': 50,
    });
