import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_section_scaffold.dart';
import '../../../lesson_test/presentation/refactor/lesson_test_args.dart';
import '../../../lesson_test/presentation/screens/lesson_test_screen.dart';
import '../refactor/assessment_detail_body.dart';
import '../refactor/assessment_labels.dart';
import '../refactor/assessment_overview.dart';
import '../refactor/assessment_routes_args.dart';
import '../widgets/assessment_page_header.dart';

class AssessmentDetailScreen extends StatelessWidget {
  const AssessmentDetailScreen({required this.args, super.key});

  final AssessmentDetailArgs args;

  @override
  Widget build(BuildContext context) {
    final assessment = args.assessment;
    final String title = assessment.type.screenTitleKey.tr();
    if (assessment.canOpenQuiz) {
      return LessonTestScreen(
        args: LessonTestArgs(
          // Midterm and practice have no lesson; they load by assessment ID.
          lessonId: assessment.contentId ?? 0,
          quizId: assessment.id,
          popOnResultBack: true,
          requireMatchingAssessment: true,
        ),
        introTitle: title,
        runningTitle: assessment.type.isLessonQuiz ? null : title,
        introHeader: (onBack) =>
            AssessmentPageHeader(title: title, onBack: onBack, detail: true),
        introOverview: (quiz) =>
            AssessmentOverview(assessment: assessment, quiz: quiz),
      );
    }

    return AppSectionScaffold(
      title: title,
      header: AssessmentPageHeader(
        title: title,
        onBack: () => Navigator.of(context).pop(),
        detail: true,
      ),
      child: AssessmentDetailBody(assessment: assessment),
    );
  }
}
