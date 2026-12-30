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
const _createClassroom = 'POST /rest/v1/rpc/create_classroom';
const _students = 'GET /rest/v1/students';
const _allow = 'POST /rest/v1/rpc/allow_device_change';
const _remove = 'DELETE /rest/v1/students';
const _update = 'PATCH /rest/v1/classrooms';
const _delete = 'DELETE /rest/v1/classrooms';
const _warnings = 'GET /rest/v1/classroom_expiry_warnings';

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
  int createStatusCode = 200;
  Map<String, Object> createError = {};
  final requests = <http.Request>[];
  List<Map<String, Object>> students = [];
  int studentsStatusCode = 200;
  int allowStatusCode = 200;
  List<Map<String, Object>> warnings = [];
  int warningsStatusCode = 200;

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
      '/rest/v1/classrooms' when request.method == 'DELETE' => (204, ''),
      '/rest/v1/classrooms' when request.method == 'PATCH' => (
        200,
        {
          'id': 'class-1',
          'name': '1º A',
          'code': 'ABC234',
          'module_ids':
              (jsonDecode(request.body) as Map<String, dynamic>)['module_ids']
                  as Object,
          'ends_on': '2027-12-18',
        },
      ),
      '/rest/v1/classrooms' => (200, classes),
      '/rest/v1/classroom_expiry_warnings' when warningsStatusCode != 200 => (
        warningsStatusCode,
        {'message': 'failed'},
      ),
      '/rest/v1/classroom_expiry_warnings' => (200, warnings),
      '/rest/v1/rpc/create_classroom' when createStatusCode != 200 => (
        createStatusCode,
        createError,
      ),
      '/rest/v1/rpc/create_classroom' => (
        200,
        {
          'id': 'class-2',
          'teacher_id': 'teacher-1',
          'name': '2º B',
          'code': 'XYZ789',
          'module_ids': ['example-module'],
          'created_on': '2026-12-25',
          'ends_on': '2027-02-05',
        },
      ),
      '/rest/v1/students' when studentsStatusCode != 200 => (
        studentsStatusCode,
        {'message': 'failed'},
      ),
      '/rest/v1/students' when request.method == 'DELETE' => (204, ''),
      '/rest/v1/students' => (200, students),
      '/rest/v1/rpc/allow_device_change' when allowStatusCode != 200 => (
        allowStatusCode,
        {'code': '42501', 'message': 'not your student'},
      ),
      '/rest/v1/rpc/allow_device_change' => (
        200,
        '2026-12-25T17:20:00.123456+00:00',
      ),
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

  group('createClass', () {
    Future<CreateClassResult> create(_Server server) => server.gateway
        .createClass('2º B', DateTime(2027, 2, 5), ['example-module']);

    Map<String, Object> violation(String constraint) => {
      'code': '23514',
      'message':
          'new row for relation "classrooms" violates check constraint '
          '"$constraint"',
    };

    test('calls create_classroom and returns the new class', () async {
      final server = _Server();
      await _signIn(server);

      final result = await create(server);

      expect(server.calls.last, _createClassroom);
      expect(jsonDecode(server.requests.last.body), {
        'classroom_name': '2º B',
        'end_date': '2027-02-05',
        'modules': ['example-module'],
      });
      final created = (result as ClassCreated).teacherClass;
      expect(created.id, 'class-2');
      expect(created.name, '2º B');
      expect(created.code.display, 'XYZ-789');
      expect(created.endsOn, DateTime(2027, 2, 5));
      expect(created.moduleIds, ['example-module']);
    });

    test('a refused name is answered as such', () async {
      final server = _Server()
        ..createStatusCode = 400
        ..createError = violation('classrooms_name_check');

      expect(await create(server), isA<InvalidClassName>());
    });

    for (final constraint in [
      'classrooms_ends_after_creation',
      'classrooms_ends_within_13_months',
    ]) {
      test('a date refused by $constraint is answered as such', () async {
        final server = _Server()
          ..createStatusCode = 400
          ..createError = violation(constraint);

        expect(await create(server), isA<InvalidEndDate>());
      });
    }

    test('any other refusal propagates', () async {
      final server = _Server()
        ..createStatusCode = 400
        ..createError = violation('classrooms_module_ids_check');

      await expectLater(create(server), throwsA(isA<PostgrestException>()));
    });

    test('a user who is not a teacher gets the failure', () async {
      final server = _Server()
        ..createStatusCode = 403
        ..createError = {
          'code': '42501',
          'message': 'only teachers create classes',
        };

      await expectLater(create(server), throwsA(isA<PostgrestException>()));
    });

    test('a network failure propagates', () async {
      final server = _Server()..offline = true;

      await expectLater(create(server), throwsA(isA<Exception>()));
    });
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

  group('students', () {
    Map<String, Object> row(String id, String nickname, [int completed = 0]) =>
        {
          'id': id,
          'nickname': nickname,
          'lesson_progress': [
            for (var i = 0; i < completed; i++) {'lesson_id': 'lesson-$i'},
          ],
        };

    test('asks for one class and only the completed lessons', () async {
      final server = _Server()..students = [row('s1', 'Lua', 2)];

      final students = await server.gateway.students('class-1');

      expect(server.calls, [_students]);
      final query = server.requests.single.url.queryParameters;
      expect(query['select'], 'id,nickname,lesson_progress(lesson_id)');
      expect(query['classroom_id'], 'eq.class-1');
      expect(query['lesson_progress.completed'], 'eq.true');
      expect(students.single.id, 's1');
      expect(students.single.nickname, 'Lua');
      expect(students.single.completedLessons, 2);
    });

    test('orders by nickname ignoring case and accents', () async {
      final server = _Server()
        ..students = [
          row('1', 'bia'),
          row('2', 'Érica'),
          row('3', 'Zeca'),
          row('4', 'Ana'),
          row('5', 'edu'),
          row('6', 'Ícaro'),
          row('7', 'Çiro'),
        ];

      final students = await server.gateway.students('class-1');

      expect(
        [for (final student in students) student.nickname],
        ['Ana', 'bia', 'Çiro', 'edu', 'Érica', 'Ícaro', 'Zeca'],
      );
    });

    test('a failure is thrown', () async {
      final server = _Server()..studentsStatusCode = 500;
      await expectLater(
        server.gateway.students('class-1'),
        throwsA(isA<PostgrestException>()),
      );
      server.offline = true;
      await expectLater(
        server.gateway.students('class-1'),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('allowing a device change returns when the window closes', () async {
      final server = _Server();

      final closesAt = await server.gateway.allowDeviceChange('s1');

      expect(server.calls, [_allow]);
      expect(jsonDecode(server.requests.single.body), {'student': 's1'});
      expect(closesAt.isUtc, isFalse);
      expect(
        closesAt.isAtSameMomentAs(
          DateTime.utc(2026, 12, 25, 17, 20, 0, 123, 456),
        ),
        isTrue,
      );
    });

    test('a refused or lost device change is thrown', () async {
      final server = _Server()..allowStatusCode = 403;
      await expectLater(
        server.gateway.allowDeviceChange('s1'),
        throwsA(isA<PostgrestException>()),
      );
      server.offline = true;
      await expectLater(
        server.gateway.allowDeviceChange('s1'),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('removes one student', () async {
      final server = _Server();

      await server.gateway.removeStudent('s1');

      expect(server.calls, [_remove]);
      expect(server.requests.single.url.queryParameters, {'id': 'eq.s1'});
    });

    test('a failed removal is thrown', () async {
      final server = _Server()..studentsStatusCode = 500;
      await expectLater(
        server.gateway.removeStudent('s1'),
        throwsA(isA<PostgrestException>()),
      );
      server.offline = true;
      await expectLater(
        server.gateway.removeStudent('s1'),
        throwsA(isA<http.ClientException>()),
      );
    });
  });

  group('class settings', () {
    test('changes the modules and returns the updated class', () async {
      final server = _Server();

      final updated = await server.gateway.updateModules('class-1', [
        'example-module',
        'other-module',
      ]);

      expect(server.calls, [_update]);
      final request = server.requests.single;
      expect(jsonDecode(request.body), {
        'module_ids': ['example-module', 'other-module'],
      });
      expect(request.url.queryParameters['id'], 'eq.class-1');
      expect(
        request.url.queryParameters['select'],
        'id,name,code,ends_on,module_ids',
      );
      expect(updated.id, 'class-1');
      expect(updated.name, '1º A');
      expect(updated.code.value, 'ABC234');
      expect(updated.endsOn, DateTime(2027, 12, 18));
      expect(updated.moduleIds, ['example-module', 'other-module']);
    });

    test('a failed module change is thrown', () async {
      final server = _Server()..classroomsStatusCode = 500;
      await expectLater(
        server.gateway.updateModules('class-1', const []),
        throwsA(isA<PostgrestException>()),
      );
      server.offline = true;
      await expectLater(
        server.gateway.updateModules('class-1', const []),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('deletes one class', () async {
      final server = _Server();

      await server.gateway.deleteClass('class-1');

      expect(server.calls, [_delete]);
      expect(server.requests.single.url.queryParameters, {'id': 'eq.class-1'});
    });

    test('a failed deletion is thrown', () async {
      final server = _Server()..classroomsStatusCode = 500;
      await expectLater(
        server.gateway.deleteClass('class-1'),
        throwsA(isA<PostgrestException>()),
      );
      server.offline = true;
      await expectLater(
        server.gateway.deleteClass('class-1'),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('reads the days left of the classes about to be deleted', () async {
      final server = _Server()
        ..warnings = [
          {'id': 'class-1', 'days_left': 7},
          {'id': 'class-2', 'days_left': 0},
        ];

      final warnings = await server.gateway.expiryWarnings();

      expect(server.calls, [_warnings]);
      expect(
        server.requests.single.url.queryParameters['select'],
        'id,days_left',
      );
      expect(warnings, {'class-1': 7, 'class-2': 0});
    });

    test('a failed read of the warnings is thrown', () async {
      final server = _Server()..warningsStatusCode = 500;
      await expectLater(
        server.gateway.expiryWarnings(),
        throwsA(isA<PostgrestException>()),
      );
      server.offline = true;
      await expectLater(
        server.gateway.expiryWarnings(),
        throwsA(isA<http.ClientException>()),
      );
    });
  });
}
