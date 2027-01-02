import '../../data/models/assessment_summary.dart';

class AssessmentsArgs {
  const AssessmentsArgs.global() : categorySubjectId = null;
  const AssessmentsArgs.subject(int id)
    : assert(id > 0),
      categorySubjectId = id;

  final int? categorySubjectId;
}

class AssessmentDetailArgs {
  const AssessmentDetailArgs({required this.assessment});

  final AssessmentSummary assessment;
}
