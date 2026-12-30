import 'dart:convert';

import 'package:app/features/classroom/data/classroom_gateway.dart';
import 'package:app/features/classroom/data/supabase_classroom_gateway.dart';
import 'package:app/features/classroom/data/supabase_config.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _signUp = 'POST /auth/v1/signup';
const _rpc = 'POST /rest/v1/rpc/join_classroom';
const _ownRow = 'GET /rest/v1/students';

String _jwt() {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.'
      '${part({'sub': 'user-1', 'exp': 4102444800})}.signature';
}

/// A Supabase project that answers from memory and records what it got.
final class _Server {
  _Server({
    this.status = 'joined',
    this.rpcStatusCode = 200,
    this.signUpStatusCode = 200,
    this.offline = false,
  });

  String status;
  int rpcStatusCode;
  int signUpStatusCode;
  bool offline;
  int logoutStatusCode = 204;
  final requests = <http.Request>[];

  List<String> get calls => [
    for (final request in requests) '${request.method} ${request.url.path}',
  ];

  late final client = SupabaseClient(
    'https://example.supabase.co',
    'test-key',
    httpClient: MockClient(_answer),
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    if (offline) throw http.ClientException('no network', request.url);
    final (code, Object body) = switch (request.url.path) {
      '/auth/v1/logout' when logoutStatusCode != 204 => (
        logoutStatusCode,
        {'msg': 'failed'},
      ),
      '/auth/v1/logout' => (204, <String, Object>{}),
      '/auth/v1/signup' when signUpStatusCode != 200 => (
        signUpStatusCode,
        {'msg': 'failed'},
      ),
      '/auth/v1/signup' => (
        200,
        {
          'access_token': _jwt(),
          'token_type': 'bearer',
          'expires_in': 3600,
          'refresh_token': 'refresh',
          'user': {'id': 'user-1', 'is_anonymous': true},
        },
      ),
      '/rest/v1/rpc/join_classroom' when rpcStatusCode != 200 => (
        rpcStatusCode,
        {'message': 'failed'},
      ),
      '/rest/v1/rpc/join_classroom' => (
        200,
        {
          'status': status,
          'student_id': 'student-1',
          'classroom_id': 'classroom-1',
        },
      ),
      '/rest/v1/students' => (200, {'nickname': 'Sol'}),
      _ => (404, {'message': 'unknown path'}),
    };
    return http.Response(
      jsonEncode(body),
      code,
      headers: {'content-type': 'application/json; charset=utf-8'},
      request: request,
    );
  }
}

Future<JoinResult> _join(_Server server) =>
    SupabaseClassroomGateway(server.client)
        .join(ClassCode('ABC-234'), Nickname('Lua'));

void main() {
  test('signs in anonymously and calls join_classroom', () async {
    final server = _Server();
    await _join(server);

    expect(server.calls, [_signUp, _rpc]);
    final signUp = jsonDecode(server.requests.first.body) as Map;
    expect(signUp.keys, isNot(contains('email')));
    expect(signUp['data'], isEmpty);
    expect(jsonDecode(server.requests.last.body), {
      'class_code': 'ABC234',
      'student_nickname': 'Lua',
    });
    expect(server.requests.last.headers['Authorization'], 'Bearer ${_jwt()}');
  });

  test('keeps the session it already has', () async {
    final server = _Server(status: 'invalid_code');
    await _join(server);
    await _join(server);

    expect(server.calls, [_signUp, _rpc, _rpc]);
  });

  for (final status in ['joined', 'relinked']) {
    test('$status enters with the typed nickname', () async {
      final server = _Server(status: status);
      final result = await _join(server);

      final student = (result as Joined).student;
      expect(student.nickname.value, 'Lua');
      expect(student.classroomId, 'classroom-1');
      expect(server.calls, isNot(contains(_ownRow)));
    });
  }

  test('already_joined reads the nickname of the student row', () async {
    final server = _Server(status: 'already_joined');
    final result = await _join(server);

    final student = (result as Joined).student;
    expect(student.nickname.value, 'Sol');
    expect(student.classroomId, 'classroom-1');
    final read = server.requests.last;
    expect('${read.method} ${read.url.path}', _ownRow);
    expect(read.url.queryParameters, {
      'select': 'nickname',
      'id': 'eq.student-1',
    });
  });

  final refusals = <String, Matcher>{
    'invalid_code': isA<ClassNotFound>(),
    'nickname_taken': isA<NicknameTaken>(),
    'too_many_attempts': isA<TooManyAttempts>(),
  };
  refusals.forEach((status, matcher) {
    test('$status is answered to the student', () async {
      expect(await _join(_Server(status: status)), matcher);
    });
  });

  for (final status in ['invalid_nickname', 'not_anonymous', 'something']) {
    test('$status throws, naming the status', () async {
      await expectLater(
        _join(_Server(status: status)),
        throwsA(
          isA<ClassroomGatewayException>().having(
            (error) => error.toString(),
            'message',
            contains(status),
          ),
        ),
      );
    });
  }

  test('a server failure in the call propagates', () async {
    await expectLater(
      _join(_Server(rpcStatusCode: 500)),
      throwsA(isA<PostgrestException>()),
    );
  });

  test('a server failure in the sign-in propagates', () async {
    final server = _Server(signUpStatusCode: 500);

    await expectLater(_join(server), throwsA(isA<AuthException>()));
    expect(server.calls, [_signUp]);
  });

  test('a network failure propagates', () async {
    await expectLater(_join(_Server(offline: true)), throwsA(isA<Exception>()));
  });

  group('leave', () {
    test('signs out of this device only', () async {
      final server = _Server();
      await _join(server);

      await SupabaseClassroomGateway(server.client).leave();

      expect(server.client.auth.currentSession, isNull);
      final logout = server.requests.last;
      expect(logout.url.path, '/auth/v1/logout');
      expect(logout.url.queryParameters['scope'], 'local');
    });

    for (final status in [404, 500]) {
      test('signs out even when the server answers $status', () async {
        final server = _Server();
        await _join(server);
        server.logoutStatusCode = status;

        await SupabaseClassroomGateway(server.client).leave();

        expect(server.client.auth.currentSession, isNull);
      });
    }

    test('signs out even without a network, and the next entry makes a new '
        'anonymous session', () async {
      final server = _Server();
      await _join(server);
      server.offline = true;

      await SupabaseClassroomGateway(server.client).leave();
      expect(server.client.auth.currentSession, isNull);

      server
        ..offline = false
        ..requests.clear();
      await _join(server);
      expect(server.calls, [_signUp, _rpc]);
    });

    test('does nothing without a session', () async {
      final server = _Server();

      await SupabaseClassroomGateway(server.client).leave();

      expect(server.requests, isEmpty);
    });
  });

  group('classroomGatewayProvider', () {
    test('is the simulated gateway without a configured project', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(supabaseClientProvider), isNull);
      expect(
        container.read(classroomGatewayProvider),
        isA<SimulatedClassroomGateway>(),
      );
    });

    test('is the Supabase gateway with a client', () {
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(_Server().client)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(classroomGatewayProvider),
        isA<SupabaseClassroomGateway>(),
      );
    });
  });
}
