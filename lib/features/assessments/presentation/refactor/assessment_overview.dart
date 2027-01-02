import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/lang_keys.dart';
import '../../../lesson_test/data/models/lesson_test_model.dart';
import '../../data/models/assessment_summary.dart';
import '../widgets/assessment_badge.dart';
import '../widgets/assessment_detail_sections.dart';
import 'assessment_design.dart';
import 'assessment_labels.dart';

class AssessmentOverview extends StatelessWidget {
  const AssessmentOverview({required this.assessment, this.quiz, super.key});

  final AssessmentSummary assessment;
  final LessonTestModel? quiz;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final quiz = this.quiz;
    final title = (quiz?.title.trim().isNotEmpty ?? false)
        ? quiz!.title
        : assessment.title ??
              assessment.lessonTitle ??
              assessment.type.labelKey.tr();
    final instructions = quiz?.instructions?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 11,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: design.dark ? design.action : const Color(0xff2B3B2B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: design.text(
                          25,
                          line: 33,
                          color: const Color(0xffF7F4ED),
                        ),
                      ),
                    ),
                    AssessmentBadge.type(assessment.type, onHero: true),
                  ],
                ),
                if (assessment.subjectName case final subjectName?
                    when subjectName != title)
                  Text(
                    subjectName,
                    style: design.text(
                      14,
                      line: 23,
                      weight: FontWeight.w400,
                      color: const Color(0xffF7F4ED),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (quiz != null ||
            assessment.maximumScore != null ||
            assessment.passPercent != null)
          AssessmentMetrics(
            questionCount: quiz?.questionCount,
            maximumScore: assessment.maximumScore ?? quiz?.totalScore,
            passPercent: assessment.passPercent ?? quiz?.passScore.toDouble(),
          ),
        if (instructions != null && instructions.isNotEmpty)
          AssessmentDetailPanel(
            icon: 'info.svg',
            iconSize: 24,
            title: LangKeys.assessmentInstructions.tr(),
            isInstructions: true,
            child: AssessmentInstructions(text: instructions),
          ),
        if (quiz?.isBlocking ?? false)
          AssessmentDetailPanel(
            icon: 'effect.svg',
            title: LangKeys.assessmentEffect.tr(),
            child: AssessmentDetailRow(
              label: LangKeys.assessmentUnlockRequirement.tr(),
              value: LangKeys.assessmentYes.tr(),
            ),
          ),
        if (quiz?.hasTimeLimit == true ||
            assessment.durationMinutes != null ||
            assessment.opensAt != null ||
            assessment.closesAt != null)
          AssessmentSchedule(
            assessment: assessment,
            durationMinutes: quiz?.hasTimeLimit == true
                ? quiz?.timeLimitMinutes
                : null,
          ),
      ],
    );
  }
}
