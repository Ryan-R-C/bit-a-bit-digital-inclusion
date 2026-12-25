import 'dart:convert';

import 'package:app/features/classroom/data/supabase_config.dart';
import 'package:app/features/classroom/data/supabase_teacher_gateway.dart';
import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _token = 'POST /auth/v1/token';
const _logout = 'POST /auth/v1/logout';
const _teachers = 'GET /rest/v1/teachers';
const _classrooms = 'GET /rest/v1/classrooms';

String _jwt() {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.'
      '${part({'sub': 'teacher-1', 'exp': 4102444800})}.signature';
}

Map<String, Object> _session({required bool anonymous}) => {
  'access_token': _jwt(),
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'refresh',
  'user': {'id': 'teacher-1', 'is_anonymous': anonymous},
};

/// A Supabase project that answers from memory and records what it got.
final class _Server {
  bool isTeacher = true;
  bool offline = false;
  int tokenStatusCode = 200;
  String tokenErrorCode = 'invalid_credentials';
  int teachersStatusCode = 200;
  int classroomsStatusCode = 200;
  List<Map<String, Object>> classes = [];
  final requests = <http.Request>[];

  List<String> get calls => [
    for (final request in requests) '${request.method} ${request.url.path}',
  ];

  late final client = SupabaseClient(
    'https://example.supabase.co',
    'test-key',
    httpClient: MockClient(_answer),
    // No retries, so a failure answers at once.
    postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );

  late final gateway = SupabaseTeacherGateway(client);

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    if (offline) throw http.ClientException('no network', request.url);
    final (code, Object body) = switch (request.url.path) {
      '/auth/v1/token' when tokenStatusCode != 200 => (
        tokenStatusCode,
        {'error_code': tokenErrorCode, 'msg': 'failed'},
      ),
      '/auth/v1/token' => (200, _session(anonymous: false)),
      '/auth/v1/signup' => (200, _session(anonymous: true)),
      '/auth/v1/logout' => (204, ''),
      '/rest/v1/teachers' when teachersStatusCode != 200 => (
        teachersStatusCode,
        {'message': 'failed'},
      ),
      '/rest/v1/teachers' => (
        200,
        [
          if (isTeacher) {'id': 'teacher-1'},
        ],
      ),
      '/rest/v1/classrooms' when classroomsStatusCode != 200 => (
        classroomsStatusCode,
        {'message': 'failed'},
      ),
      '/rest/v1/classrooms' => (200, classes),
      _ => (404, {'message': 'unknown path'}),
    };
    return http.Response(
      code == 204 ? '' : jsonEncode(body),
      code,
      headers: {'content-type': 'application/json; charset=utf-8'},
      request: request,
    );
  }
}

Future<TeacherSignInResult> _signIn(_Server server) =>
    server.gateway.signIn('ana@escola.br', ' segredo ');

void main() {
  test('signs in with e-mail and password and reads the own row', () async {
    final server = _Server();
    final result = await _signIn(server);

    expect(result, isA<TeacherSignedIn>());
    expect(server.calls, [_token, _teachers]);
    final token = server.requests.first;
    expect(token.url.queryParameters['grant_type'], 'password');
    final body = jsonDecode(token.body) as Map;
    expect(body['email'], 'ana@escola.br');
    expect(body['password'], ' segredo ');
    final read = server.requests.last;
    expect(read.url.queryParameters['select'], 'id');
    expect(read.url.queryParameters['id'], 'eq.teacher-1');
    expect(read.headers['Authorization'], 'Bearer ${_jwt()}');
    expect(server.gateway.hasTeacherSession, isTrue);
  });

  test('a wrong e-mail or password is answered to the teacher', () async {
    final server = _Server()..tokenStatusCode = 400;

    expect(await _signIn(server), isA<WrongCredentials>());
    expect(server.calls, [_token]);
    expect(server.gateway.hasTeacherSession, isFalse);
  });

  test('an account without the teacher row is signed out at once', () async {
    final server = _Server()..isTeacher = false;

    expect(await _signIn(server), isA<NotATeacher>());
    expect(server.calls, [_token, _teachers, _logout]);
    expect(server.client.auth.currentSession, isNull);
  });

  test('another refusal of the sign-in propagates', () async {
    final server = _Server()
      ..tokenStatusCode = 429
      ..tokenErrorCode = 'over_request_rate_limit';

    await expectLater(_signIn(server), throwsA(isA<AuthException>()));
  });

  test('a network failure in the sign-in propagates', () async {
    final server = _Server()..offline = true;

    await expectLater(_signIn(server), throwsA(isA<Exception>()));
  });

  test('a failure reading the row signs out and propagates', () async {
    final server = _Server()..teachersStatusCode = 500;

    await expectLater(_signIn(server), throwsA(isA<PostgrestException>()));
    expect(server.calls, [_token, _teachers, _logout]);
    expect(server.client.auth.currentSession, isNull);
  });

  test('there is no teacher session without a user', () async {
    final server = _Server();

    expect(server.gateway.hasTeacherSession, isFalse);
    expect(await server.gateway.isTeacher(), isFalse);
    expect(server.calls, isEmpty);
  });

  test('an anonymous session is not a teacher session', () async {
    final server = _Server();
    await server.client.auth.signInAnonymously();

    expect(server.gateway.hasTeacherSession, isFalse);
  });

  test('lists the classes ordered by name', () async {
    final server = _Server()
      ..classes = [
        {
          'id': 'class-1',
          'name': '1º A',
          'code': 'ABC234',
          'ends_on': '2027-12-18',
          'module_ids': ['example-module'],
        },
      ];
    await _signIn(server);

    final classes = await server.gateway.classes();

    final only = classes.single;
    expect(only.id, 'class-1');
    expect(only.name, '1º A');
    expect(only.code.display, 'ABC-234');
    expect(only.endsOn, DateTime(2027, 12, 18));
    expect(only.moduleIds, ['example-module']);
    expect(server.calls.last, _classrooms);
    final query = server.requests.last.url.queryParameters;
    expect(
      query['select']!.replaceAll(' ', ''),
      'id,name,code,ends_on,module_ids',
    );
    expect(query['order'], startsWith('name.asc'));
  });

  test('a failure listing the classes propagates', () async {
    final server = _Server()..classroomsStatusCode = 500;
    await _signIn(server);

    await expectLater(
      server.gateway.classes(),
      throwsA(isA<PostgrestException>()),
    );
  });

  test('sign out ends the session, even without a connection', () async {
    final server = _Server();
    await _signIn(server);
    server.offline = true;

    await server.gateway.signOut();

    expect(server.client.auth.currentSession, isNull);
    expect(server.gateway.hasTeacherSession, isFalse);
  });

  group('teacherGatewayProvider', () {
    test('is null without a configured project', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(teacherGatewayProvider), isNull);
    });

    test('is the Supabase gateway with a client', () {
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(_Server().client)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(teacherGatewayProvider),
        isA<SupabaseTeacherGateway>(),
      );
    });
  });
}
