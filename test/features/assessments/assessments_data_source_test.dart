import 'package:bilhikma/core/enums/assessment_type_enum.dart';
import 'package:bilhikma/core/network/api_client.dart';
import 'package:bilhikma/core/network/api_envelope.dart';
import 'package:bilhikma/core/utils/error_mapper.dart';
import 'package:bilhikma/features/assessments/data/data_source/assessments_data_source.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_filters.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_status.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_summary.dart';
import 'package:flutter_test/flutter_test.dart';

const _gradedLesson = <String, dynamic>{
  'id': 17,
  'kind': 'electronic',
  'type': 'lesson_quiz',
  'title': 'فحص حقول الأسئلة 1',
  'subject': {'category_subject_id': 109, 'name': 'فحص شامل للاختبارات'},
  'lesson': {'id': 183, 'title': 'اختبار أنواع الأسئلة وحقولها'},
  'max_score': 56,
  'pass_score': 100,
  'status': 'graded',
  'status_label': 'مصحح',
  'my_score': 16.33,
  'is_passed': false,
  'is_locked': false,
  'attempt_id': 371,
};

void main() {
  test(
    'reads the documented response and sends only supported query fields',
    () async {
      final client = _ListClient({
        'items': [_gradedLesson],
        'count': 1,
        'current_page': 1,
        'per_page': 20,
        'total': 24,
      });
      final page = await AssessmentsDataSource(client: client).fetchPage(
        page: 1,
        search: 'اختبار',
        filters: (
          type: AssessmentType.lessonQuiz,
          status: AssessmentStatus.graded,
          subjectId: null,
          lessonId: null,
        ),
        categorySubjectId: 109,
      );

      expect(client.path, '/user/assessments');
      expect(client.query, {
        'type': 'lesson_quiz',
        'status': 'graded',
        'search': 'اختبار',
        'category_subject_id': 109,
        'page': 1,
        'per_page': 20,
      });
      expect(page.hasMore, isTrue);
      expect(page.meta.nextPage, 2);
      final assessment = page.items.single;
      expect(assessment.id, 17);
      expect(assessment.contentId, 183);
      expect(assessment.attemptId, 371);
      expect(assessment.categorySubjectId, 109);
      expect(assessment.awardedScore, 16.33);
      expect(assessment.passed, isFalse);
      expect(assessment.canViewResult, isTrue);
      expect(
        AssessmentSummary.fromJson(assessment.toJson()).toJson(),
        assessment.toJson(),
      );
    },
  );

  test(
    'does not expose a score until the assessment is graded and unlocked',
    () {
      for (final status in [
        'available',
        'in_progress',
        'pending_review',
        'new_value',
      ]) {
        final assessment = AssessmentSummary.fromJson({
          ..._gradedLesson,
          'status': status,
        });
        expect(assessment.awardedScore, isNull, reason: status);
        expect(assessment.passed, isNull, reason: status);
        expect(assessment.canViewResult, isFalse, reason: status);
        expect(assessment.toJson()['my_score'], isNull, reason: status);
      }
      final locked = AssessmentSummary.fromJson({
        ..._gradedLesson,
        'is_locked': true,
      });
      expect(locked.awardedScore, isNull);
      expect(locked.displayStatus, AssessmentStatus.locked);
      expect(locked.canOpenQuiz, isFalse);
      expect(locked.canViewResult, isFalse);
    },
  );

  test('midterm and practice open without a lesson; final_exam does not', () {
    for (final String type in ['practice', 'midterm']) {
      final assessment = AssessmentSummary.fromJson({
        'id': 84,
        'kind': 'electronic',
        'type': type,
        'status': 'available',
        'lesson': null,
        'opens_at': '2026-01-01T00:00:00+00:00',
        'closes_at': '2999-02-24T23:59:59+00:00',
      });
      expect(assessment.contentId, isNull, reason: type);
      expect(assessment.canOpenQuiz, isTrue, reason: type);
      expect(assessment.displayStatus, AssessmentStatus.available);
    }
    final upcoming = AssessmentSummary.fromJson({
      'id': 85,
      'kind': 'electronic',
      'type': 'midterm',
      'status': 'available',
      'opens_at': '2999-01-01T00:00:00+00:00',
    });
    expect(upcoming.isUpcoming, isTrue);
    expect(upcoming.displayStatus, AssessmentStatus.upcoming);
    expect(upcoming.canOpenQuiz, isFalse);

    final closed = AssessmentSummary.fromJson({
      'id': 86,
      'kind': 'electronic',
      'type': 'midterm',
      'status': 'available',
      'closes_at': '2000-01-01T00:00:00+00:00',
    });
    expect(closed.isExpiredUnsubmitted, isTrue);
    expect(closed.canOpenQuiz, isFalse);
  });

  test('final exams stay read-only and optional times round-trip', () {
    for (final String type in ['final_exam']) {
      final assessment = AssessmentSummary.fromJson({
        'id': 57,
        'kind': 'electronic',
        'type': type,
        'status': 'available',
        'duration_minutes': 20,
        'opens_at': '2026-12-22T09:00:00+03:00',
        'closes_at': 'invalid',
      });
      expect(assessment.contentId, isNull);
      expect(assessment.canOpenQuiz, isFalse);
      expect(assessment.opensAt?.toUtc(), DateTime.utc(2026, 12, 22, 6));
      expect(assessment.closesAt, isNull);
      expect(assessment.toJson()['opens_at'], '2026-12-22T06:00:00.000Z');
    }
    final unknown = AssessmentSummary.fromJson({
      'id': 1,
      'duration_minutes': -4,
    });
    expect(unknown.type, AssessmentType.unknown);
    expect(unknown.durationMinutes, isNull);
    expect(unknown.canOpenQuiz, isFalse);
  });

  test('distinguishes an empty page from an invalid response', () async {
    final client = _ListClient({
      'items': [],
      'count': 0,
      'current_page': 1,
      'per_page': 20,
      'total': 0,
    });
    final source = AssessmentsDataSource(client: client);
    final page = await source.fetchPage(
      page: 1,
      search: '',
      filters: noAssessmentFilters,
    );
    expect(page.isEmpty, isTrue);
    expect(client.query, {'page': 1, 'per_page': 20});

    client.body.remove('per_page');
    await expectLater(
      source.fetchPage(page: 1, search: '', filters: noAssessmentFilters),
      throwsA(isA<AppException>()),
    );
  });
}

class _ListClient extends ApiClient {
  _ListClient(this.body);

  final Map<String, dynamic> body;
  String? path;
  Map<String, dynamic>? query;

  @override
  Future<ApiEnvelope> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    this.path = path;
    query = queryParameters;
    return ApiEnvelope(statusCode: 1, data: body);
  }
}
