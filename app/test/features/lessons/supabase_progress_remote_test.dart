import 'dart:convert';

import 'package:app/features/lessons/data/supabase_progress_remote.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _studentId = '00000000-0000-0000-0000-0000000000d1';

/// Answers as PostgREST does and records the requests it gets.
final class _Server {
  _Server({
    this.students = const [
      {'id': _studentId},
    ],
    this.rows = const [],
    this.medals = const [],
    this.failOn,
  });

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
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(client.dispose);
    return SupabaseProgressRemote(client);
  }

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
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
      throwsA(isA<NoStudentException>()),
    );
    expect(server.writes, isEmpty);
  });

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
        throwsA(isA<Exception>()),
      );
    });
  }
}
