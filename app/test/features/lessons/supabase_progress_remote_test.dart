import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/features/lessons/data/supabase_progress_remote.dart';
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _studentId = '00000000-0000-0000-0000-0000000000d1';

/// Gives [client] a saved session, as after joining a class. Its access
/// token has expired with [expired].
void _signIn(SupabaseClient client, {bool expired = false}) {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final expiry = expired ? 946684800 : 4102444800;
  final token =
      '${part({'alg': 'HS256'})}.'
      '${part({'sub': 'user-1', 'exp': expiry})}.signature';
  unawaited(
    client.auth.setInitialSession(
      jsonEncode({
        'access_token': token,
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh',
        'user': {'id': 'user-1', 'is_anonymous': true},
      }),
    ),
  );
}

/// Answers as PostgREST does and records the requests it gets.
final class _Server {
  _Server({
    this.students = const [
      {'id': _studentId},
    ],
    this.rows = const [],
    this.medals = const [],
    this.failOn,
    this.session = true,
    this.expired = false,
    this.refreshStatus,
    this.refreshCode = 'refresh_token_not_found',
    this.offline,
  });

  /// Whether the client has a saved session, and whether it has expired.
  final bool session;
  final bool expired;

  /// What the token refresh answers, when the session has expired, and the
  /// error code in its body.
  final int? refreshStatus;
  final String refreshCode;

  /// What every request to the database throws.
  final Exception? offline;

  final List<Map<String, Object?>> students;
  final List<Map<String, Object?>> rows;
  final List<Map<String, Object?>> medals;

  /// The method and table that answers HTTP 500, such as `POST
  /// lesson_progress`.
  final String? failOn;

  final requests = <http.Request>[];

  SupabaseProgressRemote remote() {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      httpClient: MockClient(_answer),
      // Without the client's own retries, which wait seconds in between.
      postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(client.dispose);
    if (session) _signIn(client, expired: expired);
    return SupabaseProgressRemote(client);
  }

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    if (request.url.path == '/auth/v1/token') {
      return http.Response(
        jsonEncode({'code': refreshCode, 'message': 'refused'}),
        refreshStatus!,
        headers: {'x-supabase-api-version': '2024-01-01'},
        request: request,
      );
    }
    if (offline case final offline?) throw offline;
    final table = request.url.pathSegments.last;
    // postgrest reads the request back from the response.
    http.Response reply(String body, int status) =>
        http.Response(body, status, request: request);
    if (failOn == '${request.method} $table') {
      return reply('{"message": "boom", "code": "XX000"}', 500);
    }
    if (request.method == 'POST') return reply('', 201);
    final body = switch (table) {
      'students' => students,
      'kept_medals' => medals,
      _ => rows,
    };
    return reply(jsonEncode(body), 200);
  }

  Iterable<http.Request> get writes =>
      requests.where((request) => request.method != 'GET');
}

Matcher _noStudent({required bool confirmed}) => isA<NoStudentException>()
    .having((error) => error.confirmed, 'confirmed', confirmed);

Map<String, Object?> _medal(String kind, [String moduleId = '']) => {
  'student_id': _studentId,
  'kind': kind,
  'module_id': moduleId,
};

Map<String, Object?> _row(
  String lessonId, {
  bool completed = false,
  int? bestCorrect,
  int? bestTotal,
  int maxCorrect = 0,
  bool narration = false,
}) => {
  'student_id': _studentId,
  'module_id': 'history',
  'lesson_id': lessonId,
  'completed': completed,
  'best_correct': bestCorrect,
  'best_total': bestTotal,
  'max_correct': maxCorrect,
  'narration_completed': narration,
};

void main() {
  test('upserts one row per lesson, keyed by student and lesson', () async {
    final server = _Server();

    await server.remote().push(
      StudentProgress(
        lessons: [
          LessonProgress(
            moduleId: 'history',
            lessonId: 'abacus',
            best: LessonScore(correctCount: 3, questionCount: 4),
            completed: true,
            maxCorrectCount: 5,
          ),
          const LessonProgress(
            moduleId: 'history',
            lessonId: 'eniac',
            narrationCompleted: true,
          ),
        ],
      ),
    );

    final upsert = server.writes.single;
    expect(upsert.method, 'POST');
    expect(upsert.url.path, '/rest/v1/lesson_progress');
    expect(
      upsert.url.queryParameters['on_conflict'],
      'student_id,module_id,lesson_id',
    );
    expect(upsert.headers['Prefer'], 'resolution=merge-duplicates');
    expect(jsonDecode(upsert.body), [
      _row(
        'abacus',
        completed: true,
        bestCorrect: 3,
        bestTotal: 4,
        maxCorrect: 5,
      ),
      _row('eniac', narration: true),
    ]);
  });

  test('sends nothing for empty progress and still returns the rows', () async {
    final server = _Server(rows: [_row('abacus', completed: true)]);

    final progress = await server.remote().push(StudentProgress.empty);

    expect(server.writes, isEmpty);
    expect(progress.lesson('history', 'abacus').completed, isTrue);
  });

  test('returns every row of the student as progress', () async {
    final server = _Server(
      rows: [
        _row(
          'abacus',
          completed: true,
          bestCorrect: 3,
          bestTotal: 4,
          maxCorrect: 5,
          narration: true,
        ),
        _row('removed-lesson'),
      ],
    );

    final progress = await server.remote().push(
      StudentProgress(
        lessons: [
          const LessonProgress(moduleId: 'history', lessonId: 'abacus'),
        ],
      ),
    );

    expect(
      progress,
      StudentProgress(
        lessons: [
          LessonProgress(
            moduleId: 'history',
            lessonId: 'abacus',
            best: LessonScore(correctCount: 3, questionCount: 4),
            completed: true,
            narrationCompleted: true,
            maxCorrectCount: 5,
          ),
          const LessonProgress(moduleId: 'history', lessonId: 'removed-lesson'),
        ],
      ),
    );
    final read = server.requests.lastWhere(
      (request) => request.url.path == '/rest/v1/lesson_progress',
    );
    expect(read.method, 'GET');
    expect(read.url.queryParameters['student_id'], 'eq.$_studentId');
  });

  test('adds the kept medals, ignoring the ones already there', () async {
    final server = _Server();

    await server.remote().push(
      StudentProgress(
        keptMedals: {
          const ModuleCompletedMedal('history'),
          const PerfectLessonMedal(),
          const FullNarrationMedal(),
        },
      ),
    );

    final upsert = server.writes.single;
    expect(upsert.method, 'POST');
    expect(upsert.url.path, '/rest/v1/kept_medals');
    expect(
      upsert.url.queryParameters['on_conflict'],
      'student_id,kind,module_id',
    );
    expect(upsert.headers['Prefer'], 'resolution=ignore-duplicates');
    expect(jsonDecode(upsert.body), [
      _medal('module_completed', 'history'),
      _medal('perfect_lesson'),
      _medal('full_narration'),
    ]);
  });

  test('sends no medals when none is kept', () async {
    final server = _Server();

    await server.remote().push(
      StudentProgress(
        lessons: [
          const LessonProgress(moduleId: 'history', lessonId: 'abacus'),
        ],
      ),
    );

    expect(server.writes.single.url.path, '/rest/v1/lesson_progress');
  });

  test('brings the medals kept on the server, as on a new phone', () async {
    final server = _Server(
      medals: [
        _medal('module_completed', 'history'),
        _medal('perfect_lesson'),
        _medal('full_narration'),
      ],
    );

    final progress = await server.remote().push(StudentProgress.empty);

    expect(server.writes, isEmpty);
    expect(progress.keptMedals, {
      const ModuleCompletedMedal('history'),
      const PerfectLessonMedal(),
      const FullNarrationMedal(),
    });
    final read = server.requests.last;
    expect(read.method, 'GET');
    expect(read.url.path, '/rest/v1/kept_medals');
    expect(read.url.queryParameters['student_id'], 'eq.$_studentId');
    expect(
      server.requests.where((r) => r.url.path == '/rest/v1/students'),
      hasLength(1),
    );
  });

  test('fails on a medal kind the app does not know', () async {
    final server = _Server(medals: [_medal('first_place')]);

    await expectLater(
      server.remote().push(StudentProgress.empty),
      throwsA(isA<FormatException>()),
    );
  });

  test('fails, without writing, when the session has no student', () async {
    final server = _Server(students: []);

    await expectLater(
      server.remote().push(StudentProgress.empty),
      throwsA(_noStudent(confirmed: true)),
    );
    expect(server.writes, isEmpty);
  });

  test('without a session the student is gone, unconfirmed, and nothing is '
      'requested', () async {
    final server = _Server(session: false);

    await expectLater(
      server.remote().push(StudentProgress.empty),
      throwsA(_noStudent(confirmed: false)),
    );
    expect(server.requests, isEmpty);
  });

  for (final (status, code, confirmed) in [
    (400, 'refresh_token_not_found', true),
    (400, 'session_not_found', true),
    (404, 'user_not_found', true),
    (429, 'over_request_rate_limit', false),
    (400, 'refresh_token_already_used', false),
    (400, 'session_expired', false),
    (403, 'something_else', false),
  ]) {
    test('a token refresh refused with $code is a gone student, '
        '${confirmed ? 'confirmed' : 'unconfirmed'}, and the database is not '
        'asked', () async {
      final server = _Server(
        expired: true,
        refreshStatus: status,
        refreshCode: code,
      );

      await expectLater(
        server.remote().push(StudentProgress.empty),
        throwsA(_noStudent(confirmed: confirmed)),
      );
      expect(server.requests.map((request) => request.url.path), [
        '/auth/v1/token',
      ]);
    });
  }

  test('a token refresh the server fails to answer is not a gone '
      'student', () async {
    // Retried for some seconds before giving up.
    final server = _Server(expired: true, refreshStatus: 500);

    await expectLater(
      server.remote().push(StudentProgress.empty),
      throwsA(
        isA<Exception>().having(
          (error) => error is NoStudentException,
          'NoStudentException',
          isFalse,
        ),
      ),
    );
  });

  for (final error in <Exception>[
    const SocketException('network is down'),
    TimeoutException('no answer'),
    http.ClientException('connection closed'),
  ]) {
    test('a ${error.runtimeType} is not a gone student', () async {
      final server = _Server(offline: error);

      await expectLater(
        server.remote().push(StudentProgress.empty),
        throwsA(
          isA<Exception>().having(
            (error) => error is NoStudentException,
            'NoStudentException',
            isFalse,
          ),
        ),
      );
    });
  }

  for (final request in [
    'GET students',
    'POST lesson_progress',
    'GET lesson_progress',
    'POST kept_medals',
    'GET kept_medals',
  ]) {
    test('an HTTP 500 on $request is an Exception', () async {
      final server = _Server(failOn: request);

      await expectLater(
        server.remote().push(
          StudentProgress(
            lessons: [
              const LessonProgress(moduleId: 'history', lessonId: 'abacus'),
            ],
            keptMedals: {const PerfectLessonMedal()},
          ),
        ),
        throwsA(
          isA<Exception>().having(
            (error) => error is NoStudentException,
            'NoStudentException',
            isFalse,
          ),
        ),
      );
    });
  }

  group('RN-34 a dropping network', () {
    late _FlakyServer server;
    late LocalProgressRepository repository;
    late LocalSyncQueue queue;

    setUp(() async {
      server = _FlakyServer();
      final db = await newDatabaseFactoryMemory().openDatabase('drop.db');
      repository = LocalProgressRepository(db);
      queue = LocalSyncQueue(db);
    });

    final waiting = StudentProgress(
      lessons: [
        LessonProgress(
          moduleId: 'history',
          lessonId: 'abacus',
          best: LessonScore(correctCount: 3, questionCount: 4),
          completed: true,
          maxCorrectCount: 3,
        ),
      ],
    );

    Future<SyncOutcome> sync(SupabaseProgressRemote remote) => ProgressSync(
      repository: repository,
      queue: queue,
      remote: remote,
    ).run();

    Future<void> seed() async {
      await repository.save(waiting);
      await queue.enqueue(waiting);
    }

    for (final error in <Exception>[
      const SocketException('network is down'),
      http.ClientException('connection closed'),
    ]) {
      test('${error.runtimeType} on the upsert fails the push and keeps the '
          'queue', () async {
        await seed();
        server.drop = ('POST lesson_progress', error);
        final remote = server.remote();

        await expectLater(remote.push(waiting), throwsA(isA<Exception>()));
        expect(await sync(remote), SyncOutcome.failed);
        expect(await queue.pending(), waiting);
        expect(await repository.load(), waiting);
        expect(server.rows, isEmpty);

        server.drop = null;
        expect(await sync(remote), SyncOutcome.sent);
        expect(await queue.pending(), isNull);
        expect(await repository.load(), waiting);
      });
    }

    test('when only the select fails after the upsert, the next push sends '
        'the same rows and the result is right', () async {
      await seed();
      server.drop = (
        'GET lesson_progress',
        http.ClientException('connection closed'),
      );
      // Without the client's own retries, which wait seconds in between.
      final remote = server.remote(retry: false);

      expect(await sync(remote), SyncOutcome.failed);
      expect(server.rows, hasLength(1));
      expect(await queue.pending(), waiting);

      server.drop = null;
      expect(await sync(remote), SyncOutcome.sent);
      expect(server.upserts, hasLength(2));
      expect(server.upserts.last, server.upserts.first);
      expect(server.rows, hasLength(1));
      expect(await repository.load(), waiting);
      expect(await queue.pending(), isNull);
    });
  });
}

/// Keeps what is upserted, one row per lesson and one per medal, and drops
/// the connection on one method and table while [drop] is set.
final class _FlakyServer {
  (String, Exception)? drop;
  final rows = <Object?, Map<String, Object?>>{};
  final medals = <Object?, Map<String, Object?>>{};
  final upserts = <String>[];

  SupabaseProgressRemote remote({bool retry = true}) {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      httpClient: MockClient(_answer),
      postgrestOptions: PostgrestClientOptions(retryEnabled: retry),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(client.dispose);
    _signIn(client);
    return SupabaseProgressRemote(client);
  }

  Future<http.Response> _answer(http.Request request) async {
    final table = request.url.pathSegments.last;
    if (drop case (final call, final error)
        when call == '${request.method} $table') {
      throw error;
    }
    http.Response reply(Object? body, [int status = 200]) => http.Response(
      body == null ? '' : jsonEncode(body),
      status,
      request: request,
    );
    if (request.method == 'POST' && table == 'kept_medals') {
      for (final row in jsonDecode(request.body) as List<Object?>) {
        final fields = row! as Map<String, Object?>;
        medals[(fields['kind'], fields['module_id'])] = fields;
      }
      return reply(null, 201);
    }
    if (request.method == 'POST') {
      upserts.add(request.body);
      for (final row in jsonDecode(request.body) as List<Object?>) {
        final fields = row! as Map<String, Object?>;
        rows[fields['lesson_id']] = fields;
      }
      return reply(null, 201);
    }
    return switch (table) {
      'students' => reply([
        {'id': _studentId},
      ]),
      'kept_medals' => reply(medals.values.toList()),
      _ => reply(rows.values.toList()),
    };
  }
}
