import 'dart:convert';

import 'package:data/data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  final base = Uri.parse('https://content.test/root/');
  final bytes = List<int>.generate(10, (i) => i);
  final seen = <http.BaseRequest>[];

  HttpContentRemote remote(MockClientHandler handler) => HttpContentRemote(
        base,
        client: MockClient((request) {
          seen.add(request);
          return handler(request);
        }),
      );

  setUp(seen.clear);

  test('fetches text relative to the configured origin', () async {
    final text = await remote(
      (_) async => http.Response.bytes(utf8.encode('{"á": 1}'), 200),
    ).fetchText('catalog.json');

    expect(text, '{"á": 1}');
    expect(
      seen.single.url.toString(),
      'https://content.test/root/catalog.json',
    );
  });

  test('a server error is ContentUnavailableException', () async {
    await expectLater(
      remote((_) async => http.Response('', 500)).fetchText('catalog.json'),
      throwsA(isA<ContentUnavailableException>()),
    );
  });

  test('a network failure is ContentUnavailableException', () async {
    await expectLater(
      remote((_) => throw http.ClientException('down')).fetchText('a'),
      throwsA(isA<ContentUnavailableException>()),
    );
    await expectLater(
      remote((_) => throw http.ClientException('down'))
          .fetchBytes('a')
          .toList(),
      throwsA(isA<ContentUnavailableException>()),
    );
  });

  test('resumes with a Range request', () async {
    final received = await remote(
      (request) async => http.Response.bytes(bytes.sublist(4), 206),
    ).fetchBytes('modules/m/a.webp', start: 4).toList();

    expect(seen.single.headers['range'], 'bytes=4-');
    expect(received.expand((chunk) => chunk), bytes.sublist(4));
  });

  test('skips the start when the server ignores Range', () async {
    final received = await remote((_) async => http.Response.bytes(bytes, 200))
        .fetchBytes('modules/m/a.webp', start: 4)
        .toList();

    expect(received.expand((chunk) => chunk), bytes.sublist(4));
  });

  test('asks for the whole file from the start', () async {
    final received = await remote((_) async => http.Response.bytes(bytes, 200))
        .fetchBytes('modules/m/a.webp')
        .toList();

    expect(seen.single.headers.containsKey('range'), isFalse);
    expect(received.expand((chunk) => chunk), bytes);
  });

  test('a missing file is ContentUnavailableException', () async {
    await expectLater(
      remote((_) async => http.Response('', 404)).fetchBytes('a').toList(),
      throwsA(isA<ContentUnavailableException>()),
    );
  });
}
