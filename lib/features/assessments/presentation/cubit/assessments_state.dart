part of 'assessments_cubit.dart';

class AssessmentsState {
  const AssessmentsState({
    this.query = '',
    this.filters = noAssessmentFilters,
    this.items = const <AssessmentSummary>[],
    this.nextPage,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorKey,
    this.failedToLoadMore = false,
  });

  final String query;
  final AssessmentFilters filters;
  final List<AssessmentSummary> items;
  final int? nextPage;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorKey;
  final bool failedToLoadMore;
}
