import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/json_reader.dart';
import '../../../../core/network/paginated_result.dart';
import '../../../../core/network/pagination_meta.dart';
import '../../../../core/utils/error_mapper.dart';
import '../models/assessment_filters.dart';
import '../models/assessment_summary.dart';

class AssessmentsDataSource {
  const AssessmentsDataSource({this.client = const ApiClient()});

  final ApiClient client;

  Future<PaginatedResult<AssessmentSummary>> fetchPage({
    required int page,
    required String search,
    required AssessmentFilters filters,
    int? categorySubjectId,
  }) async {
    try {
      final ApiEnvelope response = await client.get(
        ApiEndpoints.assessments,
        queryParameters: <String, dynamic>{
          'page': page,
          'per_page': 20,
          if (search.isNotEmpty) 'search': search,
          if (filters.type case final type?) 'type': type.key,
          if (filters.status case final status?) 'status': status.key,
          if (categorySubjectId != null)
            'category_subject_id': categorySubjectId,
        },
      );
      final Map<String, dynamic> data = response.dataMap;
      final Object? rawItems = data['items'];
      if (rawItems is! List ||
          Json.asOptionalInt(data['current_page']) != page ||
          (Json.asOptionalInt(data['per_page']) ?? 0) <= 0 ||
          (Json.asOptionalInt(data['total']) ?? -1) < 0) {
        throw const FormatException('Invalid assessments page');
      }
      final items = Json.asList<AssessmentSummary>(
        rawItems,
        AssessmentSummary.fromJson,
      );
      if (items.length != rawItems.length) {
        throw const FormatException('Invalid assessment item');
      }
      return PaginatedResult<AssessmentSummary>(
        items: items,
        meta: PaginationMeta.fromJson(data),
      );
    } catch (error) {
      throw ErrorMapper.toException(error);
    }
  }
}
