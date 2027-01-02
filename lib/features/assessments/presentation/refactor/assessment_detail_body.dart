import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/lang_keys.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../lesson_test/presentation/refactor/lesson_test_args.dart';
import '../../data/models/assessment_status.dart';
import '../../data/models/assessment_summary.dart';
import '../widgets/assessment_badge.dart';
import '../widgets/assessment_card.dart';
import '../widgets/assessment_detail_sections.dart';
import 'assessment_overview.dart';
import 'assessment_design.dart';

class AssessmentDetailBody extends StatelessWidget {
  const AssessmentDetailBody({required this.assessment, super.key});

  final AssessmentSummary assessment;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      children: <Widget>[
        AssessmentOverview(assessment: assessment),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AssessmentBadge.status(
            assessment.displayStatus,
            fallbackLabel: assessment.statusLabel,
          ),
        ),
        const SizedBox(height: 12),
        if (assessment.awardedScore != null)
          AssessmentDetailPanel(
            icon: 'event.svg',
            title: LangKeys.resultLabel.tr(),
            child: AssessmentScore(assessment: assessment),
          ),
        if (assessment.canViewResult) ...[
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.lessonTest,
              arguments: LessonTestArgs(
                lessonId: assessment.contentId ?? 0,
                quizId: assessment.id,
                attemptId: assessment.attemptId,
                openResult: true,
                popOnResultBack: true,
                requireMatchingAssessment: true,
              ),
            ),
            child: Text(LangKeys.viewResultAndReview.tr()),
          ),
        ] else if (assessment.awardedScore == null) ...[
          if (assessment.displayStatus == AssessmentStatus.pendingReview)
            AssessmentDetailPanel(
              icon: 'event.svg',
              title: LangKeys.assessmentResultDisplay.tr(),
              child: Text(_unavailableKey.tr()),
            )
          else
            Text(
              _unavailableKey.tr(),
              style: AssessmentDesign(
                context,
              ).text(13, weight: FontWeight.w400),
            ),
        ],
      ],
    ),
  );

  String get _unavailableKey => switch (assessment.displayStatus) {
    AssessmentStatus.locked => LangKeys.assessmentLockedMessage,
    AssessmentStatus.pendingReview => LangKeys.assessmentResultPending,
    AssessmentStatus.upcoming => LangKeys.assessmentNotOpenYet,
    AssessmentStatus.available ||
    AssessmentStatus.open ||
    AssessmentStatus.inProgress when !assessment.type.isSupported =>
      LangKeys.assessmentUnsupportedMessage,
    _ => LangKeys.assessmentUnavailable,
  };
}
