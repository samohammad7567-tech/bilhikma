import '../../../../core/network/paginated_result.dart';
import '../data_source/assessments_data_source.dart';
import '../models/assessment_filters.dart';
import '../models/assessment_summary.dart';

class AssessmentsRepo {
  const AssessmentsRepo({this.dataSource = const AssessmentsDataSource()});

  final AssessmentsDataSource dataSource;

  Future<PaginatedResult<AssessmentSummary>> fetchPage({
    required int page,
    required String search,
    required AssessmentFilters filters,
    int? categorySubjectId,
  }) => dataSource.fetchPage(
    page: page,
    search: search,
    filters: filters,
    categorySubjectId: categorySubjectId,
  );
}
