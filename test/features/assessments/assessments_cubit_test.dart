import 'dart:async';

import 'package:bilhikma/core/enums/assessment_type_enum.dart';
import 'package:bilhikma/core/network/paginated_result.dart';
import 'package:bilhikma/core/network/pagination_meta.dart';
import 'package:bilhikma/core/utils/error_mapper.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_filters.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_summary.dart';
import 'package:bilhikma/features/assessments/data/repos/assessments_repo.dart';
import 'package:bilhikma/features/assessments/presentation/cubit/assessments_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'lesson filter skips nonmatching subject pages and matches the exact lesson ID',
    () async {
      final repo = _Repo();
      final cubit = AssessmentsCubit(repo: repo);
      addTearDown(cubit.close);
      final applied = cubit.applyFilters((
        type: AssessmentType.lessonQuiz,
        subjectId: 103,
        lessonId: 214,
        status: null,
      ));
      expect(repo.requests.single.categorySubjectId, 103);

      PaginatedResult<AssessmentSummary> lessonPage(int page, int lessonId) =>
          PaginatedResult(
            items: [
              AssessmentSummary.fromJson({
                'id': page,
                'type': 'lesson_quiz',
                'lesson': {'id': lessonId, 'title': 'Lesson'},
              }),
            ],
            meta: PaginationMeta(currentPage: page, perPage: 1, total: 2),
          );

      repo.requests.first.response.complete(lessonPage(1, 213));
      await Future<void>.delayed(Duration.zero);
      expect(repo.requests.last.page, 2);
      expect(cubit.state.isLoading, isTrue);
      repo.requests.last.response.complete(lessonPage(2, 214));
      await applied;
      expect(cubit.state.items.single.contentId, 214);
      expect(cubit.state.nextPage, isNull);
    },
  );

  testWidgets('debounces search and rejects an older response', (tester) async {
    final repo = _Repo();
    final cubit = AssessmentsCubit(repo: repo, categorySubjectId: 103);
    final initial = cubit.refresh();
    expect(cubit.state.isLoading, isTrue);
    cubit.search('lesson');
    await tester.pump(const Duration(milliseconds: 200));
    cubit.search(' lesson one ');
    await tester.pump(const Duration(milliseconds: 349));
    expect(repo.requests, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(repo.requests.last.search, 'lesson one');
    expect(repo.requests.last.categorySubjectId, 103);

    repo.requests.last.response.complete(_page([52]));
    await tester.pump();
    repo.requests.first.response.complete(_page([57]));
    await initial;
    expect(cubit.state.items.single.id, 52);
    await cubit.close();
  });

  test('paginates once, preserves rows on an error, and retries', () async {
    final repo = _Repo();
    final cubit = AssessmentsCubit(repo: repo);
    addTearDown(cubit.close);

    final initial = cubit.refresh();
    repo.requests.last.response.complete(_page([17, 28], total: 3));
    await initial;
    final loadingMore = cubit.loadMore();
    await cubit.loadMore();
    expect(repo.requests.map((request) => request.page), [1, 2]);
    repo.requests.last.response.completeError(
      const AppException('no_internet_connection'),
    );
    await loadingMore;
    expect(cubit.state.items.map((assessment) => assessment.id), [17, 28]);
    expect(cubit.state.failedToLoadMore, isTrue);

    final retry = cubit.loadMore();
    repo.requests.last.response.complete(_page([28, 52], page: 2, total: 3));
    await retry;
    expect(cubit.state.items.map((assessment) => assessment.id), [17, 28, 52]);
    expect(cubit.state.nextPage, isNull);

    final refresh = cubit.refresh();
    repo.requests.last.response.completeError(
      const AppException('no_internet_connection'),
    );
    await refresh;
    expect(cubit.state.items, hasLength(3));
    expect(cubit.state.failedToLoadMore, isFalse);
  });

  test(
    'applying and resetting filters reloads page one and discards stale rows',
    () async {
      final repo = _Repo();
      final cubit = AssessmentsCubit(repo: repo);
      final filtered = cubit.applyFilters((
        type: AssessmentType.practice,
        status: null,
        subjectId: null,
        lessonId: null,
      ));
      expect(repo.requests.last.filters.type, AssessmentType.practice);
      final reset = cubit.applyFilters(noAssessmentFilters);
      expect(repo.requests.last.filters, noAssessmentFilters);
      expect(repo.requests.last.page, 1);
      repo.requests.last.response.complete(_page([]));
      await reset;
      repo.requests.first.response.complete(_page([57]));
      await cubit.close();
      await filtered;
      expect(cubit.state.items, isEmpty);
    },
  );
}

PaginatedResult<AssessmentSummary> _page(
  List<int> ids, {
  int page = 1,
  int? total,
}) => PaginatedResult(
  items: [
    for (final id in ids) AssessmentSummary.fromJson({'id': id}),
  ],
  meta: PaginationMeta(
    currentPage: page,
    perPage: 2,
    total: total ?? ids.length,
  ),
);

typedef _Request = ({
  int page,
  String search,
  AssessmentFilters filters,
  int? categorySubjectId,
  Completer<PaginatedResult<AssessmentSummary>> response,
});

class _Repo extends AssessmentsRepo {
  final requests = <_Request>[];

  @override
  Future<PaginatedResult<AssessmentSummary>> fetchPage({
    required int page,
    required String search,
    required AssessmentFilters filters,
    int? categorySubjectId,
  }) {
    final response = Completer<PaginatedResult<AssessmentSummary>>();
    requests.add((
      page: page,
      search: search,
      filters: filters,
      categorySubjectId: categorySubjectId,
      response: response,
    ));
    return response.future;
  }
}
