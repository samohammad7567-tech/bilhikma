import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/enums/assessment_type_enum.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../data/models/assessment_status.dart';

extension AssessmentTypeLabel on AssessmentType {
  String get labelKey => switch (this) {
    AssessmentType.lessonQuiz => LangKeys.assessmentLessonQuiz,
    AssessmentType.practice => LangKeys.assessmentPractice,
    AssessmentType.midterm => LangKeys.assessmentMidterm,
    AssessmentType.finalExam => LangKeys.assessmentFinalExam,
    AssessmentType.unknown => LangKeys.assessmentUnknownType,
  };

  /// Title of the assessment screen.
  String get screenTitleKey => switch (this) {
    AssessmentType.midterm => LangKeys.assessmentMidtermTitle,
    AssessmentType.practice => LangKeys.assessmentPracticeTitle,
    _ => LangKeys.assessmentDetails,
  };
}

extension AssessmentStatusLabel on AssessmentStatus {
  String get labelKey => switch (this) {
    AssessmentStatus.available => LangKeys.assessmentPublished,
    AssessmentStatus.inProgress => LangKeys.assessmentInProgress,
    AssessmentStatus.pendingReview => LangKeys.assessmentPendingReview,
    AssessmentStatus.graded => LangKeys.assessmentCorrected,
    AssessmentStatus.upcoming => LangKeys.assessmentUpcoming,
    AssessmentStatus.open => LangKeys.assessmentOpen,
    AssessmentStatus.locked => LangKeys.assessmentLocked,
    AssessmentStatus.unknown => LangKeys.assessmentUnknownStatus,
  };
}

String assessmentNumber(BuildContext context, num value) =>
    NumberFormat.decimalPattern(context.locale.toLanguageTag()).format(value);
