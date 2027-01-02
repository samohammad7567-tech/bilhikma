import '../../../../core/enums/assessment_type_enum.dart';
import 'assessment_status.dart';

typedef AssessmentFilters = ({
  AssessmentType? type,
  AssessmentStatus? status,
  int? subjectId,
  int? lessonId,
});

const AssessmentFilters noAssessmentFilters = (
  type: null,
  status: null,
  subjectId: null,
  lessonId: null,
);
