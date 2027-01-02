import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/enums/assessment_type_enum.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/models/lessons_filter.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../lessons/data/repos/lessons_repo.dart';
import '../../../subjects/data/repos/subjects_repo.dart';
import '../../data/models/assessment_filters.dart';
import '../refactor/assessment_design.dart';

typedef _Options = Map<int, String>;

class AssessmentFilterSheet extends StatefulWidget {
  const AssessmentFilterSheet({
    required this.initial,
    this.subjectsRepo = const SubjectsRepo(),
    this.lessonsRepo = const LessonsRepo(),
    super.key,
  });

  final AssessmentFilters initial;
  final SubjectsRepo subjectsRepo;
  final LessonsRepo lessonsRepo;

  @override
  State<AssessmentFilterSheet> createState() => _AssessmentFilterSheetState();
}

class _AssessmentFilterSheetState extends State<AssessmentFilterSheet> {
  late AssessmentFilters filters = widget.initial;
  late Future<_Options> subjects = _loadSubjects();
  Future<_Options>? lessons;

  @override
  void initState() {
    super.initState();
    if (filters.subjectId case final id?
        when filters.type == AssessmentType.lessonQuiz) {
      lessons = _loadLessons(id);
    }
  }

  Future<_Options> _loadSubjects() async => {
    for (final s in await widget.subjectsRepo.fetchSubjects())
      if (s.categorySubjectId > 0) s.categorySubjectId: s.name,
  };

  Future<_Options> _loadLessons(int id) async => {
    for (final l in await widget.lessonsRepo.fetchAllLessons(
      LessonsFilter(categorySubjectId: id, perPage: 50),
    ))
      if (l.id > 0) l.id: l.title,
  };

  void _selectType(AssessmentType? type) {
    setState(() {
      filters = (
        type: type,
        status: null,
        subjectId: filters.subjectId,
        lessonId: null,
      );
      if (type == AssessmentType.lessonQuiz && filters.subjectId != null) {
        lessons = _loadLessons(filters.subjectId!);
      }
    });
  }

  void _selectSubject(int? id) {
    setState(() {
      filters = (
        type: filters.type,
        status: null,
        subjectId: id,
        lessonId: null,
      );
      lessons = id != null && filters.type == AssessmentType.lessonQuiz
          ? _loadLessons(id)
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    return SizedBox(
      height: (MediaQuery.sizeOf(context).height * .88)
          .clamp(0, 480)
          .toDouble(),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xff79747E),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              Text(
                LangKeys.assessmentFilters.tr(),
                textAlign: TextAlign.center,
                style: design.text(20, line: 28, color: design.accent),
              ),
              _FilterField<AssessmentType>(
                label: LangKeys.assessmentFilterType.tr(),
                value: filters.type,
                options: {
                  AssessmentType.lessonQuiz: LangKeys.assessmentFilterQuizzes
                      .tr(),
                  AssessmentType.midterm: LangKeys.assessmentFilterMidterms
                      .tr(),
                  AssessmentType.finalExam: LangKeys.assessmentFilterExams.tr(),
                  AssessmentType.practice: LangKeys.assessmentFilterPractice
                      .tr(),
                },
                placeholder: LangKeys.assessmentFilterAny.tr(),
                onChanged: _selectType,
              ),
              FutureBuilder<_Options>(
                future: subjects,
                builder: (context, snapshot) => _FilterField<int>(
                  label: LangKeys.assessmentFilterSubject.tr(),
                  placeholder: LangKeys.assessmentChooseSubject.tr(),
                  value: filters.subjectId,
                  options: snapshot.data,
                  onChanged: _selectSubject,
                  onRetry: snapshot.hasError
                      ? () => setState(() => subjects = _loadSubjects())
                      : null,
                ),
              ),
              if (filters.type == AssessmentType.lessonQuiz)
                FutureBuilder<_Options>(
                  future: lessons,
                  builder: (context, snapshot) => _FilterField<int>(
                    label: LangKeys.assessmentFilterLesson.tr(),
                    placeholder:
                        (filters.subjectId == null
                                ? LangKeys.assessmentChooseSubjectFirst
                                : LangKeys.assessmentChooseLesson)
                            .tr(),
                    value: filters.lessonId,
                    options: snapshot.connectionState == ConnectionState.done
                        ? snapshot.data
                        : null,
                    onChanged: (id) => setState(
                      () => filters = (
                        type: filters.type,
                        status: null,
                        subjectId: filters.subjectId,
                        lessonId: id,
                      ),
                    ),
                    onRetry: snapshot.hasError
                        ? () => setState(
                            () => lessons = _loadLessons(filters.subjectId!),
                          )
                        : null,
                  ),
                ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(filters),
                style: FilledButton.styleFrom(
                  backgroundColor: design.action,
                  minimumSize: const Size.fromHeight(40),
                  maximumSize: const Size.fromHeight(40),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  LangKeys.assessmentFilterApply.tr(),
                  style: design.text(
                    15,
                    line: 24,
                    color: design.dark ? Colors.white : design.paper,
                  ),
                ),
              ),
              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() {
                    filters = noAssessmentFilters;
                    lessons = null;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      LangKeys.assessmentFilterReset.tr(),
                      style: design.text(
                        12,
                        line: 28,
                        weight: FontWeight.w400,
                        color: design.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterField<T> extends StatelessWidget {
  const _FilterField({
    required this.label,
    required this.placeholder,
    required this.value,
    required this.options,
    required this.onChanged,
    this.onRetry,
  });

  final String label;
  final String placeholder;
  final T? value;
  final Map<T, String>? options;
  final ValueChanged<T?> onChanged;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final entries = options;
    final enabled = entries != null && entries.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(label, style: design.text(14, line: 20)),
        DecoratedBox(
          decoration: BoxDecoration(
            color: design.paper,
            border: Border.all(color: design.outline),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: onRetry != null
                ? SizedBox(
                    height: 38,
                    child: InkWell(
                      onTap: onRetry,
                      child: Center(
                        child: Text(
                          LangKeys.retry.tr(),
                          style: design.text(
                            14,
                            line: 24,
                            weight: FontWeight.w400,
                            color: design.accent,
                          ),
                        ),
                      ),
                    ),
                  )
                : Semantics(
                    label: label,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<T>(
                        isExpanded: true,
                        isDense: true,
                        // 40px Figma field = 1px borders + 38px row.
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        dropdownColor: design.paper,
                        style: design.text(
                          14,
                          line: 24,
                          weight: FontWeight.w400,
                        ),
                        icon: AppIcon(
                          asset: AssessmentDesign.asset(
                            enabled ? 'dropdown.svg' : 'dropdown_disabled.svg',
                          ),
                          width: 11.7,
                          height: 6.7,
                        ),
                        hint: Text(
                          placeholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        value: entries?.containsKey(value) == true
                            ? value
                            : null,
                        items: entries == null
                            ? null
                            : [
                                DropdownMenuItem<T>(child: Text(placeholder)),
                                for (final entry in entries.entries)
                                  DropdownMenuItem<T>(
                                    value: entry.key,
                                    child: Text(
                                      entry.value,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                        onChanged: enabled ? onChanged : null,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
