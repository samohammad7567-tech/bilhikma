import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/enums/lesson_category_enum.dart';
import '../../../../core/models/subject_content_model.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/utils/lesson_view_data.dart';
import '../../../../core/widgets/app_icon.dart';
import '../refactor/assessment_design.dart';
import '../refactor/assessment_labels.dart';
import 'assessment_ornament.dart';

class SubjectAssessmentHeader extends StatelessWidget {
  const SubjectAssessmentHeader({
    required this.subject,
    required this.onSelected,
    super.key,
  });

  final SubjectContentModel subject;
  final ValueChanged<LessonCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final gutter = AssessmentDesign.gutter(context, 38);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ColoredBox(
              color: design.sand,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: AssessmentOrnament(subjectHeader: true),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      subject.position > 0 ? 34 : 14,
                      12,
                      13,
                      14,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppIcon(
                          asset: AssessmentDesign.asset('subject_brand.svg'),
                          width: 60,
                          height: 58.1,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 4,
                            children: [
                              Text(
                                subject.name,
                                style: design.text(
                                  14,
                                  line: 24,
                                  color: design.dark
                                      ? design.ink
                                      : Colors.black,
                                ),
                              ),
                              Text(
                                NumberFormat.percentPattern(
                                  context.locale.toLanguageTag(),
                                ).format(subject.progress),
                                textAlign: TextAlign.end,
                                style: design.text(
                                  10,
                                  line: 20,
                                  color: design.accent,
                                ),
                              ),
                              LinearProgressIndicator(
                                value: subject.progress,
                                minHeight: 4,
                                backgroundColor: Colors.white,
                                valueColor: AlwaysStoppedAnimation(
                                  design.action,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (subject.position > 0)
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      bottom: 0,
                      width: 19,
                      child: ColoredBox(
                        color: AppColors.gold,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            assessmentNumber(context, subject.position),
                            textAlign: TextAlign.center,
                            style: design.text(
                              14,
                              line: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 25),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(12) > 16 ? 42 : 35,
          child: ListView.separated(
            reverse: true,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = category == LessonCategory.assessments;
              final color = selected ? Colors.white : design.accent;
              final (
                asset,
                iconWidth,
                iconHeight,
                minWidth,
              ) = switch (category) {
                LessonCategory.assessments => (
                  AssessmentDesign.asset('category.svg'),
                  18.0,
                  18.0,
                  110.0,
                ),
                LessonCategory.books => (
                  AssessmentDesign.asset('category_books.svg'),
                  18.0,
                  18.0,
                  90.0,
                ),
                LessonCategory.live => (
                  AssessmentDesign.asset('category_live.svg'),
                  19.0,
                  19.0,
                  111.0,
                ),
                LessonCategory.lessons => (
                  AssessmentDesign.asset('category_lessons.svg'),
                  23.0,
                  18.0,
                  89.0,
                ),
                LessonCategory.pictures => (category.icon, 18.0, 18.0, 89.0),
              };
              return Material(
                color: selected ? design.action : Colors.transparent,
                shape: StadiumBorder(
                  side: selected ? BorderSide.none : BorderSide(color: color),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelected(category),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: minWidth),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      child: Row(
                        spacing: 5,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            asset: asset,
                            width: iconWidth,
                            height: iconHeight,
                            color: color,
                          ),
                          Text(
                            category.label.tr(),
                            style: design.text(12, line: 19, color: color),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 26),
      ],
    );
  }
}

const _categories = [
  LessonCategory.assessments,
  LessonCategory.books,
  LessonCategory.live,
  LessonCategory.lessons,
  LessonCategory.pictures,
];
