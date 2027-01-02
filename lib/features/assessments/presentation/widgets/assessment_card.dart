import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../core/localization/lang_keys.dart';
import '../../../../core/enums/assessment_type_enum.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/ornamented_card.dart';
import '../../data/models/assessment_status.dart';
import '../../data/models/assessment_summary.dart';
import '../refactor/assessment_design.dart';
import '../refactor/assessment_labels.dart';
import 'assessment_badge.dart';

class AssessmentCard extends StatelessWidget {
  const AssessmentCard({
    required this.assessment,
    required this.onTap,
    super.key,
  });

  final AssessmentSummary assessment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final title =
        assessment.subjectName ??
        assessment.title ??
        assessment.type.labelKey.tr();
    final subtitle = assessment.lessonTitle;
    final hasLesson = subtitle != null && subtitle != title;
    final showStatus =
        assessment.displayStatus != AssessmentStatus.available ||
        assessment.type != AssessmentType.practice;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          if (!design.dark)
            const BoxShadow(
              color: Color(0x33C0A572),
              offset: Offset(4, 4),
              blurRadius: 4,
            ),
        ],
      ),
      child: Material(
        // Same surface and ornaments as SubjectCard for a consistent look.
        color: Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            const Positioned.fill(child: OrnamentBackdrop()),
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 14, 5),
                child: Column(
                  spacing: 6,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: design.text(
                                  12,
                                  line: 23,
                                  color: design.dark
                                      ? design.ink
                                      : Colors.black,
                                ),
                              ),
                              if (hasLesson)
                                Text(
                                  subtitle,
                                  style: design.text(
                                    12,
                                    line: 23,
                                    color: design.dark
                                        ? design.ink
                                        : Colors.black,
                                  ),
                                ),
                              AssessmentBadge.type(assessment.type),
                            ],
                          ),
                        ),
                        if (showStatus) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.topEnd,
                              child: AssessmentBadge.status(
                                assessment.displayStatus,
                                fallbackLabel: assessment.statusLabel,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: assessment.durationMinutes == null
                                ? const SizedBox.shrink()
                                : Wrap(
                                    spacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      AppIcon(
                                        asset: AssessmentDesign.asset(
                                          'clock.svg',
                                        ),
                                        size: 12,
                                        color: design.accent,
                                      ),
                                      Text(
                                        LangKeys.minuteCount.tr(
                                          namedArgs: {
                                            'count': assessmentNumber(
                                              context,
                                              assessment.durationMinutes!,
                                            ),
                                          },
                                        ),
                                        style: design.text(
                                          10,
                                          line: 23,
                                          color: design.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        if (assessment.maximumScore != null ||
                            assessment.awardedScore != null)
                          Flexible(
                            child: AssessmentScore(assessment: assessment),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AssessmentScore extends StatelessWidget {
  const AssessmentScore({required this.assessment, super.key});

  final AssessmentSummary assessment;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final awarded = assessment.awardedScore;
    final maximum = assessment.maximumScore;
    final passed = assessment.passed;
    final score = awarded != null && maximum != null
        ? '${assessmentNumber(context, awarded)}/${assessmentNumber(context, maximum)}'
        : LangKeys.assessmentPoints.tr(
            namedArgs: {
              'count': assessmentNumber(context, awarded ?? maximum!),
            },
          );
    final spokenScore = awarded == null || maximum == null
        ? score
        : LangKeys.assessmentScoreOutOf.tr(
            namedArgs: {
              'score': assessmentNumber(context, awarded),
              'total': assessmentNumber(context, maximum),
            },
          );
    final label = switch (passed) {
      true => '$spokenScore · ${LangKeys.assessmentPassed.tr()}',
      false => '$spokenScore · ${LangKeys.assessmentFailed.tr()}',
      null => spokenScore,
    };

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: passed == false ? design.paper.withValues(alpha: .65) : null,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: passed == false ? 10 : 0),
          child: Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (passed == true)
                AppIcon(
                  asset: AssessmentDesign.asset('correct.svg'),
                  size: 24,
                  color: design.accent,
                ),
              Text(
                score,
                textDirection: awarded != null && maximum != null
                    ? TextDirection.ltr
                    : null,
                style: design.text(
                  awarded == null ? 10 : 14,
                  line: 23,
                  weight: awarded == null ? FontWeight.w700 : FontWeight.w800,
                  color: passed == false
                      ? (design.dark
                            ? design.colors.error
                            : const Color(0xffF52525))
                      : design.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
