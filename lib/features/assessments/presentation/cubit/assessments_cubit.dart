import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/paginated_result.dart';
import '../../../../core/utils/error_mapper.dart';
import '../../data/models/assessment_filters.dart';
import '../../data/models/assessment_summary.dart';
import '../../data/repos/assessments_repo.dart';

part 'assessments_state.dart';

class AssessmentsCubit extends Cubit<AssessmentsState> {
  AssessmentsCubit({required this.repo, this.categorySubjectId})
    : super(const AssessmentsState());

  final int? categorySubjectId;
  final AssessmentsRepo repo;

  Timer? _debounce;
  int _revision = 0;

  void search(String value) {
    final String query = value.trim();
    if (query == state.query) return;

    _debounce?.cancel();
    _revision++;
    emit(
      AssessmentsState(query: query, filters: state.filters, isLoading: true),
    );
    if (query.isEmpty) {
      unawaited(refresh());
    } else {
      _debounce = Timer(const Duration(milliseconds: 350), refresh);
    }
  }

  Future<void> applyFilters(AssessmentFilters filters) async {
    if (filters == state.filters) return;
    emit(
      AssessmentsState(query: state.query, filters: filters, isLoading: true),
    );
    await refresh();
  }

  Future<void> refresh() {
    _debounce?.cancel();
    return _fetch(page: 1, revision: ++_revision);
  }

  Future<void> loadMore() async {
    final int? nextPage = state.nextPage;
    if (nextPage == null || state.isLoading || state.isLoadingMore) return;
    await _fetch(page: nextPage, revision: _revision);
  }

  Future<void> _fetch({required int page, required int revision}) async {
    final AssessmentsState before = state;
    final bool append = page > 1;
    emit(
      AssessmentsState(
        query: before.query,
        filters: before.filters,
        items: before.items,
        nextPage: before.nextPage,
        isLoading: !append,
        isLoadingMore: append,
      ),
    );
    try {
      final int? lessonId = before.filters.lessonId;
      int requestPage = page;
      PaginatedResult<AssessmentSummary> result;
      Iterable<AssessmentSummary> matching;
      // The list endpoint accepts a subject filter. Scan its pages for an
      // exact lesson ID so duplicate lesson titles do not broaden the filter.
      do {
        result = await repo.fetchPage(
          page: requestPage,
          search: before.query,
          filters: before.filters,
          categorySubjectId: categorySubjectId ?? before.filters.subjectId,
        );
        if (isClosed || revision != _revision) return;
        // The server hides closed, unsubmitted assessments; drop any that
        // slip through so a closed midterm is never offered.
        matching = result.items.where(
          (item) =>
              !item.isExpiredUnsubmitted &&
              (lessonId == null || item.contentId == lessonId),
        );
        requestPage = result.meta.nextPage;
      } while (matching.isEmpty && result.hasMore && lessonId != null);

      final items = <int, AssessmentSummary>{
        if (append)
          for (final item in before.items) item.id: item,
        for (final item in matching) item.id: item,
      };
      emit(
        AssessmentsState(
          query: before.query,
          filters: before.filters,
          items: List<AssessmentSummary>.unmodifiable(items.values),
          nextPage: result.hasMore ? result.meta.nextPage : null,
        ),
      );
    } catch (error) {
      if (isClosed || revision != _revision) return;
      emit(
        AssessmentsState(
          query: before.query,
          filters: before.filters,
          items: before.items,
          nextPage: before.nextPage,
          errorKey: ErrorMapper.map(error),
          failedToLoadMore: append,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
